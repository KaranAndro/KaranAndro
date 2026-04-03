#ifndef COORDINATECONVERTER_H
#define COORDINATECONVERTER_H

#include <QObject>
#include <QVariantMap>
#include <QGeoCoordinate>
#include <QList>
#include<QJSEngine>
#include <QQmlProperty>

class CoordinateConverter : public QObject
{
    Q_OBJECT
public:

     QVariantMap m_getResult;
    explicit CoordinateConverter(QObject *parent = nullptr);
    static CoordinateConverter *m_instance;
    static CoordinateConverter *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}
    Q_INVOKABLE QVariantMap wgs84ToEPSG24381(double latDeg, double lonDeg);
    Q_INVOKABLE QString latLonToMGRS(double lat, double lon);
    Q_INVOKABLE QVariantMap epsg24381ToWGS84(double easting, double northing);
};

#endif // COORDINATECONVERTER_H
