#ifndef CAMERAGIMBALSETTINGS_H
#define CAMERAGIMBALSETTINGS_H

#include <QObject>
#include <QQuickItem>
#include <QProcess>
#include <QCamera>
#include <QCameraImageCapture>
#include <QCameraInfo>
#include <QJsonArray>
#include <QJsonObject>
#include <QtNetwork>

class CameraGimbalSettings : public QObject
{
    Q_OBJECT
    static CameraGimbalSettings *m_instance;
public:

    uint16_t  m_rcUpdatedChannels[18];
    uint16_t  m_rcSprayUpdatedChannel[18];

    explicit CameraGimbalSettings(QObject *parent = nullptr);

    static CameraGimbalSettings *m_CameraGimbleController;
    static CameraGimbalSettings *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE int getCameraGimbalYawPWM();

    Q_INVOKABLE int getCameraGimbalPitchPWM();

    Q_INVOKABLE int getCameraGimbalRollPWM();

    Q_INVOKABLE void setCameraGimbalRollPitchYawValue(int pitch, int yaw);

signals:

};

#endif // CAMERAGIMBALSETTINGS_H
