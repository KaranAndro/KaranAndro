message("Adding Serial Java Classes and Configuring Android")
QT += androidextras
#ANDROID_PACKAGE_SOURCE_DIR = $$PWD/android

ANDROID_EXTRA_LIBS += \
$$PWD/android_openssl/latest/arm/libcrypto_1_1.so \
$$PWD/android_openssl/latest/arm/libssl_1_1.so

include($$PWD/qtandroidserialport/src/qtandroidserialport.pri)
#include(android_openssl/openssl.pri)
include(android_quazip/quazip.pri)

OTHER_FILES += \
    $$PWD/AndroidManifest.xml \
    $$PWD/res/xml/device_filter.xml \
    $$PWD/src/com/hoho/android/usbserial/driver/CdcAcmSerialDriver.java \
    $$PWD/src/com/hoho/android/usbserial/driver/CommonUsbSerialDriver.java \
    $$PWD/src/com/hoho/android/usbserial/driver/Cp2102SerialDriver.java \
    $$PWD/src/com/hoho/android/usbserial/driver/FtdiSerialDriver.java \
    $$PWD/src/com/hoho/android/usbserial/driver/ProlificSerialDriver.java \
    $$PWD/src/com/hoho/android/usbserial/driver/UsbId.java \
    $$PWD/src/com/hoho/android/usbserial/driver/UsbSerialDriver.java \
    $$PWD/src/com/hoho/android/usbserial/driver/UsbSerialProber.java \
    $$PWD/src/com/hoho/android/usbserial/driver/UsbSerialRuntimeException.java \
    $$PWD/src/org/pdrl/aerogcs/AeroGCSActivity.java \
    $$PWD/src/org/pdrl/aerogcs/UsbIoManager.java \
    $$PWD/src/org/pdrl/aerogcs/TSync.java


DISTFILES += \
    $$PWD/gradle/wrapper/gradle-wrapper.jar \
    $$PWD/gradlew \
    $$PWD/proguard-project.txt \
    $$PWD/res/values/libs.xml \
    $$PWD/build.gradle \
    $$PWD/gradle/wrapper/gradle-wrapper.properties \
    $$PWD/gradlew.bat \
    $$PWD/src/org/freedesktop/gstreamer/androidmedia/GstAhcCallback.java \
    $$PWD/src/org/freedesktop/gstreamer/androidmedia/GstAhsCallback.java \
    $$PWD/src/org/freedesktop/gstreamer/androidmedia/GstAmcOnFrameAvailableListener.java \
    $$PWD/src/org/pdrl/aerogcs/VideoClient.java
