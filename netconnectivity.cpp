#include "netconnectivity.h"
#include "mainwindowglobalcontext.h"

NetConnectivity::NetConnectivity(QObject *parent) : QObject(parent)
{
    checkConnectivity();
}
NetConnectivity* NetConnectivity::net_tracker;
NetConnectivity* NetConnectivity::getInstance()
{
    if (NetConnectivity::net_tracker == nullptr)
    {
        NetConnectivity::net_tracker = new NetConnectivity(nullptr);
    }
    return NetConnectivity::net_tracker;
}
bool NetConnectivity::checkConnectivity()
{
    QNetworkAccessManager nam;
    QNetworkRequest req(QUrl("https://www.google.com"));
    QNetworkReply* reply = nam.get(req);
    QEventLoop loop;
    QTimer timeoutTimer;
    connect(&timeoutTimer, SIGNAL(timeout()), &loop, SLOT(quit()),Qt::UniqueConnection);
    connect(reply, SIGNAL(finished()), &loop, SLOT(quit()),Qt::UniqueConnection);
    timeoutTimer.setSingleShot(true);
    timeoutTimer.start(3000);
    loop.exec();
    if (reply->bytesAvailable())
    {
        setNetworkAvailableFlag(true);
        noUserDetailsRecd = noUserDetailsRecd+3;
        noInternetTimeout =0;
        return true;
    }
    else
    {
        noInternetTimeout = noInternetTimeout + 3;
        setNetworkAvailableFlag(false);
        return false;
    }
}

void NetConnectivity::setNetworkAvailableFlag(bool flag)
{
    isNetworkAvailable = flag;
}

bool NetConnectivity::getNetworkAvailableFlag()
{
    return isNetworkAvailable;
}
