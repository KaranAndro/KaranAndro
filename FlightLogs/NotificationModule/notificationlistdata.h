#ifndef NOTIFICATIONLISTDATA_H
#define NOTIFICATIONLISTDATA_H
#include <QObject>
#include <QString>
class NotificationListData
{
public:
    QString m_flightLogDroneId;
    QString m_flightLogDroneName;
    QString m_flightLogType;
    QString m_flightId;
    QString m_flightLogText;
    QString m_flightDateAndTime;
    QString m_flightWarnings;
    NotificationListData();
    void setFlightLogDroneId(const  QString &flightLogDroneId);
    QString getFlightLogDroneId() const;
    void setFlightLogDroneName(const  QString &flightLogDroneName);
    QString getFlightLogDroneName() const;
    void setFlightLogType(const  QString &flightLogType);
    QString getFlightLogType() const;
    void setFlightId(const QString &flightId);
    QString getFlightId() const;
    void setFlightLogText(const  QString &flightLogText);
    QString getFlightLogText() const;
    void setFlightDateTime(const  QString &flightDateTime);
    QString getFlightDateTime() const;
    void setFlightWarnings(const  QString &flightWarnings);
    QString getFlightWarnings() const;
};
#endif // NOTIFICATIONLISTDATA_H
