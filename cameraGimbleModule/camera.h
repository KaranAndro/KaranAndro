#ifndef CAMERA_H
#define CAMERA_H

#include <QObject>
#include <QtDebug>
#include "Mavlink/PlatformIncludes.h"
#include "VehicleManager/CommLink/readdatabase.h"

class CameraTriggerController: public QObject
{
    Q_OBJECT
public:
    CameraTriggerController();
    ReadDatabase m_readDatabase;
    Q_INVOKABLE void sendCameraCaptureStatusRequest();

    Q_INVOKABLE void sendCameraStartVideoCap();
    Q_INVOKABLE void sendCameraTriggDist();
    Q_INVOKABLE void resetCameraTriggDist();
    Q_INVOKABLE void sendCameraTriggNowMsg();
    Q_INVOKABLE void setCamRelayPin();

    Q_INVOKABLE void stepZoom(int direction);

    //    MySerialPort *m_serialPort;


private slots:
};

#endif // CAMERA_H
