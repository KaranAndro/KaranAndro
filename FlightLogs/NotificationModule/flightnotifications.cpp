#include "flightnotifications.h"
#include "mainwindowglobalcontext.h"

FlightNotifications::FlightNotifications(QObject *parent) : QObject(parent)
{
}
FlightNotifications* FlightNotifications::m_instance;
FlightNotifications* FlightNotifications::getInstance()
{
    if (FlightNotifications::m_instance == nullptr)
    {
        FlightNotifications::m_instance = new FlightNotifications(nullptr);
    }
    return FlightNotifications::m_instance;
}

void FlightNotifications::addFlightLogs(QString droneId, QString droneName, QString flightType, QString flightId, QString flightTextLogs) {
   // qDebug()<<"DROM"<<droneId<<droneName;
    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();

    if (!databaseInstance->dbconn.isOpen()) {
        if (!databaseInstance->initDb()) {
            //qDebug() << "Connection failed: " << databaseInstance->dbconn.lastError().driverText();
            return;
        }
    }

    // Get current timestamp
    QDateTime currentDateTime = QDateTime::currentDateTime();
    QString logArrivalTime = currentDateTime.toString("yyyy-MM-dd hh:mm:ss");

    // Check for duplicate logs using timestamp
    if (checkDummyLogs(droneId, droneName, flightType, flightId, flightTextLogs, logArrivalTime)) {
        //qDebug() << "Duplicate logs detected. Skipping insertion.";
        return;
    }

    // Insert flight logs into the database
    setFlightLogs(droneId, droneName, flightType, flightId, flightTextLogs, logArrivalTime);

    QSqlQuery query;
    query.prepare("INSERT INTO FlightLogs (droneId, droneName, flightType, flightId, flightTextLogs, logArrivalTime) "
                  "VALUES (:droneId, :droneName, :flightType, :flightId, :flightTextLogs, :logArrivalTime);");
    query.bindValue(":droneId", droneId);
    query.bindValue(":droneName", droneName);
    query.bindValue(":flightType", flightType);
    query.bindValue(":flightId", flightId);
    query.bindValue(":flightTextLogs", flightTextLogs);
    query.bindValue(":logArrivalTime", logArrivalTime);

    if (!query.exec()) {
        //qDebug() << "Error inserting data into FlightLogs table:" << query.lastError().text();
        return;
    }

    //qDebug() << "Flight logs inserted into the database.";
}

bool FlightNotifications::checkDummyLogs(QString droneId, QString droneName, QString flightType, QString flightId, QString flightTextLogs, QString logArrivalTime)
{
    Q_UNUSED(droneId);
    Q_UNUSED(droneName);
    Q_UNUSED(flightType);

    if(!(m_flightId == flightId))
        return false;
    if(!(m_flightTextLogs == flightTextLogs))
        return false;
    if(!(m_logArrivalTime == logArrivalTime))
        return false;
    return true;
}

/// @brief This function is used to set the logs to the global variables.
/// @param value to notification tags set by user.
void FlightNotifications::setFlightLogs(QString droneId, QString droneName, QString flightType, QString flightId, QString flightTextLogs, QString logArrivalTime)
{
    m_droneId = droneId;
    m_droneName = droneName;
    m_flightType = flightType;
    m_flightId = flightId;
    m_flightTextLogs = flightTextLogs;
    m_logArrivalTime = logArrivalTime;
}

/// @brief This function is used to read all notification logs from file.
void FlightNotifications::readFlightLogs() {
    FlightNotificationList::getInstance()->clearListData(); // Clear existing data in the list model

    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
        //qDebug() << "Reopening database";
        if (!databaseInstance->initDb()) {
            //qDebug() << "Connection failed: " << databaseInstance->dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query("SELECT * FROM FlightLogs");
    while (query.next()) {
        QString droneId = query.value("droneId").toString();
        QString droneName = query.value("droneName").toString();
        QString flightType = query.value("flightType").toString();
        QString flightId = query.value("flightId").toString();
        QString flightTextLogs = query.value("flightTextLogs").toString();
        QString logArrivalTime = query.value("logArrivalTime").toString();

        FlightNotificationList::getInstance()->addAsset(droneId, droneName, flightType, flightId, flightTextLogs, logArrivalTime,"name");
    }
}
/// @brief This function will return the logs stored into notification file as per drone id set by user.
/// @param drone id set by user.
void FlightNotifications::getLogsAsPerDroneId(QString droneId)
{
    FlightNotificationList::getInstance()->clearListData();

    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
      //  qDebug() << "Reopening database";
        if (!databaseInstance->initDb()) {
            //qDebug() << "Connection failed: " << databaseInstance->dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;
    query.prepare("SELECT * FROM FlightLogs WHERE droneId = :droneId");
    query.bindValue(":droneId", droneId);
    if (!query.exec()) {
        //qDebug() << "Error executing query:" << query.lastError().text();
        return;
    }

    while (query.next()) {
        QString droneId = query.value("droneId").toString();
        QString droneName = query.value("droneName").toString();
        QString flightType = query.value("flightType").toString();
        QString flightId = query.value("flightId").toString();
        QString flightTextLogs = query.value("flightTextLogs").toString();
        QString logArrivalTime = query.value("logArrivalTime").toString();

        FlightNotificationList::getInstance()->addAsset(droneId, droneName, flightType, flightId, flightTextLogs, logArrivalTime, "name");
    }
}

/// @brief This function will return the logs stored into notification file as per drone name set by user.
/// @param drone name set by user.
void FlightNotifications::getLogsAsPerDroneName(QString droneName)
{
    FlightNotificationList::getInstance()->clearListData();
    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
       // qDebug() << "Reopening database";
        if (!databaseInstance->initDb()) {
            //qDebug() << "Connection failed: " << databaseInstance->dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;
    query.prepare("SELECT * FROM FlightLogs WHERE droneName = :droneName OR (flightType = 'Flight' OR flightType = 'Warnings')");
    query.bindValue(":droneName", droneName);
    if (!query.exec()) {
       // qDebug() << "Error executing query:" << query.lastError().text();
        return;
    }

    QString prevTextLog;
    while (query.next()) {
        QString droneId = query.value("droneId").toString();
        QString flightType = query.value("flightType").toString();
        QString flightId = query.value("flightId").toString();
        QString flightTextLogs = query.value("flightTextLogs").toString();
        QString logArrivalTime = query.value("logArrivalTime").toString();

        if (flightTextLogs != prevTextLog && !flightTextLogs.isEmpty()) {
            FlightNotificationList::getInstance()->addAsset(droneId, droneName, flightType, flightId, flightTextLogs, logArrivalTime, "name");
        }
        prevTextLog = flightTextLogs;
    }
}

/// @brief This function will return the NPNT type logs stored into notification file for user selected drone.
/// @param drone name set by user.
void FlightNotifications :: getNPNTTypeNotification(QString droneName)
{
    FlightNotificationList::getInstance()->clearListData();

    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
       // qDebug() << "Reopening database";
        if (!databaseInstance->initDb()) {
           // qDebug() << "Connection failed: " << databaseInstance->dbconn.lastError().driverText();
            return;
        }
    }
    QSqlQuery query;
    QString queryString = "SELECT * FROM Notifications WHERE Type = 'NPNT' OR DroneName = :droneName";
    query.prepare(queryString);
    query.bindValue(":droneName", droneName);
    if (query.exec()) {
        while (query.next()) {
            QString droneId = query.value("DroneId").toString();
            QString type = query.value("Type").toString();
            QString flightId = query.value("FlightId").toString();
            QString textLog = query.value("TextLog").toString();
            QString dateTime = query.value("DateAndTime").toString();

            FlightNotificationList::getInstance()->addAsset(droneId, droneName, type, flightId, textLog, dateTime, "name");
        }
    } else {
       // qDebug() << "Error executing query:" << query.lastError().text();
    }
}

/// @brief This function will return the flight type logs stored into notification file for user selected drone.
/// @param drone name set by user.
void FlightNotifications::getFlightTypeNotification(QString droneName)
{
    FlightNotificationList::getInstance()->clearListData();

    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
     //   qDebug() << "Reopening database";
        if (!databaseInstance->initDb()) {
        //    qDebug() << "Connection failed: " << databaseInstance->dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;
    query.prepare("SELECT * FROM FlightLogs WHERE droneName = :droneName OR flightType = 'Flight'");
    query.bindValue(":droneName", droneName);
    if (!query.exec()) {
       // qDebug() << "Error executing query:" << query.lastError().text();
        return;
    }

    while (query.next()) {
        QString droneIdLogs = query.value("droneId").toString();
        QString droneName = query.value("droneName").toString();
        QString flightType = query.value("flightType").toString();
        QString flightId = query.value("flightId").toString();
        QString flightTextLogs = query.value("flightTextLogs").toString();
        QString logArrivalTime = query.value("logArrivalTime").toString();
        FlightNotificationList::getInstance()->addAsset(droneIdLogs, droneName, flightType, flightId, flightTextLogs, logArrivalTime, "name");
    }
}


/// @brief This function will return the warnings logs stored into notification file for user selected drone.
/// @param drone name set by user.
void FlightNotifications::getFlightWarningsNotification(QString droneName)
{
    FlightNotificationList::getInstance()->clearListData();

    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
      //  qDebug() << "Reopening database";
        if (!databaseInstance->initDb()) {
          //  qDebug() << "Connection failed: " << databaseInstance->dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;
    query.prepare("SELECT * FROM FlightLogs WHERE droneName = :droneName OR flightType = 'Warnings'");
    query.bindValue(":droneName", droneName);
    if (!query.exec()) {
       // qDebug() << "Error executing query:" << query.lastError().text();
        return;
    }

    QString prevTextLog;
    while (query.next()) {
        QString droneIdLogs = query.value("droneId").toString();
        QString droneName = query.value("droneName").toString();
        QString flightType = query.value("flightType").toString();
        QString flightId = query.value("flightId").toString();
        QString flightTextLogs = query.value("flightTextLogs").toString();
        QString logArrivalTime = query.value("logArrivalTime").toString();

        if (flightTextLogs != prevTextLog && !flightTextLogs.isEmpty()) {
            FlightNotificationList::getInstance()->addAsset(droneIdLogs, droneName, flightType, flightId, flightTextLogs, logArrivalTime, "name");
        }

        prevTextLog = flightTextLogs;
    }
}


/// @brief This function will return the total warning count for all drones.
int FlightNotifications::getFlightWarningsCount() // QString droneName)
{
    m_warningCount = 0;
    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
       // qDebug() << "Reopening database";
        if (!databaseInstance->initDb()) {
          //  qDebug() << "Connection failed: " << databaseInstance->dbconn.lastError().driverText();
            return m_warningCount;
        }
    }
    QSqlQuery query("SELECT COUNT(*) FROM FlightLogs WHERE flightType = 'Warnings'");
    if (!query.exec()) {
        qDebug() << "Error executing query:" << query.lastError().text();
        return m_warningCount;
    }

    if (query.next()) {
        m_warningCount = query.value(0).toInt();
    }

    return m_warningCount;
}


/// @brief  This function will return the logs as per log type and drone name selected by user.
void FlightNotifications::getLogsAsPerDroneNameAndType(QString droneName, QString type)
{
    FlightNotificationList::getInstance()->clearListData();

    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
       // qDebug() << "Reopening database";
        if (!databaseInstance->initDb()) {
         //   qDebug() << "Connection failed: " << databaseInstance->dbconn.lastError().driverText();
            return;
        }
    }
    QSqlQuery query;
    query.prepare("SELECT * FROM FlightLogs WHERE droneName = :droneName OR flightType = :flightType");
    query.bindValue(":droneName", droneName);
    query.bindValue(":flightType", type);
    if (!query.exec()) {
        qDebug() << "Error executing query:" << query.lastError().text();
        return;
    }

    while (query.next()) {
        QString droneId = query.value("droneId").toString();
        QString droneName = query.value("droneName").toString();
        QString flightType = query.value("flightType").toString();
        QString flightId = query.value("flightId").toString();
        QString flightTextLogs = query.value("flightTextLogs").toString();
        QString logArrivalTime = query.value("logArrivalTime").toString();

        FlightNotificationList::getInstance()->addAsset(droneId, droneName, flightType, flightId, flightTextLogs, logArrivalTime, "name");
    }
}
