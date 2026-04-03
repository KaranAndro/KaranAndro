#include "LiveTracking/livetrackerhelper.h"

LiveTrackerHelper::LiveTrackerHelper()
{

}

const QString &LiveTrackerHelper::missionAltitude() const
{
    return m_missionAltitude;
}

void LiveTrackerHelper::setMissionAltitude(const QString &newMissionAltitude)
{
    m_missionAltitude = newMissionAltitude;
}

const QString &LiveTrackerHelper::index() const
{
    return m_index;
}

void LiveTrackerHelper::setIndex(const QString &newIndex)
{
    m_index = newIndex;
}

const QString &LiveTrackerHelper::longitude() const
{
    return m_longitude;
}

void LiveTrackerHelper::setLongitude(const QString &newLongitude)
{
    m_longitude = newLongitude;
}

const QString &LiveTrackerHelper::latitude() const
{
    return m_latitude;
}

void LiveTrackerHelper::setLatitude(const QString &newLatitude)
{
    m_latitude = newLatitude;
}
