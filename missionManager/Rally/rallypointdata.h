#ifndef RALLYPOINTDATA_H
#define RALLYPOINTDATA_H

#include <QObject>
#include <QColor>
#include <QGeoCoordinate>
#include <QString>

class RallyPointData
{

public:
    RallyPointData();

    void setRPLatitude(const  QString &RPLatitude);
    QString getRPLatitude() const;
    void setRPLongitude(const  QString &RPLongitude);
    QString getRPLongitude() const;
    void setRPIndex(const  QString &RPIndex);
    QString getRPIndex() const;
    void setRPAltitude(const  QString &RPAltitude);
    QString getRPAltitude() const;
    void setRPSpeed(const  QString &RPSpeed);
    QString getRPSpeed() const;


    QString m_RPLatitude ;
    QString m_RPLongitude;
    QString m_RPIndex;
    QString m_RPAltitude;
    QString m_RPSpeed;

signals:

};

#endif // RALLYPOINTDATA_H
