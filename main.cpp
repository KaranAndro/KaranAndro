#include "mainwindowglobalcontext.h"
#include "GCSStyleControl/GlobalStyle/styleglobalsconsts.h"
#include<QObject>

#ifdef Q_OS_WIN //Q_OS_UNIX
extern "C"
{
#include <openssl/applink.c>
}
#endif

#ifdef MyMapPlugin_Static
#include <QtPlugin>
#endif

#ifdef __android__

#include <QWidget>
#include <QtAndroidExtras>
#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQuickWindow>
#include <QQuickItem>
#include <QRunnable>
#include <QtAndroid>
#include <jni.h>

static jobject _class_loader = nullptr;
static jobject _context = nullptr;

//-----------------------------------------------------------------------------
extern "C" {
void gst_amc_jni_set_java_vm(JavaVM *java_vm);

jobject gst_android_get_application_class_loader(void)
{
    return _class_loader;
}
}

//-----------------------------------------------------------------------------
static void
gst_android_init(JNIEnv* env, jobject context)
{
    jobject class_loader = nullptr;

    jclass context_cls = env->GetObjectClass(context);
    if (!context_cls) {
        return;
    }

    jmethodID get_class_loader_id = env->GetMethodID(context_cls, "getClassLoader", "()Ljava/lang/ClassLoader;");
    if (env->ExceptionCheck()) {
        env->ExceptionDescribe();
        env->ExceptionClear();
        return;
    }

    class_loader = env->CallObjectMethod(context, get_class_loader_id);
    if (env->ExceptionCheck()) {
        env->ExceptionDescribe();
        env->ExceptionClear();
        return;
    }

    _context = env->NewGlobalRef(context);
    _class_loader = env->NewGlobalRef (class_loader);
}

//-----------------------------------------------------------------------------
static const char kJniClassName[] {"org/pdrl/aerogcs/AeroGCSActivity"};

void setNativeMethods(void)
{
    JNINativeMethod javaMethods[] {
        {"nativeInit", "()V", reinterpret_cast<void *>(gst_android_init)}
    };

    QAndroidJniEnvironment jniEnv;
    if (jniEnv->ExceptionCheck()) {
        jniEnv->ExceptionDescribe();
        jniEnv->ExceptionClear();
    }

    jclass objectClass = jniEnv->FindClass(kJniClassName);
    if(!objectClass) {
        qWarning() << "Couldn't find class:" << kJniClassName;
        return;
    }

    jint val = jniEnv->RegisterNatives(objectClass, javaMethods, sizeof(javaMethods) / sizeof(javaMethods[0]));

    if (val < 0) {
        qWarning() << "Error registering methods: " << val;
    } else {
        qDebug() << "Main Native Functions Registered";
    }

    if (jniEnv->ExceptionCheck()) {
        jniEnv->ExceptionDescribe();
        jniEnv->ExceptionClear();
    }
}

//-----------------------------------------------------------------------------
jint JNI_OnLoad(JavaVM* vm, void* reserved)
{
    Q_UNUSED(reserved);

    JNIEnv* env;
    if (vm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) != JNI_OK) {
        return -1;
    }

    setNativeMethods();

#if defined(QGC_GST_STREAMING)
    // Tell the androidmedia plugin about the Java VM
    gst_amc_jni_set_java_vm(vm);
#endif
    return JNI_VERSION_1_6;
}


//-----------------------------------------------------------------------------
#ifdef __android__
#include <QtAndroid>
bool checkAndroidWritePermission() {
    QtAndroid::PermissionResult r = QtAndroid::checkPermission("android.permission.WRITE_EXTERNAL_STORAGE");
    if(r == QtAndroid::PermissionResult::Denied) {
        QtAndroid::requestPermissionsSync( QStringList() << "android.permission.WRITE_EXTERNAL_STORAGE" );
        r = QtAndroid::checkPermission("android.permission.WRITE_EXTERNAL_STORAGE");
        if(r == QtAndroid::PermissionResult::Denied) {
            return false;
        }
    }
    return true;
}
#endif

void setFullScreenMode(bool on)
{
    QtAndroid::runOnAndroidThread([on]{
        QAndroidJniObject window = QtAndroid::androidActivity().callObjectMethod("getWindow", "()Landroid/view/Window;");
        QAndroidJniObject decorView = window.callObjectMethod("getDecorView", "()Landroid/view/View;");
        int flags = 0x00000002 | 0x00000400 | 0x00000100 | 0x00000200 | 0x00000004 | 0x00001000;
        decorView.callMethod<void>("setSystemUiVisibility", "(I)V", flags);
    });
}

void androidWritePermission()
{
    QtAndroid::PermissionResult we = QtAndroid::checkPermission("android.permission.WRITE_EXTERNAL_STORAGE");
    if(we == QtAndroid::PermissionResult::Denied) {
        QtAndroid::requestPermissionsSync( QStringList() << "android.permission.WRITE_EXTERNAL_STORAGE" );
        we = QtAndroid::checkPermission("android.permission.WRITE_EXTERNAL_STORAGE");
    }

    QtAndroid::PermissionResult wi = QtAndroid::checkPermission("android.permission.WRITE_INTERNAL_STORAGE");
    if(wi == QtAndroid::PermissionResult::Denied) {
        QtAndroid::requestPermissionsSync( QStringList() << "android.permission.WRITE_INTERNAL_STORAGE" );
        wi = QtAndroid::checkPermission("android.permission.WRITE_INTERNAL_STORAGE");
    }
}

void androidReadPermission()
{
    QtAndroid::PermissionResult re = QtAndroid::checkPermission("android.permission.READ_EXTERNAL_STORAGE");
    if(re == QtAndroid::PermissionResult::Denied) {
        QtAndroid::requestPermissionsSync( QStringList() << "android.permission.READ_EXTERNAL_STORAGE" );
        re = QtAndroid::checkPermission("android.permission.READ_EXTERNAL_STORAGE");
    }

    re = QtAndroid::checkPermission("android.permission.READ_INTERNAL_STORAGE");
    if(re == QtAndroid::PermissionResult::Denied) {
        QtAndroid::requestPermissionsSync( QStringList() << "android.permission.READ_INTERNAL_STORAGE" );
        re = QtAndroid::checkPermission("android.permission.READ_INTERNAL_STORAGE");
    }

    re = QtAndroid::checkPermission("android.permission.CAMERA");
    if(re == QtAndroid::PermissionResult::Denied) {
        QtAndroid::requestPermissionsSync( QStringList() << "android.permission.CAMERA" );
        re = QtAndroid::checkPermission("android.permission.CAMERA");
    }

    re = QtAndroid::checkPermission("android.permission.BLUETOOTH");
    if(re == QtAndroid::PermissionResult::Denied) {
        QtAndroid::requestPermissionsSync( QStringList() << "android.permission.BLUETOOTH" );
        re = QtAndroid::checkPermission("android.permission.BLUETOOTH");
    }


    re = QtAndroid::checkPermission("android.permission.ACCESS_FINE_LOCATION");
    if(re == QtAndroid::PermissionResult::Denied) {
        QtAndroid::requestPermissionsSync( QStringList() << "android.permission.ACCESS_FINE_LOCATION" );
        re = QtAndroid::checkPermission("android.permission.ACCESS_FINE_LOCATION");
    }
}
#endif

int main(int argc, char *argv[])
{
    qputenv("QT_AUTO_SCREEN_SCALE_FACTOR", "0");
    QLoggingCategory::defaultCategory()->setEnabled(QtDebugMsg, true);
    QCoreApplication::addLibraryPath(".");
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QCoreApplication::setAttribute(Qt::AA_UseHighDpiPixmaps);
    MainWindowGlobalContext *m_MainWindowGlobalContext;
    m_MainWindowGlobalContext = MainWindowGlobalContext::getInstance();
#ifdef __android__
    setFullScreenMode(true);
    androidWritePermission();
    androidReadPermission();
#endif
    QApplication app(argc, argv);
    app.setOrganizationName("aeromegh");
    //  app.setOrganizationDomain(APIUrls::getInstance()->getBaseURL());
    getAeroMapEngine()->init();
#ifdef MyMapPlugin_Static
    Q_IMPORT_PLUGIN(MyMapPlugin);
#endif

    GStreamer::initialize(argc, argv, QString(""), (char*)"");
    qmlRegisterType<NoflyZoneDatabase>("NoflyZoneDatabaseLib", 1, 0, "NoflyZoneDatabase");

    qmlRegisterType<FileListModel>("FileHandlerLib", 1, 0, "FileListModel");
    qmlRegisterSingletonType<GPSUpdate>("GPSUpdateLib",1, 0, "GPSUpdate", &GPSUpdate::getInstance);

    qmlRegisterSingletonType<FlightLogsDownload>("FlightLogsDownloadLib", 1, 0, "FlightLogsDownload", &FlightLogsDownload::getInstance);
    qmlRegisterSingletonType<NotificationDownload>("NotificationDownloadLib", 1, 0, "NotificationDownload", &NotificationDownload::getInstance);

    qmlRegisterSingletonType<CameraFootprintHlpr>("CameraFootprintHlprLib", 1, 0, "CameraFootprintHlpr",&CameraFootprintHlpr::getInstance);
    qmlRegisterSingletonType<TileServerHelper>("TileServerHelperLib", 1, 0, "TileServerHelper", &TileServerHelper::getInstance);

    qmlRegisterSingletonType<WeatherDB>("WeatherDBLib", 1, 0, "WeatherDB",&WeatherDB::getInstance);
    qmlRegisterSingletonType<WeatherForcast>("WeatherForcastLib",1,0, "WeatherForcast",&WeatherForcast::getInstance);
    qmlRegisterSingletonType<GCSLog>("GCSLogsLib",1,0, "GCSLogs",&GCSLog::getInstance);
    qmlRegisterSingletonType<SrtFile>("SrtFileLib",1 , 0, "SrtFile", &SrtFile::getInstance);
    qmlRegisterType<CommLinkSettings>("CommLinkSettingLib", 1, 0, "CommLinkSettings");
    qmlRegisterType<ArmingCheck>("ArmingCheckLib", 1, 0, "ArmingCheck");
    qmlRegisterType<SafetyController>("safetyLib", 1, 0, "SafetyController");
    qmlRegisterSingletonType<TerrainSettings>("TerrainSettingsLib", 1, 0, "TerrainSettings",&TerrainSettings::getInstance);
    qmlRegisterType<SetFlightParameters>("SetFlightParametersLib", 1, 0, "SetFlightParameters");
    qmlRegisterType<ReadDatabase>("ReadDatabaseLib", 1, 0, "ReadDatabase");
    qmlRegisterType<SensorsComponentController>("SensorComponentControllerLib", 1, 0, "SensorComponentController");
    qmlRegisterType<PathController>("PathControllerLib",1,0,"PathController");
    qmlRegisterType<FileOpenWrapper>("FileOpenWrapperLib", 1, 0, "FileOpenWrapper");
    qmlRegisterSingletonType<FlightLogsAnalysis>("FlightLogsAnalysisLib",1 ,0 ,"FlightLogsAnalysis",&FlightLogsAnalysis::getInstance);
    qmlRegisterSingletonType<FlightLogs>("FlightLogsLib",1,0,"FlightLogs",&FlightLogs::getInstance);
    qmlRegisterSingletonType<MySerialPort>("SerialPortLib", 1, 0, "MySerialPort",&MySerialPort::getInstance);
    qmlRegisterSingletonType<ProjectStructure>("ProjectStructureLib", 1, 0, "ProjectStructure",&ProjectStructure::getInstance);
    qmlRegisterSingletonType<FlightNotifications>("FlightNotificationsLib", 1, 0, "FlightNotifications",&FlightNotifications::getInstance);
    qmlRegisterSingletonType<FlightNotificationList>("FlightNotificationListLib", 1, 0, "FlightNotificationList",&FlightNotificationList::getInstance);
    qmlRegisterSingletonType<SelectPlanBackend>("SelectPlanBackendLib", 1, 0, "SelectPlanBackend",&SelectPlanBackend::getInstance);
    qmlRegisterSingletonType<FlightStatestics>("FlightStatesticsLib", 1, 0, "FlightStatestics",&FlightStatestics::getInstance);
    qmlRegisterSingletonType<SettingsHandler>("SettingsHandlerLib", 1, 0, "SettingsHandler",&SettingsHandler::getInstance);
    qmlRegisterSingletonType<LocalStrings>("LocalStringsLib", 1, 0, "LocalStrings",&LocalStrings::getInstance);
    qmlRegisterSingletonType<CommLinkSettings>("CommLinkSettingsLib", 1, 0, "CommLinkSettings",&CommLinkSettings::getInstance);
    qmlRegisterSingletonType<HandleMavlinkResponse>("HandleMavlinkResponseLib", 1, 0, "HandleMavlinkResponse",&HandleMavlinkResponse::getInstance);
    qmlRegisterSingletonType<CameraGimbleController>("CameraGimbleControllerLib", 1, 0, "CameraGimbleController",&CameraGimbleController::getInstance);
    qmlRegisterType<CameraTriggerController>("CameraTriggerControllerLib", 1, 0, "CameraTriggerController");
    qmlRegisterSingletonType<NetConnectivity>("NetConnectivityLib",1, 0, "NetConnectivity", &NetConnectivity::getInstance);
    qmlRegisterType<QGCLogEntry>("QGCLogEntryLib", 1, 0, "QGCLogEntry");
    qmlRegisterSingletonType<LogDownloadController>("LogDownloadControllerLib", 1, 0, "LogDownloadController",&LogDownloadController::getInstance);
    qmlRegisterSingletonType<StyleGlobalConsts>("StyleGlobalConstsLib", 1, 0, "StyleGlobalConsts",&StyleGlobalConsts::getInstance);
    qmlRegisterSingletonType<UIUpdater>("UIUpdaterLib", 1, 0, "UIUpdater",&UIUpdater::getInstance);
    qmlRegisterSingletonType<CoordinateConverter>("CoordinateConverterLib", 1, 0, "CoordinateConverter",&CoordinateConverter::getInstance);
    qmlRegisterSingletonType<CameraGimbalSettings>("CameraGimbalSettingsLib", 1, 0, "CameraGimbalSettings", &CameraGimbalSettings::getInstance);
    qmlRegisterSingletonType<MissionStatistics>("MissionStatisticsLib", 1, 0, "MissionStatistics",&MissionStatistics::getInstance);
    qmlRegisterSingletonType<VerticalPlanGeneration>("VerticalPlanGenerationLib", 1, 0, "VerticalPlanGeneration",&VerticalPlanGeneration::getInstance);
    qmlRegisterSingletonType<MavlinkAdapter>("MavlinkAdapterLib", 1, 0, "MavlinkAdapter",&MavlinkAdapter::getInstance);
    qmlRegisterSingletonType<Flightflyplanning>("FlightflyplanningLib", 1, 0, "Flightflyplanning",&Flightflyplanning::getInstance);
    qmlRegisterSingletonType<CompassSensorParameters>("CompassSensorParametersLib", 1, 0, "CompassSensorParameters",&CompassSensorParameters::getInstance);
    qmlRegisterSingletonType<RCCalibrationController>("RCCalibrationControllerLib", 1, 0, "RCCalibrationController",&RCCalibrationController::getInstance);

    qmlRegisterSingletonType<MissionHelper>("MissionHelperLib", 1, 0, "MissionHelper",&MissionHelper::getInstance);
    qmlRegisterSingletonType<MavRally>("MavRallyLib",1,0,"MavRally",&MavRally::getInstance);
    qmlRegisterSingletonType<VehicleTypeManager>("VehicleTypeManagerLib", 1, 0, "VehicleTypeManager", &VehicleTypeManager::getInstance);

    qmlRegisterSingletonType<MainWindowGlobalContext>("MainWindowGlobalContextLib", 1, 0, "MainWindowGlobalContext",&MainWindowGlobalContext::getInstance);
    qmlRegisterSingletonType<AudioModule>("AudioModuleLib", 1, 0, "AudioModule",&AudioModule::getInstance);
    qmlRegisterSingletonType<FileManager>("FileManagerLib", 1, 0, "FileManager",&FileManager::getInstance);
    qmlRegisterSingletonType<FlightModesController>("FlightModesControllerLib", 1, 0, "FlightModesController",&FlightModesController::getInstance);

    qmlRegisterType<VideoSettings>("VideoManagerLib", 1, 0, "VideoSettings");
    qmlRegisterType<GeoJsoner>("GeoJsonerLib", 1, 0, "GeoJsoner");
    qmlRegisterSingletonType<VideoManager>("VideoManagerLib", 1, 0, "VideoManager",&VideoManager::getInstance);
    qmlRegisterSingletonType<LiveTracker>("LiveTrackerLib", 1, 0, "LiveTracker",&LiveTracker::getInstance);
    qmlRegisterSingletonType<FileEncryptor>("FileEncryptorLib", 1, 0, "FileEncryptor",&FileEncryptor::getInstance);
    qmlRegisterSingletonType<RegionOfInterest>("RegionOfInterestLib", 1, 0, "RegionOfInterest", &RegionOfInterest::getInstance);

#ifdef __android__
#else
    qmlRegisterType<JoystickManager>("JoystickManagerLib", 1, 0, "JoystickManager");
    qmlRegisterType<JoystickConfigController>("JoystickConfigControllerLib", 1, 0, "JoystickConfigController");

#endif
    qmlRegisterSingletonType<ParachuteSetup>("ParachuteSetupLib", 1, 0, "ParachuteSetup", &ParachuteSetup::getInstance);
    qmlRegisterType<JoystickManager>("JoystickManagerLib", 1, 0, "JoystickManager");
    qmlRegisterType<JoystickConfigController>("JoystickConfigControllerLib", 1, 0, "JoystickConfigController");
    qmlRegisterSingletonType<BluetoothLink>("BluetoothLinkLib", 1, 0, "BluetoothLink",&BluetoothLink::getInstance);
    qmlRegisterSingletonType<BluetoothConfiguration>("BluetoothConfiguration", 1, 0, "BluetoothConfiguration",&BluetoothConfiguration::getInstance);
    qmlRegisterSingletonType<UserManagementHandler>("UserManagementHandlerLib", 1, 0, "UserManagementHandler",&UserManagementHandler::getInstance);

    qmlRegisterUncreatableType<QmlObjectListModel>  ("AeroMapEngineController",1, 0, "QmlObjectListModel","Reference only");
    qmlRegisterSingletonType<AeroMapEngineController>("AeroMapEngineControllerLib", 1, 0, "AeroMapEngineController",&AeroMapEngineController::getInstance);

    qmlRegisterSingletonType<TrackerRectangleModel>("ImgTrackingLib", 1, 0, "TrackerRectangleModel",&TrackerRectangleModel::getInstance);

    m_MainWindowGlobalContext->appInit(&app);


    app.processEvents(QEventLoop::AllEvents);

    //#ifdef Q_OS_WIN
    //        _CrtSetReportHook(WindowsCrtReportHook);
    //#endif

    QByteArray val;
    QFile file("AeroGCSLoginData.json");
    file.close();

    /*------------------ Check Version Number ------------------*/

    QString versionPreviousNum = SettingsHandler::getInstance()->getSoftwareVersionFlag();
    QString currentVersionNum = LocalStrings::getInstance()->getLocalTextValue("versionNo");
    if(currentVersionNum == versionPreviousNum){
    }
    else{
        SettingsHandler::getInstance()->createDefaultGeneralSettingsData();
    }

    QByteArray logData;
    QFile logFile("AeroGCSLogs.txt");
    if(logFile.exists())
    {
        logFile.open(QIODevice::ReadOnly | QIODevice::Text);
        logData = logFile.readAll();
        logFile.write(logData);
    }
    else {
        logFile.open(QFile::WriteOnly);
    }

    RegionOfInterest::getInstance()->setIsROIAdded(false);
    UserManagementHandler::getInstance()->setGCSLoginFlag(false);

    /*--------------- Add two sample projects when AeroGCSWorkspace is created ----------------*/
#ifdef __android__
    QString AeroGCSWorkspace = MySerialPort::getInstance()->getAndroidFolderPath() + "/AeroGCSWorkspace";
    if(QDir(AeroGCSWorkspace).exists())
    {
        qDebug() << "Directory exits at " << QDir(AeroGCSWorkspace).absolutePath();
    }
    else
    {
        QDir().mkdir(AeroGCSWorkspace);

        if((QDir(AeroGCSWorkspace).exists()))
        {
            qDebug() << "root WorkSpace created at " << QDir(AeroGCSWorkspace).absolutePath();
        }
    }

    if(MainWindowGlobalContext::getInstance()->getHerelinkFlagStatus() == 1){
        QString kml = MySerialPort::getInstance()->getAndroidFolderPath() + "/KML";
        if(!(QDir(kml).exists()))
        {
            QDir().mkdir(kml);
        }
        else{
            qDebug() << "Directory exits at " << QDir(kml).absolutePath();
        }
    }
#else
    if(QDir("AeroGCSWorkspace").exists())
    {
        qDebug()<< "Directory exits at " << QDir("AeroGCSWorkspace").absolutePath();
    }
    else
    {// create a new workspace
        QDir().mkdir("AeroGCSWorkspace");

        if((QDir("AeroGCSWorkspace").exists()))
        {
            qDebug() << "root WorkSpace created at " << QDir("AeroGCSWorkspace").absolutePath();
        }
    }

#endif

    LocalStrings::getInstance()->readHellaGCSThemeFile();
    LocalStrings::getInstance()->setThemeData("");

    QQmlApplicationEngine engine;
    m_MainWindowGlobalContext->engineStart(&engine);

    engine.rootContext()->setContextProperty("applicationDirPath", QGuiApplication::applicationDirPath());
    engine.rootContext()->setContextProperty("Geofence", &m_MainWindowGlobalContext->geoFenceList);
    engine.rootContext()->setContextProperty("Lists",&m_MainWindowGlobalContext->model);
    engine.rootContext()->setContextProperty("RallyPoint", &m_MainWindowGlobalContext->rallyPointList);
    engine.rootContext()->setContextProperty("pathController", &m_MainWindowGlobalContext->controller);
    engine.rootContext()->setContextProperty("RectList", &m_MainWindowGlobalContext->recList);
    engine.rootContext()->setContextProperty("RectPath", &m_MainWindowGlobalContext->rectPath);

#ifdef QT_DEBUG
    engine.rootContext()->setContextProperty("debug_mode", true);
#else
    engine.rootContext()->setContextProperty("debug_mode", false);
#endif
    int ret_code = 0;

    // engine.load(QUrl(QStringLiteral("qrc:/assetDownloader.qml")));

    QString path;

    path = ":Assets/loading_screen.png";
    QPixmap pixmap(path);

    if(pixmap.isNull())
    {
        QMessageBox::warning(0, "Error", "Failed to load Splash Screen image!");
    }

    QRect screenGeometry = QGuiApplication::primaryScreen()->geometry();

#ifdef __android__
    int screenWidth = screenGeometry.width();
    int screenHeight = screenGeometry.height();
#else
    int screenWidth = screenGeometry.width()/2;
    int screenHeight = screenGeometry.height()/2;
#endif

    SplashScreen *splash;
    splash = new SplashScreen(&pixmap,screenWidth,screenHeight,"","","© 2024 https://www.pdrl.in","Beta ");

    splash->show();
    engine.load(QUrl(QStringLiteral("qrc:/MainWindowStackView.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    QObject *rootObj = nullptr;

    rootObj = engine.rootObjects().at(engine.rootObjects().count()-1);
    QQuickWindow *w = qobject_cast<QQuickWindow*>(rootObj);
    if (w){
    SettingsHandler::getInstance()->setWindow(w);
    }
    w->setFlags(Qt::Window | Qt::FramelessWindowHint );
    splash->close();
    ret_code = app.exec();
    destroyMapEngine();
    //    if((ret_code == 0) && AssetDownloader::getInstance()->getIsAssedsOk())
    //    {

    //        QString path;

    //        path = ":Assets/loading_screen.png";
    //        QPixmap pixmap(path);

    //        if(pixmap.isNull())
    //        {
    //            QMessageBox::warning(0, "Error", "Failed to load Splash Screen image!");
    //        }

    //        QRect screenGeometry = QGuiApplication::primaryScreen()->geometry();

    //#ifdef __android__
    //        int screenWidth = screenGeometry.width();
    //        int screenHeight = screenGeometry.height();
    //#else
    //        int screenWidth = screenGeometry.width()/2;
    //        int screenHeight = screenGeometry.height()/2;
    //#endif

    //        SplashScreen *splash;
    //        splash = new SplashScreen(&pixmap,screenWidth,screenHeight,"","","","");

    //        splash->show();
    //        engine.load(QUrl(QStringLiteral("qrc:/MainWindowStackView.qml")));

    //        if (engine.rootObjects().isEmpty())
    //            return -1;

    //        QObject *rootObj = nullptr;

    //        rootObj = engine.rootObjects().at(engine.rootObjects().count()-1);
    //        //qDebug() << " Class Name =" << rootObj->metaObject()->className();
    //        QQuickWindow *w = qobject_cast<QQuickWindow*>(rootObj);
    //        w->setFlags(Qt::Window | Qt::FramelessWindowHint );
    //        splash->close();

    //        ret_code = app.exec();
    //    }

    return ret_code;
}

