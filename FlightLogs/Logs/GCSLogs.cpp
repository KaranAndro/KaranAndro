#include "GCSLogs.h"
#include <QSettings>
#include <QFile>
#include <QTextStream>
#include <QDebug>
#include <QDateTime>
#include <QQueue>
#include <QThread>
#include "mainwindowglobalcontext.h"
#include "GCSStyleControl/GlobalStyle/styleglobalsconsts.h"
#include <QList>
#include <QString>
#include <algorithm>

#define ENABLE_SYS_LOG_PRINT 0
#if ENABLE_SYS_LOG_PRINT
#define CONSOLE_LOG(category, message)
#else
#define CONSOLE_LOG(category, message)
#endif

static const char* kVideoAllLogCategory = "VideoAllLog";
/*************************************************************************************************************
 * @brief               This is a constructor of GCSLog class. It will create log file
 * @date                05/12/2023
 * @author              Pawan Chendhalane
 * @param               none
 * @return              none
**************************************************************************************************************/

// Add Global logging categories (not class specific) here using QGC_LOGGING_CATEGORY
GCS_LOGGING_CATEGORY(FlightLog,                     "FlightLog")
GCS_LOGGING_CATEGORY(GCSLoginLog,                   "GCSLoginLog")
GCS_LOGGING_CATEGORY(MissionManagerCommandsLog,     "MissionManagerCommandsLog")
GCS_LOGGING_CATEGORY(LogFilesDownloadLog,           "LogFilesDownloadLog")
GCS_LOGGING_CATEGORY(WeatherLog,                    "WeatherLog")
GCS_LOGGING_CATEGORY(AudioModuleLog,                "AudioModuleLog")
GCS_LOGGING_CATEGORY(RTKGPSLog,                     "RTKGPSLog")
GCS_LOGGING_CATEGORY(GuidedActionsControllerLog,    "GuidedActionsControllerLog")
GCS_LOGGING_CATEGORY(ADSBVehicleManagerLog,         "ADSBVehicleManagerLog")
GCS_LOGGING_CATEGORY(LocalizationLog,               "LocalizationLog")
GCS_LOGGING_CATEGORY(VideoAllLog,                   kVideoAllLogCategory)
GCS_LOGGING_CATEGORY(JoystickLog,                   "JoystickLog")


GCSLog* GCSLog::instance = nullptr;
GCSLog::GCSLog(QObject *parent) : QThread(parent) {
    startNewSession();
}

const char* GCSLog::_filterRulesSettingsGroup = "LoggingFilters";
GCSLog* GCSLog::getInstance()
{
    if (instance == nullptr)
    {
        instance = new GCSLog();
    }
    return instance;
}
QStringList GCSLog::registeredCategories(void)
{
    _registeredCategories.sort();
    return _registeredCategories;
}

void GCSLog::setCategoryLoggingOn(const QString& category, bool enable)
{
    QSettings settings;

    settings.beginGroup(_filterRulesSettingsGroup);
    settings.setValue(category, enable);
}

bool GCSLog::categoryLoggingOn(const QString& category)
{
    QSettings settings;

    settings.beginGroup(_filterRulesSettingsGroup);
    return settings.value(category, false).toBool();
}

void GCSLog::setFilterRulesFromSettings(const QString& commandLineLoggingOptions)
{
    QString filterRules;
    QString filterRuleFormat("%1.debug=true\n");
    bool    videoAllLogSet = false;

    if (!commandLineLoggingOptions.isEmpty()) {
        _commandLineLoggingOptions = commandLineLoggingOptions;
    }

    filterRules += "*Log.debug=false\n";

    // Set up filters defined in settings
    foreach (QString category, _registeredCategories) {
        if (categoryLoggingOn(category)) {
            filterRules += filterRuleFormat.arg(category);
            if (category == kVideoAllLogCategory) {
                videoAllLogSet = true;
            }
        }
    }

    // Command line rules take precedence, so they go last in the list
    if (!_commandLineLoggingOptions.isEmpty()) {
        QStringList logList = _commandLineLoggingOptions.split(",");

        if (logList[0] == "full") {
            filterRules += "*Log.debug=true\n";
            for(int i=1; i<logList.count(); i++) {
                filterRules += filterRuleFormat.arg(logList[i]);
            }
        } else {
            for (auto& category: logList) {
                filterRules += filterRuleFormat.arg(category);
                if (category == kVideoAllLogCategory) {
                    videoAllLogSet = true;
                }
            }
        }
    }

    if (videoAllLogSet) {
        filterRules += filterRuleFormat.arg("VideoManagerLog");
        filterRules += filterRuleFormat.arg("VideoReceiverLog");
        filterRules += filterRuleFormat.arg("GStreamerLog");
    }

    // Logging from GStreamer library itself controlled by gstreamer debug levels is always turned on
    filterRules += filterRuleFormat.arg("GStreamerAPILog");

    filterRules += "qt.qml.connections=false";
    QLoggingCategory::setFilterRules(filterRules);
}

QStringList GCSLog::loggingCategories(void){
    return registeredCategories();
}
void GCSLog::updateLoggingFilterRules(void) {
    setFilterRulesFromSettings(QString());
}
/*************************************************************************************************************
 * @brief               run() dequeues log entries from a queue and writes them to a log file
 * @date                19/12/2023
 * @author              Sweta Pal
 * @param               none
 * @return              none
**************************************************************************************************************/
void GCSLog::run() {
    while (true) {
        // Check if the queue is not empty
        if (!q.isEmpty()) {
            QString logEntry = q.dequeue();

            // Write to the log file
            out << logEntry << endl;
        }

        // Sleep for a short time to avoid busy-waiting
        QThread::msleep(10);
    }
}

/*************************************************************************************************************
 * @brief               This function creates a log entry in the specified format
 *                      including the current date and time in UTC, log level, category, and message.
 * @date                19/12/2023
 * @author              Sweta Pal
 * @param               const QString& logLevelStr, const QString& category, const QString& message
 * @return              QString
**************************************************************************************************************/
QString GCSLog::createLogEntry(const QString& logLevelStr, const QString& category, const QString& message) {
    QDateTime currentDateTime = QDateTime::currentDateTime();
    QString userName = UserManagementHandler::getInstance()->getCurrentUserName();

    // Create log entry string
    QString logEntry = QString("[%1][%2][%3][%4]%5")
            .arg(currentDateTime.toString("yyyy-MM-dd HH:mm:ss"))
            .arg(logLevelStr)
            .arg(userName)
            .arg(category)
            .arg(message);

    // Insert the log entry into the database
    insertLogIntoDatabase(currentDateTime, logLevelStr, userName, category, message);

    return logEntry;
}

void GCSLog::insertLogIntoDatabase(QDateTime timestamp, QString logLevelStr, QString userName, QString category, QString message) {
    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (currentSessionID.isNull()) {
        // If no active session, start a new one
        startNewSession();
    }
    if (!databaseInstance->dbconn.isOpen()) {
        if (!databaseInstance->initDb()) {
            return;
        }
    }

    // Check if the current session ID exists in the SessionIds table
    QSqlQuery sessionQuery;
    sessionQuery.prepare("SELECT * FROM SessionIds WHERE SessionID = :sessionID");
    sessionQuery.bindValue(":sessionID", currentSessionID);

    if (!sessionQuery.exec()) {
        // Handle the error accordingly
        return;
    }

    if (!sessionQuery.next()) {
        // If the session ID doesn't exist, insert it into the SessionIds table
        QSqlQuery insertSessionQuery;
        insertSessionQuery.prepare("INSERT INTO SessionIds (SessionID) VALUES (:sessionID)");
        insertSessionQuery.bindValue(":sessionID", currentSessionID);

        if (!insertSessionQuery.exec()) {
            // Handle the error accordingly
            return;
        }
    }

    // Continue with log insertion into SystemLogs table
    QSqlQuery query;
    query.prepare("INSERT INTO SystemLogs (SessionID, Timestamp, LogLevel, UserName, Category, Message) "
                  "VALUES (:sessionID, :timestamp, :logLevel, :userName, :category, :message)");
    query.bindValue(":sessionID", currentSessionID);
    query.bindValue(":timestamp", timestamp);
    query.bindValue(":logLevel", logLevelStr);
    query.bindValue(":userName", userName);
    query.bindValue(":category", category);
    query.bindValue(":message", message);
    if (!query.exec()) {
        // Handle the error accordingly
    }
}

QString GCSLog::startNewSession() {
    // Generate a new session ID when starting a new session
    QDateTime currentDateTime = QDateTime::currentDateTime();
    currentSessionID = currentDateTime.toString("dd-MM-yyyy hh:mm:ss");
    return currentSessionID;
}


void GCSLog::endCurrentSession() {
    // Get the current date and time in the local time zone
    QDateTime currentDateTime = QDateTime::currentDateTime();
    // You can perform additional cleanup or logging related to ending the session
    currentSessionID.clear(); // Clear the session ID
}
void GCSLog::setSessionId(const QString &id) {
    sessionId = id;
}

// Getter function for session ID
QString GCSLog::getSessionId() const {
    return sessionId;
}
// Function to retrieve all session IDs from the SessionIds table
QStringList GCSLog::getAllSessionIds() {
    QStringList sessionIds;
    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();

    if (!databaseInstance->dbconn.isOpen()) {
        return sessionIds;
    }

    QSqlQuery query("SELECT SessionID FROM SessionIds");

    if (!query.exec()) {
        return sessionIds;
    }

    // Fetch session IDs and add them to the list
    while (query.next()) {
        sessionIds.append(query.value(0).toString());
    }

    // Reverse the order of session IDs using std::reverse
    std::reverse(sessionIds.begin(), sessionIds.end());

    return sessionIds;
}

QStringList GCSLog::getSessionIdsBySessionId(const QString &sessionIdToSearch) {
    QStringList sessionIds;
    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();

    // Check if the database connection is open
    if (!databaseInstance->dbconn.isOpen()) {
        return sessionIds;
    }

    // Prepare and execute a query to select the session IDs matching the provided session ID
    QSqlQuery query;
    query.prepare("SELECT SessionID FROM SessionIds WHERE SessionID = :sessionId");
    query.bindValue(":sessionId", sessionIdToSearch);

    if (!query.exec()) {
        return sessionIds;
    }

    // Fetch session IDs and add them to the list if they match the provided session ID
    while (query.next()) {
        QString sessionID = query.value(0).toString();
        if(sessionID == sessionIdToSearch) {
            sessionIds.append(sessionID);
        }
    }
    return sessionIds;
}



QString GCSLog::getSessionIDCount() {
    int count = 0;

    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();

    if (!databaseInstance->dbconn.isOpen()) {
        return "Error: Database connection not open.";
    }

    QSqlQuery query("SELECT COUNT(*) FROM SessionIds");

    if (!query.exec()) {
    }

    if (query.next()) {
        count = query.value(0).toInt();
    }

    QString temp = "Total Session IDs: ";
    QString countStr = QString::number(count);
    temp.append(countStr);

    return temp;
}

void GCSLog::setSysLogsFilePath(QString path, QString sessionID)
{
    path = path + "/";
    downloadLogsForSession(path, sessionID);
}

void GCSLog::downloadLogsForSession(QString outputFolderPath, QString sessionID) {
    if (outputFolderPath.isEmpty() || sessionID.isEmpty()) {
        return;
    }

    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
        return;
    }

    QSqlQuery query;
    query.prepare("SELECT * FROM SystemLogs WHERE SessionID = :sessionID");
    query.bindValue(":sessionID", sessionID);

    if (!query.exec()) {
        return;
    }

    QString sanitizedSessionID = sessionID.replace(QRegExp("[^a-zA-Z0-9_]"), "_");
    QString fileName = outputFolderPath + "/" + sanitizedSessionID + "_logs.csv";
    QFile file(fileName);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        return;
    }

    QTextStream out(&file);
    out << "Timestamp,LogLevel,UserName,Category,Message\n";

    while (query.next()) {
        out << query.value("Timestamp").toDateTime().toString() << ","
            << query.value("LogLevel").toString() << ","
            << query.value("UserName").toString() << ","
            << query.value("Category").toString() << ","
            << "\"" << query.value("Message").toString() << "\"\n";
    }

    file.close();
    emit fileSysLogsSaved();
}

QStringList GCSLog::getLogsAsStringForSession(QString sessionID) {
    QStringList logsList;
    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
        return logsList;
    }
    QSqlQuery query;
    query.prepare("SELECT * FROM SystemLogs WHERE SessionID = :sessionID");
    query.bindValue(":sessionID", sessionID);

    if (!query.exec()) {
        return logsList;
    }

    while (query.next()) {
        QString timestamp = query.value("Timestamp").toDateTime().toString("dd-MM-yyyy hh:mm:ss");
        QString logLevel = query.value("LogLevel").toString();
        QString userName = query.value("UserName").toString();
        QString category = query.value("Category").toString();
        QString message = query.value("Message").toString();
        QString logEntry = timestamp;
        logEntry.append(",");
        logEntry.append(logLevel);
        logEntry.append(",");
        logEntry.append(userName);
        logEntry.append(",");
        logEntry.append(category);
        logEntry.append(",");
        logEntry.append(message);
        logsList.append(logEntry);
    }

    std::reverse(logsList.begin(), logsList.end());

    return logsList;
}


QStringList GCSLog::getSearchAsStringForSession(QString searchString) {
    QStringList logsList;
    DatabaseOperations *databaseInstance = DatabaseOperations::getInstance();
    if (!databaseInstance->dbconn.isOpen()) {
        return logsList;
    }
    QSqlQuery query;
    query.prepare("SELECT * FROM SystemLogs WHERE SessionID = :sessionId AND Message LIKE :searchString");
    query.bindValue(":sessionId", sessionId);
    query.bindValue(":searchString", searchString + "%");

    if (!query.exec()) {
        return logsList;
    }

    while (query.next()) {
        QString timestamp = query.value("Timestamp").toDateTime().toString("dd-MM-yyyy hh:mm:ss");
        QString logLevel = query.value("LogLevel").toString();
        QString userName = query.value("UserName").toString();
        QString category = query.value("Category").toString();
        QString message = query.value("Message").toString();
        QString logEntry = timestamp;
        logEntry.append(",");
        logEntry.append(logLevel);
        logEntry.append(",");
        logEntry.append(userName);
        logEntry.append(",");
        logEntry.append(category);
        logEntry.append(",");
        logEntry.append(message);
        logsList.append(logEntry);
    }
    return logsList;
}




/*************************************************************************************************************
 * @brief               This function enqueues an error log entry.
 * @date                19/12/2023
 * @author              Sweta Pal
 * @param               const QString& category, const QString& message
 * @return              none
**************************************************************************************************************/
void GCSLog::e(const QString& category, const QString& message) {
    q.enqueue(createLogEntry("E", category, message));
    CONSOLE_LOG(category, message);
}
/*************************************************************************************************************
 * @brief               This function enqueues an warning log entry.
 * @date                19/12/2023
 * @author              Sweta Pal
 * @param               const QString& category, const QString& message
 * @return              none
**************************************************************************************************************/
void GCSLog::w(const QString& category, const QString& message) {
    q.enqueue(createLogEntry("W", category, message));
    CONSOLE_LOG(category, message);
}
/*************************************************************************************************************
 * @brief               This function enqueues an Information log entry..
 * @date                19/12/2023
 * @author              Sweta Pal
 * @param               const QString& category, const QString& message
 * @return              none
**************************************************************************************************************/
void GCSLog::i(const QString& category, const QString& message) {
    q.enqueue(createLogEntry("I", category, message));
    CONSOLE_LOG(category, message);
}
/*************************************************************************************************************
 * @brief               This function enqueues an debug log entry.
 * @date                19/12/2023
 * @author              Sweta Pal
 * @param               none
 * @return              none
**************************************************************************************************************/
void GCSLog::d(const QString& category, const QString& message) {
    q.enqueue(createLogEntry("D", category, message));
    CONSOLE_LOG(category, message);
}
GCSLog::~GCSLog()
{
    endCurrentSession();
}
