#ifndef FLIGHTSTATESTICS_H
#define FLIGHTSTATESTICS_H
#include <QObject>
#include <qdir.h>
#include <qfile.h>
#include <qdebug.h>
#include <qjsonarray.h>
#include <qjsonobject.h>
#include <qjsonvalue.h>
#include <qjsondocument.h>
#include <qdatetime.h>
#include <QQmlProperty>
#include <QQuickItem>
#include "MissionManager/Mission/MissionUpload/flightflyplanning.h"
#include <MissionManager/Mission/MissionMarker/mylistmodel.h>
#include <MissionManager/Mission/MissionMarker/mylistitem.h>

#define _GP_EARTH_RADIUS_  6371.0f            /* Earth radius */
class FlightStatestics : public QObject
{
    Q_OBJECT
    Q_DISABLE_COPY(FlightStatestics);

    Q_PROPERTY(double currMissionAltitude MEMBER m_currAlt NOTIFY currMissionAltitudeChanged)
private:
    static FlightStatestics *m_instance;
public:

    QJsonObject m_missionStatObj;
    QJsonObject m_MissionStatArrayNew;

    QJsonObject m_planConfigObj;
    Flightflyplanning flightFly;
    QList<MyListItem> myList;
    double m_ToatlFlightCalculatedTime=0;
    double m_ToatlFlightCalculatedDistance=0;
    double m_Altitude;
    double m_speed;
    double m_flightCoveredDistance = 0;
    double m_flightCoveredTime;
    double m_currentLocationLatitude, m_currentLocationLongitude, m_previousLocationLatitude, m_PrevioueLocationLongitude;
    double m_currAlt = 0;

    explicit FlightStatestics(QObject *parent = nullptr);
    Q_INVOKABLE void updateCompletedPlanStatus(QString planName); //Each plan
    Q_INVOKABLE QString getPlanCreationDateTime(QString planName);
    Q_INVOKABLE QString getMissionVehicleType(QString vehicleType);

    Q_INVOKABLE int isPlanCompleted(QString planName);
    Q_INVOKABLE int isAllProjectFilePresent(QString planName);
    Q_INVOKABLE double calculateDistanceBetweenTwoGeoLocation(double sourceLatitude,double sourceLongitude,double destinationLatitude,double destinationLongitude);
    double calculateTotalFlightTime(QString fileName);
    Q_INVOKABLE double getFlightCurrentAltitude();

    Q_INVOKABLE QString getFlightApproximateTime(QString planName);
    Q_INVOKABLE double getFlightCoveredDistance(int flightTime);
    Q_INVOKABLE QString getMisssionType(QString planName);
    Q_INVOKABLE QString getFlightCoveredTime(double flightTime);
    Q_INVOKABLE QString getLatestPlanIcon(QString projectName);
    static FlightStatestics *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}
    Q_INVOKABLE QString remarkStatusString(QString planName);
    Q_INVOKABLE qint64 getTimeStampSec(qint64 flightTime);
    Q_INVOKABLE double getFlightCurrentAltitudeInM();
signals:
    void currMissionAltitudeChanged();
};
#endif // FLIGHTSTATESTICS_H
