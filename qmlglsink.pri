LinuxBuild {
    DEFINES += HAVE_QT_X11 HAVE_QT_EGLFS HAVE_QT_WAYLAND
} else:MacBuild {
    DEFINES += HAVE_QT_MAC
} else:iOSBuild {
    DEFINES += HAVE_QT_IOS
} else:WindowsBuild {
    DEFINES += HAVE_QT_WIN32 HAVE_QT_QPA_HEADER
#    LIBS += opengl32.lib user32.lib
} else:AndroidBuild {
    DEFINES += HAVE_QT_ANDROID
}



INCLUDEPATH += \
    $$PWD/lib/qmlglsink/gst-plugins-bad-1.18.5/gst-libs \
#    $$GST_ROOT/include/ \
#    $$GST_ROOT/include/librtmp \

#HEADERS += \
#    $$GST_ROOT/include/librtmp/amf.h \
#    $$GST_ROOT/include/librtmp/http.h \
#    $$GST_ROOT/include/librtmp/log.h \
#    $$GST_ROOT/include/librtmp/rtmp.h \


SOURCES += \
    $$PWD/lib/qmlglsink/gst-plugins-bad-1.18.5/ext/rtmp/gstrtmp.c \
    $$PWD/lib/qmlglsink/gst-plugins-bad-1.18.5/ext/rtmp/gstrtmpsink.c \
    $$PWD/lib/qmlglsink/gst-plugins-bad-1.18.5/ext/rtmp/gstrtmpsrc.c \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstplugin.cc \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqtglutility.cc \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqsgtexture.cc \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqtoverlay.cc \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqtsink.cc \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqtsrc.cc \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/qtglrenderer.cc \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/qtwindow.cc \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/qtitem.cc \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/gst/flv/gstflvdemux.c \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/gst/flv/gstflvmux.c \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/gst/flv/gstindex.c \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/gst/flv/gstmemindex.c

HEADERS += \
    $$PWD/lib/qmlglsink/gst-plugins-bad-1.18.5/ext/rtmp/gstrtmpsink.h \
    $$PWD/lib/qmlglsink/gst-plugins-bad-1.18.5/ext/rtmp/gstrtmpsrc.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqsgtexture.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqtgl.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqtglutility.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqtoverlay.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqtsink.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/gstqtsrc.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/qtglrenderer.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/qtwindow.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/ext/qt/qtitem.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/gst/flv/amfdefs.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/gst/flv/gstflvdemux.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/gst/flv/gstflvmux.h \
    $$PWD/lib/qmlglsink/gst-plugins-good-1.18.5/gst/flv/gstindex.h
