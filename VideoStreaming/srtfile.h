#ifndef SRTFILE_H
#define SRTFILE_H

#include <QObject>
#include <QFile>
#include <QTextStream>
#include <QDebug>
#include <QTimer>
#include <QQmlProperty>
#include <QQuickItem>
#include <QFileInfo>

class SrtFile : public QObject
{
    Q_OBJECT
private:
    static SrtFile *s_instance;
public:
    explicit SrtFile(QObject *parent = nullptr);
    Q_INVOKABLE void generateFile();
    Q_INVOKABLE void stopTimer();
    int i=1, j=0;
    QString fileName;
    QTimer *timer;
    QTime *time;

    static SrtFile *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

public slots:
        void MyTimerSlot();

signals:
//        void sendAltitude();

};

#endif // SRTFILE_H
