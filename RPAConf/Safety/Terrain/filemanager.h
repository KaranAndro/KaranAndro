/*
 *  filemanager.h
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

#ifndef FILEMANAGER_H
#define FILEMANAGER_H

#include <QObject>
#include <QDir>
#include <QTimer>
#include <QQueue>
#include "ardupilotmega/mavlink.h"
#include "Mavlink/mavlink_helpers.h"
#include <QQmlProperty>
#include <QQuickItem>

// Structure to store the file details.
typedef struct FileDetails{
    QString fileName;
    qint64 fileSize;
}FileDetails;

class FileManager : public QObject
{
    Q_OBJECT

public:
    //constructor
    explicit FileManager(QObject *parent = nullptr);
    static FileManager* getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    bool sendCmdTestAck(void) { return sendOpcodeOnlyCmd(kCmdNone, kCOAck); };
    bool sendCmdTestNoAck(void) { return sendOpcodeOnlyCmd(kCmdTestNoAck, kCOAck); };

    static const int ackTimerTimeoutMsecs = 100;
    static const int ackTimerMaxRetries = 6;

    QList<FileDetails> m_filesList;        /// object to access FileDetails structure
    /// Lists the specified directory. Emits listEntry signal for each entry, followed by listComplete signal.
    /// @param dirPath Fully qualified path to list
    void listDirectory(const QString& dirPath);

    /// Upload the specified file to the specified location
    void uploadPath(const QString& toPath, const QFileInfo& uploadFile);

    /// Create a remote directory
    void createDirectory(const QString& directory);

    /// upload file at specified location
    Q_INVOKABLE void uploadFile(QString filename);

    /// Get the uploading progressbar value
    Q_INVOKABLE float getProgressBarValue();

    /// Returns that terrain file is currently uploading or not.
    Q_INVOKABLE bool isTerrainFileUploading();

    /// Cancels the current file uploading.
    Q_INVOKABLE void cancelFileUploading();

    /// Sets the error received from MAVFTP protocol
    void setError(QString error);

    /// Returns the error received from MAVFTP protocol
    Q_INVOKABLE QString getError();

    /// Send reset opcode command.
    void sendResetCommand(void);

    /// Returns files list present in Arducopter SD card. This list is stored in FileDetails structure.
    QList<FileDetails> getFilesList();

signals:
    // Signals associated with the listDirectory method

    /// Signalled to indicate a new directory entry was received.
    void listEntry(const QString& entry);

    /// Signalled after get all the files list.
    void listCommandComplete(void);

    // Signals associated with all commands

    /// Signalled after a command has completed
    void commandComplete(void);

    /// Signalled when an error occurs during a command. In this case a commandComplete signal will
    /// not be sent.
    void commandError(const QString& msg);

    /// Signalled during a lengthy command to show progress
    /// @param value Amount of progress: 0.0 = none, 1.0 = complete
    void commandProgress(int value);

    /// Signalled while the file uploading starts.
    void startFileUploading();

    /// Signalled when file uploading is done.
    void fileUploadingDone();

    /// Signalled when read all the files details from SD card.
    void filesListComplete();

    /// Signalled when any NAK error received.
    void nakErrorReceived();

public slots:
    void receiveMessage(mavlink_message_t message);

private slots:
    void ackTimeout(void);

private:
    /// private static object of a class.
    static FileManager* m_instance;
    float m_ProgressBarvalue = 0.0001;
    QString m_nakError;
    bool listAccess = false;
    uint8_t listSession = 0;

    /// @brief This is the fixed length portion of the protocol data.
    /// This needs to be packed, because it's typecasted from mavlink_file_transfer_protocol_t.payload, which starts
    /// at a 3 byte offset, causing an unaligned access to seq_number and offset
    typedef struct _RequestHeader
        {
            uint16_t    seqNumber;      ///< sequence number for message
            uint8_t     session;        ///< Session id for read and write commands
            uint8_t     opcode;         ///< Command opcode
            uint8_t     size;           ///< Size of data
            uint8_t     req_opcode;     ///< Request opcode returned in kRspAck, kRspNak message
            uint8_t     burstComplete;  ///< Only used if req_opcode=kCmdBurstReadFile - 1: set of burst packets complete, 0: More burst packets coming.
            uint8_t     padding;        ///< 32 bit aligment padding
            uint32_t    offset;         ///< Offsets for List and Read commands
        } RequestHeader;

    typedef struct _Request
    {
        RequestHeader hdr;

        // We use a union here instead of just casting (uint32_t)&payload[0] to not break strict aliasing rules
        union {
            // The entire Request must fit into the payload member of the mavlink_file_transfer_protocol_t structure. We use as many leftover bytes
            // after we use up space for the RequestHeader for the data portion of the Request.
            uint8_t data[sizeof(((mavlink_file_transfer_protocol_t*)0)->payload) - sizeof(RequestHeader)];

            // File length returned by Open command
            uint32_t openFileLength;

            // Length of file chunk written by write command
            uint32_t writeFileLength;
        };
    }Request;

    enum Opcode
    {
        kCmdNone,				///< ignored, always acked
        kCmdTerminateSession,	///< Terminates open Read session
        kCmdResetSessions,		///< Terminates all open Read sessions
        kCmdListDirectory,		///< List files in <path> from <offset>
        kCmdOpenFileRO,			///< Opens file at <path> for reading, returns <session>
        kCmdReadFile,			///< Reads <size> bytes from <offset> in <session>
        kCmdCreateFile,			///< Creates file at <path> for writing, returns <session>
        kCmdWriteFile,			///< Writes <size> bytes to <offset> in <session>
        kCmdRemoveFile,			///< Remove file at <path>
        kCmdCreateDirectory,	///< Creates directory at <path>
        kCmdRemoveDirectory,	///< Removes Directory at <path>, must be empty
        kCmdOpenFileWO,			///< Opens file at <path> for writing, returns <session>
        kCmdTruncateFile,		///< Truncate file at <path> to <offset> length
        kCmdRename,				///< Rename <path1> to <path2>
        kCmdCalcFileCRC32,		///< Calculate CRC32 for file at <path>
        kCmdBurstReadFile,      ///< Burst download session file

        kRspAck = 128,          ///< Ack response
        kRspNak = 129,          ///< Nak response

        // Used for testing only, not part of protocol
        kCmdTestNoAck,          ///< ignored, ack not sent back, should timeout waiting for ack
    };

    /// @brief Error codes returned in Nak response PayloadHeader.data[0].
    enum ErrorCode
    {
        kErrNone,
        kErrFail,                   ///< Unknown failure
        kErrFailErrno,              ///< errno sent back in PayloadHeader.data[1]
        kErrInvalidDataSize,		///< PayloadHeader.size is invalid
        kErrInvalidSession,         ///< Session is not currently open
        kErrNoSessionsAvailable,	///< All available Sessions in use
        kErrEOF,                    ///< Offset past end of file for List and Read commands
        kErrUnknownCommand,          ///< Unknown command opcode
        kErrFailFileExists,         ///< File exists already
        kErrFailFileProtected       ///< File is write protected
    };

    enum OperationState
        {
            kCOIdle,		/// not doing anything
            kCOAck,			/// waiting for an Ack
            kCOList,		/// waiting for List response
            kCOOpenRead,    /// waiting for Open response followed by Read download
            kCOOpenBurst,   /// waiting for Open response, followed by Burst download
            kCORead,		/// waiting for Read response
            kCOBurst,		/// waiting for Burst response
            kCOWrite,       /// waiting for Write response
            kCOCreate,      /// waiting for Create response
            kCOCreateDir,   /// waiting for Create Directory response
        };

    /// Sends a command which only requires an opcode and no additional data
    bool sendOpcodeOnlyCmd(uint8_t opcode, OperationState newOpState);

    /// Starts the ack timeout timer
    void setupAckTimeout(void);

    /// Clears the ack timeout timer
    void clearAckTimeout(void);

    /// emits error message signal when received from device
    void emitErrorMessage(const QString& msg);

    /// emits listEntry signal
    void emitListEntry(const QString& entry);

    /// Sends the specified Request out to the UAS
    void sendRequest(Request* request);

    /// Sends the specified Request out to the UAS, without ack timeout handling
    void sendRequestNoAck(Request* request);

    /// Add header and data into request
    void fillRequestWithString(Request* request, const QString& str);

    /// handle open command ACK response
    void openAckResponse(Request* openAck);

    /// handle download file ACK response
    void downloadAckResponse(Request* readAck, bool readFile);

    /// handle files list/ directory list ACK response
    void listAckResponse(Request* listAck);

    /// handles create file/directory ACK response
    void createAckResponse(Request* createAck);

    /// handle write data ACK response
    void writeAckResponse(Request* writeAck);

    /// Sends the next data block to write into file
    void writeFileDatablock(void);

    /// Prepare to send list command to the device
    void sendListCommand(void);

    /// close data downloading session
    void closeDownloadSession(bool success);

    /// close data uploading session
    void closeUploadSession(bool success);

//    /// Send the download file command
//    void downloadWorker(const QString& from, const QDir& downloadDir, bool readFile);

    /// request the mission part of partially downloaded file
    void requestMissingData();

    static QString errorString(uint8_t errorCode);

    OperationState  m_currentOperation;              ///< Current operation of state machine
    QTimer          m_ackTimer;                      ///< Used to signal a timeout waiting for an ack
    int             m_ackNumTries;                   ///< current number of tries

    Request  m_lastOutgoingRequest; ///< contains the last outgoing packet

    unsigned    m_listOffset;    ///< offset for the current List operation
    QString     m_listPath;      ///< path for the current List operation

    uint8_t     m_activeSession;             ///< currently active session, 0 for none

    uint32_t    m_readOffset;                ///< current read offset

    uint32_t    m_writeOffset;               ///< current write offset
    uint32_t    m_writeSize;                 ///< current write data size
    uint32_t    m_writeFileSize;             ///< Size of file being uploaded
    QByteArray  m_writeFileAccumulator;      ///< Holds file being uploaded

    struct MissingData {
        uint32_t offset;
        uint32_t size;
    };
    uint32_t    m_downloadOffset;            ///< current download offset
    uint32_t    m_missingDownloadedBytes;    ///< number of missing bytes for burst download
    QQueue<MissingData> m_missingData;       ///< missing chunks of downloaded file (for burst downloads)
    bool        m_downloadingMissingParts;   ///< true if we are currently downloading missing parts
    QByteArray  m_readFileAccumulator;       ///< Holds file being downloaded
    QDir        m_readFileDownloadDir;       ///< Directory to download file to
    QString     m_readFileDownloadFilename;  ///< Filename (no path) for download file
    uint32_t    m_downloadFileSize;          ///< Size of file being downloaded
};

#endif // FILEMANAGER_H
