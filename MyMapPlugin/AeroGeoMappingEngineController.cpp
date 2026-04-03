#include "AeroGeoMappingEngineController.h"
#include "AeroMapTileLoader.h"
#include "AeroMapEngine.h"
#include <QFileInfo>
#include <QDir>
#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QtLocation/private/qgeocameracapabilities_p.h>
#include <QtLocation/private/qgeomaptype_p.h>
#include <QtLocation/private/qgeotiledmap_p.h>
#include <QtLocation/private/qgeofiletilecache_p.h>

QT_BEGIN_NAMESPACE
AeroGeoMappingEngineController::AeroGeoMappingEngineController(
    const QVariantMap &parameters,
    QGeoServiceProvider::Error *error,
    QString *errorString)
{
    //Map perspective related settings, corresponding to attributes of QML Map type
    QGeoCameraCapabilities camera_caps;
    camera_caps.setMinimumZoomLevel(0.0);
    camera_caps.setMaximumZoomLevel(28.0);
    camera_caps.setSupportsBearing(true);
    camera_caps.setSupportsTilting(true);
    camera_caps.setMinimumTilt(0);
    camera_caps.setMaximumTilt(80);
    camera_caps.setMinimumFieldOfView(20.0);
    camera_caps.setMaximumFieldOfView(120.0);
    camera_caps.setOverzoomEnabled(true);
    setCameraCapabilities(camera_caps);

    //Tile size
    setTileSize(QSize(256, 256));

    //Tile acquisition, the default interface is to obtain through network request
    //parameters It is set in QML PluginParameter
    AeroMapTileLoader *tile_fetcher = new AeroMapTileLoader(parameters, this);
    setTileFetcher(tile_fetcher);

    //Tile cache-this part refers to the esri source code of QtLocation
    //If QGeoFileTileCache is not used, the default loading cache will not be released. For details, you need to analyze its source code.
    QString cache_dir = QGuiApplication::applicationDirPath()+"/mymapCache";
//    if(parameters.contains("mapPath")){
//        cache_dir = parameters.value("mapPath").toString() + QString("/mymapCache");
//    }else{
//        cache_dir = QAbstractGeoTileCache::baseLocationCacheDirectory() + QString("mymapCache");
//    }
    //todo customize QGeoFileTileCache
    QGeoFileTileCache *tile_cache = new QGeoFileTileCache(cache_dir,this);
    //Disk cache setup -- defaults to ByteSize (old behavior)
    //tile_cache->setCostStrategyDisk(QGeoFileTileCache::ByteSize);
    //Memory cache setup -- defaults to ByteSize (old behavior)
    //tile_cache->setCostStrategyMemory(QGeoFileTileCache::ByteSize);
    //Texture cache setup -- defaults to ByteSize (old behavior)
    //tile_cache->setCostStrategyTexture(QGeoFileTileCache::ByteSize);
    const int cache_size = 512 * 1024 * 1024;
    tile_cache->setMaxDiskUsage(cache_size);
    setTileCache(tile_cache);

    m_prefetchStyle = QGeoTiledMap::NoPrefetching;
    *error = QGeoServiceProvider::NoError;
    errorString->clear();
}

AeroGeoMappingEngineController::~AeroGeoMappingEngineController()
{
}

QGeoMap *AeroGeoMappingEngineController::createMap()
{
    //todo customize QGeoTiledMap
    QGeoTiledMap *map = new QGeoTiledMap(this, nullptr);
    map->setPrefetchStyle(m_prefetchStyle);
    return map;
}

//-----------------------------------------------------------------------------
void
AeroGeoMappingEngineController::_setCache(const QVariantMap &parameters)
{
    QString cacheDir;
    if (parameters.contains(QStringLiteral("mapping.cache.directory")))
        cacheDir = parameters.value(QStringLiteral("mapping.cache.directory")).toString();
    else {
        cacheDir = getAeroMapEngine()->getCachePath();
        if(!QFileInfo::exists(cacheDir)) {
            if(!QDir::root().mkpath(cacheDir)) {
                qWarning() << "Could not create mapping disk cache directory: " << cacheDir;
                cacheDir = QDir::homePath() + QStringLiteral("/.qgcmapscache/");
            }
        }
    }
    if(!QFileInfo::exists(cacheDir)) {
        if(!QDir::root().mkpath(cacheDir)) {
            qWarning() << "Could not create mapping disk cache directory: " << cacheDir;
            cacheDir.clear();
        }
    }
    //-- Memory Cache
    uint32_t memLimit = 0;
    if (parameters.contains(QStringLiteral("mapping.cache.memory.size"))) {
        bool ok = false;
        memLimit = parameters.value(QStringLiteral("mapping.cache.memory.size")).toString().toUInt(&ok);
        if (!ok)
            memLimit = 0;
    }
    if(!memLimit)
    {
        //-- Value saved in MB
        memLimit = getAeroMapEngine()->getMaxMemCache() * (1024 * 1024);
    }
    //-- It won't work with less than 1M of memory cache
    if(memLimit < 1024 * 1024)
        memLimit = 1024 * 1024;
    //-- On the other hand, Qt uses signed 32-bit integers. Limit to 1G to round it down (you don't need more than that).
    if(memLimit > 1024 * 1024 * 1024)
        memLimit = 1024 * 1024 * 1024;
    //-- Disable Qt's disk cache (sort of)
    QAbstractGeoTileCache *pTileCache = new QGeoFileTileCache(cacheDir);
    setTileCache(pTileCache);
    if(pTileCache)
    {
        //-- We're basically telling it to use 100k of disk for cache. It doesn't like
        //   values smaller than that and I could not find a way to make it NOT cache.
        //   We handle our own disk caching elsewhere.
        pTileCache->setMaxDiskUsage(1024 * 100);
        pTileCache->setMaxMemoryUsage(memLimit);
    }
}
QT_END_NAMESPACE
