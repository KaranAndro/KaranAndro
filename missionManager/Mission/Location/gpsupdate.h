#ifndef GPSUPDATE_H
#define GPSUPDATE_H

#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include <QGeoPositionInfoSource>

class GPSUpdate : public QObject
{
    Q_OBJECT
public:
    explicit GPSUpdate(QObject *parent = nullptr);
    double gps_lat, gps_long, gps_alt;
    bool isGPSUpdateStarted = false, isDeviceLocationSelected=false;
    Q_INVOKABLE void getGPSData();
    Q_INVOKABLE void stopUpdates();
    QGeoPositionInfoSource *source;

    static GPSUpdate *m_Winstance;
    static GPSUpdate *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE double getGps_lat() const;
    void setGps_lat(double newGps_lat);

    Q_INVOKABLE double getGps_long() const;
    void setGps_long(double newGps_long);

    Q_INVOKABLE bool getIsGPSUpdateStarted() const;
    void setIsGPSUpdateStarted(bool newIsGPSUpdateStarted);

    Q_INVOKABLE double getGps_alt() const;
    void setGps_alt(double newGps_alt);

    Q_INVOKABLE void addCordInList();

    Q_INVOKABLE bool getIsDeviceLocationSelected();
    Q_INVOKABLE void setIsDeviceLocationSelected(bool newIsDeviceLocationSelected);

signals:
    void gpsSignalLost();
    void turnOnGPS();
    void receivedLoc();
    void listDataChanged();

public slots:
    void positionUpdated(const QGeoPositionInfo &info);
    void sourceErrorReceived(const QGeoPositionInfoSource::Error positioningError);

};

#endif // GPSUPDATE_H
