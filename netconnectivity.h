#ifndef NETCONNECTIVITY_H
#define NETCONNECTIVITY_H

#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QtNetwork>
#include <QUuid>
#include <QTimer>

class NetConnectivity : public QObject
{
    Q_OBJECT
public:

    bool isNetworkAvailable = false;
    int noInternetTimeout = 0, noUserDetailsRecd = 0;

    explicit NetConnectivity(QObject *parent = nullptr);
    Q_INVOKABLE bool checkConnectivity();
    void setNetworkAvailableFlag(bool flag);
    Q_INVOKABLE bool getNetworkAvailableFlag();

    static NetConnectivity *net_tracker;
    static NetConnectivity *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

};

#endif // NETCONNECTIVITY_H
