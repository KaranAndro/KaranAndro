#ifndef GEOFENCEDATA_H
#define GEOFENCEDATA_H

#include <QObject>
#include <QColor>
#include <QGeoCoordinate>
#include <QString>

class GeofenceData
{

public:
    GeofenceData();
    void setFenceLatitude(const  QString &fenceLatitude);
    QString getFenceLatitude() const;
    void setFenceLongitude(const  QString &fenceLongitude);
    QString getFenceLongitude() const;
    void setFenceIndex(const  QString &fenceIndex);
    QString getFenceIndex() const;
    void setFenceAltitude(const  QString &fenceAltitude);
    QString getFenceAltitude() const;
    void setFenceSpeed(const  QString &fenceSpeed);
    QString getFenceSpeed() const;


    QString m_fenceLatitude ;
    QString m_fenceLongitude;
    QString m_fenceIndex;
    QString m_fenceAltitude;
    QString m_fenceSpeed;
};

#endif // GEOFENCEDATA_H
