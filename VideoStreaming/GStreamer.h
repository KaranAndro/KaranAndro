#pragma once

#include <QObject>
#include <QQuickItem>

#include "VideoReceiver.h"
#include "VideoSettings.h"
#include <QLoggingCategory>

Q_DECLARE_LOGGING_CATEGORY(GStreamerLog)
Q_DECLARE_LOGGING_CATEGORY(GStreamerAPILog)

class GStreamer {
public:
    static QString getAndroidFolderPath();
    static void blacklist(VideoSettings::VideoDecoderOptions option);
    static void initialize(int argc, char* argv[],QString logpath, char* debuglevel);
    static void* createVideoSink(QObject* parent, QQuickItem* widget);
    static void releaseVideoSink(void* sink);
    static VideoReceiver* createVideoReceiver(QObject* parent);
};
