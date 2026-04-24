#include "notificationlistdata.h"
NotificationListData::NotificationListData()
{
}

void NotificationListData::setFlightLogDroneId(const QString &flightLogDroneId)
{
    m_flightLogDroneId = flightLogDroneId;
}

QString NotificationListData::getFlightLogDroneId() const
{
    return m_flightLogDroneId;
}

void NotificationListData::setFlightLogDroneName(const QString &flightLogDroneName)
{
    m_flightLogDroneName = flightLogDroneName;
}

QString NotificationListData::getFlightLogDroneName() const
{
    return m_flightLogDroneName;
}

void NotificationListData::setFlightLogType(const  QString &flightLogType)
{
  m_flightLogType = flightLogType;
}

QString NotificationListData::getFlightLogType() const
{
    return m_flightLogType;
}

void NotificationListData::setFlightId(const QString &flightId)
{
    m_flightId = flightId;
}

QString NotificationListData::getFlightId() const
{
    return m_flightId;
}

void NotificationListData::setFlightLogText(const  QString &flightLogText)
{
     m_flightLogText = flightLogText;
}

QString NotificationListData::getFlightLogText() const
{
    return m_flightLogText;
}

void NotificationListData::setFlightDateTime(const  QString &flightDateTime)
{
    m_flightDateAndTime = flightDateTime;
}

QString NotificationListData::getFlightDateTime() const
{
    return m_flightDateAndTime;
}

void NotificationListData :: setFlightWarnings(const  QString &flightWarnings)
{
   m_flightWarnings = flightWarnings;
}

QString NotificationListData ::getFlightWarnings() const
{
    return m_flightWarnings;
}
