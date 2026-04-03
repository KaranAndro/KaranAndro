#include <QObject>
#include <QApplication>
#include <QMessageBox>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <RPAConf/Safety/safetycontroller.h>
#include <RPAConf/Calibration/Flow/serialParameters.h>
#include <VehicleManager/CommLink/readdatabase.h>
#include <RPAConf/Calibration/sensorscomponentcontroller.h>
#include <QQmlContext>
#include <QTimer>
#include <random>
#include <QQuickWindow>
#include <QSplashScreen>
#include "netconnectivity.h"
#include "MissionManager/Mission/MissionUpload/flightflyplanning.h"
#include "MissionManager/Mission/MissionMarker/mylistitem.h"
#include "MissionManager/Mission/MissionMarker/mylistmodel.h"
#include "RPAConf/settingshandler.h"
#include "VehicleManager/CommLink/myserialport.h"
#include "VehicleManager/CommLink/commlinksettings.h"
#include "RPAConf/Safety/Arming/armingcheck.h"
#include "MissionManager/Mission/MissionPath/pathcontroller.h"
#include "MissionManager/Mission/MissionOpen/fileopenwrapper.h"
#include "ProjectModule/PlanModule/projectstructure.h"
#include "FlightLogs/NotificationModule/flightnotifications.h"
#include "FlightLogs/NotificationModule/flightnotificationlist.h"
#include <QQuickView>
#include "ProjectModule/PlanModule/selectplanbackend.h"
#include "ProjectModule/PlanModule/selectplanmodel.h"
#include "GCSStyleControl/LocalStrings/localstrings.h"
#include "MissionManager/Mission/MissionUpload/handlemavlinkresponse.h"
#include "CameraGimbleModule/cameragimblecontroller.h"
#include "CameraGimbleModule/camera.h"
#include "CameraGimbleModule/cameragimbalsettings.h"
#include "GCSStyleControl/GlobalStyle/styleglobalsconsts.h"
#include "MissionManager/GeoFence/geofencepolygon.h"
#include "MissionManager/Mission/MissionSave/missionstatistics.h"
#include "MissionManager/VerticalMission/verticalplangeneration.h"
#include "FlightLogs/Analysis/flightlogsanalysis.h"
#include "FlightLogs/Logs/flightlogs.h"
#include "FlightLogs/Logs/GCSLogs.h"
#include "geoShapes/shapehandler.h"
#include "LiveTracking/livetracker.h"
#include "NoFlyZone/noflyzonedatabase.h"
#include "VideoManager.h"
#include "GeoConverters/CoordinateConverter.h"
#ifdef __android__
#endif

#include "Joystick/joystickmanager.h"
#include "Joystick/joystickconfigcontroller.h"
#include "RPAConf/Flightmodes/flightmodescontroller.h"
#include "RPAConf/Calibration/Compass/compasssensorparameters.h"
#include "RPAConf/Calibration/Rc/rccalibrationcontroller.h"
#include "AudioModule/audiomodule.h"
#include "RPAConf/Safety/Terrain/filemanager.h"
#include "RPAConf/Safety/Terrain/terrainsettings.h"
#include "VideoStreaming/srtfile.h"
#include "RPAConf/Safety/Parachute/parachutesetup.h"
#include "Weather/weatherforcast.h"
#include "Weather/weatherdb.h"
#include "MissionManager/MissionHelper/missionhelper.h"
#include "MissionManager/Rally/rallypointmodule.h"
#include "MissionManager/Rally/mavrally.h"
#include "MissionManager/ROI/regionofinterest.h"

#include "VehicleManager/CommLink/Bluetooth/bluetoothlink.h"
#include "VehicleManager/vehicletypemanager.h"
#include "GCSStyleControl/GlobalStyle/splashscreen.h"
#include "FlightLogs/Download/flightlogsdownload.h"
#include "FlightLogs/NotificationModule/notificationdownload.h"
#include "MissionManager/Mission/Location/gpsupdate.h"
#include "LogDownloader/logfiilesdownload.h"
#include "VideoStreaming/GStreamer.h"
#include "UserManagmentModule/usermanagementhandler.h"
#include "MissionManager/filehandler.h"
#include "DVTool/Imageprocessmanager/imagevalidation.h"
#include "DVTool/Imageprocessmanager/imagerectangle.h"
#include "DVTool/Imageprocessmanager/imagerectanglepath.h"
#include "DVTool/camerafootprinthlpr.h"

#include "MyMapPlugin/AeroMapEngineController.h"
#include "MyMapPlugin/AeroMapEngine.h"
#include "TileServer/tileserverhelper.h"
#include "EncDecModule/fileencryptor.h"

#include "DVTool/ImageProcessManager/objtrackerhlpr.h"


#ifndef MAINWINDOWGLOBALCONTEXT_H
#define MAINWINDOWGLOBALCONTEXT_H
typedef enum ALERT_TYPE{
    NOT_DEF,
    INFO,
    WARNING,
    CRITICAL,
    QUESTION
}ALERT_TYPE;

class MainWindowGlobalContext : public QObject
{


#if __HERELINK__
    int m_herelinkFlag = 1;
#else
    int m_herelinkFlag = 0;
#endif

#if __SKYDROID__
    int m_skydroidFlag = 1;
#else
    int m_skydroidFlag = 0;
#endif

#ifdef __android__

    int m_androidFlag = 1;
#else
    int m_androidFlag = 0;
#endif

    Q_OBJECT
    Q_DISABLE_COPY(MainWindowGlobalContext)
    explicit MainWindowGlobalContext(QObject *parent = nullptr);
    QObject* rootObject;
public:
    QGuiApplication *app = nullptr;
    QQmlApplicationEngine *engine = nullptr;
    MyListItem listItem;
    MyListModel model;
    PathController controller;
    GeofenceData fenceData;
    GeoFencePolygon geoFenceList;
    RallyPointModule rallyPointList;
    ImageRectangle recList;
    ImagerectanglePath rectPath;

    TileServerHelper tileSrvrHlpr;

    QObject *rootObj = nullptr;

    int appInit(QApplication *appPtr);
    int appExec();
    int loadEngine(QUrl url);
    int engineStart(QQmlApplicationEngine *engine);
    QQmlApplicationEngine *getEngine();

  Q_INVOKABLE int getHerelinkFlagStatus();
    Q_INVOKABLE int getSkydroidFlagStatus();
    Q_INVOKABLE int getAndroidFlagStatus();
    Q_INVOKABLE QString getBuildType();

    static MainWindowGlobalContext* m_MainWindowGlobalContext;
    static MainWindowGlobalContext*  getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

#ifdef __android__
    void startSkydroidVideo();
    void closeSkyDroidVideo();
    void setNativeMethods();
    void _pushVideoData(JNIEnv *envA, jobject thizA, jbyteArray array);
#endif
public slots:
    void uiUpdateLoop();
};

#endif // MAINWINDOWGLOBALCONTEXT_H
