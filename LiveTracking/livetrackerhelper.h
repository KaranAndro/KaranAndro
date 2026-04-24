#ifndef LIVETRACKERHELPER_H
#define LIVETRACKERHELPER_H

#include<QDebug>
#include<QString>

class LiveTrackerHelper
{
public:
    LiveTrackerHelper();
    QString m_latitude ;
    QString m_longitude;
    QString m_index;
    QString m_missionAltitude;
    const QString &latitude() const;
    void setLatitude(const QString &newLatitude);
    const QString &longitude() const;
    void setLongitude(const QString &newLongitude);
    const QString &index() const;
    void setIndex(const QString &newIndex);
    const QString &missionAltitude() const;
    void setMissionAltitude(const QString &newMissionAltitude);
};

#endif // LIVETRACKERHELPER_H
