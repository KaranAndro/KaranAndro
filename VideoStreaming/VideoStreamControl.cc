#include <QDebug>
#include "VideoManager.h"
#include "VideoStreamControl.h"
#include "VehicleManager/CommLink/myserialport.h"
#include "common/mavlink_msg_set_video_stream_settings.h"

VideoStreamControl::VideoStreamControl(QObject *parent)
    : QObject(parent)
    , _systemId(-1)
    , _videoStreamSetupTimeout(0)
    , _checkResolutionTimeout(0)
    , _cameraServiceUid(0)
    , _cameraCount(0)
    , _cameraIdInUse(0)
    , _settingInProgress(false)
{
    //    connect(_mavlinkProtocol, &MAVLinkProtocol::messageReceived, this, &VideoStreamControl::_mavlinkMessageReceived);
    _videoSettings = VideoSettings::getInstance();
    _currentCameraID = (uint32_t)_videoSettings->cameraId();
    //    connect(_videoSettings->cameraId(),   &Fact::rawValueChanged, this, &VideoStreamControl::_cameraIdChanged);
    connect(_videoSettings,SIGNAL(cameraIdchanged(int)),this,SLOT(_cameraIdChanged(int)));
    connect(&_connectionLostTimer, &QTimer::timeout, this, &VideoStreamControl::_connectionLostTimeout);
    connect(&_settingInProgressTimer, &QTimer::timeout, this, &VideoStreamControl::_settingInProgressTimeout);
}

VideoStreamControl::~VideoStreamControl()
{
}

QString VideoStreamControl::videoStreamUrl()
{
    return _videoStreamUrl;
}

QString VideoStreamControl::videoResolution()
{
    return _videoResolution;
}

uint VideoStreamControl::cameraCount()
{
    return _cameraCount;
}

bool VideoStreamControl::settingInProgress()
{
    return _settingInProgress;
}

void VideoStreamControl::fhdEnabledChanged(bool fhdEnabled)
{
    _setFhdEnabledLockUi(fhdEnabled, true);
}

void VideoStreamControl::_mavlinkMessageReceived( mavlink_message_t message)
{

    if(message.msgid == MAVLINK_MSG_ID_HEARTBEAT && message.compid == MAV_COMP_ID_CAMERA) {
        _handleHeartbeatInfo(message);
        return;
    } else if (/*message.sysid != _systemId || */message.compid != MAV_COMP_ID_CAMERA) {
        return;
    }
    qDebug() << "Camera message received" << message.msgid << " message.compid "<<message.compid ;
    switch(message.msgid) {
    case MAVLINK_MSG_ID_VIDEO_STREAM_INFORMATION: {
        _handleVideoStreamInfo(message);
        break;
    }
    case MAVLINK_MSG_ID_COMMAND_ACK: {
        mavlink_command_ack_t ack;
        mavlink_msg_command_ack_decode(&message, &ack);
        if (ack.command == MAV_CMD_REQUEST_VIDEO_STREAM_INFORMATION) {
            qDebug() << "ACK for REQUEST_VIDEO_STREAM_INFORMATION received" << ack.result;
            _connectionLostTimer.stop();
        } else if (ack.command == MAV_CMD_VIDEO_START_STREAMING) {
            qDebug() << "ACK for VIDEO_START_STREAMING received" << ack.result;
            _connectionLostTimer.stop();
        }
        break;
    }
    }
}

void VideoStreamControl::_connectionLostTimeout(void)
{
    if (_connectionLostTimer.isActive()){
        qDebug() << "Camera heartbeat lost, but do nothing";
    }
}

void VideoStreamControl::_settingInProgressTimeout()
{
    qDebug() << "Time out to setting camera, unlock UI!";
    _setSettingInProgress(false);
}

void VideoStreamControl::_cameraIdChanged(int cameraId)
{
    qDebug() << "CameraId changed : " << cameraId;
    _cameraIdChanged();
}

void VideoStreamControl::_cameraIdChanged()
{
    _setCameraIdLockUi(true);
}

void VideoStreamControl::_videoShareChanged()
{
    emit videoStreamUrlChanged();
}

void VideoStreamControl::_handleHeartbeatInfo(mavlink_message_t& message)
{
    mavlink_heartbeat_t heartbeat;
    mavlink_msg_heartbeat_decode(&message, &heartbeat);

    if (message.sysid == _systemId) {
        if (heartbeat.custom_mode == _cameraServiceUid) {
            //_videoStreamSetupTimeout = 0;
            _connectionActive();
            //_checkResolution();
            //_checkCameraId();
            return;
        } else {
            // customMode is a uid, the change means remote peer reset
            // need to restart the video streaming
            qDebug() << "remote peer reset";
            _resetVideoStreamInfo();
            _startVideoStreaming();
            emit videoStreamUrlChanged();
        }
    }

    qDebug() << "First camera heartbeat:" << message.sysid << heartbeat.system_status << heartbeat.custom_mode;

    _systemId = message.sysid;
    _cameraServiceUid = heartbeat.custom_mode;
    // customMode 32bits: bits 25-31: camera count, bits 16-24: timestamp, bits 0-15 remote peer pid
    _cameraCount = _cameraServiceUid >> 24;
    emit cameraCountChanged();
    qDebug() << "Camera found uid:" << _cameraServiceUid << "count:" << _cameraCount;
    _videoStreamSetupTimeout = 0;
    _setupVideoStream();
}

void VideoStreamControl::_handleVideoStreamInfo(mavlink_message_t& message)
{
    mavlink_video_stream_information_t streamInfo;
    mavlink_msg_video_stream_information_decode(&message, &streamInfo);

    qDebug() << "Video stream URL:"  << streamInfo.uri;

    //dont update URL if user set it from settings
    if(_videoSettings->rtspUrl() == "")
        VideoSettings::getInstance()->currentStreamInstance()->setUri(QString(streamInfo.uri));

    bool uriNotChange = false;
    if (_videoStreamUrl.compare(streamInfo.uri) == 0) {
        uriNotChange = true;
        qDebug() << "URL is not change";
    } else {
        _videoStreamUrl = streamInfo.uri;
    }

    QString newRes = QString::number(streamInfo.resolution_h) + "x" + QString::number(streamInfo.resolution_v);
    if (_videoResolution != newRes) {
        _videoResolution = newRes;
        emit videoResolutionChanged();
    }
    qDebug() << "Video stream resolution:" << _videoResolution;
    _cameraIdInUse = streamInfo.stream_id;
    qDebug() << "Camera id in use:" <<  _cameraIdInUse;

    if (!uriNotChange) {
        //this will trigger video receiver to setup video streaming
        emit videoStreamUrlChanged();
    }

    //Till now, video connection setup is ready, then begin to
    //monitor the connection lost after 10 seconds of missed heartbeat
    _connectionLostTimer.setInterval(8000);
    _connectionLostTimer.setSingleShot(false);
    _connectionLostTimer.start();

    //Video streaming info receivedmeans previous setting is done
    _setSettingInProgress(false);
}

void VideoStreamControl::_setupVideoStream()
{
    _setCameraId();
    uint res = _videoSettings->videoResolution();
    if (res != 0) {
        if(res == 2) {
            _setVideoResolution(1920, 1080);
        } else {
            _setVideoResolution(1280, 720);
        }
    }
    _requestVideoStreamInfo();
}

void VideoStreamControl::_resetVideoStreamInfo()
{
    qDebug() << "Reset camera ID";
    _systemId = 0;
    _videoStreamUrl = "";
    _videoResolution = "";
    _connectionLostTimer.stop();
}

void VideoStreamControl::_requestVideoStreamInfo()
{
    uint8_t buffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;

    mavlink_msg_command_long_pack(MySerialPort::getInstance()->m_MSID, MySerialPort::getInstance()->getComponentID(), &msg, _systemId, MAV_COMP_ID_CAMERA,MAV_CMD_REQUEST_VIDEO_STREAM_INFORMATION,0, 0, 0, 0, 0, 0, 0, 0);

    int len = mavlink_msg_to_send_buffer(buffer, &msg);
    MySerialPort::getInstance()->write((char*)buffer, len);
    qDebug() << "Request video stream info is sent";
}

void VideoStreamControl::_requestCameraInfo()
{
    uint8_t buffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;

    mavlink_msg_command_long_pack(MySerialPort::getInstance()->m_MSID, MySerialPort::getInstance()->getComponentID(), &msg, _systemId,MAV_COMP_ID_CAMERA, MAV_CMD_REQUEST_CAMERA_INFORMATION,0, 1, 0, 0, 0, 0, 0, 0);

    int len = mavlink_msg_to_send_buffer(buffer, &msg);
    MySerialPort::getInstance()->write((char*)buffer, len);
    qDebug() << "Request Camera info is sent";
}

void VideoStreamControl::_requestCameraSettings()
{
    uint8_t buffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;

    mavlink_msg_command_long_pack(MySerialPort::getInstance()->m_MSID, MySerialPort::getInstance()->getComponentID(), &msg, _systemId,MAV_COMP_ID_CAMERA, MAV_CMD_REQUEST_CAMERA_SETTINGS,0, 1, 0, 0, 0, 0, 0, 0);

    int len = mavlink_msg_to_send_buffer(buffer, &msg);
    MySerialPort::getInstance()->write((char*)buffer, len);
    qDebug() << "Request Camera Setting is sent";
}


void VideoStreamControl::_checkCameraId()
{
    if((_cameraCount > 1) && ((uint32_t)_currentCameraID != _cameraIdInUse)) {
        _setCameraIdLockUi(false);
    }
}

void VideoStreamControl::_setCameraId(int m_id)
{
    qDebug() << "Camera Id changed "<<m_id;
    if(_cameraCount > 1) {
        _currentCameraID = (uint32_t)_videoSettings->cameraId();
        _startVideoStreaming();
    }
}

void VideoStreamControl::_setCameraId()
{
    qDebug() << "Camera Id changed _setCameraId()";
    if(_cameraCount > 1) {
        _currentCameraID = (uint32_t)_videoSettings->cameraId();
        _startVideoStreaming();
    }
}

void VideoStreamControl::_setcurrentCameraID(int mcamId)
{
    qDebug() << "Camera Id changed "<<mcamId;
    if(_cameraCount > 1) {
        _currentCameraID = mcamId;
        //        VideoReceiver::getInstance()->stop(true);
        //        VideoReceiver::getInstance()->start();
        _startVideoStreaming();
    }
}

void VideoStreamControl::_setCameraIdLockUi(bool lockUi)
{
    _currentCameraID = (uint32_t)_videoSettings->cameraId();

    _setCameraId();

    qDebug() << "Request video stream info to make sure setting is done";
    _requestVideoStreamInfo();
    if (lockUi) {
        _setSettingInProgress(true);
    }
}

void VideoStreamControl::_startVideoStreaming() {
    mavlink_message_t msg;
    mavlink_msg_command_long_pack(MySerialPort::getInstance()->m_MSID, MySerialPort::getInstance()->getComponentID(), &msg,
                                  _systemId, MAV_COMP_ID_CAMERA,
                                  MAV_CMD_VIDEO_START_STREAMING, 0, _currentCameraID, 0, 0, 0, 0, 0, 0);
    uint8_t buffer[MAVLINK_MAX_PACKET_LEN];
    int len = mavlink_msg_to_send_buffer(buffer, &msg);

    MySerialPort::getInstance()->write((char*)buffer, len);
    qDebug() << "Request Start camera is sent";
    //_requestVideoStreamInfo();
}

void VideoStreamControl::_checkResolution()
{
    if (_videoResolution.isEmpty()) {
        return;
    }
    if((_videoSettings->videoResolution() == 2)
        && _videoResolution.compare("1920x1080") != 0) {
        qDebug() << "fhd set but res is" << _videoResolution;
        if (_checkResolutionTimeout++ > 3) {
            qDebug() << "resolution check failed, resend the request";
            _setFhdEnabledLockUi(true, false);
        }
    } else if ((_videoSettings->videoResolution() == 1)
               && _videoResolution.compare("1920x1080") == 0) {
        qDebug() << "fhd not set but res is" << _videoResolution;
        if (_checkResolutionTimeout++ > 3) {
            qDebug() << "resolution check failed, resend the request";
            _setFhdEnabledLockUi(false, false);
        }
    }
}

void VideoStreamControl::_setFhdEnabledLockUi(bool fhdEnabled, bool lockUi)
{
    if(_videoSettings->videoResolution() == 0) {
        if (fhdEnabled && QString::compare(_videoResolution, "1920x1080") != 0) {
            qDebug() << "fhdEnabled setting is changed to:" << fhdEnabled;
            _videoSettings->mvideoResolution = 2;
        } else if (!fhdEnabled && QString::compare(_videoResolution, "1920x1080") == 0) {
            qDebug() << "fhdEnabled setting is changed to:" << fhdEnabled;
            _videoSettings->mvideoResolution = 1;
        }
    } else {
        qDebug() << "fhdEnabled setting is changed to:" << fhdEnabled;
        _videoSettings->mvideoResolution -= fhdEnabled ? 2 : 1;
    }

    if (fhdEnabled) {
        _setVideoResolution(1920, 1080);
    } else {
        _setVideoResolution(1280, 720);
    }

    qDebug()  << "Request video stream info to make sure setting is done";
    _requestVideoStreamInfo();
    if (lockUi) {
        _setSettingInProgress(true);
    }
}

void VideoStreamControl::_setVideoResolution(int h, int v)
{
    uint8_t buffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_msg_set_video_stream_settings_pack(MySerialPort::getInstance()->m_MSID, MySerialPort::getInstance()->getComponentID(), &msg, _systemId, MAV_COMP_ID_CAMERA, _currentCameraID, 30, h, v, -1, 0, "");
    int len = mavlink_msg_to_send_buffer(buffer, &msg);
    MySerialPort::getInstance()->write((char*)buffer, len);
    qDebug() << "set stream resolution sent for " << h << "x" << v;
    _checkResolutionTimeout = 0;
}

void VideoStreamControl::_setSettingInProgress(bool inProgress)
{
    _settingInProgress = inProgress;
    emit settingInProgressChanged();
    if (inProgress) {
        _settingInProgressTimer.setInterval(15000);
        _settingInProgressTimer.setSingleShot(true);
        _settingInProgressTimer.start();
        qDebug() << "Setup timer for setting camera, and lock UI";
    } else {
        if (_settingInProgressTimer.isActive()) {
            _settingInProgressTimer.stop();
            qDebug() << "Done for setting camera, unlock UI and clear timer";
        }
    }
    return;
}

void VideoStreamControl::_connectionActive(void)
{
    //   qDebug() << "_connectionActive 2 timeout :" << QString::number(_videoStreamSetupTimeout);
    if (!_connectionLostTimer.isActive()){
        if(_videoStreamSetupTimeout++ > 3) {
            _videoStreamSetupTimeout = 0;
            bool currentVideoSatus = VideoManager::getInstance()->decoding();
            qDebug() << "VideoReceiver::getInstance()->_running : " << currentVideoSatus;
            if(currentVideoSatus == false)
            {
                //_requestVideoStreamInfo();
                //VideoReceiver::getInstance()->_updateTimer();
                //_startVideoStreaming();
                //_requestVideoStreamInfo();
                //_requestCameraInfo();
                _setupVideoStream();
            }
            else
                _connectionLostTimer.stop();
        }
        return;
    }
    _videoStreamSetupTimeout = 0;
    _connectionLostTimer.start();
}
