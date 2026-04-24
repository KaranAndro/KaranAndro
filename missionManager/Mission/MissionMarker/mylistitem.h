#ifndef MYLISTITEM_H
#define MYLISTITEM_H

#include <QObject>
#include <QColor>
#include <QGeoCoordinate>
#include <QString>

class MyListItem
{
public:
    QString m_latitude ;
    QString m_longitude;
    QString m_index;
    QString m_missionAltitude;
    QString m_missionSpeed;
    QString m_gimbalPitch;
    QString m_gimbalYaw;
    QString m_gimbalRoll;
    QString m_doDelay;
    QString m_cameraAction;
    QString m_objectDrop;
    QString m_fileAltitude;
    QString m_fileSpeed;
    QString m_coordType;

    QList<QGeoCoordinate> m_coordinates;
    MyListItem();

    void setCoordType(const  QString &coordType);
    QString getCoordType() const;

    void setLatitude(const  QString &latitude);
    QString getLatitude() const;
    void setLongitude(const  QString &longitude);
    QString getLongitude() const;
    void setIndex(const  QString &index);
    QString getIndex() const;
    void setAltitude(const  QString &missionAltitude, int altUnit);
    QString getAltitude() const;
    QString getFileAltitude() const;
    void setMissionSpeed(const  QString &missionSpeed, int speedUnit);
    QString getMissionSpeed() const;
    QString getFileSpeed() const;
    QString getGimbalPitch() const;
    void setGimbalPitch(const QString &gimbalPitch);
    QString getGimbalYaw() const;
    void setGimbalYaw(const QString &gimbalYaw);
    QString getGimbalRoll() const;
    void setGimbalRoll(const QString &gimbalRoll);
    QString getDoDelay() const;
    void setDoDelay(const QString &doDelay);
    QString getCameraAction() const;
    void setCameraAction(const QString &cameraAction);
    void setObjectDropAction(const QString &objectDrop);
    QString getObjectDropAction() const;
};

#endif // MYLISTITEM_H
