#include "notificationdownload.h"
#include "mainwindowglobalcontext.h"

NotificationDownload::NotificationDownload(QObject *parent) : QObject(parent)
{

}

NotificationDownload* NotificationDownload::m_instance;

NotificationDownload* NotificationDownload::getInstance()
{
    if (NotificationDownload::m_instance == nullptr)
    {
        NotificationDownload::m_instance = new NotificationDownload(nullptr);
    }

    return NotificationDownload::m_instance;
}

bool NotificationDownload::getIsLogsPresent()
{
    // Check if data is present in the FlightLogs table
    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();

    // Check if the database connection is open; if not, reopen it
    if (!databaseInstance->dbconn.isOpen()) {
        if (!databaseInstance->initDb()) {
            isLogsPresent = false;
            return isLogsPresent;
        }
    }

    // Check if data is present in the FlightLogs table
    QSqlQuery checkQuery("SELECT COUNT(*) FROM FlightLogs");
    if (!checkQuery.exec() || !checkQuery.next()) {
        isLogsPresent = false;
        return isLogsPresent;
    }

    int rowCount = checkQuery.value(0).toInt();
    isLogsPresent = (rowCount > 0);

    return isLogsPresent;
}

void NotificationDownload::setIsLogsPresent(bool newIsLogsPresent)
{
    isLogsPresent = newIsLogsPresent;
}
void NotificationDownload::setFilePath(QString path)
{
#ifdef __android__
    copyNotificationFile(path+"/");
#else
    path = path + "/";
    copyNotificationFile(path+"/");
#endif

}

void NotificationDownload::copyNotificationFile(QString path)
{
    // Reopen the database connection
    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
        if (!databaseInstance->initDb()) {
            setIsLogsPresent(false);
            return;
        }
    }

    // Execute SQL query to select all rows from the FlightLogs table
    QSqlQuery query("SELECT * FROM FlightLogs");

    // Check if the query was successful
    if (!query.isActive()) {
        setIsLogsPresent(false);
        return;
    }

    // Create the CSV file at the destination path
    QFile file(path + "FlightNotifications.csv");
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        setIsLogsPresent(false);
        return;
    }

    // Write the header row to the CSV file
    QTextStream out(&file);
    out << "DroneId,DroneName,Type,FlightId,TextLog,Date and Time\n";

    // Iterate over the query results and write each row to the CSV file
    while (query.next()) {
        QString droneId = query.value("droneId").toString();
        QString droneName = query.value("droneName").toString();
        QString type = query.value("flightType").toString();
        QString flightId = query.value("flightId").toString();
        QString textLog = query.value("flightTextLogs").toString();
        QString dateTime = query.value("logArrivalTime").toString();

        // Format the row data and write to the CSV file
        out << droneId << "," << droneName << "," << type << "," << flightId << "," << textLog << "," << dateTime << "\n";
    }

    file.close();

    // Check if the file was created successfully
    if (QFile::exists(path + "FlightNotifications.csv")) {
        // Emit the fileSaved signal
        emit fileSaved();

        // Set the flag indicating that logs are present
        setIsLogsPresent(true);
    } else {
        setIsLogsPresent(false);
    }
}
QString NotificationDownload::getJSONFile(QString jsonFile)
{
    QString fileName = jsonFile.replace("file:///","");
    return fileName;
}
