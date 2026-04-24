#include "VideoSettings.h"
#include "VideoManager.h"

#include <QQmlEngine>
#include <QtQml>
#include <QVariantList>

#ifndef VIDEO_DISABLE_UVC
#include <QCameraInfo>
#endif

const char* VideoSettings::videoSourceNoVideo           = QT_TRANSLATE_NOOP("VideoSettings", "No Video Available");
const char* VideoSettings::videoDisabled                = QT_TRANSLATE_NOOP("VideoSettings", "Video Stream Disabled");
const char* VideoSettings::videoSourceRTSP              = QT_TRANSLATE_NOOP("VideoSettings", "RTSP Video Stream");
const char* VideoSettings::videoSourceUDPH264           = QT_TRANSLATE_NOOP("VideoSettings", "UDP h.264 Video Stream");
const char* VideoSettings::videoSourceUDPH265           = QT_TRANSLATE_NOOP("VideoSettings", "UDP h.265 Video Stream");
const char* VideoSettings::videoSourceTCP               = QT_TRANSLATE_NOOP("VideoSettings", "TCP-MPEG2 Video Stream");
const char* VideoSettings::videoSourceMPEGTS            = QT_TRANSLATE_NOOP("VideoSettings", "MPEG-TS (h.264) Video Stream");
const char* VideoSettings::videoSource3DRSolo           = QT_TRANSLATE_NOOP("VideoSettings", "3DR Solo (requires restart)");
const char* VideoSettings::videoSourceParrotDiscovery   = QT_TRANSLATE_NOOP("VideoSettings", "Parrot Discovery");
const char* VideoSettings::videoSourceYuneecMantisG     = QT_TRANSLATE_NOOP("VideoSettings", "Yuneec Mantis G");
const char* VideoSettings::videoSourceHerelinkAirUnit   = QT_TRANSLATE_NOOP("VideoSettings", "Herelink AirUnit");
const char* VideoSettings::videoSourceHerelinkHotspot   = QT_TRANSLATE_NOOP("VideoSettings", "Herelink Hotspot");

VideoSettings *VideoSettings::m_VideoSettings = nullptr;

VideoSettings::VideoSettings(QObject* parent):
      QObject (parent)
{
    settings.beginGroup("VideoSettings");
    mcameraId = settings.value("mcameraId", 0).toInt();
    mvideoResolution = settings.value("mvideoResolution", 1).toInt();
    mstreamEnabled = settings.value("mstreamEnabled", true).toBool();
    mtcpUrl = settings.value("mtcpUrl", mtcpUrl).toString();
    mrtspUrl = settings.value("mrtspUrl", mrtspUrl).toString();


    emit videoResolutionChanged(mvideoResolution);
    emit cameraIdchanged(mcameraId);
    emit streamEnabledchanged(mstreamEnabled);

    QQmlEngine::setObjectOwnership(this, QQmlEngine::CppOwnership);
    // Set default value for videoSource
    _setDefaults();
}

void VideoSettings::setRtspUrl(QString mUri)
{
    mrtspUrl = mUri;
    settings.setValue("mrtspUrl", mrtspUrl);    
}

void VideoSettings::_setDefaults()
{
//    if (_noVideo) {
//        _nameToMetaDataMap[videoSourceName]->setRawDefaultValue(videoSourceNoVideo);
//    } else {
//        _nameToMetaDataMap[videoSourceName]->setRawDefaultValue(videoSourceAuto);
//    }
}

bool VideoSettings::streamConfigured(void)
{
#if !defined(QGC_GST_STREAMING)
    return false;
#endif
    //-- First, check if it's autoconfigured
    if(VideoManager::getInstance()->autoStreamConfigured()) {
        qCDebug(VideoManagerLog) << "Stream auto configured";
        return true;
    }
    //-- Check if it's disabled
    QString vSource = videoSource();
    if(vSource == videoSourceNoVideo || vSource == videoDisabled) {
        return false;
    }
    //-- If UDP, check if port is set
    if(vSource == videoSourceUDPH264 || vSource == videoSourceUDPH265) {
        qCDebug(VideoManagerLog) << "Testing configuration for UDP Stream:" << udpPort();
        return udpPort() != 0;
    }
    //-- If RTSP, check for URL
    if(vSource == videoSourceRTSP) {
        qCDebug(VideoManagerLog) << "Testing configuration for RTSP Stream:" << rtspUrl();
        return !rtspUrl().isEmpty();
    }
    //-- If TCP, check for URL
    if(vSource == videoSourceTCP) {
        qCDebug(VideoManagerLog) << "Testing configuration for TCP Stream:" << tcpUrl();
        return !tcpUrl().isEmpty();
    }
    //-- If MPEG-TS, check if port is set
    if(vSource == videoSourceMPEGTS) {
        qCDebug(VideoManagerLog) << "Testing configuration for MPEG-TS Stream:" << udpPort();
        return udpPort() != 0;
    }
    return false;
}

void VideoSettings::_configChanged(QVariant)
{
    emit streamConfiguredChanged();
}
