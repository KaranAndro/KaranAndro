QT -= gui
QT += core
QT += sql
QT += network
QT += concurrent
qtHaveModule(location-private){
    QT += location-private
}else{
    QT += location
}
qtHaveModule(positioning-private){
    QT += positioning-private
}else{
    QT += positioning
}

CONFIG += c++11
CONFIG += utf8_source

SOURCE_DIR = $$PWD/../assets/redist
# Define the build directory path (modify as needed)
BUILD_DIR = $$OUT_PWD

# Custom build step to copy all files from source directory to build directory
win32 {
    message(Copying tile server from $$SOURCE_DIR to $$BUILD_DIR)
    ROBOCOPY_CMD = robocopy "$$quote($$SOURCE_DIR)" "$$quote($$BUILD_DIR)" /E /njh /njs /ndl /nc /ns
    message(Command : $$ROBOCOPY_CMD)
    # Execute the robocopy command after linking
    QMAKE_POST_LINK += $$quote($$system($$ROBOCOPY_CMD))

}

INCLUDEPATH += $$PWD/Providers

HEADERS += \
    $$PWD/AeroCacheProcessor.h \
    $$PWD/AeroGeoCodeResponse.h \
    $$PWD/AeroGeoCodingProcessor.h \
    $$PWD/AeroGeoMappingEngineController.h \
    $$PWD/AeroGeoTileLoader.h \
    $$PWD/AeroGeoTiledMapController.h \
    $$PWD/AeroMapEngine.h \
    $$PWD/AeroMapEngineController.h \
    $$PWD/AeroMapFactory.h \
    $$PWD/AeroMapInfo.h \
    $$PWD/AeroMapLinkProcessor.h \
    $$PWD/AeroMapProvider.h \
    $$PWD/AeroMapTile.h \
    $$PWD/AeroMapTileLoader.h \
    $$PWD/AeroMapTileResponse.h \
    $$PWD/AeroTileCollection.h \
    $$PWD/AeroTiledMapDataResponse.h \
    $$PWD/Providers/BingMapProvider.h \
    $$PWD/Providers/ElevationMapProvider.h \
    $$PWD/Providers/EsriMapProvider.h \
    $$PWD/Providers/GenericMapProvider.h \
    $$PWD/Providers/GoogleMapProvider.h \
    $$PWD/Providers/MapboxMapProvider.h \
    $$PWD/QmlObjectListModel.h \
    $$PWD/TerrainTile.h

SOURCES += \
    $$PWD/AeroCacheProcessor.cpp \
    $$PWD/AeroGeoCodeResponse.cpp \
    $$PWD/AeroGeoCodingProcessor.cpp \
    $$PWD/AeroGeoMappingEngineController.cpp \
    $$PWD/AeroGeoTileLoader.cpp \
    $$PWD/AeroGeoTiledMapController.cpp \
    $$PWD/AeroMapEngine.cpp \
    $$PWD/AeroMapEngineController.cc \
    $$PWD/AeroMapFactory.cpp \
    $$PWD/AeroMapLinkProcessor.cpp \
    $$PWD/AeroMapTile.cpp \
    $$PWD/AeroMapTileLoader.cpp \
    $$PWD/AeroMapTileResponse.cpp \
    $$PWD/AeroTiledMapDataResponse.cpp \
    $$PWD/Providers/AeroMapProvider.cpp \
    $$PWD/Providers/BingMapProvider.cpp \
    $$PWD/Providers/ElevationMapProvider.cpp \
    $$PWD/Providers/EsriMapProvider.cpp \
    $$PWD/Providers/GenericMapProvider.cpp \
    $$PWD/Providers/GoogleMapProvider.cpp \
    $$PWD/Providers/MapboxMapProvider.cpp \
    $$PWD/QmlObjectListModel.cc \
    $$PWD/TerrainTile.cc

DISTFILES += \
    $$PWD/mymap_plugin.json
