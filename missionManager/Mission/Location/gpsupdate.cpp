#include "gpsupdate.h"
#include "mainwindowglobalcontext.h"

GPSUpdate::GPSUpdate(QObject *parent) : QObject(parent)
{

}

bool GPSUpdate::getIsDeviceLocationSelected()
{
    return isDeviceLocationSelected;
}

void GPSUpdate::setIsDeviceLocationSelected(bool newIsDeviceLocationSelected)
{
    isDeviceLocationSelected = newIsDeviceLocationSelected;
}

double GPSUpdate::getGps_alt() const
{
    return gps_alt;
}

void GPSUpdate::setGps_alt(double newGps_alt)
{
    gps_alt = newGps_alt;
}

void GPSUpdate::addCordInList()
{
    QGeoCoordinate cord(getGps_lat(), getGps_long());
    emit listDataChanged();
}

bool GPSUpdate::getIsGPSUpdateStarted() const
{
    return isGPSUpdateStarted;
}

void GPSUpdate::setIsGPSUpdateStarted(bool newIsGPSUpdateStarted)
{
    isGPSUpdateStarted = newIsGPSUpdateStarted;
}


GPSUpdate* GPSUpdate::m_Winstance;
GPSUpdate* GPSUpdate::getInstance()
{
    if (GPSUpdate::m_Winstance == nullptr)
    {
        GPSUpdate::m_Winstance = new GPSUpdate(nullptr);
    }
    return GPSUpdate::m_Winstance;
}
double GPSUpdate::getGps_long() const
{
    return gps_long;
}

void GPSUpdate::setGps_long(double newGps_long)
{
    gps_long = newGps_long;
}

double GPSUpdate::getGps_lat() const
{
    return gps_lat;
}

void GPSUpdate::setGps_lat(double newGps_lat)
{
    gps_lat = newGps_lat;
}
void GPSUpdate::positionUpdated(const QGeoPositionInfo &info)
{
    if(info.isValid())
          {
              QGeoCoordinate currentLocation = info.coordinate();
              setGps_lat(currentLocation.latitude());
              setGps_long(currentLocation.longitude());
              setGps_alt(currentLocation.altitude());
              emit receivedLoc();
    }
}

void GPSUpdate::sourceErrorReceived(const QGeoPositionInfoSource::Error error)
{
    if (error == QGeoPositionInfoSource::AccessError)
            qDebug()<<"Access error";
        else if (error == QGeoPositionInfoSource::ClosedError){
            qDebug()<<"GPS connection closed";
            emit gpsSignalLost();
            emit  turnOnGPS();
    }
        else if (error == QGeoPositionInfoSource::NoError)
            qDebug()<<"No error";
        else
            qDebug()<<"Unknown error";
}
void GPSUpdate::getGPSData()
{
    source = QGeoPositionInfoSource::createDefaultSource(this);
            if (source) {
        source->setPreferredPositioningMethods(QGeoPositionInfoSource::SatellitePositioningMethods);
                connect(source, SIGNAL(positionUpdated(QGeoPositionInfo)),
                this, SLOT(positionUpdated(QGeoPositionInfo)),Qt::UniqueConnection);
                connect(source, SIGNAL(error(QGeoPositionInfoSource::Error)),
                this, SLOT(sourceErrorReceived(QGeoPositionInfoSource::Error)),Qt::UniqueConnection);
        source->setUpdateInterval(2000);
                source->startUpdates();
                setIsGPSUpdateStarted(true);
            }

}

void GPSUpdate::stopUpdates()
{
    source->stopUpdates();
    setIsGPSUpdateStarted(false);
}
