#ifndef FlightLogsDownload_H
#define FlightLogsDownload_H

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
#include <QIODevice>
#include <QDataStream>

class FlightLogsDownload : public QObject
{
    Q_OBJECT
    static FlightLogsDownload *m_instance;

public:
    explicit FlightLogsDownload(QObject *parent = nullptr);
    Q_INVOKABLE void setFilePath1(QString path, QString UUID);
    void copyNotificationFile(QString path, QString uuid);


    static FlightLogsDownload *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

signals:
    void fileLogsSaved();

};

#endif // FlightLogsDownload_H
