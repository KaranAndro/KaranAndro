QT += quick
QT += widgets sql positioning location
QT += qml quick
QT += gui
QT += core
QT += network
QT += xml
QT += svg
QT += texttospeech
QT += multimedia
QT += core-private
QT += multimedia
QT += opengl
QT += concurrent
QT += quickwidgets
QT += sql
QT += multimediawidgets
QT += websockets
QT += charts
QT += bluetooth
QT += multimediawidgets
QT += gui-private
QT += qml quick core gui printsupport
QT += core qml network quick positioning location-private
CONFIG += c++11
CONFIG += c++17
CONFIG += utf8_source
CONFIG += resources_big
QMAKE_CXXFLAGS += -fstack-protector-strong -fPIE
QMAKE_LFLAGS += -pie -Wl,-z,relro,-z,now


#PRECOMPILED_HEADER  = precompHeaders.h
#DEFINES += USING_PCH

#unix:!symbian {
#    DEFINES += __Linux__
#    LIBS += -L/usr/lib -lssl -lcrypto -lquazip -lz
#    INCLUDEPATH+=/usr/local/zlib/include \
#                 /include   \
#                 /include/quazip \
#                 $$PWD/CameraGimbleModule \
#                 $$PWD/notificationModule \
#                 $$PWD/PAParsers/libnpnt  \
#                 $$PWD/include \
#                 $$PWD/common \
#                 $$PWD/ardupilotmega \
#                 $$PWD/icarous \
#                 $$PWD/uAvionix
#}

#TARGET_COMPILE_SKYDROID = SKYDROID

TARGET_COMPILE_HERELINK = HERELINK
DEFINES += ENABLE_OEM_BUILD
QMAKE_OEM_NAME = "SCANDRON"
DEFINES += OEM_NAME=\"\\\"$${QMAKE_OEM_NAME}\\\"\"
DEFINES += OEMVALIDATION

unix:!symbian:!android {
    CONFIG += LinuxBuild
    QT += serialport
    PKGCONFIG += openssl
    QMAKE_CXXFLAGS_WARN_OFF -= -Wunused-parameter
    DEFINES += QT_DEPRECATED_WARNINGS
    DEFINES += __Linux__
    RC_FILE = AeroGCS.rc
    RC_ICONS +=  Assets\aerogcs_icon.ico

    MSVC_PATH  = /usr/lib

    QTPLUGIN += /plugins

    QMAKE_LFLAGS += -Wl,--rpath=\$$ORIGIN/lib

#    LIBS += -L$$MSVC_PATH/lib -lz -lpthread -lquazip1-qt5d -lcrypto -lssl -lrdkafka -lrdkafka++ -lsdl2
    LIBS += -L$$MSVC_PATH/lib -lz -lpthread -lquazip1-qt5d -lcrypto -lssl -lSDL2 \
            -L/usr/local/lib/ -lopencv_calib3d -lopencv_videostab -lopencv_core -lopencv_imgproc -lopencv_imgcodecs -lopencv_highgui

    INCLUDEPATH+=$$MSVC_PATH/include \
                 $$PWD/CameraGimbleModule \
                 $$PWD/notificationModule \
                 $$PWD/PAParsers/libnpnt  \
                 $$PWD/include \
                 $$PWD/common \
                 $$PWD/ardupilotmega \
                 $$PWD/icarous \
                 $$PWD/uAvionix \
                 /usr/include/libsvm

    HEADERS += \
            include/quazip/JlCompress.h \
            include/quazip/ioapi.h \
            include/quazip/minizip_crypt.h \
            include/quazip/quaadler32.h \
            include/quazip/quachecksum32.h \
            include/quazip/quacrc32.h \
            include/quazip/quagzipfile.h \
            include/quazip/quaziodevice.h \
            include/quazip/quazip.h \
            include/quazip/quazip_global.h \
            include/quazip/quazipdir.h \
            include/quazip/quazipfile.h \
            include/quazip/quazipfileinfo.h \
            include/quazip/quazipnewinfo.h \
            include/quazip/unzip.h \
            include/quazip/zip.h \

    RESOURCES += qml.qrc \
}


# using static plugin at demo
DEFINES += MyMapPlugin_Static
contains(DEFINES,MyMapPlugin_Static){
    INCLUDEPATH += $$PWD/MyMapPlugin
    include($$PWD/MyMapPlugin/MyMapPlugin.pri)

    LOCATION_PLUGIN_DESTDIR = $${OUT_PWD}/MyMapPlugin
    LOCATION_PLUGIN_NAME    = MyMapFactory
}

win32 {
    CONFIG += WindowsBuild
    QT += serialport
    PKGCONFIG += openssl
    QMAKE_CXXFLAGS_WARN_OFF -= -Wunused-parameter
    DEFINES += QT_DEPRECATED_WARNINGS
    DEFINES += __Win__
    RC_FILE = AeroGCS.rc
    RC_ICONS +=  Assets\aerogcs_icon.ico

    MSVC_PATH  = "C:/Qt/5.14.1/mingw73_64"

    QTPLUGIN += /plugins

    QMAKE_LFLAGS += -Wl,--rpath=\$$ORIGIN/lib

    LIBS += -L$$MSVC_PATH/lib -lz -lpthread
    LIBS += -L$$PWD/lib -lquazipd -lcrypto -lssl -lSDL2 -lexiv2
    LIBS += -LC:/Qt/Tools/mingw730_64/x86_64-w64-mingw32/lib  -lgdi32
    LIBS += -L$$PWD/opencv/x64/mingw/bin -lopencv_calib3d3417 -lopencv_videostab3417 -lopencv_core3417 -lopencv_imgproc3417 -lopencv_imgcodecs3417 -lopencv_highgui3417 -lopencv_videoio3417 -lopencv_video3417 -lopencv_tracking3417
    LIBS += -L$$PWD/lib -lquazipd -lcrypto -lssl -lSDL2
    LIBS += -lopengl32 -luser32 -lws2_32 -lwinmm

    include(VideoStreaming/VideoStreaming.pri)

    INCLUDEPATH+=$$MSVC_PATH/include \
                 $$PWD/CameraGimbleModule \
                 $$PWD/notificationModule \
                 $$PWD/PAParsers/libnpnt  \
                 $$PWD/include \
                 $$PWD/include/sdl \
                 $$PWD/common \
                 $$PWD/ardupilotmega \
                 $$PWD/icarous \
                 $$PWD/uAvionix \
                 $$PWD/opencv/include


    HEADERS += \
            include/quazip/JlCompress.h \
            include/quazip/ioapi.h \
            include/quazip/minizip_crypt.h \
            include/quazip/quaadler32.h \
            include/quazip/quachecksum32.h \
            include/quazip/quacrc32.h \
            include/quazip/quagzipfile.h \
            include/quazip/quaziodevice.h \
            include/quazip/quazip.h \
            include/quazip/quazip_global.h \
            include/quazip/quazipdir.h \
            include/quazip/quazipfile.h \
            include/quazip/quazipfileinfo.h \
            include/quazip/quazipnewinfo.h \
            include/quazip/unzip.h \
            include/quazip/zip.h \
            Joystick/JoystickSDL.h \


    SOURCES += \
        Joystick/JoystickSDL.cpp \
        include/openssl/applink.c \

    RESOURCES += qml.qrc \

INCLUDEPATH += \
    VideoStreaming
}

android {
    DEFINES += __android__
    DEFINES += GST_VIDEO_STREAMING
    QT += androidextras

    CONFIG += AndroidBuild MobileBuild

    equals(TARGET_COMPILE_SKYDROID, "SKYDROID") {
        message("Compiling for Skydroid")
        DEFINES += __SKYDROID__
        ANDROID_PACKAGE_SOURCE_DIR = $$PWD/android_skydroid
        include(android_skydroid/android.pri)
    } else {
        equals(TARGET_COMPILE_HERELINK , "HERELINK"){
            message("Compiling for Herelink")
            DEFINES += __HERELINK__
            ANDROID_PACKAGE_SOURCE_DIR = $$PWD/android_herelink
            include(android_herelink/android.pri)
        } else {
            message("Compiling for Mobile")
            ANDROID_PACKAGE_SOURCE_DIR = $$PWD/android_herelink
            include(android_herelink/android.pri)
        }
    }



INCLUDEPATH+=$$PWD/android_herelink/android_quazip/quazip \
             $$PWD/include
LIBS += -L$$MSVC_PATH/lib -lz

        contains(ANDROID_TARGET_ARCH, armeabi-v7a) {
        GST_ROOT = $$PWD/../gstreamer-1.0-android-universal-1.18.5/armv7
        LIBS += -L$$PWD/android_herelink/lib/android_openssl/arm -lcrypto -lssl
        } else:contains(ANDROID_TARGET_ARCH, arm64-v8a) {
        GST_ROOT = $$PWD/../gstreamer-1.0-android-universal-1.18.5/arm64
        LIBS += -L$$PWD/lib/android_openssl/arm64 -lcrypto -lssl
        } else:contains(ANDROID_TARGET_ARCH, x86_64) {
        GST_ROOT = $$PWD/../gstreamer-1.0-android-universal-1.18.5/x86_64
        LIBS += -L$$PWD/lib/android_openssl/x86_64 -lcrypto -lssl
        } else {
            message(Unknown ANDROID_TARGET_ARCH $$ANDROID_TARGET_ARCH)
            GST_ROOT = $$PWD/../gstreamer-1.0-android-universal-1.18.5/x86
            LIBS += -L$$PWD/lib/android_openssl/x86 -lcrypto -lssl
        }
        message(GST path $$GST_ROOT)
        INCLUDEPATH += \
            $$GSTROOT/include/gstreamer-1.0 \
            $$GSTROOT/lib/gstreamer-1.0/include \
            $$GSTROOT/include/glib-2.0 \
            $$GSTROOT/lib/glib-2.0/include \
            $$GSTROOT/include \
            $$MSVC_PATH/include \
             $$PWD/CameraGimbleModule \
             $$PWD/FlightLogs/NotificationModule \
#             $$PWD/PAParsers/libnpnt  \
             $$PWD/include \
             $$PWD/common \
             $$PWD/ardupilotmega \
             $$PWD/icarous \
             $$PWD/uAvionix \
             $$PWD/include/openssl \

        CONFIG(debug)
        {
            message(" ")
            message("********************************************************************")
            message("*********************** DEBUG MODE IS ON ***************************")
            message("************** Please dont share this build externally *************")
            message("********************************************************************")
            message(" ")
            CONFIG += declarative_debug
            CONFIG += qml_debug
            CONFIG += console
        }

        # Video Streaming

        include(VideoStreaming/VideoStreaming.pri)

        INCLUDEPATH += \
            $PWD \
            VideoStreaming

        HEADERS += \
        Joystick/joystickandroid.h \


        SOURCES += \
        Joystick/joystickandroid.cpp


          RESOURCES += android_qml.qrc\

}



SOURCES += \
#    DVTool/ImageIQA/brisque.cpp \
#    DVTool/ImageIQA/computescore.cpp \
#    DVTool/ImageIQA/imageAnalysisUtils.cpp \
#    DVTool/ImageIQA/libsvm/svm.cpp \
#    DVTool/ImageIQA/sample.cpp \
#    DVTool/ImageIQA/trainModel.cpp \
    DVTool/ImageProcessManager/imagerectangle.cpp \
    DVTool/ImageProcessManager/imagerectanglehelper.cpp \
    DVTool/ImageProcessManager/imagerectanglepath.cpp \
    DVTool/ImageProcessManager/imagevalidation.cpp \
    DVTool/camerafootprinthlpr.cpp \
    DVTool/ImageProcessManager/objtrackerhlpr.cpp \
    EncDecModule/fileencryptor.cpp \
    FlightLogs/Logs/GCSLogs.cpp \
    FlightLogs/NotificationModule/flightnotificationlist.cpp \
    FlightLogs/NotificationModule/flightnotifications.cpp \
    FlightLogs/NotificationModule/notificationdownload.cpp \
    FlightLogs/NotificationModule/notificationlistdata.cpp \
    FlightLogs/Analysis/flightlogsanalysis.cpp \
    FlightLogs/Download/flightlogsdownload.cpp \
    FlightLogs/Logs/flightlogs.cpp \
    GCSStyleControl/GlobalStyle/splashscreen.cpp \
    GCSStyleControl/GlobalStyle/styleglobalsconsts.cpp \
    GCSStyleControl/LocalStrings/localstrings.cpp \
    GeoConverters/CoordinateConverter.cpp \
    Joystick/joystick.cpp \
    Joystick/joystickconfigcontroller.cpp \
    Joystick/joystickmanager.cpp \
    KML/kmldocument.cpp \
    KML/kmlfilecontroller.cpp \
    LiveTracking/livetracker.cpp \
    LiveTracking/livetrackerhelper.cpp \
    LiveTracking/livetrackermarker.cpp \
    LogDownloader/logfiilesdownload.cpp \
    MissionManager/GeoFence/geofencedata.cpp \
    MissionManager/GeoFence/geofencepolygon.cpp \
    MissionManager/Mission/Location/gpsupdate.cpp \
    MissionManager/Mission/MissionMarker/mylistitem.cpp \
    MissionManager/Mission/MissionMarker/mylistmodel.cpp \
    MissionManager/Mission/MissionOpen/filemissionopen.cpp \
    MissionManager/Mission/MissionOpen/fileopenwrapper.cpp \
    MissionManager/Mission/MissionPath/pathcontroller.cpp \
    MissionManager/Mission/MissionSave/missionstatistics.cpp \
    MissionManager/Mission/MissionUpload/adaptermissionupload.cpp \
    MissionManager/Mission/MissionUpload/flightflyplanning.cpp \
    MissionManager/Mission/MissionUpload/handlemavlinkresponse.cpp \
    MissionManager/Mission/MissionUpload/mavlinkadapter.cpp \
    MissionManager/MissionHelper/missionhelper.cpp \
    MissionManager/Rally/mavrally.cpp \
    MissionManager/Rally/rallypointdata.cpp \
    MissionManager/Rally/rallypointmodule.cpp \
    MissionManager/VerticalMission/verticalplangeneration.cpp \
    NoFlyZone/noflyzonedatabase.cpp \
    ProjectModule/PlanModule/projectstructure.cpp \
    MissionManager/filehandler.cpp \
    ProjectModule/PlanModule/selectplanbackend.cpp \
    ProjectModule/PlanModule/selectplanmodel.cpp \
    RPAConf/Calibration/Compass/compasscal.cpp \
    RPAConf/Calibration/Compass/compasscalworkerthread.cpp \
    RPAConf/Calibration/Compass/compasssensorparameters.cpp \
    RPAConf/Safety/Parachute/parachutesetup.cpp \
    RPAConf/Calibration/Rc/rccalibrationcontroller.cpp \
    RPAConf/Calibration/sensorscomponent.cpp \
    RPAConf/Calibration/sensorscomponentcontroller.cpp \
    RPAConf/Safety/Arming/armingcheck.cpp \
    RPAConf/Safety/safetycontroller.cpp \
    RPAConf/Safety/Terrain/terrainsettings.cpp \
    RPAConf/Flightmodes/flightmodescontroller.cpp \
    UserManagmentModule/databaseoperations.cpp \
    UserManagmentModule/userhandler.cpp \
    UserManagmentModule/usermanagementhandler.cpp \
    TileServer/tileserverhelper.cpp \
    VehicleManager/CommLink/Bluetooth/bluetoothlink.cpp \
    VehicleManager/CommLink/commlinksettings.cpp \
    VehicleManager/CommLink/myserialport.cpp \
    VehicleManager/CommLink/readdatabase.cpp \
    VehicleManager/vehicletypemanager.cpp \
    VideoStreaming/GLVideoItemStub.cc \
    VideoStreaming/SubtitleWriter.cc \
    VideoStreaming/VideoManager.cc \
    VideoStreaming/VideoSettings.cc \
    Weather/weatherdb.cpp \
    Weather/weatherforcast.cpp \
    AudioModule/audiomodule.cpp \
    CameraGimbleModule/cameragimbalsettings.cpp \
    RPAConf/Safety/Terrain/filemanager.cpp \
    geoShapes/shapehandler.cpp \
    geoShapes/shapelib/dbfopen.cpp \
    geoShapes/shapelib/shpopen.cpp \
    geoShapes/shapelib/shptree.cpp \
    include/openssl/applink.c \
    Librtmp/amf.c \
    Librtmp/log.c \
    Librtmp/parseurl.c \
    Librtmp/rtmp.c \
    main.cpp \
    mainwindowglobalcontext.cpp \
    missionManager/Mission/MissionUpload/flightstatestics.cpp \
    RPAConf/Calibration/Flow/serialParameters.cpp \
    RPAConf/settingshandler.cpp \
    VideoStreaming/srtfile.cpp \
    RPAConf/Calibration/uas.cpp \
    RPAConf/uiupdater.cpp \
    CameraGimbleModule/cameragimblecontroller.cpp \
    CameraGimbleModule/camera.cpp \
    missionManager/ROI/regionofinterest.cpp \
    netconnectivity.cpp

# Additional import path used to resolve QML modules in Qt Creator's code model
QML_IMPORT_PATH =

# Additional import path used to resolve QML modules just for Qt Quick Designer
QML_DESIGNER_IMPORT_PATH =

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

HEADERS += \
    DVTool/ImageProcessManager/imagerectangle.h \
    DVTool/ImageProcessManager/imagerectanglehelper.h \
    DVTool/ImageProcessManager/imagerectanglepath.h \
    DVTool/ImageProcessManager/imagevalidation.h \
    DVTool/camerafootprinthlpr.h \
    DVTool/ImageProcessManager/objtrackerhlpr.h \
    DVTool/utm.h \
    EncDecModule/fileencryptor.h \
    FlightLogs/Logs/GCSLogs.h \
    FlightLogs/NotificationModule/flightnotificationlist.h \
    FlightLogs/NotificationModule/flightnotifications.h \
    FlightLogs/NotificationModule/notificationdownload.h \
    FlightLogs/NotificationModule/notificationlistdata.h \
    FlightLogs/Analysis/flightlogsanalysis.h \
    FlightLogs/Download/flightlogsdownload.h \
    FlightLogs/Logs/flightlogs.h \
    GCSStyleControl/GlobalStyle/splashscreen.h \
    GCSStyleControl/GlobalStyle/styleglobalsconsts.h \
    GCSStyleControl/LocalStrings/localstrings.h \
    GeoConverters/CoordinateConverter.h \
    Joystick/SDL_joystick.h \
    Joystick/joystick.h \
    Joystick/joystickconfigcontroller.h \
    Joystick/joystickmanager.h \
    KML/kmldocument.h \
    KML/kmlfilecontroller.h \
    LiveTracking/livetracker.h \
    LiveTracking/livetrackerhelper.h \
    LiveTracking/livetrackermarker.h \
    LogDownloader/logfiilesdownload.h \
    Mavlink/PlatformIncludes.h \
    Mavlink/checksum.h \
    Mavlink/mavlink_conversions.h \
    Mavlink/mavlink_get_info.h \
    Mavlink/mavlink_helpers.h \
    Mavlink/mavlink_sha256.h \
    Mavlink/mavlink_types.h \
    Mavlink/protocol.h \
    MissionManager/GeoFence/geofencedata.h \
    MissionManager/GeoFence/geofencepolygon.h \
    MissionManager/Mission/MissionMarker/mylistitem.h \
    MissionManager/Mission/MissionMarker/mylistmodel.h \
    MissionManager/Mission/MissionOpen/filemissionopen.h \
    MissionManager/Mission/MissionOpen/fileopenwrapper.h \
    MissionManager/Mission/MissionPath/pathcontroller.h \
    MissionManager/Mission/MissionSave/missionstatistics.h \
    MissionManager/Mission/MissionUpload/adaptermissionupload.h \
    MissionManager/Mission/MissionUpload/flightflyplanning.h \
    MissionManager/Mission/MissionUpload/handlemavlinkresponse.h \
    MissionManager/Mission/MissionUpload/mavlinkadapter.h \
    MissionManager/MissionHelper/missionhelper.h \
    MissionManager/Rally/mavrally.h \
    MissionManager/Rally/rallypointdata.h \
    MissionManager/Rally/rallypointmodule.h \
    MissionManager/VerticalMission/verticalplangeneration.h \
    MissionManager/Mission/Location/gpsupdate.h \
    NoFlyZone/noflyzonedatabase.h \
    ProjectModule/PlanModule/projectstructure.h \
    MissionManager/filehandler.h \
    ProjectModule/PlanModule/selectplanbackend.h \
    ProjectModule/PlanModule/selectplanmodel.h \
    RPAConf/Calibration/Compass/compasscal.h \
    RPAConf/Calibration/Compass/compasscalworkerthread.h \
    RPAConf/Calibration/Compass/compasssensorparameters.h \
    RPAConf/Safety/Parachute/parachutesetup.h \
    RPAConf/Calibration/Rc/rccalibrationcontroller.h \
    RPAConf/Calibration/sensorscomponent.h \
    RPAConf/Calibration/sensorscomponentcontroller.h \
    RPAConf/Safety/Arming/armingcheck.h \
    RPAConf/Safety/safetycontroller.h \
    RPAConf/Safety/Terrain/terrainsettings.h \
    RPAConf/Flightmodes/flightmodescontroller.h \
    UserManagmentModule/databaseoperations.h \
    UserManagmentModule/userhandler.h \
    UserManagmentModule/usermanagementhandler.h \
    TileServer/tileserverhelper.h \
    VehicleManager/CommLink/Bluetooth/bluetoothlink.h \
    VehicleManager/CommLink/commlinksettings.h \
    VehicleManager/CommLink/myserialport.h \
    VehicleManager/CommLink/readdatabase.h \
    VehicleManager/vehicletypemanager.h \
    VideoStreaming/GLVideoItemStub.h \
    VideoStreaming/SubtitleWriter.h \
    VideoStreaming/VideoManager.h \
    VideoStreaming/VideoSettings.h \
    VideoStreaming/gstreamer_android.h \
    Weather/weatherdb.h \
    Weather/weatherforcast.h \
    ardupilotmega/mavlink_msg_ack_for_command.h \
    ardupilotmega/mavlink_msg_command_transfer.h \
    ardupilotmega/mavlink_msg_data_transfer.h \
    ardupilotmega/mavlink_msg_efi_status.h \
    AudioModule/audiomodule.h \
    CameraGimbleModule/cameragimbalsettings.h \
    geoShapes/shapehandler.h \
    geoShapes/shapelib/nsdef.h \
    geoShapes/shapelib/shapefil.h \
    geoShapes/shapelib/support.h \
    include/openssl/__DECC_INCLUDE_EPILOGUE.H \
    include/openssl/__DECC_INCLUDE_PROLOGUE.H \
    include/openssl/aes.h \
    include/openssl/asn1.h \
    include/openssl/asn1_mac.h \
    include/openssl/asn1err.h \
    include/openssl/asn1t.h \
    include/openssl/async.h \
    include/openssl/asyncerr.h \
    include/openssl/bio.h \
    include/openssl/bioerr.h \
    include/openssl/blowfish.h \
    include/openssl/bn.h \
    include/openssl/bnerr.h \
    include/openssl/buffer.h \
    include/openssl/buffererr.h \
    include/openssl/camellia.h \
    include/openssl/cast.h \
    include/openssl/cmac.h \
    include/openssl/cms.h \
    include/openssl/cmserr.h \
    include/openssl/comp.h \
    include/openssl/comperr.h \
    include/openssl/conf.h \
    include/openssl/conf_api.h \
    include/openssl/conferr.h \
    include/openssl/crypto.h \
    include/openssl/cryptoerr.h \
    include/openssl/ct.h \
    include/openssl/cterr.h \
    include/openssl/des.h \
    include/openssl/dh.h \
    include/openssl/dherr.h \
    include/openssl/dsa.h \
    include/openssl/dsaerr.h \
    include/openssl/dtls1.h \
    include/openssl/e_os2.h \
    include/openssl/ebcdic.h \
    include/openssl/ec.h \
    include/openssl/ecdh.h \
    include/openssl/ecdsa.h \
    include/openssl/ecerr.h \
    include/openssl/engine.h \
    include/openssl/engineerr.h \
    include/openssl/err.h \
    include/openssl/evp.h \
    include/openssl/evperr.h \
    include/openssl/hmac.h \
    include/openssl/idea.h \
    include/openssl/kdf.h \
    include/openssl/kdferr.h \
    include/openssl/lhash.h \
    include/openssl/md2.h \
    include/openssl/md4.h \
    include/openssl/md5.h \
    include/openssl/mdc2.h \
    include/openssl/modes.h \
    include/openssl/obj_mac.h \
    include/openssl/objects.h \
    include/openssl/objectserr.h \
    include/openssl/ocsp.h \
    include/openssl/ocsperr.h \
    include/openssl/opensslconf.h \
    include/openssl/opensslconf.h.in \
    include/openssl/opensslv.h \
    include/openssl/ossl_typ.h \
    include/openssl/pem.h \
    include/openssl/pem2.h \
    include/openssl/pemerr.h \
    include/openssl/pkcs12.h \
    include/openssl/pkcs12err.h \
    include/openssl/pkcs7.h \
    include/openssl/pkcs7err.h \
    include/openssl/rand.h \
    include/openssl/rand_drbg.h \
    include/openssl/randerr.h \
    include/openssl/rc2.h \
    include/openssl/rc4.h \
    include/openssl/rc5.h \
    include/openssl/ripemd.h \
    include/openssl/rsa.h \
    include/openssl/rsaerr.h \
    include/openssl/safestack.h \
    include/openssl/seed.h \
    include/openssl/sha.h \
    include/openssl/srp.h \
    include/openssl/srtp.h \
    include/openssl/ssl.h \
    include/openssl/ssl2.h \
    include/openssl/ssl3.h \
    include/openssl/sslerr.h \
    include/openssl/stack.h \
    include/openssl/store.h \
    include/openssl/storeerr.h \
    include/openssl/symhacks.h \
    include/openssl/tls1.h \
    include/openssl/ts.h \
    include/openssl/tserr.h \
    include/openssl/txt_db.h \
    include/openssl/ui.h \
    include/openssl/uierr.h \
    include/openssl/whrlpool.h \
    include/openssl/x509.h \
    include/openssl/x509_vfy.h \
    include/openssl/x509err.h \
    include/openssl/x509v3.h \
    include/openssl/x509v3err.h \
    common/common.h \
    common/mavlink.h \
    common/mavlink_msg_set_video_stream_settings.h \
    common/mavlink_msg_actuator_control_target.h \
    common/mavlink_msg_actuator_output_status.h \
    common/mavlink_msg_adsb_vehicle.h \
    common/mavlink_msg_altitude.h \
    common/mavlink_msg_att_pos_mocap.h \
    common/mavlink_msg_attitude.h \
    common/mavlink_msg_attitude_quaternion.h \
    common/mavlink_msg_attitude_quaternion_cov.h \
    common/mavlink_msg_attitude_target.h \
    common/mavlink_msg_auth_key.h \
    common/mavlink_msg_autopilot_version.h \
    common/mavlink_msg_battery_status.h \
    common/mavlink_msg_button_change.h \
    common/mavlink_msg_camera_capture_status.h \
    common/mavlink_msg_camera_image_captured.h \
    common/mavlink_msg_camera_information.h \
    common/mavlink_msg_camera_settings.h \
    common/mavlink_msg_camera_trigger.h \
    common/mavlink_msg_change_operator_control.h \
    common/mavlink_msg_change_operator_control_ack.h \
    common/mavlink_msg_collision.h \
    common/mavlink_msg_command_ack.h \
    common/mavlink_msg_command_int.h \
    common/mavlink_msg_command_long.h \
    common/mavlink_msg_control_system_state.h \
    common/mavlink_msg_data_stream.h \
    common/mavlink_msg_data_transmission_handshake.h \
    common/mavlink_msg_debug.h \
    common/mavlink_msg_debug_float_array.h \
    common/mavlink_msg_debug_vect.h \
    common/mavlink_msg_distance_sensor.h \
    common/mavlink_msg_encapsulated_data.h \
    common/mavlink_msg_estimator_status.h \
    common/mavlink_msg_extended_sys_state.h \
    common/mavlink_msg_fence_status.h \
    common/mavlink_msg_file_transfer_protocol.h \
    common/mavlink_msg_flight_information.h \
    common/mavlink_msg_follow_target.h \
    common/mavlink_msg_global_position_int.h \
    common/mavlink_msg_global_position_int_cov.h \
    common/mavlink_msg_global_vision_position_estimate.h \
    common/mavlink_msg_gps2_raw.h \
    common/mavlink_msg_gps2_rtk.h \
    common/mavlink_msg_gps_global_origin.h \
    common/mavlink_msg_gps_inject_data.h \
    common/mavlink_msg_gps_input.h \
    common/mavlink_msg_gps_raw_int.h \
    common/mavlink_msg_gps_rtcm_data.h \
    common/mavlink_msg_gps_rtk.h \
    common/mavlink_msg_gps_status.h \
    common/mavlink_msg_heartbeat.h \
    common/mavlink_msg_high_latency.h \
    common/mavlink_msg_highres_imu.h \
    common/mavlink_msg_hil_actuator_controls.h \
    common/mavlink_msg_hil_controls.h \
    common/mavlink_msg_hil_gps.h \
    common/mavlink_msg_hil_optical_flow.h \
    common/mavlink_msg_hil_rc_inputs_raw.h \
    common/mavlink_msg_hil_sensor.h \
    common/mavlink_msg_hil_state.h \
    common/mavlink_msg_hil_state_quaternion.h \
    common/mavlink_msg_home_position.h \
    common/mavlink_msg_isbd_link_status.h \
    common/mavlink_msg_landing_target.h \
    common/mavlink_msg_local_position_ned.h \
    common/mavlink_msg_local_position_ned_cov.h \
    common/mavlink_msg_local_position_ned_system_global_offset.h \
    common/mavlink_msg_log_data.h \
    common/mavlink_msg_log_entry.h \
    common/mavlink_msg_log_erase.h \
    common/mavlink_msg_log_request_data.h \
    common/mavlink_msg_log_request_end.h \
    common/mavlink_msg_log_request_list.h \
    common/mavlink_msg_logging_ack.h \
    common/mavlink_msg_logging_data.h \
    common/mavlink_msg_logging_data_acked.h \
    common/mavlink_msg_manual_control.h \
    common/mavlink_msg_manual_setpoint.h \
    common/mavlink_msg_memory_vect.h \
    common/mavlink_msg_message_interval.h \
    common/mavlink_msg_mission_ack.h \
    common/mavlink_msg_mission_clear_all.h \
    common/mavlink_msg_mission_count.h \
    common/mavlink_msg_mission_current.h \
    common/mavlink_msg_mission_item.h \
    common/mavlink_msg_mission_item_int.h \
    common/mavlink_msg_mission_item_reached.h \
    common/mavlink_msg_mission_request.h \
    common/mavlink_msg_mission_request_int.h \
    common/mavlink_msg_mission_request_list.h \
    common/mavlink_msg_mission_request_partial_list.h \
    common/mavlink_msg_mission_set_current.h \
    common/mavlink_msg_mission_write_partial_list.h \
    common/mavlink_msg_mount_orientation.h \
    common/mavlink_msg_named_value_float.h \
    common/mavlink_msg_named_value_int.h \
    common/mavlink_msg_nav_controller_output.h \
    common/mavlink_msg_obstacle_distance.h \
    common/mavlink_msg_odometry.h \
    common/mavlink_msg_optical_flow.h \
    common/mavlink_msg_optical_flow_rad.h \
    common/mavlink_msg_param_map_rc.h \
    common/mavlink_msg_param_request_list.h \
    common/mavlink_msg_param_request_read.h \
    common/mavlink_msg_param_set.h \
    common/mavlink_msg_param_value.h \
    common/mavlink_msg_ping.h \
    common/mavlink_msg_play_tune.h \
    common/mavlink_msg_position_target_global_int.h \
    common/mavlink_msg_position_target_local_ned.h \
    common/mavlink_msg_power_status.h \
    common/mavlink_msg_no_fly_zone_circle.h\
    common/mavlink_msg_no_fly_zone_polygon.h\
    Librtmp/amf.h \
    Librtmp/bytes.h \
    Librtmp/dhgroups.h \
    Librtmp/log.h \
    Librtmp/rtmp.h \
    Librtmp/rtmp_sys.h \
    common/mavlink_msg_radio_status.h \
    common/mavlink_msg_raw_imu.h \
    common/mavlink_msg_raw_pressure.h \
    common/mavlink_msg_rc_channels.h \
    common/mavlink_msg_rc_channels_override.h \
    common/mavlink_msg_rc_channels_raw.h \
    common/mavlink_msg_rc_channels_scaled.h \
    common/mavlink_msg_request_data_stream.h \
    common/mavlink_msg_resource_request.h \
    common/mavlink_msg_safety_allowed_area.h \
    common/mavlink_msg_safety_set_allowed_area.h \
    common/mavlink_msg_scaled_imu.h \
    common/mavlink_msg_scaled_imu2.h \
    common/mavlink_msg_scaled_imu3.h \
    common/mavlink_msg_scaled_pressure.h \
    common/mavlink_msg_scaled_pressure2.h \
    common/mavlink_msg_scaled_pressure3.h \
    common/mavlink_msg_serial_control.h \
    common/mavlink_msg_servo_output_raw.h \
    common/mavlink_msg_set_actuator_control_target.h \
    common/mavlink_msg_set_attitude_target.h \
    common/mavlink_msg_set_gps_global_origin.h \
    common/mavlink_msg_set_home_position.h \
    common/mavlink_msg_set_mode.h \
    common/mavlink_msg_set_position_target_global_int.h \
    common/mavlink_msg_set_position_target_local_ned.h \
    common/mavlink_msg_set_video_stream_settings.h \
    common/mavlink_msg_setup_signing.h \
    common/mavlink_msg_sim_state.h \
    common/mavlink_msg_statustext.h \
    common/mavlink_msg_statustext_long.h \
    common/mavlink_msg_storage_information.h \
    common/mavlink_msg_sys_status.h \
    common/mavlink_msg_system_time.h \
    common/mavlink_msg_terrain_check.h \
    common/mavlink_msg_terrain_data.h \
    common/mavlink_msg_terrain_report.h \
    common/mavlink_msg_terrain_request.h \
    RPAConf/settingshandler.h \
    common/mavlink_msg_timesync.h \
    common/mavlink_msg_uavcan_node_info.h \
    common/mavlink_msg_uavcan_node_status.h \
    common/mavlink_msg_v2_extension.h \
    common/mavlink_msg_vfr_hud.h \
    common/mavlink_msg_vibration.h \
    common/mavlink_msg_vicon_position_estimate.h \
    common/mavlink_msg_video_stream_information.h \
    missionManager/Mission/MissionUpload/flightstatestics.h \
    common/mavlink_msg_vision_position_estimate.h \
    common/mavlink_msg_vision_speed_estimate.h \
    common/mavlink_msg_wheel_distance.h \
    common/mavlink_msg_wifi_config_ap.h \
    common/mavlink_msg_wind_cov.h \
    common/testsuite.h \
    common/version.h \
    RPAConf/Safety/Terrain/filemanager.h \
    include/openssl/__DECC_INCLUDE_EPILOGUE.H \
    include/openssl/__DECC_INCLUDE_PROLOGUE.H \
    include/openssl/aes.h \
    include/openssl/asn1.h \
    include/openssl/asn1_mac.h \
    include/openssl/asn1err.h \
    include/openssl/asn1t.h \
    include/openssl/async.h \
    include/openssl/asyncerr.h \
    include/openssl/bio.h \
    include/openssl/bioerr.h \
    include/openssl/blowfish.h \
    include/openssl/bn.h \
    include/openssl/bnerr.h \
    include/openssl/buffer.h \
    include/openssl/buffererr.h \
    include/openssl/camellia.h \
    include/openssl/cast.h \
    include/openssl/cmac.h \
    include/openssl/cms.h \
    include/openssl/cmserr.h \
    include/openssl/comp.h \
    include/openssl/comperr.h \
    include/openssl/conf.h \
    include/openssl/conf_api.h \
    include/openssl/conferr.h \
    include/openssl/crypto.h \
    include/openssl/cryptoerr.h \
    include/openssl/ct.h \
    include/openssl/cterr.h \
    include/openssl/des.h \
    include/openssl/dh.h \
    include/openssl/dherr.h \
    include/openssl/dsa.h \
    include/openssl/dsaerr.h \
    include/openssl/dtls1.h \
    include/openssl/e_os2.h \
    include/openssl/ebcdic.h \
    include/openssl/ec.h \
    include/openssl/ecdh.h \
    include/openssl/ecdsa.h \
    include/openssl/ecerr.h \
    include/openssl/engine.h \
    include/openssl/engineerr.h \
    include/openssl/err.h \
    include/openssl/evp.h \
    include/openssl/evperr.h \
    include/openssl/hmac.h \
    include/openssl/idea.h \
    include/openssl/kdf.h \
    include/openssl/kdferr.h \
    include/openssl/lhash.h \
    include/openssl/md2.h \
    include/openssl/md4.h \
    include/openssl/md5.h \
    include/openssl/mdc2.h \
    include/openssl/modes.h \
    include/openssl/obj_mac.h \
    include/openssl/objects.h \
    include/openssl/objectserr.h \
    include/openssl/ocsp.h \
    include/openssl/ocsperr.h \
    include/openssl/opensslconf.h \
    include/openssl/opensslv.h \
    include/openssl/ossl_typ.h \
    include/openssl/pem.h \
    include/openssl/pem2.h \
    include/openssl/pemerr.h \
    include/openssl/pkcs12.h \
    include/openssl/pkcs12err.h \
    include/openssl/pkcs7.h \
    include/openssl/pkcs7err.h \
    include/openssl/rand.h \
    include/openssl/rand_drbg.h \
    include/openssl/randerr.h \
    include/openssl/rc2.h \
    include/openssl/rc4.h \
    include/openssl/rc5.h \
    include/openssl/ripemd.h \
    include/openssl/rsa.h \
    include/openssl/rsaerr.h \
    include/openssl/safestack.h \
    include/openssl/seed.h \
    include/openssl/sha.h \
    include/openssl/srp.h \
    include/openssl/srtp.h \
    include/openssl/ssl.h \
    include/openssl/ssl2.h \
    include/openssl/ssl3.h \
    include/openssl/sslerr.h \
    include/openssl/stack.h \
    include/openssl/store.h \
    include/openssl/storeerr.h \
    include/openssl/symhacks.h \
    include/openssl/tls1.h \
    include/openssl/ts.h \
    include/openssl/tserr.h \
    include/openssl/txt_db.h \
    include/openssl/ui.h \
    include/openssl/uierr.h \
    include/openssl/whrlpool.h \
    include/openssl/x509.h \
    include/openssl/x509_vfy.h \
    include/openssl/x509err.h \
    include/openssl/x509v3.h \
    include/openssl/x509v3err.h \
    mainwindowglobalcontext.h \
    missionManager/ROI/regionofinterest.h \
    netconnectivity.h \
    offspec/mavlink.h \
    offspec/mavlink_msg_video_stream_information.h \
    offspec/offspec.h \
    offspec/testsuite.h \
    offspec/version.h \
    RPAConf/Calibration/Flow/serialParameters.h \
    ardupilotmega/ardupilotmega.h \
    ardupilotmega/mavlink.h \
    ardupilotmega/mavlink_msg_adap_tuning.h \
    ardupilotmega/mavlink_msg_ahrs.h \
    ardupilotmega/mavlink_msg_ahrs2.h \
    ardupilotmega/mavlink_msg_ahrs3.h \
    ardupilotmega/mavlink_msg_airspeed_autocal.h \
    ardupilotmega/mavlink_msg_aoa_ssa.h \
    ardupilotmega/mavlink_msg_ap_adc.h \
    ardupilotmega/mavlink_msg_autopilot_version_request.h \
    ardupilotmega/mavlink_msg_battery2.h \
    ardupilotmega/mavlink_msg_camera_feedback.h \
    ardupilotmega/mavlink_msg_camera_status.h \
    ardupilotmega/mavlink_msg_compassmot_status.h \
    ardupilotmega/mavlink_msg_data16.h \
    ardupilotmega/mavlink_msg_data32.h \
    ardupilotmega/mavlink_msg_data64.h \
    ardupilotmega/mavlink_msg_data96.h \
    ardupilotmega/mavlink_msg_deepstall.h \
    ardupilotmega/mavlink_msg_device_op_read.h \
    ardupilotmega/mavlink_msg_device_op_read_reply.h \
    ardupilotmega/mavlink_msg_device_op_write.h \
    ardupilotmega/mavlink_msg_device_op_write_reply.h \
    ardupilotmega/mavlink_msg_digicam_configure.h \
    ardupilotmega/mavlink_msg_digicam_control.h \
    ardupilotmega/mavlink_msg_ekf_status_report.h \
    ardupilotmega/mavlink_msg_esc_telemetry_1_to_4.h \
    ardupilotmega/mavlink_msg_esc_telemetry_5_to_8.h \
    ardupilotmega/mavlink_msg_esc_telemetry_9_to_12.h \
    ardupilotmega/mavlink_msg_fence_fetch_point.h \
    ardupilotmega/mavlink_msg_fence_point.h \
    ardupilotmega/mavlink_msg_gimbal_control.h \
    ardupilotmega/mavlink_msg_gimbal_report.h \
    ardupilotmega/mavlink_msg_gimbal_torque_cmd_report.h \
    ardupilotmega/mavlink_msg_gopro_get_request.h \
    ardupilotmega/mavlink_msg_gopro_get_response.h \
    ardupilotmega/mavlink_msg_gopro_heartbeat.h \
    ardupilotmega/mavlink_msg_gopro_set_request.h \
    ardupilotmega/mavlink_msg_gopro_set_response.h \
    ardupilotmega/mavlink_msg_hwstatus.h \
    ardupilotmega/mavlink_msg_led_control.h \
    ardupilotmega/mavlink_msg_limits_status.h \
    ardupilotmega/mavlink_msg_mag_cal_progress.h \
    ardupilotmega/mavlink_msg_mag_cal_report.h \
    ardupilotmega/mavlink_msg_meminfo.h \
    ardupilotmega/mavlink_msg_mount_configure.h \
    ardupilotmega/mavlink_msg_mount_control.h \
    ardupilotmega/mavlink_msg_mount_status.h \
    ardupilotmega/mavlink_msg_pid_tuning.h \
    ardupilotmega/mavlink_msg_radio.h \
    ardupilotmega/mavlink_msg_rally_fetch_point.h \
    ardupilotmega/mavlink_msg_rally_point.h \
    ardupilotmega/mavlink_msg_rangefinder.h \
    ardupilotmega/mavlink_msg_remote_log_block_status.h \
    ardupilotmega/mavlink_msg_remote_log_data_block.h \
    ardupilotmega/mavlink_msg_rpm.h \
    ardupilotmega/mavlink_msg_sensor_offsets.h \
    ardupilotmega/mavlink_msg_set_mag_offsets.h \
    ardupilotmega/mavlink_msg_simstate.h \
    ardupilotmega/mavlink_msg_vision_position_delta.h \
    ardupilotmega/mavlink_msg_wind.h \
    ardupilotmega/testsuite.h \
    ardupilotmega/version.h \
    ardupilotmega/ardupilotmega.h \
    ardupilotmega/mavlink.h \
    ardupilotmega/mavlink_msg_adap_tuning.h \
    ardupilotmega/mavlink_msg_ahrs.h \
    ardupilotmega/mavlink_msg_ahrs2.h \
    ardupilotmega/mavlink_msg_ahrs3.h \
    ardupilotmega/mavlink_msg_airspeed_autocal.h \
    ardupilotmega/mavlink_msg_aoa_ssa.h \
    ardupilotmega/mavlink_msg_ap_adc.h \
    ardupilotmega/mavlink_msg_autopilot_version_request.h \
    ardupilotmega/mavlink_msg_battery2.h \
    ardupilotmega/mavlink_msg_camera_feedback.h \
    ardupilotmega/mavlink_msg_camera_status.h \
    ardupilotmega/mavlink_msg_compassmot_status.h \
    ardupilotmega/mavlink_msg_data16.h \
    ardupilotmega/mavlink_msg_data32.h \
    ardupilotmega/mavlink_msg_data64.h \
    ardupilotmega/mavlink_msg_data96.h \
    ardupilotmega/mavlink_msg_deepstall.h \
    ardupilotmega/mavlink_msg_device_op_read.h \
    ardupilotmega/mavlink_msg_device_op_read_reply.h \
    ardupilotmega/mavlink_msg_device_op_write.h \
    ardupilotmega/mavlink_msg_device_op_write_reply.h \
    ardupilotmega/mavlink_msg_digicam_configure.h \
    ardupilotmega/mavlink_msg_digicam_control.h \
    ardupilotmega/mavlink_msg_ekf_status_report.h \
    ardupilotmega/mavlink_msg_esc_telemetry_1_to_4.h \
    ardupilotmega/mavlink_msg_esc_telemetry_5_to_8.h \
    ardupilotmega/mavlink_msg_esc_telemetry_9_to_12.h \
    ardupilotmega/mavlink_msg_fence_fetch_point.h \
    ardupilotmega/mavlink_msg_fence_point.h \
    ardupilotmega/mavlink_msg_gimbal_control.h \
    ardupilotmega/mavlink_msg_gimbal_report.h \
    ardupilotmega/mavlink_msg_gimbal_torque_cmd_report.h \
    ardupilotmega/mavlink_msg_gopro_get_request.h \
    ardupilotmega/mavlink_msg_gopro_get_response.h \
    ardupilotmega/mavlink_msg_gopro_heartbeat.h \
    ardupilotmega/mavlink_msg_gopro_set_request.h \
    ardupilotmega/mavlink_msg_gopro_set_response.h \
    ardupilotmega/mavlink_msg_hwstatus.h \
    ardupilotmega/mavlink_msg_key_transfer.h \
    ardupilotmega/mavlink_msg_led_control.h \
    ardupilotmega/mavlink_msg_limits_status.h \
    ardupilotmega/mavlink_msg_mag_cal_progress.h \
    ardupilotmega/mavlink_msg_mag_cal_report.h \
    ardupilotmega/mavlink_msg_meminfo.h \
    ardupilotmega/mavlink_msg_mount_configure.h \
    ardupilotmega/mavlink_msg_mount_control.h \
    ardupilotmega/mavlink_msg_mount_status.h \
    ardupilotmega/mavlink_msg_pid_tuning.h \
    ardupilotmega/mavlink_msg_radio.h \
    ardupilotmega/mavlink_msg_rally_fetch_point.h \
    ardupilotmega/mavlink_msg_rally_point.h \
    ardupilotmega/mavlink_msg_rangefinder.h \
    ardupilotmega/mavlink_msg_remote_log_block_status.h \
    ardupilotmega/mavlink_msg_remote_log_data_block.h \
    ardupilotmega/mavlink_msg_rpm.h \
    ardupilotmega/mavlink_msg_sensor_offsets.h \
    ardupilotmega/mavlink_msg_set_mag_offsets.h \
    ardupilotmega/mavlink_msg_simstate.h \
    ardupilotmega/mavlink_msg_vision_position_delta.h \
    ardupilotmega/mavlink_msg_wind.h \
    ardupilotmega/testsuite.h \
    ardupilotmega/version.h \
    icarous/icarous.h \
    icarous/mavlink.h \
    icarous/mavlink_msg_icarous_heartbeat.h \
    icarous/mavlink_msg_icarous_kinematic_bands.h \
    icarous/testsuite.h \
    icarous/version.h \
    VideoStreaming/srtfile.h \
    uAvionix/mavlink.h \
    uAvionix/mavlink_msg_uavionix_adsb_out_cfg.h \
    uAvionix/mavlink_msg_uavionix_adsb_out_dynamic.h \
    uAvionix/mavlink_msg_uavionix_adsb_transceiver_health_report.h \
    uAvionix/testsuite.h \
    uAvionix/uAvionix.h \
    uAvionix/version.h \
    RPAConf/Calibration/uas.h \
    RPAConf/uiupdater.h \
    CameraGimbleModule/cameragimblecontroller.h \
    CameraGimbleModule/camera.h

DISTFILES += \
    PAParsers/libnpnt/dgca_pubkey.der \
    PAParsers/libnpnt/dgca_pubkey.pem \
    PAParsers/libnpnt/permissionArtifact.xml \
    ProjectModule/PlanModule/PlanDetails.qml
