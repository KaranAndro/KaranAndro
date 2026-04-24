/*
 *  filemanager.cpp
 *
 *  Created on: 18-May-2021
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description: This class is responsible to control all the operations related to Mavlink file transfer protocol.
 *               It handles operations like Create, Delete, Upload, Download, Listing of files using MAVFTP protocol.
 *               The MAVFTP Protocol enables an FTP-like file transfer protocol over MAVLink.
 *               It supports common FTP operations like: reading, truncating, writing, removing and creating files,
 *               listing and removing directories.
 *   Copyright: PDRL@2021
 */

#include "filemanager.h"
#include <QDebug>
#include "VehicleManager/CommLink/myserialport.h"

FileManager* FileManager::m_instance = nullptr;

/// @brief: constructor of FileManager class
FileManager::FileManager(QObject *parent)
    : QObject(parent)
    , m_currentOperation(kCOIdle)
    , m_activeSession(0)
    , m_missingDownloadedBytes(0)
    , m_downloadingMissingParts(false)
{
    connect(&m_ackTimer, &QTimer::timeout, this, &FileManager::ackTimeout);
    m_lastOutgoingRequest.hdr.seqNumber = 0;
    // Make sure we don't have bad structure packing
    Q_ASSERT(sizeof(RequestHeader) == 12);
}

/// @brief Returns the Singleton object of FileManager class.
FileManager* FileManager::getInstance()
{
    if (FileManager::m_instance == nullptr)
    {
        FileManager::m_instance = new FileManager(nullptr);
    }
    return FileManager::m_instance;
}

/// @brief Respond to the Ack associated with the Open command with the next read command.
void FileManager::openAckResponse(Request* openAck)
{
    Q_ASSERT(m_currentOperation == kCOOpenRead || m_currentOperation == kCOOpenBurst);
    m_currentOperation = m_currentOperation == kCOOpenRead ? kCORead : kCOBurst;
    m_activeSession = openAck->hdr.session;

    // File length comes back in data
    Q_ASSERT(openAck->hdr.size == sizeof(uint32_t));
    m_downloadFileSize = openAck->openFileLength;

    // Start the sequence of read commands
    m_downloadOffset = 0;            // Start reading at beginning of file
    m_readFileAccumulator.clear();   // Start with an empty file
    m_missingDownloadedBytes = 0;
    m_downloadingMissingParts = false;
    m_missingData.clear();

    // create request to read file
    Request request;
    request.hdr.session = m_activeSession;
    Q_ASSERT(m_currentOperation == kCORead || m_currentOperation == kCOBurst);
    request.hdr.opcode = m_currentOperation == kCORead ? kCmdReadFile : kCmdBurstReadFile;
    request.hdr.offset = m_downloadOffset;
    request.hdr.size = sizeof(request.data);
    sendRequest(&request);
}

/// @brief request the next missing part of a (partially) downloaded file
void FileManager::requestMissingData()
{
    if (m_missingData.empty()) {
        m_downloadingMissingParts = false;
        m_missingDownloadedBytes = 0;
        // there might be more data missing at the end
        if ((uint32_t)m_readFileAccumulator.length() != m_downloadFileSize) {
            m_downloadOffset = m_readFileAccumulator.length();
        } else {
            closeDownloadSession(true);
            return;
        }
    } else {
        m_downloadOffset = m_missingData.head().offset;
    }

    Request request;
    m_currentOperation = kCORead;
    request.hdr.session = m_activeSession;
    request.hdr.opcode = kCmdReadFile;
    request.hdr.offset = m_downloadOffset;
    request.hdr.size = sizeof(request.data);
    sendRequest(&request);
}

/// @brief Closes out a download session by writing the file and doing cleanup.
/// @param success true: successful download completion, false: error during download
void FileManager::closeDownloadSession(bool success)
{
    m_currentOperation = kCOIdle;
    if (success) {
        if (m_missingDownloadedBytes > 0 || (uint32_t)m_readFileAccumulator.length() < m_downloadFileSize) {
            // we're not done yet: request the missing parts individually (either we had missing parts or
            // the last (few) packets right before the EOF got dropped)
            m_downloadingMissingParts = true;
            requestMissingData();
            return;
        }

        QString downloadFilePath = m_readFileDownloadDir.absoluteFilePath(m_readFileDownloadFilename);
        QFile file(downloadFilePath);
        if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
            emitErrorMessage(tr("Unable to open local file for writing (%1)").arg(downloadFilePath));
            return;
        }

        qint64 bytesWritten = file.write((const char *)m_readFileAccumulator, m_readFileAccumulator.length());
        if (bytesWritten != m_readFileAccumulator.length()) {
            file.close();
            emitErrorMessage(tr("Unable to write data to local file (%1)").arg(downloadFilePath));
            return;
        }
        file.close();
        emit commandComplete();
    }

    // clear the data
    m_readFileAccumulator.clear();

    // Close the open session
    sendResetCommand();
}

/// @brief Closes out an upload session doing cleanup.
/// @param success true: successful upload completion, false: error during download
void FileManager::closeUploadSession(bool success)
{
    m_currentOperation = kCOIdle;
    m_writeFileAccumulator.clear();
    m_writeFileSize = 0;

    if (success) {
        emit commandComplete();
    }

    // Close the open session
    sendResetCommand();
}

/// @brief Respond to the Ack associated with the Read or Stream commands.
/// @param readFile: true: read file, false: stream file
void FileManager::downloadAckResponse(Request* readAck, bool readFile)
{
    if (readAck->hdr.session != m_activeSession) {
        closeDownloadSession(false /* failure */);
        emitErrorMessage(tr("Download: Incorrect session returned"));
        return;
    }

    if (readAck->hdr.offset != m_downloadOffset) {
        if (readFile) {
            closeDownloadSession(false /* failure */);
            emitErrorMessage(tr("Download: Offset returned (%1) differs from offset requested/expected (%2)").arg(readAck->hdr.offset).arg(m_downloadOffset));
            return;
        } else { // burst
            if (readAck->hdr.offset < m_downloadOffset) { // old data: ignore it
                setupAckTimeout();
                return;
            }
            // keep track of missing data chunks
            MissingData missingData;
            missingData.offset = m_downloadOffset;
            missingData.size = readAck->hdr.offset - m_downloadOffset;
            m_missingData.push_back(missingData);
            m_missingDownloadedBytes += readAck->hdr.offset - m_downloadOffset;
            m_downloadOffset = readAck->hdr.offset;
            m_readFileAccumulator.resize(m_downloadOffset); // placeholder for the missing data
        }
    }

    if (m_downloadingMissingParts) {
        Q_ASSERT(m_missingData.head().offset == m_downloadOffset);
        m_missingDownloadedBytes -= readAck->hdr.size;
        m_readFileAccumulator.replace(m_downloadOffset, readAck->hdr.size, (const char*)readAck->data, readAck->hdr.size);
        if (m_missingData.head().size <= readAck->hdr.size) {
            m_missingData.pop_front();
        } else {
            m_missingData.head().size -= readAck->hdr.size;
            m_missingData.head().offset += readAck->hdr.size;
        }
    } else {
        m_downloadOffset += readAck->hdr.size;
        m_readFileAccumulator.append((const char*)readAck->data, readAck->hdr.size);
    }

    if (m_downloadFileSize != 0) {
        emit commandProgress(100 * ((float)(m_readFileAccumulator.length() - m_missingDownloadedBytes) / (float)m_downloadFileSize));
    }

    if (m_downloadingMissingParts) {
        requestMissingData();
    } else if (readFile || readAck->hdr.burstComplete) {
        // Possibly still more data to read, send next read request

        Request request;
        request.hdr.session = m_activeSession;
        request.hdr.opcode = readFile ? kCmdReadFile : kCmdBurstReadFile;
        request.hdr.offset = m_downloadOffset;
        request.hdr.size = 0;

        sendRequest(&request);
    } else if (!readFile) {
        // Streaming, so next ack should come automatically
        setupAckTimeout();
    }
}

/// @brief Respond to the Ack associated with the List command.
void FileManager::listAckResponse(Request* listAck)
{
    if (listAck->hdr.offset != m_listOffset) {
        // this is a real error (directory listing is synchronous), no need to retransmit
        m_currentOperation = kCOIdle;
        emitErrorMessage(tr("List: Offset returned (%1) differs from offset requested (%2)").arg(listAck->hdr.offset).arg(m_listOffset));
        return;
    }

    uint8_t offset = 0;
    uint8_t cListEntries = 0;
    uint8_t cBytes = listAck->hdr.size;

    // parse filenames out of the buffer
    while (offset < cBytes) {
        const char * ptr = ((const char *)listAck->data) + offset;

        // get the length of the name
        uint8_t cBytesLeft = cBytes - offset;
        uint8_t nlen = static_cast<uint8_t>(strnlen(ptr, cBytesLeft));
        if ((*ptr == 'S' && nlen > 1) || (*ptr != 'S' && nlen < 2)) {
            m_currentOperation = kCOIdle;
            emitErrorMessage(tr("Incorrectly formed list entry: '%1'").arg(ptr));
            return;
        } else if (nlen == cBytesLeft) {
            m_currentOperation = kCOIdle;
            emitErrorMessage(tr("Missing NULL termination in list entry"));
            return;
        }

        // Returned names are prepended with D for directory, F for file, S for skip
        if (*ptr == 'F' || *ptr == 'D') {
            // put it in the view
            emitListEntry(ptr);
        } else if (*ptr == 'S') {
            // do nothing
        } else {
            //qDebug() << "unknown entry :" << ptr;
        }

        // account for the name + NUL
        offset += nlen + 1;
        cListEntries++;
    }

    if (listAck->hdr.size == 0 || cListEntries == 0) {
        // Directory is empty, we're done
        Q_ASSERT(listAck->hdr.opcode == kRspAck);
        m_currentOperation = kCOIdle;
        emit listCommandComplete();
    } else {
        // Possibly more entries to come, need to keep trying till we get EOF
        m_currentOperation = kCOList;
        m_listOffset += cListEntries;
        sendListCommand();
        if(cListEntries == m_listOffset)
        {
            m_currentOperation = kCOIdle;
            emit listCommandComplete();
        }
    }
    m_listOffset++;
}

/// @brief Respond to the Ack associated with the create command.
void FileManager::createAckResponse(Request* createAck)
{
    m_currentOperation = kCOWrite;
    m_activeSession = createAck->hdr.session;

    // Start the sequence of write commands from the beginning of the file
    m_writeOffset = 0;
    m_writeSize = 0;
    m_ProgressBarvalue = 0;

    // file creation success. Start uploading data
    emit startFileUploading();
    writeFileDatablock();
}

/// @brief Respond to the Ack associated with the write command.
void FileManager::writeAckResponse(Request* writeAck)
{
    if(m_writeOffset + m_writeSize >= m_writeFileSize){
        m_ProgressBarvalue = 1;
        closeUploadSession(true /* success */);
        emit fileUploadingDone();   // file data uploading done.
        return;
    }

    if (writeAck->hdr.session != m_activeSession) {
        closeUploadSession(false /* failure */);
        emitErrorMessage(tr("Write: Incorrect session returned"));
        return;
    }

    if (writeAck->hdr.offset != m_writeOffset) {
        closeUploadSession(false /* failure */);
        emitErrorMessage(tr("Write: Offset returned (%1) differs from offset requested (%2)").arg(writeAck->hdr.offset).arg(m_writeOffset));
        return;
    }

    // calculate file uploading progressbar value
    m_ProgressBarvalue = (float)(m_writeOffset + m_writeSize) / (float)m_writeFileSize;
    writeFileDatablock();
}

/// @brief Send next write file data block.
void FileManager::writeFileDatablock(void)
{
    if (m_writeOffset + m_writeSize >= m_writeFileSize){
        m_ProgressBarvalue = 1;
        closeUploadSession(true /* success */);
        return;
    }

    m_writeOffset += m_writeSize;

    Request request;
    request.hdr.session = m_activeSession;
    request.hdr.opcode = kCmdWriteFile;
    request.hdr.offset = m_writeOffset;

    if(m_writeFileSize - m_writeOffset > sizeof(request.data) )
        m_writeSize = sizeof(request.data);
    else
        m_writeSize = m_writeFileSize - m_writeOffset;

    request.hdr.size = m_writeSize;

    memcpy(request.data, &m_writeFileAccumulator.data()[m_writeOffset], m_writeSize);

    sendRequest(&request);
}

/// @brief receive mavlink_msg_file_transfer_protocol message from device.
/// @param mavlink_message_t received mavlink message
void FileManager::receiveMessage(mavlink_message_t message)
{
    // receiveMessage is signalled will all mavlink messages so we need to filter everything else out but ours.
    if (message.msgid != MAVLINK_MSG_ID_FILE_TRANSFER_PROTOCOL) {
        return;
    }

    mavlink_file_transfer_protocol_t data;
    mavlink_msg_file_transfer_protocol_decode(&message, &data);

    Request* request = (Request*)&data.payload[0];

    uint16_t incomingSeqNumber = request->hdr.seqNumber;

    // Make sure we have a good sequence number
    uint16_t expectedSeqNumber = m_lastOutgoingRequest.hdr.seqNumber + 1;

    // ignore old/reordered packets (handle wrap-around properly)
    if ((uint16_t)((expectedSeqNumber - 1) - incomingSeqNumber) < (std::numeric_limits<uint16_t>::max()/2)) {
        //qDebug() << "Received old packet: expected seq:" << expectedSeqNumber << "got:" << incomingSeqNumber;
        return;
    }

    clearAckTimeout();

    if (incomingSeqNumber != expectedSeqNumber) {
        bool doAbort = true;
        switch (m_currentOperation) {
        case kCOBurst: // burst download drops are handled in _downloadAckResponse()
            doAbort = false;
            break;
        case kCORead:
            closeDownloadSession(false /* failure */);
            break;

        case kCOWrite:
            closeUploadSession(false /* failure */);
            break;

        case kCOOpenRead:
        case kCOOpenBurst:
        case kCOCreate:
            //qDebug() << "in kCOCreate response receive";
            // We could have an open session hanging around
            m_currentOperation = kCOIdle;
           // qDebug() << "current operation before sendResetCommand :" << m_currentOperation;
            sendResetCommand();
            break;

        default:
            // Don't need to do anything special
            m_currentOperation = kCOIdle;
            break;
        }

        if (doAbort) {
            emitErrorMessage(tr("Bad sequence number on received message: expected(%1) received(%2)").arg(expectedSeqNumber).arg(incomingSeqNumber));
            return;
        }
    }

    // Move past the incoming sequence number for next request
    m_lastOutgoingRequest.hdr.seqNumber = incomingSeqNumber;

    if (request->hdr.opcode == kRspAck) {
       // qDebug() << "ACK response received for opcode :" << request->hdr.req_opcode;
        switch (request->hdr.req_opcode) {
        case kCmdListDirectory:
            listAckResponse(request);
            break;

        case kCmdOpenFileRO:
        case kCmdOpenFileWO:
            openAckResponse(request);
            break;

        case kCmdReadFile:
            downloadAckResponse(request, true /* read file */);
            break;

        case kCmdBurstReadFile:
            downloadAckResponse(request, false /* stream file */);
            break;

        case kCmdCreateFile:
            createAckResponse(request);
            break;

        case kCmdWriteFile:
            writeAckResponse(request);
            break;

        default:
            // Ack back from operation which does not require additional work
            m_currentOperation = kCOIdle;
            break;
        }
    } else if (request->hdr.opcode == kRspNak) {
        uint8_t errorCode = request->data[0];
       // qDebug() << " NAK received opcode :" << request->hdr.opcode << "Errorcode :" << errorCode;
        if (request->hdr.req_opcode == kCmdListDirectory && errorCode == kErrEOF) {
            // This is not an error, just the end of the list loop
            m_currentOperation = kCOIdle;
            emit listCommandComplete();
            return;
        } else if ((request->hdr.req_opcode == kCmdReadFile || request->hdr.req_opcode == kCmdBurstReadFile) && errorCode == kErrEOF) {
            // This is not an error, just the end of the download loop
            closeDownloadSession(true /* success */);
            return;
        } else if (request->hdr.req_opcode == kCmdCreateFile) {
            emitErrorMessage(tr("Nak received creating file, error: %1").arg(errorString(request->data[0])));
            return;
        } else if (request->hdr.req_opcode == kCmdCreateDirectory) {
            m_currentOperation = kCOIdle;
            emit listCommandComplete();
            return;
        } else {
            // Generic Nak handling
            if (request->hdr.req_opcode == kCmdReadFile || request->hdr.req_opcode == kCmdBurstReadFile) {
                // Nak error during download loop, download failed
                closeDownloadSession(false /* failure */);
            } else if (request->hdr.req_opcode == kCmdWriteFile) {
                // Nak error during upload loop, upload failed
                closeUploadSession(false /* failure */);
            }
            emitErrorMessage(tr("Nak received, error: %1").arg(errorString(request->data[0])));
        }
    } else {
        // Note that we don't change our operation state. If something goes wrong beyond this, the operation
        // will time out.
        emitErrorMessage(tr("Unknown opcode returned from server: %1").arg(request->hdr.opcode));
    }
}

/// @brief send command to get the list of directory or files from device SD card
/// @param dirPath Directory path/name from where you want the list of files/directory
void FileManager::listDirectory(const QString& dirPath)
{
    m_filesList.empty();
    if (m_currentOperation != kCOIdle) {
        emitErrorMessage(tr("Command not sent. Waiting for previous command to complete."));
        return;
    }

    // initialise the lister
    m_listPath = dirPath;
    m_currentOperation = kCOList;
    m_listOffset = 0;

    // send the initial request
    sendListCommand();
}

/// @brief Add the Request header and Payload into the request
void FileManager::fillRequestWithString(Request* request, const QString& str)
{
    memset(&request->data,0,sizeof(request->data));
    int i = 0;
    for(i = 0 ; (i < ((int)str.length()) && (i < (int)sizeof(request->data)+1) );i++)
    {
        request->data[i] = (uint8_t)str.at(i).toLatin1();
    }
    request->data[i] = '\0';
    request->hdr.size = static_cast<uint8_t>(strnlen((const char *)&request->data, sizeof(request->data)));

//    size_t actualDatalen = ((size_t)str.length() > sizeof(request->data)) ? (size_t)sizeof(request->data) : (size_t)str.length();
//    memset(&request->data,0,sizeof(request->data));
//    strncpy((char *)&request->data, str.toStdString().c_str(),actualDatalen);
//    request->hdr.size = static_cast<uint8_t>(strnlen((const char *)&request->data, sizeof(request->data)));
}

/// @brief send the files/directory list command to the device
void FileManager::sendListCommand(void)
{
    Request request;
    request.hdr.session = 0;
    request.hdr.opcode = kCmdListDirectory;
    request.hdr.offset = m_listOffset;
    request.hdr.size = 0;

    fillRequestWithString(&request, m_listPath);
    sendRequest(&request);
}

/// @brief Uploads the specified file.
/// @param toPath File in UAS to upload to, fully qualified path
/// @param uploadFile Local file to upload from
void FileManager::uploadPath(const QString& toPath, const QFileInfo& uploadFile)
{
    if(m_currentOperation != kCOIdle){
        emitErrorMessage(tr("UAS File manager busy. Try again later"));
        return;
    }

    if (toPath.isEmpty()) {
        return;
    }

    if (!uploadFile.isReadable()){
        emitErrorMessage(tr("File (%1) is not readable for upload").arg(uploadFile.path()));
        return;
    }

    QFile file(uploadFile.absoluteFilePath());
    if (!file.open(QIODevice::ReadOnly)) {
        emitErrorMessage(tr("Unable to open local file for upload (%1)").arg(uploadFile.absoluteFilePath()));
        return;
    }

    // read all the data from file to upload
    m_writeFileAccumulator = file.readAll();
    m_writeFileSize = m_writeFileAccumulator.size();
    file.close();

    if (m_writeFileAccumulator.size() == 0) {
        emitErrorMessage(tr("Unable to read data from local file (%1)").arg(uploadFile.absoluteFilePath()));
        return;
    }

    m_currentOperation = kCOCreate;

    Request request;
    request.hdr.session = 0;
    request.hdr.opcode = kCmdCreateFile;
    request.hdr.offset = 0;
    request.hdr.size = 0;
    fillRequestWithString(&request, toPath + "/" + uploadFile.fileName());
    sendRequest(&request);
}

/// @brief Create a remote directory
/// @param directory name of creating directory
void FileManager::createDirectory(const QString& directory)
{
    if(m_currentOperation != kCOIdle){
        emitErrorMessage(tr("UAS File manager busy. Try again later"));
        return;
    }

    m_currentOperation = kCOCreateDir;

    Request request;
    request.hdr.session = 0;
    request.hdr.opcode = kCmdCreateDirectory;
    request.hdr.offset = 0;
    request.hdr.size = 0;
    fillRequestWithString(&request, directory);
    sendRequest(&request);
}

/// @brief handle the error codes returned from device
/// @param errorcode
/// @return meaning of given errorcode
QString FileManager::errorString(uint8_t errorCode)
{
    switch(errorCode) {
    case kErrNone:
        return QString("no error");
    case kErrFail:
        return QString("unknown error");
    case kErrEOF:
        return QString("read beyond end of file");
    case kErrUnknownCommand:
        return QString("unknown command");
    case kErrFailErrno:
        return QString("command failed");
    case kErrInvalidDataSize:
        return QString("invalid data size");
    case kErrInvalidSession:
        return QString("invalid session");
    case kErrNoSessionsAvailable:
        return QString("no sessions available");
    case kErrFailFileExists:
        return QString("File already exists on target");
    case kErrFailFileProtected:
        return QString("File is write protected");
    default:
        return QString("unknown error code");
    }
}

/// @brief Sends a command which only requires an opcode and no additional data
/// @param opcode Opcode to send
/// @param newOpState State to put state machine into
/// @return TRUE: command sent, FALSE: command not sent, waiting for previous command to finish
bool FileManager::sendOpcodeOnlyCmd(uint8_t opcode, OperationState newOpState)
{
    if (m_currentOperation != kCOIdle) {
        // Can't have multiple commands in play at the same time
        return false;
    }

    Request request;
    request.hdr.session = 0;
    request.hdr.opcode = opcode;
    request.hdr.offset = 0;
    request.hdr.size = 0;

    m_currentOperation = newOpState;

    sendRequest(&request);

    return true;
}

/// @brief Starts the ack timeout timer
void FileManager::setupAckTimeout(void)
{
    m_ackNumTries = 0;
    m_ackTimer.setSingleShot(false);
    m_ackTimer.start(ackTimerTimeoutMsecs);
}

/// @brief Clears the ack timeout timer
void FileManager::clearAckTimeout(void)
{
    m_ackTimer.stop();
}

/// @brief Called when ack timeout timer fires
void FileManager::ackTimeout(void)
{
    if (++m_ackNumTries <= ackTimerMaxRetries) {
//        qDebug() << "ack timeout - retrying" << "m_currentOperation :" << m_currentOperation;
        if (m_currentOperation == kCOBurst) {
            // for burst downloads try to initiate a new burst
            Request request;
            request.hdr.session = m_activeSession;
            request.hdr.opcode = kCmdBurstReadFile;
            request.hdr.offset = m_downloadOffset;
            request.hdr.size = 0;
            request.hdr.seqNumber = ++m_lastOutgoingRequest.hdr.seqNumber;

            sendRequestNoAck(&request);
        } else {
            sendRequestNoAck(&m_lastOutgoingRequest);
        }
        return;
    }

    clearAckTimeout();

    // Make sure to set m_currentOperation state before emitting error message. Code may respond
    // to error message signal by sending another command, which will fail if state is not back
    // to idle. FileView UI works this way with the List command.

    switch (m_currentOperation) {
    case kCORead:
    case kCOBurst:
        closeDownloadSession(false /* failure */);
        emitErrorMessage(tr("Timeout waiting for ack: Download failed"));
        break;

    case kCOOpenRead:
    case kCOOpenBurst:
        m_currentOperation = kCOIdle;
        emitErrorMessage(tr("Timeout waiting for ack: Download failed"));
        sendResetCommand();
        break;

    case kCOCreate:
        m_currentOperation = kCOIdle;
        emitErrorMessage(tr("Timeout waiting for ack: Upload failed"));
        sendResetCommand();
        break;

    case kCOWrite:
        closeUploadSession(false /* failure */);
        emitErrorMessage(tr("Timeout waiting for ack: Upload failed"));
        break;

    default:
    {
        OperationState currentOperation = m_currentOperation;
        m_currentOperation = kCOIdle;
        emitErrorMessage(QString("Timeout waiting for ack: Command failed (%1)").arg(currentOperation));
    }
        break;
    }
}

/// @brief sent the opcode reset command
void FileManager::sendResetCommand(void)
{
    Request request;
    request.hdr.opcode = kCmdResetSessions;
    request.hdr.size = 0;
    request.hdr.session = 0;
    sendRequest(&request);
}

/// @brief emit the error received signal and store the error
/// @param msg: error message
void FileManager::emitErrorMessage(const QString& msg)
{
    emit commandError(msg);
    m_nakError = msg;
    emit nakErrorReceived();
}

/// @brief emit the listEntry signal. store the list of file names into FileDetails structure
/// @param entry: name of entry received
void FileManager::emitListEntry(const QString& entry)
{
   // qDebug() << "_emitListEntry" << entry;
    emit listEntry(entry);
    QStringList list = entry.split("\t");
    QString filename = list.first().replace("F", "");
    qint64 fileSize = static_cast<quint64>(list.last().toULongLong());
    FileDetails m_fileDetails;
    m_fileDetails.fileName = filename;
    m_fileDetails.fileSize = fileSize;
    m_filesList << m_fileDetails;
}

/// @brief returns the files list stored in FileDetails structure
/// @return returns the list of FileDetails structure
QList<FileDetails> FileManager::getFilesList()
{
    return m_filesList;
}

/// @brief Sends the specified Request out to the UAS.
void FileManager::sendRequest(Request* request)
{
    setupAckTimeout();
    request->hdr.seqNumber = ++m_lastOutgoingRequest.hdr.seqNumber;
    // store the current request
    if (request->hdr.size <= sizeof(request->data)) {
        memset(&m_lastOutgoingRequest,0,sizeof (m_lastOutgoingRequest));
        memcpy(&m_lastOutgoingRequest, request, sizeof(RequestHeader) + request->hdr.size);
    } else {
        qCritical() << "request length too long:" << request->hdr.size;
    }
  //  qDebug() << "_sendRequest opcode:" << request->hdr.opcode << "seqNumber:" << request->hdr.seqNumber;
    sendRequestNoAck(request);
}

/// @brief Sends the specified Request out to the UAS, without ack timeout handling
void FileManager::sendRequestNoAck(Request* request)
{
    mavlink_message_t message;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];

    mavlink_msg_file_transfer_protocol_pack_chan(MySerialPort::getInstance()->m_MSID,
                                                 MySerialPort::getInstance()->getComponentID(),
                                                 MySerialPort::getInstance()->getMavLinkChannel(),
                                                 &message,           // Mavlink Message to pack into
                                                 0,                  // Target network
                                                 0,                  // Target system
                                                 0,                  // Target component
                                                 (uint8_t*)request); // Payload
    len = mavlink_msg_to_send_buffer(buf, &message);
    MySerialPort::getInstance()->write((char *)buf, len);
    qDebug() << "sent ftp message";
}

/// @brief upload file at specified location
/// @param filename: local location of file
void FileManager::uploadFile(QString filename)
{
    uploadPath("APM/TERRAIN",QFile(filename));
}

/// @brief returns the uploading file progressbar value
float FileManager::getProgressBarValue()
{
    return m_ProgressBarvalue;
}

/// @brief returns that file is currently uploading or not
/// @return true: file is uploading currently  false: file is not uploading currently
bool FileManager::isTerrainFileUploading()
{
    if((m_ProgressBarvalue > 0.01) && (m_ProgressBarvalue < 1))
        return true;
    return false;
}

/// @brief store the current error and emit the nakErrorReceived signal
void FileManager::setError(QString error)
{
    m_nakError = error;
    emit nakErrorReceived();
}

/// @brief returns the error string
QString FileManager::getError()
{
    return m_nakError;
}

/// @brief cancel file uploading
void FileManager::cancelFileUploading()
{
    closeUploadSession(false);
}
