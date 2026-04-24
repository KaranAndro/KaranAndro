#ifndef QGC_MAP_URL_ENGINE_H
#define QGC_MAP_URL_ENGINE_H


#include "GoogleMapProvider.h"
#include "BingMapProvider.h"
#include "GenericMapProvider.h"
#include "EsriMapProvider.h"
#include "MapboxMapProvider.h"
#include "ElevationMapProvider.h"

#define MAX_MAP_ZOOM (28.0)

class AeroMapLinkProcessor : public QObject {
    Q_OBJECT
public:
    static const char* kCopernicusElevationProviderKey;
    static const char* kCopernicusElevationProviderNotice;

    AeroMapLinkProcessor      ();
    ~AeroMapLinkProcessor     ();

    QNetworkRequest getTileURL          (const QString& type, int x, int y, int zoom, QNetworkAccessManager* networkManager);
    QNetworkRequest getTileURL          (int id, int x, int y, int zoom, QNetworkAccessManager* networkManager);

    QString         getImageFormat      (const QString& type, const QByteArray& image);
    QString         getImageFormat      (int id , const QByteArray& image);

    quint32  averageSizeForType  (const QString& type);

    int long2tileX(const QString& mapType, double lon, int z);
    int lat2tileY(const QString& mapType, double lat, int z);

    QHash<QString, AeroMapProvider*> getProviderTable(){return _providersTable;}

    int getIdFromType(const QString& type);
    QString getTypeFromId(int id);
    AeroMapProvider* getMapProviderFromId(int id);

    AeroTileCollection getTileCount(int zoom, double topleftLon, double topleftLat,
                            double bottomRightLon, double bottomRightLat,
                            const QString& mapType);

    bool isElevation(int mapId);

  private:
    int             _timeout;
    QHash<QString, AeroMapProvider*> _providersTable;
    void registerProvider(QString Name, AeroMapProvider* provider);

};

#endif
