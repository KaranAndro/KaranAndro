//#define DEBUG_GOOGLE_MAPS

//#include "AppSettings.h"
#include "AeroMapEngine.h"
//#include "SettingsManager.h"
#include "AeroMapEngineController.h"

#include <QByteArray>
#include <QEventLoop>
#include <QNetworkReply>
#include <QRegExp>
#include <QString>
#include <QTimer>

const char* AeroMapLinkProcessor::kCopernicusElevationProviderKey = "Copernicus Elevation";
const char* AeroMapLinkProcessor::kCopernicusElevationProviderNotice = "© Airbus Defence and Space GmbH";

//-----------------------------------------------------------------------------
AeroMapLinkProcessor::AeroMapLinkProcessor() : _timeout(5 * 1000) {

    // Warning : in _providersTable, keys needs to follow this format :
    // "Provider Type"
#ifndef QGC_NO_GOOGLE_MAPS
    _providersTable["Google Hybrid"]    = new GoogleHybridMapProvider(this);
    _providersTable["Google Satellite"]  = new GoogleSatelliteMapProvider(this);
    _providersTable["Google Street Map"] = new GoogleStreetMapProvider(this);
    _providersTable["Google Terrain"]    = new GoogleTerrainMapProvider(this);
    _providersTable["Google Labels"]     = new GoogleLabelsMapProvider(this);
#endif

    //    _providersTable["Bing Road"]      = new BingRoadMapProvider(this);
    //    _providersTable["Bing Satellite"] = new BingSatelliteMapProvider(this);
    //    _providersTable["Bing Hybrid"]    = new BingHybridMapProvider(this);

    //    _providersTable["Statkart Topo"] = new StatkartMapProvider(this);
    //    _providersTable["Statkart Basemap"] = new StatkartBaseMapProvider(this);

    //    _providersTable["Eniro Topo"] = new EniroMapProvider(this);

    //    // To be add later on Token entry !
    //    //_providersTable["Esri World Street"] = new EsriWorldStreetMapProvider(this);
    //    //_providersTable["Esri World Satellite"] = new EsriWorldSatelliteMapProvider(this);
    //    //_providersTable["Esri Terrain"] = new EsriTerrainMapProvider(this);

    //    _providersTable["Mapbox Streets"]      = new MapboxStreetMapProvider(this);
    //    _providersTable["Mapbox Light"]        = new MapboxLightMapProvider(this);
    //    _providersTable["Mapbox Dark"]         = new MapboxDarkMapProvider(this);
    //    _providersTable["Mapbox Satellite"]    = new MapboxSatelliteMapProvider(this);
    //    _providersTable["Mapbox Hybrid"]       = new MapboxHybridMapProvider(this);
    //    _providersTable["Mapbox StreetsBasic"] = new MapboxStreetsBasicMapProvider(this);
    //    _providersTable["Mapbox Outdoors"]     = new MapboxOutdoorsMapProvider(this);
    //    _providersTable["Mapbox Bright"]       = new MapboxBrightMapProvider(this);
    //    _providersTable["Mapbox Custom"]       = new MapboxCustomMapProvider(this);

    //    //_providersTable["MapQuest Map"] = new MapQuestMapMapProvider(this);
    //    //_providersTable["MapQuest Sat"] = new MapQuestSatMapProvider(this);

    //    _providersTable["VWorld Street Map"] = new VWorldStreetMapProvider(this);
    //    _providersTable["VWorld Satellite Map"] = new VWorldSatMapProvider(this);

    _providersTable[kCopernicusElevationProviderKey] = new CopernicusElevationProvider(this);

    //    _providersTable["Japan-GSI Contour"] = new JapanStdMapProvider(this);
    //    _providersTable["Japan-GSI Seamless"] = new JapanSeamlessMapProvider(this);
    //    _providersTable["Japan-GSI Anaglyph"] = new JapanAnaglyphMapProvider(this);
    //    _providersTable["Japan-GSI Slope"] = new JapanSlopeMapProvider(this);
    //    _providersTable["Japan-GSI Relief"] = new JapanReliefMapProvider(this);

    //    _providersTable["LINZ Basemap"] = new LINZBasemapMapProvider(this);

    _providersTable["CustomURL Custom"] = new CustomURLMapProvider(this);
}

void AeroMapLinkProcessor::registerProvider(QString name, AeroMapProvider* provider) {
    _providersTable[name] = provider;
}

//-----------------------------------------------------------------------------
AeroMapLinkProcessor::~AeroMapLinkProcessor() {}

QString AeroMapLinkProcessor::getImageFormat(int id, const QByteArray& image) {
    QString type = getTypeFromId(id);
    if (_providersTable.find(type) != _providersTable.end()) {
        return _providersTable[getTypeFromId(id)]->getImageFormat(image);
    } else {
        //   qDebug() << "getImageFormat : Map not registered :" << type;
        return "";
    }
}

//-----------------------------------------------------------------------------
QString AeroMapLinkProcessor::getImageFormat(const QString& type, const QByteArray& image) {
    if (_providersTable.find(type) != _providersTable.end()) {
        return _providersTable[type]->getImageFormat(image);
    } else {
        qDebug() << "getImageFormat : Map not registered :" << type;
        return "";
    }
}
QNetworkRequest AeroMapLinkProcessor::getTileURL(int id, int x, int y, int zoom,
                                       QNetworkAccessManager* networkManager) {

    QString type = getTypeFromId(id);
    if (_providersTable.find(type) != _providersTable.end()) {
        return _providersTable[type]->getTileURL(x, y, zoom, networkManager);
    }

    //  qDebug() << "getTileURL : map not registered :" << type;
    return QNetworkRequest(QUrl());
}

//-----------------------------------------------------------------------------
QNetworkRequest AeroMapLinkProcessor::getTileURL(const QString& type, int x, int y, int zoom,
                                       QNetworkAccessManager* networkManager) {
    if (_providersTable.find(type) != _providersTable.end()) {
        return _providersTable[type]->getTileURL(x, y, zoom, networkManager);
    }
    qDebug() << "getTileURL : map not registered :" << type;
    return QNetworkRequest(QUrl());
}

//-----------------------------------------------------------------------------
quint32 AeroMapLinkProcessor::averageSizeForType(const QString& type) {
    if (_providersTable.find(type) != _providersTable.end()) {
        return _providersTable[type]->getAverageSize();
    }
    //  qDebug() << "AeroMapLinkProcessor::averageSizeForType " << type<< " Not registered";

    //    case AirmapElevation:
    //        return AVERAGE_AIRMAP_ELEV_SIZE;
    //    default:
    //        break;
    //    }
    return AVERAGE_TILE_SIZE;
}

QString AeroMapLinkProcessor::getTypeFromId(int id) {
    for (auto it = _providersTable.constBegin(); it != _providersTable.constEnd(); ++it) {
        if ((int)(qHash(it.key()) >> 1) == id) {
            return it.key();
        }
    }
    //   qDebug() << "getTypeFromId : id not found" << id;
    return "";
}

AeroMapProvider* AeroMapLinkProcessor::getMapProviderFromId(int id)
{
    QString type = getTypeFromId(id);
    if (!type.isEmpty()) {
        if (_providersTable.find(type) != _providersTable.end()) {
            return _providersTable[type];
        }
    }
    return nullptr;
}

//-----------------------------------------------------------------------------
// Todo : qHash produce a uint bigger than max(int)
// There is still a low probability for this to
// generate similar hash for different types
int
AeroMapLinkProcessor::getIdFromType(const QString& type)
{
    return (int)(qHash(type)>>1);
}

//-----------------------------------------------------------------------------
int
AeroMapLinkProcessor::long2tileX(const QString& mapType, double lon, int z)
{
    return _providersTable[mapType]->long2tileX(lon, z);
}

//-----------------------------------------------------------------------------
int
AeroMapLinkProcessor::lat2tileY(const QString& mapType, double lat, int z)
{
    return _providersTable[mapType]->lat2tileY(lat, z);
}


//-----------------------------------------------------------------------------
AeroTileCollection
AeroMapLinkProcessor::getTileCount(int zoom, double topleftLon, double topleftLat, double bottomRightLon, double bottomRightLat, const QString& mapType)
{
    return _providersTable[mapType]->getTileCount(zoom, topleftLon, topleftLat, bottomRightLon, bottomRightLat);
}

bool AeroMapLinkProcessor::isElevation(int mapId){
    return _providersTable[getTypeFromId(mapId)]->_isElevationProvider();
}
