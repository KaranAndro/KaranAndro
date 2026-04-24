#include "mainwindowglobalcontext.h"

MainWindowGlobalContext* MainWindowGlobalContext::m_MainWindowGlobalContext;

MainWindowGlobalContext::MainWindowGlobalContext(QObject *parent) :
    QObject(parent)
{
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QTimer *timerUiUpdate = new QTimer(this);
    timerUiUpdate->setInterval(1000);
    connect(timerUiUpdate, SIGNAL(timeout()), this, SLOT(uiUpdateLoop()));
    timerUiUpdate->start();
#ifdef __android__
    setNativeMethods();
#endif
}

void MainWindowGlobalContext::uiUpdateLoop()
{
    app->processEvents();
}
int MainWindowGlobalContext::appInit(QApplication *appPtr)
{
    app = appPtr;
    return 1;
}
int MainWindowGlobalContext::appExec()
{
    return app->exec();
}

int MainWindowGlobalContext::loadEngine(QUrl url)
{
   qDebug() << engine->rootObjects().at(0)->objectName() <<endl;
    rootObj = engine->rootObjects().at(0);
    QQuickWindow *w = qobject_cast<QQuickWindow*>(rootObj);
    w->close();
    engine->load(url);
    return 0;
}


int MainWindowGlobalContext::engineStart(QQmlApplicationEngine *m_engine)
{
    engine = m_engine;
    return 1;
}

QQmlApplicationEngine * MainWindowGlobalContext::getEngine()
{
    return engine ;
}

MainWindowGlobalContext* MainWindowGlobalContext::getInstance()
{
    if(!m_MainWindowGlobalContext)
    {
        m_MainWindowGlobalContext = new MainWindowGlobalContext();
    }

    return m_MainWindowGlobalContext;
}

int MainWindowGlobalContext::getHerelinkFlagStatus()
{
    return m_herelinkFlag;
}

int MainWindowGlobalContext::getSkydroidFlagStatus()
{
    return m_skydroidFlag;
}

int MainWindowGlobalContext::getAndroidFlagStatus(){
 return m_androidFlag;
}

QString MainWindowGlobalContext::getBuildType(){
    int type;
    QString buildType;
    if(type == 1)
        buildType = "Test Server";
    else if(type == 0)
        buildType = "Dev Server";
    else
        buildType = "Production";
    return buildType;
}
//------------------------------------------------------------------------------------------------------------
#ifdef __android__
void MainWindowGlobalContext::_pushVideoData(JNIEnv *envA, jobject thizA, jbyteArray array){
    if(VideoManager::getInstance()->videoReceiver() != nullptr)
        VideoManager::getInstance()->videoReceiver()->takeVideoPacket(envA, thizA, array);

}

void MainWindowGlobalContext::startSkydroidVideo()
{
    qDebug() << "---startSkydroidVideo----";
    QtAndroid::runOnAndroidThread([]{
        QAndroidJniObject myJavaObject("org/pdrl/aerogcs/AeroGCSActivity");
        myJavaObject.callMethod<void>("setAppReadyForVideo","()V");
    });
}

void MainWindowGlobalContext::closeSkyDroidVideo()
{
    QtAndroid::runOnAndroidThread([]{
        QAndroidJniObject myJavaObject("org/pdrl/aerogcs/AeroGCSActivity");
        myJavaObject.callMethod<void>("resetAppReadyForVideo","()V");
    });
}

#ifdef __SKYDROID__
static const char kJniClassName[] {"org/pdrl/aerogcs/VideoClient"};
#endif
static void feedVideoBuffer(JNIEnv *envA, jobject thizA, jbyteArray array)
{
    MainWindowGlobalContext::getInstance()->_pushVideoData(envA, thizA, array);
}

static void clear_jni_exception()
{
    QAndroidJniEnvironment jniEnv;
    if (jniEnv->ExceptionCheck()) {
        jniEnv->ExceptionDescribe();
        jniEnv->ExceptionClear();
    }
}

void MainWindowGlobalContext::
setNativeMethods()
{
#ifdef __SKYDROID__
    //  REGISTER THE C++ FUNCTION WITH JNI
    JNINativeMethod javaMethods[] {
         {"nativeFeedVideoBuffer", "([B)V", reinterpret_cast<void *>(feedVideoBuffer)}
    };

    clear_jni_exception();
    QAndroidJniEnvironment jniEnv;
    jclass objectClass = jniEnv->FindClass(kJniClassName);
    if(!objectClass) {
        clear_jni_exception();
        qWarning() << "Couldn't find class:" << kJniClassName;
        return;
    }

    jint val = jniEnv->RegisterNatives(objectClass, javaMethods, sizeof(javaMethods) / sizeof(javaMethods[0]));

    if (val < 0) {
        qWarning() << "Error registering methods: " << val;
    }
    else {
        qDebug() << "Native Functions Registered";
    }
    clear_jni_exception();
    #endif
}
#endif
