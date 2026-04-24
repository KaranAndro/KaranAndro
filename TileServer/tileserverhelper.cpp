#include "tileserverhelper.h"
#include "AeroMapEngine.h"

TileServerHelper* TileServerHelper::instance = nullptr;
TileServerHelper::TileServerHelper(QObject *parent)
    : QThread(parent)
{
    delayStart = new QTimer(this);
    _updateApiRateLimiter.start();
    startProcess();
}

 TileServerHelper::~TileServerHelper()
{
    QString processCommand = "app.exe";
    QProcess::execute("taskkill", QStringList() << "/F" << "/IM" << processCommand);
    quit();
}

void TileServerHelper::cancelButtonpressed()
{
    isCancelPressed = true;
}

void TileServerHelper::processError(QProcess::ProcessError error)
{
    quit();
   // qDebug()<< "TileServer error occured"<<error;
    startProcess();
}

void TileServerHelper::processFinished(int exitCode, QProcess::ExitStatus exitStatus)
{
    Q_UNUSED(exitCode);
    quit();
  //  qDebug()<< "TileServer stoped"<<exitCode;
}

void TileServerHelper::startProcess()
{
  //  qDebug()<< "TileServer killing old process";
    QString processCommand = "app.exe";
    QProcess::execute("taskkill", QStringList() << "/F" << "/IM" << processCommand);

//    delayStart->setInterval(1000);
//    delayStart->setSingleShot(true);
//    connect(delayStart,SIGNAL(timeout()), this, SLOT(start()));
    start();
}

void  TileServerHelper::run()
{
    QProcess geotagProcess;
    QString processCommand = "app.exe";
    geotagProcess.start(processCommand);

    // // Connect signals from geotagProcess to corresponding signals of this thread
    // connect(&geotagProcess, SIGNAL(errorOccurred(QProcess::ProcessError)), this, SIGNAL(processError(QProcess::ProcessError)));
    // connect(&geotagProcess, SIGNAL(finished(int, QProcess::ExitStatus)), this, SIGNAL(processFinished(int, QProcess::ExitStatus)));

    // Start the event loop for the thread
    exec();
}

void TileServerHelper::makeApiCall()
{
    static const qint64 kUpdateApiMinIntervalMs = 2000;
    if (_updateApiRateLimiter.isValid() && _updateApiRateLimiter.elapsed() < kUpdateApiMinIntervalMs) {
        qWarning() << "Tile server update API rate limited";
        return;
    }
    _updateApiRateLimiter.restart();

    QString cacheDir = getAeroMapEngine()->getCachePath();
   // qDebug()<<"cacheDir.."<<cacheDir;
    QUrl targateUlr(QUrl("http://127.0.0.1:5000/update"));

    QNetworkRequest request;
    request.setUrl(targateUlr);

    QNetworkAccessManager *restclient;
    restclient = new QNetworkAccessManager();
    connect(restclient, SIGNAL(finished(QNetworkReply*)), this, SLOT(onApiCallFinished(QNetworkReply*)));
    // DA5 FIX: Auto-delete after request completes to prevent memory leak
    connect(restclient, &QNetworkAccessManager::finished, restclient, &QNetworkAccessManager::deleteLater);
    restclient->get(request);
}

void TileServerHelper::onApiCallFinished(QNetworkReply *reply)
{
    QByteArray bytes = reply->readAll();
    QString strReply = QString::fromUtf8(bytes.data(), bytes.size());
    Q_UNUSED(strReply);
    int res = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        qDebug() << "res:" << res;
}
