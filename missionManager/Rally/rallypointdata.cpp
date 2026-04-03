#include "rallypointdata.h"

RallyPointData::RallyPointData()
{

}

void RallyPointData::setRPLatitude(const QString &RPLatitude)
{
    m_RPLatitude = RPLatitude;
}

QString RallyPointData::getRPLatitude() const
{
    return m_RPLatitude;
}

void RallyPointData::setRPLongitude(const QString &RPLongitude)
{
    m_RPLongitude = RPLongitude;
}

QString RallyPointData::getRPLongitude() const
{
    return m_RPLongitude;
}

void RallyPointData::setRPIndex(const QString &RPIndex)
{
    m_RPIndex = RPIndex;
}

QString RallyPointData::getRPIndex() const
{
    return m_RPIndex;
}

void RallyPointData::setRPAltitude(const QString &RPAltitude)
{
    m_RPAltitude = RPAltitude;
}

QString RallyPointData::getRPAltitude() const
{
    return m_RPAltitude;
}

void RallyPointData::setRPSpeed(const QString &RPSpeed)
{
    m_RPSpeed = RPSpeed;
}

QString RallyPointData::getRPSpeed() const
{
    return m_RPSpeed;
}
