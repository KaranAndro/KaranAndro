#include "flightlogsdownload.h"
#include "ProjectModule/PlanModule/selectplanbackend.h"
#include "mainwindowglobalcontext.h"

FlightLogsDownload::FlightLogsDownload(QObject *parent) : QObject(parent)
{

}

FlightLogsDownload* FlightLogsDownload::m_instance;

FlightLogsDownload* FlightLogsDownload::getInstance()
{
    if (FlightLogsDownload::m_instance == nullptr)
    {
        FlightLogsDownload::m_instance = new FlightLogsDownload(nullptr);
    }

    return FlightLogsDownload::m_instance;
}

void FlightLogsDownload::setFilePath1(QString path, QString UUID)
{
    path = path + "/";
    copyNotificationFile(path, UUID);
}

void FlightLogsDownload::copyNotificationFile(QString path, QString uuid)
{
    Q_UNUSED(path);
    QFileInfoList hitList;
    QString directory = "Flight_Log/";
    QDirIterator it(directory, QDirIterator::Subdirectories);
    while (it.hasNext())
    {
        QString filename = it.next();
        QFileInfo file(filename);
        if (file.fileName().contains(uuid, Qt::CaseInsensitive))
        {
            hitList.append(file);
        }
    }

    for (int i = 0; i < hitList.size(); ++i)
    {
        QString sourceFileName(hitList[i].absoluteFilePath());
        QString destinationFileName = path + hitList[i].baseName() + ".csv";

        if (QFile::exists(destinationFileName))
        {
            QFile::remove(destinationFileName);
        }

        // Read encrypted data from the original file
        QByteArray encryptedData;
        {
            QFile sourceFile(sourceFileName);
            if (sourceFile.open(QIODevice::ReadOnly))
            {
                encryptedData = sourceFile.readAll();
                sourceFile.close();
            }
        }

        // Decrypt file contents
        QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(encryptedData);

        // Write decrypted data to the destination file
        {
            QFile destinationFile(destinationFileName);
            if (destinationFile.open(QIODevice::WriteOnly))
            {
                destinationFile.write(decryptedData);
                destinationFile.close();
            }
        }
        emit fileLogsSaved();
    }
}
