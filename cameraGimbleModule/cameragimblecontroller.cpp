#include "cameragimblecontroller.h"
#include "MissionManager/Mission/MissionUpload/mavlinkadapter.h"
#include "mainwindowglobalcontext.h"

CameraGimbleController *CameraGimbleController::m_CameraGimbleController = nullptr;

QString CameraGimbleController::getCurrentFlightId() const
{
    return currentFlightId;
}

void CameraGimbleController::setCurrentFlightId(const QString &value)
{
    currentFlightId = value;
}

CameraGimbleController::CameraGimbleController(QObject *parent) : QObject(parent)
{

}

void CameraGimbleController::getStreamingKey(QString data)
{

}

void CameraGimbleController::handleGetStreamKeyResponse(QNetworkReply *reply)
{
    QByteArray bytes = reply->readAll();
    QString strReply = QString::fromUtf8(bytes.data(), bytes.size());
    //qDebug()<< strReply;
    //get data in json format
    QJsonParseError parseError;
    QJsonDocument jsonResponse = QJsonDocument::fromJson(strReply.toUtf8(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) {
        qWarning() << "Camera stream key JSON parse error:" << parseError.errorString();
        emit streamKeyReceived("failed");
        reply->deleteLater();
        return;
    }
    QJsonObject jsonObjResponse = jsonResponse.object();
    if (!jsonObjResponse.contains(jsonKeyStreamKey) || !jsonObjResponse.contains(jsonKeyStreamURI)) {
        qWarning() << "Camera stream key schema validation failed";
        emit streamKeyReceived("failed");
        reply->deleteLater();
        return;
    }

    droneVideoStreamKey= jsonObjResponse.value(jsonKeyStreamKey).toString();
    droneSreamURI = jsonObjResponse.value(jsonKeyStreamURI).toString().remove("{}");

    if(reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt() == 302)
    {
        return;
    }
    else if(reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt() == 201)
    {
        emit streamKeyReceived("sucess");
    }
    else
    {
        emit streamKeyReceived("failed");
    }
    reply->deleteLater();
    //qDebug() << "From handleGetStreamKeyResponse";
}

QString CameraGimbleController::getStreamURL()
{
    return droneSreamURI+droneVideoStreamKey;

}

QString CameraGimbleController::getVideoFilePath()
{
    return videoFileSavePath;
}

int CameraGimbleController::isStreamKeyPresent()
{
    if(droneVideoStreamKey == "")
        return 0;
    else
        return 1;
}
void CameraGimbleController::gimbalControlValue(double pitch, double yaw)
{
    pitch *= 100;
    yaw *= 100;

    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  camcap;

    memset(&camcap, 0, sizeof(camcap));
    camcap.target_system =     255;
    camcap.target_component =  0;
    camcap.command =          MAV_CMD_DO_MOUNT_CONTROL;
    camcap.confirmation =      0;
    camcap.param1 =            static_cast<float>(pitch);
    camcap.param2 =            0;
    camcap.param3 =            static_cast<float>(yaw);
    camcap.param4 =            0; //EMPTY
    camcap.param5 =            0; //EMPTY
    camcap.param6 =            0;//EMPTY
    camcap.param7 =            MAV_MOUNT_MODE_MAVLINK_TARGETING; //EMPTY
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID, MySerialPort::getInstance()->getComponentID(),MySerialPort::getInstance()->getMavLinkChannel(), &msg,&camcap);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
  //  qDebug()<<"Gimbal Control";
}

void CameraGimbleController::setCameraSourceValue(const QString &key, const int &value)
{
     m_camSource.setValue(key, value);

}

int CameraGimbleController::getCameraSourceValue(const QString &key, const QVariant &defaultValue)
{
     return m_camSource.value(key, defaultValue).toInt();

}

int CameraGimbleController::startFFMPEGStreaming(QString cameraName)
{
    if(isStreamKeyPresent())
    {
        QString processCommand = ".\\ffmpeg.exe -f dshow -rtbufsize 100M -i video=\""+cameraName+"\" -pix_fmt yuv420p -deinterlace -vf \"scale=640:360\" -vsync 1 -threads 0 -vcodec h264 -x264-params keyint=24:scenecut=0 -r 24 -g 60 -sc_threshold 0 -b:v 1024k -bufsize 8M -maxrate 1280k -preset medium -profile:v baseline  -level:v 4.0 -acodec aac -b:a 128k -ac 2 -ar 48000 -af \"aresample=async=1:min_hard_comp=0.100000:first_pts=0\" -vbsf h264_mp4toannexb -f flv "+getStreamURL();
        qDebug()<<"Steram url : "<< processCommand;
        connect(&ffmpegProcess,SIGNAL(errorOccurred(QProcess::ProcessError)),this,SLOT(errorFFMPEGStreaming(QProcess::ProcessError)));
        connect(&ffmpegProcess,SIGNAL(finished(int,QProcess::ExitStatus)),this,SLOT(ffmpegFinished(int,QProcess::ExitStatus)));
        ffmpegProcess.start(processCommand);
        isFFMPEGProcessRuning = 1;

#ifdef __android__
        QFile urlF(MySerialPort::getInstance()->getAndroidFolderPath() + "/CameraFileURL.txt");
#else
        QFile urlF("CameraFileURL.txt");
#endif
        urlF.open(QFile::WriteOnly);
        urlF.write(processCommand.toUtf8());
        urlF.close();
    }
    else
    {
       // qDebug()<<"Stream key not present";
    }

    return 0;
}

void CameraGimbleController::stopFFMPEGStreaming()
{
    ffmpegProcess.close();
    isFFMPEGProcessRuning = 0;
}

void CameraGimbleController::ffmpegFinished(int exitCode, QProcess::ExitStatus exitStatus)
{
    Q_UNUSED(exitCode);
    Q_UNUSED(exitStatus);
    stopFFMPEGStreaming();
    emit streamingStopped();
}

void CameraGimbleController::errorFFMPEGStreaming(QProcess::ProcessError error)
{
    Q_UNUSED(error);
    stopFFMPEGStreaming();
    emit streamingStopped();
}

QStringList CameraGimbleController::getAvailableCameraRes(int cameraIndex)
{
    const QList<QCameraInfo> cameras = QCameraInfo::availableCameras();
    QList<QSize> resolutions;
    if(cameras.count()>0)
    {
        for (const QCameraInfo &cameraInfo : cameras) {
            cameraIndex--;
            QCamera *m_camera = new QCamera(cameraInfo);
            QCameraImageCapture *imageCapture = new QCameraImageCapture(m_camera);
            resolutions = imageCapture->supportedResolutions();
            if(cameraIndex<=0)
                break;
        }

        for(int i = 0 ; i< resolutions.count();i++)
        {
            cameraAvailableResStr.append(QString::number(resolutions[i].width())+"x"+QString::number(resolutions[i].height()));
           // qDebug()<<QString::number(resolutions[i].width())+"x"+QString::number(resolutions[i].height());
        }
    }
    else
        cameraAvailableRes.clear();
   // qDebug()<<cameraAvailableRes;
    return cameraAvailableResStr;
}

void CameraGimbleController::updImageAvailable(int va,const QVideoFrame& vidFrame)
{
   Q_UNUSED(vidFrame);
   Q_UNUSED(va);
}

void CameraGimbleController::imageCaptured(int va, const QImage img)
{
  Q_UNUSED(va);
  Q_UNUSED(img);
}

void CameraGimbleController::getAllUpdateValueFromDatabase()
{
    valueFromDB valueDb;
    QString servoNumberFunction;

    for(int i = 5 ; i <= 16 ; i ++)
    {
        servoNumberFunction = "SERVO"+QString::number(i)+"_FUNCTION";
        valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
        if((int)valueDb.m_value == 7) // tilt servo
        {
            tiltOutChannel = (int)i;

            servoNumberFunction = "SERVO"+QString::number(i)+"_MIN";
            valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
            tiltMinServoPwmLinit = (int)valueDb.m_value;

            servoNumberFunction = "SERVO"+QString::number(i)+"_MAX";
            valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
            tiltMaxServoPwmLinit = (int)valueDb.m_value;

            servoNumberFunction = "SERVO"+QString::number(i)+"_REVERSED";
            valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
            tiltServoReverse = (bool)valueDb.m_value;
          //  qDebug()<<"Tilt Param : "<<tiltOutChannel<<tiltMinServoPwmLinit<<tiltMaxServoPwmLinit<<tiltServoReverse;
        }
        else if((int)valueDb.m_value == 8) // roll servo
        {
            rollOutChannel = (int)i;

            servoNumberFunction = "SERVO"+QString::number(i)+"_MIN";
            valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
            rollMinServoPwmLinit = (int)valueDb.m_value;

            servoNumberFunction = "SERVO"+QString::number(i)+"_MAX";
            valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
            rollMaxServoPwmLinit = (int)valueDb.m_value;

            servoNumberFunction = "SERVO"+QString::number(i)+"_REVERSED";
            valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
            rollServoReverse = (bool)valueDb.m_value;
        }
        else if((int)valueDb.m_value == 6) //pan servo
        {
            panOutChannel =(int)i;

            servoNumberFunction = "SERVO"+QString::number(i)+"_MIN";
            valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
            panMinServoPwmLinit = (int)valueDb.m_value;

            servoNumberFunction = "SERVO"+QString::number(i)+"_MAX";
            valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
            panMaxServoPwmLinit = (int)valueDb.m_value;

            servoNumberFunction = "SERVO"+QString::number(i)+"_REVERSED";
            valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
            panServoReverse = (bool)valueDb.m_value;
        }
        else if((int)valueDb.m_value == 10) // roll servo
        {
            auxPinFunction = (int)i;

        }
    }

        QString servoNumberOption;
    for(int i = 5 ; i <= 16 ; i ++)
    {
        servoNumberOption = "RC"+QString::number(i)+"_OPTION";
        valueDb = m_readParameter.readFromDatabaseSt(servoNumberOption);
        if((int)valueDb.m_value == 213) // tilt servo
        {
            tiltRcChannel = (int)i;
        }
        else if((int)valueDb.m_value == 163) // roll servo
        {
            rollRcChannel = (int)i;
        }
        else if((int)valueDb.m_value == 214) //pan servo
        {
            panRcChannel = (int)i;
        }
        else if((int)valueDb.m_value == 9) //pan servo
        {
            camTriggRcChannel = (int)i;
        }
    }
   // qDebug()<<"getAllUpdateValueFromDatabase : "<<tiltRcChannel<<rollRcChannel<<panRcChannel;
    valueDb = m_readParameter.readFromDatabaseSt("MNT1_PITCH_MIN");
    tiltMinAngleLimit  = (double)valueDb.m_value;
    valueDb = m_readParameter.readFromDatabaseSt("MNT1_ROLL_MIN");
    rollMinAngleLimit =(double)valueDb.m_value;
    valueDb = m_readParameter.readFromDatabaseSt("MNT1_YAW_MIN");
    panMinAngleLimit = (double)valueDb.m_value;

    valueDb = m_readParameter.readFromDatabaseSt("MNT1_PITCH_MAX");
    tiltMaxAngleLimit =(double)valueDb.m_value;
    valueDb = m_readParameter.readFromDatabaseSt("MNT1_ROLL_MAX");
    rollMaxAngleLimit = (double)valueDb.m_value;
    valueDb = m_readParameter.readFromDatabaseSt("MNT1_YAW_MAX");
    panMaxAngleLimit = (double)valueDb.m_value;

    valueDb = m_readParameter.readFromDatabaseSt("MNT1_TYPE");
    gimbalSettingType = (int)valueDb.m_value;
    valueDb = m_readParameter.readFromDatabaseSt("MNT1_DEFLT_MODE");
    gimbalSettingDefaultMode = (int)valueDb.m_value;


    valueDb = m_readParameter.readFromDatabaseSt("RELAY_DEFAULT");
    cameraRelay = (int)valueDb.m_value;
    valueDb = m_readParameter.readFromDatabaseSt("CAM_TRIGG_TYPE");
    cameraTriggerType = (int)valueDb.m_value;
    valueDb = m_readParameter.readFromDatabaseSt("CAM_SERVO_OFF");
    cameraServoOff = (int)valueDb.m_value;
    valueDb = m_readParameter.readFromDatabaseSt("CAM_SERVO_ON");
    cameraServoOn = (int)valueDb.m_value;
    valueDb = m_readParameter.readFromDatabaseSt("CAM_TRIGG_DIST");
    cameratriggerDistance = (int)valueDb.m_value;
    valueDb = m_readParameter.readFromDatabaseSt("CAM_DURATION");
    cameratriggerDuration = (int)valueDb.m_value;

    valueDb = m_readParameter.readFromDatabaseSt("RELAY_PIN");
    m_cameraRelayPinNumber = (int)valueDb.m_value;
}

bool CameraGimbleController::getIsTiltEnabled()
{
    if(tiltOutChannel==4)
        return false;
    else {
        return true;
    }
}

int CameraGimbleController::getCamTriggRcChannel()
{
    return camTriggRcChannel;
}

int CameraGimbleController::getAuxPinFunction()
{
    return auxPinFunction;
}

int CameraGimbleController::getTiltOutChannel() const
{
    if(tiltOutChannel == 0){
        return 0;
    }
    else{
        return tiltOutChannel-4;
    }

}

void CameraGimbleController::setTiltOutChannel(const int &value)
{
    if(tiltOutChannel == (value+4))
        return;

    QString parameterStr;
    //channe lstart from 5 so add offset 5, combobox index start from 0

    if(tiltOutChannel == 4) //if alread disabled
    {
        tiltOutChannel = value+4;
        parameterStr = "SERVO"+QString::number(tiltOutChannel)+"_FUNCTION";
        MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,7,2);
        m_readParameter.updateValueInDatabase(parameterStr,7);
    }
    else if(value == 0)
    {
        parameterStr = "SERVO"+QString::number(tiltOutChannel)+"_FUNCTION";
        if(parameterStr != "SERVO0_FUNCTION")
        {
            MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,0,2);
            m_readParameter.updateValueInDatabase(parameterStr,0);
        }
        tiltOutChannel = 4;
    }
    else
    {
        //create strign of old channel to disable
        parameterStr = "SERVO"+QString::number(tiltOutChannel)+"_FUNCTION";
        if(parameterStr != "SERVO0_FUNCTION")
        {
            MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,0,2);
            m_readParameter.updateValueInDatabase(parameterStr,0);
        }

        tiltOutChannel = value+4;
        parameterStr = "SERVO"+QString::number(tiltOutChannel)+"_FUNCTION";
        MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,7,2);
        m_readParameter.updateValueInDatabase(parameterStr,7);
    }
    //modify local data base
}

bool CameraGimbleController::getTiltServoReverse() const
{
    return tiltServoReverse;
}

void CameraGimbleController::setTiltServoReverse(bool value)
{
    if(tiltServoReverse == value)
        return;
    tiltServoReverse = value;
    QString parameterStr = "SERVO"+QString::number(tiltOutChannel)+"_REVERSED";
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,(float)tiltServoReverse,2);
    m_readParameter.updateValueInDatabase(parameterStr,tiltServoReverse);
}

int CameraGimbleController::getTiltRcChannel() const
{
    return tiltRcChannel-4;
}

void CameraGimbleController::setTiltRcChannel(const int &value)
{
    if(tiltRcChannel == (value+4))
        return;
    tiltRcChannel = value+4;
    QString rcChanStr = "RC"+QString::number(tiltRcChannel)+"_OPTION";
   // qDebug()<<" setTiltRcChannel----------------------- "<<value<<rcChanStr;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( rcChanStr,213,2);
    m_readParameter.updateValueInDatabase(rcChanStr,tiltRcChannel);

}

double CameraGimbleController::getTiltMinAngleLimit() const
{
    return tiltMinAngleLimit;
}

void CameraGimbleController::setTiltMinAngleLimit(double value)
{
    if(tiltMinAngleLimit == value)
        return;
    tiltMinAngleLimit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "MNT1_PITCH_MIN",(float)tiltMinAngleLimit,4);
    m_readParameter.updateValueInDatabase("MNT1_PITCH_MIN",(float)tiltMinAngleLimit);
}

double CameraGimbleController::getTiltMaxAngleLimit() const
{
    return tiltMaxAngleLimit;
}

void CameraGimbleController::setTiltMaxAngleLimit(double value)
{
    if(tiltMaxAngleLimit == value)
        return;
    tiltMaxAngleLimit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "MNT1_PITCH_MAX",(float)tiltMaxAngleLimit,4);
    m_readParameter.updateValueInDatabase("MNT1_PITCH_MAX",(float)tiltMaxAngleLimit);
}

int CameraGimbleController::getTiltMinServoPwmLimit() const
{
    return tiltMinServoPwmLinit;
}

void CameraGimbleController::setTiltMinServoPwmLinit(const int &value)
{
    if(tiltMinServoPwmLinit == value)
        return;
    QString parameterStr = "SERVO"+QString::number(tiltOutChannel)+"_MIN";
    tiltMinServoPwmLinit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,(float)tiltMinServoPwmLinit,2);
    m_readParameter.updateValueInDatabase(parameterStr,tiltMinServoPwmLinit);
}

int CameraGimbleController::getTiltMaxServoPwmLimit() const
{
    return tiltMaxServoPwmLinit;
}

void CameraGimbleController::setTiltMaxServoPwmLinit(const int &value)
{
    if(tiltMaxServoPwmLinit == value)
        return;

    QString parameterStr = "SERVO"+QString::number(tiltOutChannel)+"_MAX";
    tiltMaxServoPwmLinit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,(float)tiltMaxServoPwmLinit,2);
    m_readParameter.updateValueInDatabase(parameterStr,tiltMaxServoPwmLinit);
}

//Roll--------------------------------

bool CameraGimbleController::getIsRollEnabled()
{
    if(tiltOutChannel==4)
        return false;
    else {
        return true;
    }
}

int CameraGimbleController::getRollOutChannel() const
{
    if(rollOutChannel == 0){
        return 0 ;
    }
    else{
        return rollOutChannel-4;
    }
}

void CameraGimbleController::setRollOutChannel(const int &value)
{
    if(rollOutChannel == (value+4))
        return;

    QString parameterStr;
    //channe lstart from 5 so add offset 5, combobox index start from 0

    if(rollOutChannel == 4) //if alread disabled
    {
        rollOutChannel = value+4;
        parameterStr = "SERVO"+QString::number(rollOutChannel)+"_FUNCTION";
        MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,8,2);
        m_readParameter.updateValueInDatabase(parameterStr,8);
    }
    else if(value == 0)
    {
        parameterStr = "SERVO"+QString::number(rollOutChannel)+"_FUNCTION";
        if(parameterStr != "SERVO0_FUNCTION")
        {
            MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,0,2);
            m_readParameter.updateValueInDatabase(parameterStr,0);
        }
        rollOutChannel = 4;
    }
    else
    {
        //create strign of old channel to disable
        parameterStr = "SERVO"+QString::number(rollOutChannel)+"_FUNCTION";
        if(parameterStr != "SERVO0_FUNCTION")
        {
            MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,0,2);
            m_readParameter.updateValueInDatabase(parameterStr,0);
        }

        rollOutChannel = value+4;
        parameterStr = "SERVO"+QString::number(rollOutChannel)+"_FUNCTION";
        MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,8,2);
        m_readParameter.updateValueInDatabase(parameterStr,8);
    }
    //modify local data base
}

bool CameraGimbleController::getRollServoReverse() const
{
    return rollServoReverse;
}

void CameraGimbleController::setRollServoReverse(bool value)
{
    if(rollServoReverse == value)
        return;
    rollServoReverse = value;
    QString parameterStr = "SERVO"+QString::number(rollOutChannel)+"_REVERSED";
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,(float)rollServoReverse,2);
    m_readParameter.updateValueInDatabase(parameterStr,rollServoReverse);
}

int CameraGimbleController::getRollRcChannel() const
{
    return rollRcChannel-4;
}

void CameraGimbleController::setRollRcChannel(const int &value)
{
    if(rollRcChannel == (value+4))
        return;
    rollRcChannel = value+4;
    QString rcChanStr = "RC"+QString::number(rollRcChannel)+"_OPTION";
    MavlinkAdapter::getInstance()->sendMavlinkMessage( rcChanStr,163,2);
    m_readParameter.updateValueInDatabase(rcChanStr,rollRcChannel);
}

double CameraGimbleController::getRollMinAngleLimit() const
{
    return rollMinAngleLimit;
}

void CameraGimbleController::setRollMinAngleLimit(double value)
{
    if(rollMinAngleLimit == value)
        return;
    rollMinAngleLimit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "MNT1_ROLL_MIN",(float)rollMinAngleLimit,4);
    m_readParameter.updateValueInDatabase("MNT1_ROLL_MIN",(float)rollMinAngleLimit);
}

double CameraGimbleController::getRollMaxAngleLimit() const
{
    return rollMaxAngleLimit;
}

void CameraGimbleController::setRollMaxAngleLimit(double value)
{
    if(rollMaxAngleLimit == value)
        return;
    rollMaxAngleLimit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "MNT1_ROLL_MAX",(float)rollMaxAngleLimit,4);
    m_readParameter.updateValueInDatabase("MNT1_ROLL_MAX",(float)rollMaxAngleLimit);
}

int CameraGimbleController::getRollMinServoPwmLimit() const
{
    return rollMinServoPwmLinit;
}

void CameraGimbleController::setRollMinServoPwmLinit(const int &value)
{
    if(rollMinServoPwmLinit == value)
        return;
    QString parameterStr = "SERVO"+QString::number(rollOutChannel)+"_MIN";
    rollMinServoPwmLinit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,(float)rollMinServoPwmLinit,2);
    m_readParameter.updateValueInDatabase(parameterStr,rollMinServoPwmLinit);
}

int CameraGimbleController::getRollMaxServoPwmLimit() const
{
    return rollMaxServoPwmLinit;
}

void CameraGimbleController::setRollMaxServoPwmLinit(const int &value)
{
    if(rollMaxServoPwmLinit == value)
        return;

    QString parameterStr = "SERVO"+QString::number(rollOutChannel)+"_MAX";
    rollMaxServoPwmLinit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,(float)rollMaxServoPwmLinit,2);
    m_readParameter.updateValueInDatabase(parameterStr,rollMaxServoPwmLinit);
}

//PAN------------------------------

bool CameraGimbleController::getIsPanEnabled()
{
    if(tiltOutChannel==4)
        return false;
    else {
        return true;
    }
}

int CameraGimbleController::getPanOutChannel() const
{
    if(panOutChannel == 0){
        return 0;
    }
    else{
        return panOutChannel-4;
    }
}

void CameraGimbleController::setPanOutChannel(const int &value)
{
    if(panOutChannel == (value+4))
        return;

    QString parameterStr;
    //channe lstart from 5 so add offset 5, combobox index start from 0

    if(panOutChannel == 4) //if alread disabled
    {
        panOutChannel = value+4;
        parameterStr = "SERVO"+QString::number(panOutChannel)+"_FUNCTION";
        MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,6,2);
        m_readParameter.updateValueInDatabase(parameterStr,6);
    }
    else if(value == 0)
    {
        parameterStr = "SERVO"+QString::number(panOutChannel)+"_FUNCTION";
        if(parameterStr != "SERVO0_FUNCTION")
        {
            MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,0,2);
            m_readParameter.updateValueInDatabase(parameterStr,0);
        }
        panOutChannel = 4;
    }
    else
    {
        //create strign of old channel to disable
        parameterStr = "SERVO"+QString::number(panOutChannel)+"_FUNCTION";
        if(parameterStr != "SERVO0_FUNCTION")
        {
            MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,0,2);
            m_readParameter.updateValueInDatabase(parameterStr,0);
        }

        panOutChannel = value+4;
        parameterStr = "SERVO"+QString::number(panOutChannel)+"_FUNCTION";
        MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,6,2);
        m_readParameter.updateValueInDatabase(parameterStr,2);
    }
    //modify local data base
}

bool CameraGimbleController::getPanServoReverse() const
{
    return panServoReverse;
}

void CameraGimbleController::setPanServoReverse(bool value)
{
    //qDebug()<< "value " << value << " , panServoReverse "<<panServoReverse<< " ,ch "<< "SERVO"+QString::number(panOutChannel)+"_REVERSED";
    if(panServoReverse == value)
        return;
    panServoReverse = value;
    QString parameterStr = "SERVO"+QString::number(panOutChannel)+"_REVERSED";
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,(float)panServoReverse,2);
    m_readParameter.updateValueInDatabase(parameterStr,panServoReverse);
}

int CameraGimbleController::getPanRcChannel() const
{
    return panRcChannel-4;
}

void CameraGimbleController::setPanRcChannel(const int &value)
{
    if(panRcChannel == (value+4))
        return;
    panRcChannel = value+4;
    QString rcChanStr = "RC"+QString::number(panRcChannel)+"_OPTION";
    MavlinkAdapter::getInstance()->sendMavlinkMessage( rcChanStr,214,2);
    m_readParameter.updateValueInDatabase(rcChanStr,panRcChannel);
}

double CameraGimbleController::getPanMinAngleLimit() const
{
    return panMinAngleLimit;
}

void CameraGimbleController::setPanMinAngleLimit(double value)
{
    if(panMinAngleLimit == value)
        return;
    panMinAngleLimit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "MNT1_YAW_MIN",(float)panMinAngleLimit,4);
    m_readParameter.updateValueInDatabase("MNT1_YAW_MIN",(float)panMinAngleLimit);
}

double CameraGimbleController::getPanMaxAngleLimit() const
{
    return panMaxAngleLimit;
}

void CameraGimbleController::setPanMaxAngleLimit(double value)
{
    if(panMaxAngleLimit == value)
        return;
    panMaxAngleLimit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "MNT1_YAW_MAX",(float)panMaxAngleLimit,4);
    m_readParameter.updateValueInDatabase("MNT1_YAW_MAX",(float)panMaxAngleLimit);
}

int CameraGimbleController::getPanMinServoPwmLimit() const
{
    return panMinServoPwmLinit;
}

void CameraGimbleController::setPanMinServoPwmLinit(const int &value)
{
    if(panMinServoPwmLinit == value)
        return;
    QString parameterStr = "SERVO"+QString::number(panOutChannel)+"_MIN";
    panMinServoPwmLinit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,(float)panMinServoPwmLinit,2);
    m_readParameter.updateValueInDatabase(parameterStr,panMinServoPwmLinit);
}

int CameraGimbleController::getPanMaxServoPwmLimit() const
{
    return panMaxServoPwmLinit;
}

void CameraGimbleController::setPanMaxServoPwmLinit(const int &value)
{
    if(panMaxServoPwmLinit == value)
        return;

    QString parameterStr = "SERVO"+QString::number(panOutChannel)+"_MAX";
    panMaxServoPwmLinit = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,(float)panMaxServoPwmLinit,2);
    m_readParameter.updateValueInDatabase(parameterStr,panMaxServoPwmLinit);
}

int CameraGimbleController::getGimbalSettingType() const
{
    return gimbalSettingType;
}

void CameraGimbleController::setGimbalSettingType(const int &value)
{
    if(gimbalSettingType == value)
        return;

    gimbalSettingType = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "MNT1_TYPE",(float)gimbalSettingType,2);
    m_readParameter.updateValueInDatabase("MNT1_TYPE",gimbalSettingType);
}

int CameraGimbleController::getGimbalSettingDefaultMode() const
{
    return gimbalSettingDefaultMode;
}

void CameraGimbleController::setGimbalSettingDefaultMode(const int &value)
{
    if(gimbalSettingDefaultMode == value)
        return;

    gimbalSettingDefaultMode = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "MNT1_DEFLT_MODE",(float)gimbalSettingDefaultMode,2);
    m_readParameter.updateValueInDatabase("MNT1_DEFLT_MODE",gimbalSettingDefaultMode);
}




int CameraGimbleController::getCameraRelay() const
{
    return cameraRelay;
}

void CameraGimbleController::setCameraRelay(int value)
{
    if(cameraRelay == value)
        return;

    cameraRelay = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "RELAY_DEFAULT",(float)cameraRelay,2);
    m_readParameter.updateValueInDatabase("RELAY_DEFAULT",cameraRelay);
}

int CameraGimbleController::getCameraTriggerType() const
{
    return cameraTriggerType;
}

void CameraGimbleController::setCameraTriggerType(int value)
{
    if(cameraTriggerType == value)
        return;

    cameraTriggerType = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "CAM_TRIGG_TYPE",(float)cameraTriggerType,2);
    m_readParameter.updateValueInDatabase("CAM_TRIGG_TYPE",cameraTriggerType);
}

int CameraGimbleController::getCameraServoOff() const
{
    return cameraServoOff;
}

void CameraGimbleController::setCameraServoOff(int value)
{
    if(cameraServoOff == value)
        return;

    cameraServoOff = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "CAM_SERVO_OFF",(float)cameraServoOff,2);
    m_readParameter.updateValueInDatabase("CAM_SERVO_OFF",cameraServoOff);
}

int CameraGimbleController:: getCamRelayPin() const{
    return m_cameraRelayPinNumber;
}

void CameraGimbleController::setCamRelayPin(int value)
{
    MavlinkAdapter *m_mavlinkAdapter = MavlinkAdapter::getInstance();
   // qDebug()<< "sending camera settings to ardupilot setCamRelayPin"<<value ;
    m_cameraRelayPinNumber = value;
    m_mavlinkAdapter->sendMavlinkMessage("RELAY_PIN",value,2);
    m_readParameter.updateValueInDatabase("RELAY_PIN",m_cameraRelayPinNumber);

}

int CameraGimbleController::getCameraServoOn() const
{
    return cameraServoOn;
}

void CameraGimbleController::setCameraServoOn(int value)
{
    if(cameraServoOn == value)
        return;

    cameraServoOn = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "CAM_SERVO_ON",(float)cameraServoOn,2);
    m_readParameter.updateValueInDatabase("CAM_SERVO_ON",cameraServoOn);
}

int CameraGimbleController::getCameratriggerDistance() const
{
    return cameratriggerDistance;
}

void CameraGimbleController::setCameratriggerDistance(int value)
{
    if(cameratriggerDistance == value)
        return;

    cameratriggerDistance = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "CAM_TRIGG_DIST",(float)cameratriggerDistance,2);
    m_readParameter.updateValueInDatabase("CAM_TRIGG_DIST",cameratriggerDistance);
}

int CameraGimbleController::getCameratriggerDuration() const
{
    return cameratriggerDuration;
}

void CameraGimbleController::setCameratriggerDuration(int value)
{
    if(cameratriggerDuration == value)
        return;

    cameratriggerDuration = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "CAM_DURATION",(float)cameratriggerDuration,2);
    m_readParameter.updateValueInDatabase("CAM_DURATION",cameratriggerDuration);
}

void CameraGimbleController::sendCameraTriggNowMsg()
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  camcap;

    memset(&camcap, 0, sizeof(camcap));
    camcap.target_system =     1;
    camcap.target_component =  1;
    camcap.command =           MAV_CMD_DO_DIGICAM_CONTROL;
    camcap.confirmation =      0;
    camcap.param1 =            0; //Distance	Camera trigger distance. 0 to stop triggering.	min:0	m
    camcap.param2 =            0; //Shutter	Camera shutter integration time. -1 or 0 to ignore	min: -1 increment:1	ms
    camcap.param3 =            0; //Trigger Cmera once immediately. (0 = no trigger, 1 = trigger)	min:0 max:1 increment:1
    camcap.param4 =            0; //EMPTY
    camcap.param5 =            1; //EMPTY
    camcap.param6 =            0; //EMPTY
    camcap.param7 =            0; //EMPTY
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID, MySerialPort::getInstance()->getComponentID(),MySerialPort::getInstance()->getMavLinkChannel(), &msg,&camcap);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
   // qDebug()<<"Camera capture";
}

void CameraGimbleController::_handleGimbalOrientation(void* msgPTr)
{

    mavlink_message_t* message = (mavlink_message_t*)msgPTr;
    mavlink_mount_orientation_t o;
    mavlink_msg_mount_orientation_decode(message, &o);
    if(fabsf(_curGimbalRoll - o.roll) > 0.5f) {
        _curGimbalRoll = o.roll;
        emit gimbalRollChanged();
    }
    if(fabsf(_curGimbalPitch - o.pitch) > 0.5f) {
        _curGimbalPitch = o.pitch;
        emit gimbalPitchChanged();
    }
    if(fabsf(_curGimbalYaw - o.yaw) > 0.5f) {
        _curGimbalYaw = o.yaw;
        emit gimbalYawChanged();
    }
    if(!_haveGimbalData) {
        _haveGimbalData = true;
        emit gimbalDataChanged();
    }
}


CameraGimbleController *CameraGimbleController::getInstance()
{
    if(!m_CameraGimbleController)
    {
        m_CameraGimbleController = new CameraGimbleController();
    }
    return m_CameraGimbleController;
}

void CameraGimbleController::sendAuxPinForCameraTrigg(QString auxCamTrigger)
{
    valueFromDB valueDb;
    QString servoNumberFunction;

    for(int i = 5 ; i <= 16 ; i ++)
    {
        servoNumberFunction = "SERVO"+QString::number(i)+"_FUNCTION";
        valueDb = m_readParameter.readFromDatabaseSt(servoNumberFunction);
         if((int)valueDb.m_value == 10)
        {
            MavlinkAdapter::getInstance()->sendMavlinkMessage( servoNumberFunction,0,2);
            m_readParameter.updateValueInDatabase(servoNumberFunction,0);
        }
    }
    QString parameterStr = "SERVO"+auxCamTrigger+"  ";
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,10,2);
    m_readParameter.updateValueInDatabase(parameterStr,10);
}

void CameraGimbleController::sendRCchannForCameraTrigg(QString rcCamTrigger)
{
    QString servoNumberOption;
    valueFromDB valueDb;
for(int i = 5 ; i <= 16 ; i ++)
{
    servoNumberOption = "RC"+QString::number(i)+"_OPTION";
    valueDb = m_readParameter.readFromDatabaseSt(servoNumberOption);

    if((int)valueDb.m_value == 9)
    {
        MavlinkAdapter::getInstance()->sendMavlinkMessage( servoNumberOption,0,2);
        m_readParameter.updateValueInDatabase(servoNumberOption,0);
    }
}
    QString parameterStr = "RC"+rcCamTrigger+"_OPTION";
   // qDebug()<<"parameterStr for setting rc channel"<<parameterStr;
    MavlinkAdapter::getInstance()->sendMavlinkMessage( parameterStr,9,2);
    m_readParameter.updateValueInDatabase(parameterStr,9);
}

void CameraGimbleController::saveAuxObjDropTrigger(int value)
{
    QSettings settings("GCSOrg", "GCS");
    settings.setValue("AuxCamTrigger", value);
}

int CameraGimbleController::loadAuxObjDropTrigger() const
{
    QSettings settings("GCSOrg", "GCS");
    return settings.value("AuxCamTrigger", 9).toInt(); // default to 9 (aux1)
}

/*
 * Servo Fuctions list
 * Values
Value	Meaning
0	Disabled
1	RCPassThru
2	Flap
3	Flap_auto
4	Aileron
6	mount_pan
7	mount_tilt
8	mount_roll
9	mount_open
10	camera_trigger
11	release
12	mount2_pan
13	mount2_tilt
14	mount2_roll
15	mount2_open
16	DifferentialSpoilerLeft1
17	DifferentialSpoilerRight1
19	Elevator
21	Rudder
24	FlaperonLeft
25	FlaperonRight
26	GroundSteering
27	Parachute
28	Gripper
29	LandingGear
30	EngineRunEnable
31	HeliRSC
32	HeliTailRSC
33	Motor1
34	Motor2
35	Motor3
36	Motor4
37	Motor5
38	Motor6
39	Motor7
40	Motor8
41	MotorTilt
51	RCIN1
52	RCIN2
53	RCIN3
54	RCIN4
55	RCIN5
56	RCIN6
57	RCIN7
58	RCIN8
59	RCIN9
60	RCIN10
61	RCIN11
62	RCIN12
63	RCIN13
64	RCIN14
65	RCIN15
66	RCIN16
67	Ignition
68	Choke
69	Starter
70	Throttle
71	TrackerYaw
72	TrackerPitch
73	ThrottleLeft
74	ThrottleRight
75	tiltMotorLeft
76	tiltMotorRight
77	ElevonLeft
78	ElevonRight
79	VTailLeft
80	VTailRight
81	BoostThrottle
82	Motor9
83	Motor10
84	Motor11
85	Motor12
86	DifferentialSpoilerLeft2
87	DifferentialSpoilerRight2
89	Main Sail
90	Camera ISO
91	Camera Focus
92	Camera Shutter Speed
94	Script 1
95	Script 2
96	Script 3
97	Script 4
98	Script 5
99	Script 6
100	Script 7
101	Script 8
102	Script 9
103	Script 10
104	Script 11
105	Script 12
106	Script 13
107	Script 14
108	Script 15
109	Script 16
120	NeoPixel1
121	NeoPixel2
122	NeoPixel3
123	NeoPixel4
124	RateRoll
125	RatePitch
126	RateThrust
127	RateYaw
 */
