#ifndef CAMERAGIMBLECONTROLLER_H
#define CAMERAGIMBLECONTROLLER_H

#include <QObject>
#include <QQuickItem>
#include <QProcess>
#include <QCamera>
#include <QCameraImageCapture>
#include <QCameraInfo>
#include <QJsonArray>
#include <QJsonObject>
#include <QtNetwork>

#include "VehicleManager/CommLink/readdatabase.h"

class CameraGimbleController : public QObject
{
    Q_OBJECT

    QSettings m_camSource;

    int tiltOutChannel = 0;
    bool tiltServoReverse = 0;
    int tiltRcChannel = 0;
    double tiltMinAngleLimit = -45;
    double tiltMaxAngleLimit = 45;
    int tiltMinServoPwmLinit = 1100;
    int tiltMaxServoPwmLinit = 1900;

    int rollOutChannel = 0;
    bool rollServoReverse = 0;
    int rollRcChannel = 0;
    double rollMinAngleLimit = -45;
    double rollMaxAngleLimit = 45;
    int rollMinServoPwmLinit = 1100;
    int rollMaxServoPwmLinit = 1900;

    int panOutChannel = 0;
    bool panServoReverse = 0;
    int panRcChannel = 0;
    double panMinAngleLimit = -45;
    double panMaxAngleLimit = 45;
    int panMinServoPwmLinit = 1100;
    int panMaxServoPwmLinit = 1900;

    int camTriggRcChannel = 0;
    int auxPinFunction = 0;

    int gimbalSettingType = 0;
    int gimbalSettingDefaultMode = 0;

    int cameraRelay = 0;
    int cameraTriggerType = 0;
    int cameraServoOff = 0;
    int cameraServoOn = 0;
    int cameratriggerDistance = 0;
    int cameratriggerDuration = 0;
    int m_cameraRelayPinNumber = 0;

    QProcess ffmpegProcess;
    int isFFMPEGProcessRuning = 1;

    ReadDatabase m_readParameter;

    QCamera *m_pCamera;
    QCameraImageCapture *m_pImgCapt;
    QStringList availableCameraList;
    QStringList cameraAvailableResStr;
    QList<QSize> cameraAvailableRes;
    QString selectedCameraIDeviceIndex = "";
    int cameraCurrentIndex = 0;
    int selectedCameraResIndex = 0;

    QString jsonKeyStreamKey = "stream_key";
    QString jsonKeyStreamURI = "stream_uri";

    QString droneVideoStreamKey = "";
    QString droneSreamURI = "";
     QString videoFileSavePath = "";
     QString currentFlightId = "";

     float               _curGimbalRoll  = 0.0f;
     float               _curGimbalPitch = 0.0f;
     float               _curGimbalYaw  = 0.0f;
     bool                _haveGimbalData = false;

    explicit CameraGimbleController(QObject *parent = nullptr);

public:
    static CameraGimbleController *m_CameraGimbleController;
    static CameraGimbleController *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    int isStreamKeyPresent();

    void setDroneVideoStream(QString m_sKey){droneVideoStreamKey = m_sKey;}
    void setDroneStreamURI(QString m_sUri){droneSreamURI = m_sUri;}
    QString getStreamURL();
    QString getVideoFilePath();
    QString getCurrentFlightId() const;
//    QString getDroneVideoStreamKey(){return droneVideoStreamKey;}
    void setCurrentFlightId(const QString &value);

    Q_INVOKABLE int getCamTriggRcChannel();
    Q_INVOKABLE int getAuxPinFunction();
    Q_INVOKABLE void sendAuxPinForCameraTrigg(QString auxCamTrigger);
    Q_INVOKABLE void sendRCchannForCameraTrigg(QString rcCamTrigger);
    Q_INVOKABLE void saveAuxObjDropTrigger(int value);
    Q_INVOKABLE int loadAuxObjDropTrigger() const;
public slots:

    //camera view controlll functions
    Q_INVOKABLE QString getDroneVideoStreamKey(){return droneVideoStreamKey;}
    Q_INVOKABLE int startFFMPEGStreaming(QString cameraName);
    Q_INVOKABLE void stopFFMPEGStreaming();
    Q_INVOKABLE int isFFMPEGStreamingRunning(){ return  isFFMPEGProcessRuning; }
    Q_INVOKABLE QStringList getAvailableCameraRes(int cameraIndex);
    Q_INVOKABLE void updImageAvailable(int va, const QVideoFrame &vidFrame);
    Q_INVOKABLE void imageCaptured(int, const QImage);
    Q_INVOKABLE QString getCameraId(){return selectedCameraIDeviceIndex;}
    Q_INVOKABLE int getCameraCurretIndex(){return cameraCurrentIndex;}
    Q_INVOKABLE void setCameraId(QString m_camId,int m_currentIndex){
        cameraCurrentIndex = m_currentIndex;
        selectedCameraIDeviceIndex = m_camId;
        emit cameraSettingChange(selectedCameraIDeviceIndex);
       // qDebug()<< "CameraID Set "<<selectedCameraIDeviceIndex;
    }

    Q_INVOKABLE void getAllUpdateValueFromDatabase();

    Q_INVOKABLE bool getIsTiltEnabled();

    Q_INVOKABLE int getTiltOutChannel() const;
    Q_INVOKABLE void setTiltOutChannel(const int &value);

    Q_INVOKABLE bool getTiltServoReverse() const;
    Q_INVOKABLE void setTiltServoReverse(bool value);

    Q_INVOKABLE int getTiltRcChannel() const;
    Q_INVOKABLE void setTiltRcChannel(const int &value);

    Q_INVOKABLE double getTiltMinAngleLimit() const;
    Q_INVOKABLE void setTiltMinAngleLimit(double value);

    Q_INVOKABLE double getTiltMaxAngleLimit() const;
    Q_INVOKABLE void setTiltMaxAngleLimit(double value);

    Q_INVOKABLE int getTiltMinServoPwmLimit() const;
    Q_INVOKABLE void setTiltMinServoPwmLinit(const int &value);

    Q_INVOKABLE int getTiltMaxServoPwmLimit() const;
    Q_INVOKABLE void setTiltMaxServoPwmLinit(const int &value);

    Q_INVOKABLE int getRollOutChannel() const;
    Q_INVOKABLE void setRollOutChannel(const int &value);

    Q_INVOKABLE bool getIsRollEnabled();

    Q_INVOKABLE bool getRollServoReverse() const;
    Q_INVOKABLE void setRollServoReverse(bool value);

    Q_INVOKABLE int getRollRcChannel() const;
    Q_INVOKABLE void setRollRcChannel(const int &value);

    Q_INVOKABLE double getRollMinAngleLimit() const;
    Q_INVOKABLE void setRollMinAngleLimit(double value);

    Q_INVOKABLE double getRollMaxAngleLimit() const;
    Q_INVOKABLE void setRollMaxAngleLimit(double value);

    Q_INVOKABLE int getRollMinServoPwmLimit() const;
    Q_INVOKABLE void setRollMinServoPwmLinit(const int &value);

    Q_INVOKABLE int getRollMaxServoPwmLimit() const;
    Q_INVOKABLE void setRollMaxServoPwmLinit(const int &value);

    Q_INVOKABLE bool getIsPanEnabled();

    Q_INVOKABLE int getPanOutChannel() const;
    Q_INVOKABLE void setPanOutChannel(const int &value);

    Q_INVOKABLE bool getPanServoReverse() const;
    Q_INVOKABLE void setPanServoReverse(bool value);

    Q_INVOKABLE int getPanRcChannel() const;
    Q_INVOKABLE void setPanRcChannel(const int &value);

    Q_INVOKABLE double getPanMinAngleLimit() const;
    Q_INVOKABLE void setPanMinAngleLimit(double value);

    Q_INVOKABLE double getPanMaxAngleLimit() const;
    Q_INVOKABLE void setPanMaxAngleLimit(double value);

    Q_INVOKABLE int getPanMinServoPwmLimit() const;
    Q_INVOKABLE void setPanMinServoPwmLinit(const int &value);

    Q_INVOKABLE int getPanMaxServoPwmLimit() const;
    Q_INVOKABLE void setPanMaxServoPwmLinit(const int &value);

    Q_INVOKABLE int getGimbalSettingType() const;
    Q_INVOKABLE void setGimbalSettingType(const int &value);

    Q_INVOKABLE int getGimbalSettingDefaultMode() const;
    Q_INVOKABLE void setGimbalSettingDefaultMode(const int &value);

    Q_INVOKABLE int getCameraRelay() const;
    Q_INVOKABLE void setCameraRelay(int value);

    Q_INVOKABLE int getCameraTriggerType() const;
    Q_INVOKABLE void setCameraTriggerType(int value);

    Q_INVOKABLE int getCameraServoOff() const;
    Q_INVOKABLE void setCameraServoOff(int value);



    Q_INVOKABLE int getCamRelayPin() const;
    Q_INVOKABLE void setCamRelayPin(int value);

    Q_INVOKABLE int getCameraServoOn() const;
    Q_INVOKABLE void setCameraServoOn(int value);

    Q_INVOKABLE int getCameratriggerDistance() const;
    Q_INVOKABLE void setCameratriggerDistance(int value);

    Q_INVOKABLE int getCameratriggerDuration() const;
    Q_INVOKABLE void setCameratriggerDuration(int value);

    Q_INVOKABLE void getStreamingKey(QString data);

    void handleGetStreamKeyResponse(QNetworkReply *reply);
    void errorFFMPEGStreaming(QProcess::ProcessError error);
    void ffmpegFinished(int exitCode, QProcess::ExitStatus exitStatus);

    void sendCameraTriggNowMsg();
    void _handleGimbalOrientation(void *msgPTr);
    void gimbalControlValue(double pitch, double yaw);


    Q_INVOKABLE void setCameraSourceValue(const QString &key, const int  &value);
    Q_INVOKABLE int getCameraSourceValue(const QString &key, const QVariant &defaultValue = QVariant());


signals:
    void cameraSettingChange(QString curruntCameraId);
    void streamKeyReceived(QString status);
    void streamingStopped();

    void gimbalRollChanged              ();
    void gimbalPitchChanged             ();
    void gimbalYawChanged               ();
    void gimbalDataChanged              ();

};

#endif // CAMERAGIMBLECONTROLLER_H
