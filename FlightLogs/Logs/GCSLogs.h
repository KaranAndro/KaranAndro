#ifndef GCSLOGS_H
#define GCSLOGS_H
#include <QLoggingCategory>
#include <QStringList>
#include <QQmlEngine>
#include <QFile>
#include <QThread>
#include <QQueue>
#include <QMutex>
#include <QMutexLocker>  // Add this line
#include <QList>
#include <QString>
#include <QDateTime>
#include <QVariantMap>

// Add Global logging categories (not class specific) here using Q_DECLARE_LOGGING_CATEGORY
Q_DECLARE_LOGGING_CATEGORY(FlightLog)
Q_DECLARE_LOGGING_CATEGORY(GCSLoginLog)
Q_DECLARE_LOGGING_CATEGORY(MissionManagerCommandsLog)
Q_DECLARE_LOGGING_CATEGORY(LogFilesDownloadLog)
Q_DECLARE_LOGGING_CATEGORY(WeatherLog)
Q_DECLARE_LOGGING_CATEGORY(AudioModuleLog)
Q_DECLARE_LOGGING_CATEGORY(RTKGPSLog)
Q_DECLARE_LOGGING_CATEGORY(GuidedActionsControllerLog)
Q_DECLARE_LOGGING_CATEGORY(ADSBVehicleManagerLog)
Q_DECLARE_LOGGING_CATEGORY(LocalizationLog)
Q_DECLARE_LOGGING_CATEGORY(VideoAllLog) // turns on all individual GCS video logs
Q_DECLARE_LOGGING_CATEGORY(JoystickLog)

/// @def GCS_LOGGING_CATEGORY
/// This is a QGC specific replacement for Q_LOGGING_CATEGORY. It will register the category name into a
/// global list. It's usage is the same as Q_LOGGING_CATEOGRY.
struct LogEntry {
    QString sessionID;
    QDateTime timestamp;
    QString logLevelStr;
    QString userName;
    QString category;
    QString message;
};
#define GCS_LOGGING_CATEGORY(name, ...) \
    static GCSLog gcsCategory ## name (__VA_ARGS__); \
    Q_LOGGING_CATEGORY(name, __VA_ARGS__)

class GCSLog : public QThread
{
    Q_OBJECT

public:
    enum LogLevel
    {
        Error,
        Warning,
        Info
    };
    Q_ENUM (LogLevel)
    explicit GCSLog(QObject *parent = nullptr);
    void run() override;
    ~GCSLog();
    QString LogThread;
    QString logsString;
    QString sessionId;
    static GCSLog *instance;
    static GCSLog *getInstance();
    //    explicit GCSLoggingCategory(QObject *parent = nullptr);
    //    static GCSLoggingCategory* getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    /// Registers the specified logging category to the system.
    void registerCategory(const char* category) { _registeredCategories << category; }

    /// Returns the list of available logging category names.
    Q_INVOKABLE QStringList registeredCategories(void);

    /// Turns on/off logging for the specified category. State is saved in app settings.
    Q_INVOKABLE void setCategoryLoggingOn(const QString& category, bool enable);

    /// Returns true if logging is turned on for the specified category.
    Q_INVOKABLE bool categoryLoggingOn(const QString& category);

    /// Sets the logging filters rules from saved settings.
    ///     @param commandLineLogggingOptions Logging options which were specified on the command line
    void setFilterRulesFromSettings(const QString& commandLineLoggingOptions);

    Q_INVOKABLE  QStringList loggingCategories();
    Q_INVOKABLE void updateLoggingFilterRules();
    GCSLog(const char* category) { GCSLog::getInstance()->registerCategory(category); }
    QFile logFile;
    QQueue<QString> q;
    QTextStream out;
    void setLogStream(QTextStream& logStream);

    QString createLogEntry(const QString& logLevelStr, const QString &category, const QString &message);
    Q_INVOKABLE void e(const QString &category, const QString &message);
    Q_INVOKABLE void w(const QString &category, const QString &message);
    Q_INVOKABLE void i(const QString &category, const QString &message);
    Q_INVOKABLE void d(const QString &category, const QString &message);
    void insertLogIntoDatabase(QDateTime timestamp, QString logLevelStr, QString userName, QString category, QString message);
    QString startNewSession();
    void endCurrentSession();
    Q_INVOKABLE QStringList getAllSessionIds();
    Q_INVOKABLE QString getSessionIDCount();
    Q_INVOKABLE void setSysLogsFilePath(QString path, QString sessionID);
    void downloadLogsForSession(QString outputFolderPath, QString sessionID);
    Q_INVOKABLE QStringList getLogsAsStringForSession(QString sessionID);
    Q_INVOKABLE QStringList getSessionIdsBySessionId(const QString &sessionIdToSearch);
    Q_INVOKABLE void setSessionId(const QString &id);
    Q_INVOKABLE QString getSessionId() const;
    Q_INVOKABLE QStringList getSearchAsStringForSession(QString searchString);
private:
    //    GCSLoggingCategory(void) { }
    QStringList _registeredCategories;
    QString     _commandLineLoggingOptions;
    static const char* _filterRulesSettingsGroup;
    QString currentSessionID;

signals:
    void fileSysLogsSaved();

};
#endif // GCSLOGS_H
