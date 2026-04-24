#pragma once

#include <QObject>
#include <QTimer>
#include <ardupilotmega/mavlink.h>
#include <ardupilotmega/ardupilotmega.h>
#include <common/common.h>
#include <Mavlink/mavlink_helpers.h>
#include "VideoSettings.h"

class VideoStreamControl : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString          videoResolution         READ videoResolution        NOTIFY videoResolutionChanged)
    Q_PROPERTY(uint             cameraCount             READ cameraCount            NOTIFY cameraCountChanged)
    Q_PROPERTY(bool             settingInProgress       READ settingInProgress      NOTIFY settingInProgressChanged)
    Q_PROPERTY(int              currentCameraID         READ _getcurrentCameraID  WRITE _setcurrentCameraID     NOTIFY currentCameraIDChanged)

public:
    VideoStreamControl(QObject *parent=nullptr);
    ~VideoStreamControl();

    QString videoStreamUrl();
    QString videoResolution();
    uint cameraCount();
    bool settingInProgress();
    void _mavlinkMessageReceived(mavlink_message_t message);
    void _startVideoStreaming();
    void _requestVideoStreamInfo();
    void _requestCameraInfo();
    void _requestCameraSettings();

public slots:
    void fhdEnabledChanged(bool fhdEnabled);

signals:
    void videoStreamUrlChanged();
    void videoResolutionChanged();
    void cameraCountChanged();
    void settingInProgressChanged();
    void currentCameraIDChanged();

private slots:
    void _connectionLostTimeout();
    void _settingInProgressTimeout();
    void _cameraIdChanged(int cameraId);
    void _cameraIdChanged();
    void _videoShareChanged();
    void _setCameraId(int id);
    void _setcurrentCameraID(int mcamId);
    int _getcurrentCameraID(){return _currentCameraID;}

private:
    int _systemId;
    VideoSettings *_videoSettings;
    QString _videoStreamUrl;
    QString _videoResolution;
    QTimer _connectionLostTimer;
    QTimer _settingInProgressTimer;
    int _videoStreamSetupTimeout;
    int _checkResolutionTimeout;
    uint32_t _cameraServiceUid;
    uint32_t _cameraCount;
    uint32_t _cameraIdInUse;
    bool _settingInProgress;
    int _currentCameraID = 0;

    void _handleHeartbeatInfo(mavlink_message_t& message);
    void _handleVideoStreamInfo(mavlink_message_t& message);
    void _setupVideoStream();
    void _resetVideoStreamInfo();
    void _checkCameraId();
    void _setCameraId();
    void _setCameraIdLockUi(bool lockUi);
    void _checkResolution();
    void _setFhdEnabledLockUi(bool fhdEnabled, bool lockUi);
    void _setVideoResolution(int h, int v);
    void _setSettingInProgress(bool inProgress);
    void _connectionActive();
};
