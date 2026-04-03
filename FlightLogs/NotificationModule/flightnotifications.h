#ifndef FLIGHTNOTIFICATIONS_H
#define FLIGHTNOTIFICATIONS_H
#include <QObject>
#include <qdir.h>
#include <qfile.h>
#include <qdebug.h>
#include <qjsonarray.h>
#include <qjsonobject.h>
#include <qjsonvalue.h>
#include <qjsondocument.h>
#include <qdatetime.h>
#include <QQmlProperty>
#include <QQuickItem>
#include <QAbstractListModel>
#include "flightnotificationlist.h"

class FlightNotifications : public QObject
{
    Q_OBJECT
    Q_ENUMS(MyRoles)
   //  QList<NotificationListData>m_flightNotificationsList;
    explicit FlightNotifications(QObject *parent = nullptr);
    void setFlightLogs(QString droneId, QString droneName, QString flightType, QString flightId, QString flightTextLogs, QString logArrivalTime);
    bool checkDummyLogs(QString droneId, QString droneName, QString flightType, QString flightId, QString flightTextLogs, QString logArrivalTime);
public:
    int m_warningCount = 0;
    bool loadLogFirstTime = 1;
    QJsonObject rootObject;
    QJsonArray rootObject1;
    QJsonArray jsonArray;
    QString m_droneId;
    QString m_droneName;
    QString m_flightType;
    QString m_flightId;
    QString m_flightTextLogs;
    QString m_logArrivalTime;

    QString m_logFilePath;
    QJsonDocument jsonOrg;
    bool isFirstTimeLoadLogs = true;

    static FlightNotifications *m_instance;
    Q_INVOKABLE void addFlightLogs(QString droneId, QString droneName, QString flightType, QString flightId, QString flightTextLogs);
    Q_INVOKABLE void readFlightLogs();
    Q_INVOKABLE void getNPNTTypeNotification(QString droneName);
    Q_INVOKABLE void getFlightTypeNotification(QString droneName);
    Q_INVOKABLE void getFlightWarningsNotification(QString droneName);
    Q_INVOKABLE int getFlightWarningsCount();//QString DroneName);
    Q_INVOKABLE void getLogsAsPerDroneId(QString droneId);
    Q_INVOKABLE void getLogsAsPerDroneName(QString droneName);
    Q_INVOKABLE void getLogsAsPerDroneNameAndType(QString droneName, QString type);
    static FlightNotifications *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}
signals:
public slots:
};
#endif // FLIGHTNOTIFICATIONS_H
