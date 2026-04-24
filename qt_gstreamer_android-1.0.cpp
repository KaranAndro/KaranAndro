#include <QtAndroid>
#include <QAndroidJniEnvironment>
#include <gst/gst.h>
#include "gstreamer_android.h"
#include <gst/gstplugin.h>

#include "VideoStreaming.h"
#include "VideoItem.h"
#include "VideoSurface.h"

//extern "C"
#ifdef __cplusplus
 extern "C" {
 #endif
gboolean
gst_qt_android_init (GError ** error,char* logpath, char* debuglevel)
{

    //-- Generic initialization
    if (logpath) {
        QString gstDebugFile = QString("%1/%2").arg(logpath).arg("gstreamer-log.txt");
        qDebug() << "GStreamer debug output:" << gstDebugFile;
        if (debuglevel) {
            qputenv("GST_DEBUG", debuglevel);
        }
        qputenv("GST_DEBUG_NO_COLOR", "1");
        qputenv("GST_DEBUG_FILE", gstDebugFile.toUtf8());
        qputenv("GST_DEBUG_DUMP_DOT_DIR", logpath);
    }

  QAndroidJniEnvironment jniEnv;
  JNIEnv *env = jniEnv;
  QAndroidJniObject QJObj = QtAndroid::androidActivity();
  jobject context = QJObj.object<jobject> ();

  //-- Generic initialization
  QString currentDir = QCoreApplication::applicationDirPath()+"/../gstreamer-1.0-android-armv7-1.18.1/lib/gstreamer-1.0";
  qputenv("GST_PLUGIN_PATH", currentDir.toUtf8());

  gst_android_init (jniEnv, NULL, context);

  if (env->ExceptionCheck()) {
    jclass throwable_class = env->FindClass("java/lang/Throwable");
    jmethodID throwable_to_string_id = env->GetMethodID(throwable_class, "toString", "()Ljava/lang/String;");
    jstring msg_obj = (jstring) env->CallObjectMethod (context, throwable_to_string_id);
    const char* msg_str = env->GetStringUTFChars (msg_obj, 0);

    g_set_error (error, GST_LIBRARY_ERROR, GST_LIBRARY_ERROR_INIT, "%s", msg_str);

    env->ReleaseStringUTFChars (msg_obj, msg_str);
    env->DeleteLocalRef (throwable_class);
    env->DeleteLocalRef (msg_obj);

    return FALSE;
  }

  return TRUE;
}
#ifdef __cplusplus
}
#endif
