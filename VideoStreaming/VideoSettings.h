#ifndef VideoSettings_H
#define VideoSettings_H
#include <QtCore/QObject>
#include <QVariant>
#include <QQmlEngine>
#include <QSettings>
#include <QString>
//#include "common/mavlink_msg_video_stream_information.h"
#include "mavlink.h"
#include "qstandardpaths.h"
#include <string.h>

#define DEFINE_SETTINGFACT(NAME,TYPE) Q_PROPERTY(TYPE NAME READ NAME WRITE NAME ## Set NOTIFY NAME ## Not)

#define DEFINE_GETTER(NAME,TYPE) TYPE NAME(){return m ## NAME;}

class QGCVideoStreamInfo : public QObject
{
    Q_OBJECT
    bool isRunning = false;
public:
    QGCVideoStreamInfo(QObject* parent, const mavlink_video_stream_information_t* si = NULL): QObject(parent)
    {
        if(si != NULL)
            memcpy(&_streamInfo, si, sizeof(mavlink_video_stream_information_t));
        //        else
        //        {
        //            _streamInfo.camera_id = 0;
        //            _streamInfo.resolution_h = 1080;
        //            _streamInfo.resolution_v = 720;
        //            _streamInfo.rotation = 0;
        //            _streamInfo.status = 0;
        //            memset(&_streamInfo.uri,0,sizeof(_streamInfo.uri));
        //            memcpy(&_streamInfo.uri,"rtsp://wowzaec2demo.streamlock.net/vod/mp4:BigBuckBunny_115k.mp4",strlen("rtsp://wowzaec2demo.streamlock.net/vod/mp4:BigBuckBunny_115k.mp4"));
        //        }
    }


    Q_PROPERTY(QString      uri                 READ uri                NOTIFY infoChanged)
    Q_PROPERTY(QString      name                READ name               NOTIFY infoChanged)
    Q_PROPERTY(int          streamID            READ streamID           NOTIFY infoChanged)
    Q_PROPERTY(int          type                READ type               NOTIFY infoChanged)
    Q_PROPERTY(qreal        aspectRatio         READ aspectRatio        NOTIFY infoChanged)
    Q_PROPERTY(qreal        hfov                READ hfov               NOTIFY infoChanged)
    Q_PROPERTY(bool         isThermal           READ isThermal          NOTIFY infoChanged)
    Q_PROPERTY(bool         isStatRunning       READ running            NOTIFY runningChanged)

    void setUri             (QString uri) { strncpy(_streamInfo.uri,uri.toStdString().c_str(),uri.length()); }
    QString uri             () { return QString(_streamInfo.uri);  }
    QString name            () { return QString(_streamInfo.name/*QString::number((int)_streamInfo.stream_id)*/); }
    qreal   aspectRatio     () const
    {
        qreal ar = 1.0;
        if(_streamInfo.resolution_h && _streamInfo.resolution_v) {
            ar = static_cast<double>(_streamInfo.resolution_h) / static_cast<double>(_streamInfo.resolution_v);
        }
        return ar;
    };
    qreal   hfov            () const{ return _streamInfo.resolution_h; }
    int     type            () const{ return _streamInfo.type;}
    int     streamID        () const{ return _streamInfo.stream_id; }
    bool    isThermal       () const{ return _streamInfo.flags & VIDEO_STREAM_STATUS_FLAGS_THERMAL; }
    bool    running         () { return isRunning;}
    void    setRunning      (bool val) {isRunning = val; emit runningChanged();}
    bool    update          (const mavlink_video_stream_status_t* vs)
    {
        bool changed = false;
        if(_streamInfo.resolution_h != vs->hfov) {changed = true;_streamInfo.resolution_h = vs->hfov;}
        if(_streamInfo.flags != vs->flags) {changed = true;_streamInfo.flags = vs->flags;}
        if(_streamInfo.bitrate != vs->bitrate) {changed = true;_streamInfo.bitrate = vs->bitrate;}
        if(_streamInfo.rotation != vs->rotation) {changed = true;_streamInfo.rotation = vs->rotation; }
        if(_streamInfo.framerate != vs->framerate) { changed = true; _streamInfo.framerate = vs->framerate; }
        if(_streamInfo.resolution_h != vs->resolution_h) { changed = true; _streamInfo.resolution_h = vs->resolution_h; }
        if(_streamInfo.resolution_v != vs->resolution_v) { changed = true; _streamInfo.resolution_v = vs->resolution_v; }
        if(changed) { emit infoChanged(); }
        return changed;
    }
signals:
    void    infoChanged     ();
    void    runningChanged  ();

private:
    mavlink_video_stream_information_t _streamInfo;
};

class VideoSettings : public QObject
{
    Q_OBJECT
    QSettings settings;
    QGCVideoStreamInfo *currentStream = nullptr;
    QGCVideoStreamInfo *thermalStream = nullptr;
public:

    enum VideoDecoderOptions {
        ForceVideoDecoderDefault = 0,
        ForceVideoDecoderSoftware,
        ForceVideoDecoderNVIDIA,
        ForceVideoDecoderVAAPI,
        ForceVideoDecoderDirectX3D,
        ForceVideoDecoderVideoToolbox,
    };
    Q_ENUM(VideoDecoderOptions)

    explicit VideoSettings(QObject* parent = nullptr);

    static VideoSettings *m_VideoSettings;
    static VideoSettings *getInstance(){
        if(m_VideoSettings == nullptr)
            m_VideoSettings = new VideoSettings();
        return m_VideoSettings;
    }
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    static const char* name;
    static const char* settingsGroup;

    DEFINE_SETTINGFACT(videoSource,QString)
    DEFINE_SETTINGFACT(uriAIO,QString)
    DEFINE_SETTINGFACT(udpPort,int)
    DEFINE_SETTINGFACT(tcpUrl,QString)
    DEFINE_SETTINGFACT(rtspUrl,QString)
    DEFINE_SETTINGFACT(videoSavePath,QString)
    DEFINE_SETTINGFACT(photoSavePath,QString)
    DEFINE_SETTINGFACT(aspectRatio,float)
    DEFINE_SETTINGFACT(videoFit,int)
    DEFINE_SETTINGFACT(gridLines,int)
    DEFINE_SETTINGFACT(showRecControl,bool)
    DEFINE_SETTINGFACT(recordingFormat,int)
    DEFINE_SETTINGFACT(maxVideoSize,int)
    DEFINE_SETTINGFACT(enableStorageLimit,bool)
    DEFINE_SETTINGFACT(rtspTimeout,int)
    DEFINE_SETTINGFACT(streamEnabled,bool)
    DEFINE_SETTINGFACT(lowLatencyMode,bool)
    DEFINE_SETTINGFACT(disableWhenDisarmed,bool)
    DEFINE_SETTINGFACT(videoResolution,int)
    DEFINE_SETTINGFACT(cameraId,int)
    DEFINE_SETTINGFACT(forceVideoDecoder,uint)
    DEFINE_SETTINGFACT(saveSdCardEnable,bool)

public :

    QString mvideoSource = "RTSP Video Stream";
    QString muriAIO = "";
    int mudpPort = 5600;
    QString mtcpUrl = "";
    QString mrtspUrl = "rtsp://127.0.0.1:8554/fpv_stream";
    QString photoFolder = QStandardPaths::writableLocation(QStandardPaths::PicturesLocation);
    QString videoFolder = QStandardPaths::writableLocation(QStandardPaths::MoviesLocation);
    QString mvideoSavePath = videoFolder + "/VIDEO";
    QString mphotoSavePath = photoFolder + "/PHOTO";
    float maspectRatio = 1.777777;
    int mvideoFit = 1;
    int mgridLines = 0;
    bool mshowRecControl = true;
    int mrecordingFormat = 1;
    int mmaxVideoSize = 10240;
    bool menableStorageLimit = false;
    int mrtspTimeout = 16;
    bool mstreamEnabled = true;
    bool mlowLatencyMode = true;
    bool mdisableWhenDisarmed = true;
    int mvideoResolution = 1;
    int mcameraId = 2;
    uint mforceVideoDecoder = 0;
    bool msaveSdCardEnable = false;

public slots:
    //getter
    QString videoSource(){return mvideoSource;}
    QString uriAIO(){ return muriAIO;}
    int udpPort(){return mudpPort;}
    QString tcpUrl(){return mtcpUrl;}
    QString rtspUrl(){return mrtspUrl;}
    QString videoSavePath(){return mvideoSavePath;}
    QString photoSavePath(){return mphotoSavePath;}
    float aspectRatio(){return maspectRatio;}
    int videoFit(){return mvideoFit;}
    int gridLines(){return mgridLines;}
    bool showRecControl(){return mshowRecControl;}
    int recordingFormat(){return mrecordingFormat;}
    int maxVideoSize(){return mmaxVideoSize;}
    bool enableStorageLimit(){return menableStorageLimit;}
    int rtspTimeout(){return mrtspTimeout;}
    bool streamEnabled(){return mstreamEnabled;}
    bool lowLatencyMode(){return mlowLatencyMode;}
    bool disableWhenDisarmed(){return mdisableWhenDisarmed;}
    int videoResolution(){return mvideoResolution;}
    int cameraId(){return mcameraId;}
    uint forceVideoDecoder(){return mforceVideoDecoder;}
    bool saveSdCardEnable(){return msaveSdCardEnable;}

    //setter
    void videoSourceSet(QString val){mvideoSource = val; emit videoSourceNot();}
    void uriAIOSet(QString val){muriAIO = val; emit uriChangedNot();}
    void udpPortSet(int val){mudpPort = val; emit udpPortNot();}
    void tcpUrlSet(QString val){mtcpUrl = val;  emit tcpUrlNot();}
    void rtspUrlSet(QString val){mrtspUrl = val; settings.setValue("mrtspUrl", mrtspUrl); emit rtspUrlNot();}
    void videoSavePathSet(QString val){mvideoSavePath = val; emit videoSavePathNot();}
    void photoSavePathSet(QString val){mphotoSavePath = val; emit photoSavePathNot();}
    void aspectRatioSet(float val){maspectRatio = val; emit aspectRatioNot();}
    void videoFitSet(int val){mvideoFit = val; emit videoFitNot();}
    void gridLinesSet(int val){mgridLines = val; emit gridLinesNot();}
    void showRecControlSet(bool val){mshowRecControl = val; emit showRecControlNot();}
    void recordingFormatSet(int val){mrecordingFormat = val; emit recordingFormatNot();}
    void maxVideoSizeSet(int val){mmaxVideoSize = val; emit maxVideoSizeNot();}
    void enableStorageLimitSet(bool val){menableStorageLimit = val; emit enableStorageLimitNot();}
    void rtspTimeoutSet(int val){mrtspTimeout = val; emit rtspTimeoutNot();}
    void streamEnabledSet(bool val){mstreamEnabled = val; emit streamEnabledNot();}
    void lowLatencyModeSet(bool val){mlowLatencyMode = val; emit lowLatencyModeNot();}
    void disableWhenDisarmedSet(bool val){mdisableWhenDisarmed = val; emit disableWhenDisarmedNot();}
    void videoResolutionSet(int val){mvideoResolution = val; emit videoResolutionNot();}
    void cameraIdSet(int val){mcameraId = val; emit cameraIdNot();}
    void forceVideoDecoderSet(uint val){mforceVideoDecoder = val; emit forceVideoDecoderNot();}
    void saveSdCardEnableSet(bool val){msaveSdCardEnable = val; emit saveSdCardEnableNot();}


signals:
    void videoSourceNot();
    void uriAIONot();
    void uriChangedNot();
    void udpPortNot();
    void tcpUrlNot();
    void rtspUrlNot();
    void videoSavePathNot();
    void photoSavePathNot();
    void aspectRatioNot();
    void videoFitNot();
    void gridLinesNot();
    void showRecControlNot();
    void recordingFormatNot();
    void maxVideoSizeNot();
    void enableStorageLimitNot();
    void rtspTimeoutNot();
    void streamEnabledNot();
    void lowLatencyModeNot();
    void disableWhenDisarmedNot();
    void videoResolutionNot();
    void cameraIdNot();
    void forceVideoDecoderNot();
    void saveSdCardEnableNot();

public:

    Q_PROPERTY(bool     streamConfigured        READ streamConfigured       NOTIFY streamConfiguredChanged)
    Q_PROPERTY(QString  rtspVideoSource         READ rtspVideoSource        CONSTANT)
    Q_PROPERTY(QString  udp264VideoSource       READ udp264VideoSource      CONSTANT)
    Q_PROPERTY(QString  udp265VideoSource       READ udp265VideoSource      CONSTANT)
    Q_PROPERTY(QString  tcpVideoSource          READ tcpVideoSource         CONSTANT)
    Q_PROPERTY(QString  mpegtsVideoSource       READ mpegtsVideoSource      CONSTANT)
    Q_PROPERTY(QString  disabledVideoSource     READ disabledVideoSource      CONSTANT)

    Q_INVOKABLE void setRtspUrl(QString mUri);


    bool     streamConfigured       ();
    QString  rtspVideoSource        () { return videoSourceRTSP; }
    QString  udp264VideoSource      () { return videoSourceUDPH264; }
    QString  udp265VideoSource      () { return videoSourceUDPH265; }
    QString  tcpVideoSource         () { return videoSourceTCP; }
    QString  mpegtsVideoSource      () { return videoSourceMPEGTS; }
    QString  disabledVideoSource    () { return videoDisabled; }
    QGCVideoStreamInfo* currentStreamInstance(){ return currentStream;}
    QGCVideoStreamInfo* thermalStreamInstance(){return thermalStream;};

    static const char* videoSourceNoVideo;
    static const char* videoDisabled;
    static const char* videoSourceUDPH264;
    static const char* videoSourceUDPH265;
    static const char* videoSourceRTSP;
    static const char* videoSourceTCP;
    static const char* videoSourceMPEGTS;
    static const char* videoSource3DRSolo;
    static const char* videoSourceParrotDiscovery;
    static const char* videoSourceYuneecMantisG;
    static const char* videoSourceHerelinkAirUnit;
    static const char* videoSourceHerelinkHotspot;

signals:

    void videoFitchanged(int val);
    void cameraIdchanged(int val);
    void streamEnabledchanged(bool val);
    void videoResolutionChanged(int val);
    void videoSourceChanged(QString val);
    void streamConfiguredChanged    ();

private slots:
    void _configChanged             (QVariant value);

private:
    void _setDefaults               ();

private:
    bool _noVideo = false;

};

#endif
