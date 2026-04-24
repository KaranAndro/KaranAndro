#include "AeroMapTileLoader.h"
#include "AeroMapTileResponse.h"

#include <QtNetwork/QNetworkAccessManager>
#include <QtNetwork/QNetworkRequest>
#include <QtLocation/private/qgeotilespec_p.h>
#include <QtLocation/private/qgeotilefetcher_p_p.h>
#include <QUrl>
#include <QDebug>

QT_BEGIN_NAMESPACE

AeroMapTileLoader::AeroMapTileLoader(
        const QVariantMap &parameters,
        QGeoMappingManagerEngine *parent)
    : QGeoTileFetcher(parent)
    , networkManager(new QNetworkAccessManager(this))
{
   // link address
    if(parameters.contains("mapPath")){
        mapUrl=QUrl::fromLocalFile(parameters.value("mapPath").toString()).toString();
    }
   //Tile image format
    if(parameters.contains("format")){
        format=parameters.value("format").toString();
    }
}

QGeoTiledMapReply *AeroMapTileLoader::getTileImage(const QGeoTileSpec &spec)
{
    QNetworkRequest request;
    request.setRawHeader("Accept", "*/*");//Set network request headers
    //request.setHeader(QNetworkRequest::UserAgentHeader, _userAgent);
    request.setUrl(getUrl(spec));

    //qDebug()<<"AeroMapTileLoader::getTileImage"<<request.url();

    QNetworkReply *reply = networkManager->get(request);
    return new AeroTileMapResponse(reply, spec, format);
}

QString AeroMapTileLoader::getUrl(const QGeoTileSpec &spec) const
{
    //In fact, lowercase is also acceptable. Generally, the system is not case-sensitive by default.
    //Arcgis tile naming format used
    const QString zz=QString("%1").arg(spec.zoom(),2,10,QLatin1Char('0')).toUpper();
    const QString yy=QString("%1").arg(spec.y(),8,10,QLatin1Char('0')).toUpper();
    const QString xx=QString("%1").arg(spec.x(),8,10,QLatin1Char('0')).toUpper();
    QString url =  QString("%1/%2/%3/%4.%5")
                      .arg("http://localhost:5000/tile")
                      .arg(zz)
                      .arg(xx)
                      .arg(yy)
                      .arg(format);
    return url;
}

QT_END_NAMESPACE
