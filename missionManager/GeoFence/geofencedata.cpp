#include "geofencedata.h"

GeofenceData::GeofenceData()
{

}

void GeofenceData :: setFenceLatitude(const  QString &fenceLatitude)
{
    m_fenceLatitude = fenceLatitude;
}
QString GeofenceData :: getFenceLatitude() const
{
    return m_fenceLatitude;
}
void GeofenceData :: setFenceLongitude(const  QString &fenceLongitude)
{
    m_fenceLongitude = fenceLongitude;
}
QString GeofenceData :: getFenceLongitude() const
{
    return m_fenceLongitude;
}
void GeofenceData :: setFenceIndex(const  QString &fenceIndex)
{
    m_fenceIndex = fenceIndex;
}
QString GeofenceData :: getFenceIndex() const
{
    return m_fenceIndex;
}
void GeofenceData :: setFenceAltitude(const  QString &fenceAltitude)
{
    m_fenceAltitude = fenceAltitude;
}
QString GeofenceData :: getFenceAltitude() const
{
    return m_fenceAltitude;
}
void GeofenceData :: setFenceSpeed(const  QString &fenceSpeed)
{
    m_fenceSpeed = fenceSpeed;
}
QString GeofenceData :: getFenceSpeed() const
{
    return m_fenceSpeed;
}
