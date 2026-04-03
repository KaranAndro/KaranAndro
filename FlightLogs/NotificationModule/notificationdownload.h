#ifndef NOTIFICATIONDOWNLOAD_H
#define NOTIFICATIONDOWNLOAD_H

#include <QObject>
#include<QDebug>
#include <QProcess>
#include<QFile>
#include<QDir>
#include<QJsonDocument>
#include<QJsonObject>
#include<QJsonArray>
#include<QUrl>
#include <QQmlApplicationEngine>

class NotificationDownload : public QObject
{
    Q_OBJECT
    static NotificationDownload *m_instance;
    bool isLogsPresent;
public:
    explicit NotificationDownload(QObject *parent = nullptr);
    Q_INVOKABLE void setFilePath(QString path);
    void copyNotificationFile(QString path);
    Q_INVOKABLE bool getIsLogsPresent();
    void setIsLogsPresent(bool newIsLogsPresent);

    static NotificationDownload *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}


    Q_INVOKABLE QString getJSONFile(QString jsonFile);
signals:
    void fileSaved();

};

#endif // NOTIFICATIONDOWNLOAD_H
