#ifndef TILESERVERHELPER_H
#define TILESERVERHELPER_H

#include <QThread>
#include <QDebug>
#include <QObject>
#include <QProcess>
#include <QTimer>
#include <QDir>
#include <QQmlProperty>
#include <QQmlApplicationEngine>
#include <QNetworkAccessManager>
#include <QNetworkRequest>
#include <QNetworkReply>
#include <QElapsedTimer>
#include <QDebug>

class TileServerHelper: public QThread
{
    Q_OBJECT
    bool isCancelPressed = false;
    int retryCount = 0;
    QProcess geotagProcess;
    QTimer *delayStart;
    QElapsedTimer _updateApiRateLimiter;
public:
    explicit TileServerHelper(QObject *parent = nullptr);
    ~TileServerHelper();
    static TileServerHelper* instance;
    static TileServerHelper* getInstance(){
        if(instance == nullptr)
            instance = new TileServerHelper();
        return instance;
    }
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    void run();
    Q_INVOKABLE void makeApiCall();
public slots:

    void cancelButtonpressed();
    void startProcess();
    void processError(QProcess::ProcessError error);
    void processFinished(int exitCode, QProcess::ExitStatus exitStatus);
    void onApiCallFinished(QNetworkReply *reply);
};

#endif // TILESERVERHELPER_H

