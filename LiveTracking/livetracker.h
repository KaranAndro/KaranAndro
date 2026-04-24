#ifndef LIVETRACKER_H
#define LIVETRACKER_H

#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include <QtNetwork>
#include <QUuid>

class LiveTracker : public QObject
{
    Q_OBJECT
    QTimer *m_teleDataTimer, *m_keepAliveTimer;
    QTimer *m_teleDataSaveTimer;
public:
    explicit LiveTracker(QObject *parent = nullptr);
    ~LiveTracker();
    Q_INVOKABLE QString get_DroneID();
    Q_INVOKABLE QString get_currentTopic();
    Q_INVOKABLE  void getTopicLocation(QString data);
    Q_INVOKABLE void flight_start();
    Q_INVOKABLE void flight_end();
    Q_INVOKABLE void flight_log_start();
    Q_INVOKABLE void flight_log_end();
    Q_INVOKABLE int getResCode();
    Q_INVOKABLE QString getFlighId();
    void keep_alive();
    void  tele_data();

    Q_INVOKABLE QString getJsonFileName();
    Q_INVOKABLE void setJsonFileName(QString name);
    Q_INVOKABLE void setOfflineLogFlag(int offlineLogFlag);
    Q_INVOKABLE int getOfflineLogFlag();
    Q_INVOKABLE void setCsvFileHeader();

    int m_offlineLogFlag = 0;
    int m_code=0, m_checkStartTimeFlag=0,m_checkDroneIdWriteFlag = 0;
    QString m_topic, m_flightID = "", m_keepAliveData, m_flightLogData, m_jsonFileName,m_fileNameUUID,m_startTime,m_endTime,m_teamID;
    QTimer *m_setLogTimer;
    QFile m_jsonFile,m_csvFlightDataFile,m_csvTeleDataFile;
    bool m_flightStartFlag = false;
    bool m_flightLiveDataStartFlag = false;
    bool m_isSocketConnected = false;

    static LiveTracker *m_lTracker;
    static LiveTracker *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE  QString generateOutputFilePath();
    Q_INVOKABLE QString getOutputFilePath();
   Q_INVOKABLE QString generateImageOutputFilePath();
public slots:
    void get_flightStartRes(QNetworkReply *reply);
    void get_flightEndRes(QNetworkReply *reply);
    void setLogs();
    void socketOpened();

    void teledataTimerSlot();
    void keepaliveTimerSlot();

    void teledataLogSaveTimerSlot();

    void addTeledataToCSV();
    void addFlightLogToCSV(QString msg);

signals:
    void topicRecd();
    void flightIdRecd();
    void offlineLog();
    void noSubscription(QString msg);

};

#endif // LIVETRACKER_H
