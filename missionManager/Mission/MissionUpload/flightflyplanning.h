

#ifndef FLIGHTFLYPLANNING_H
#define FLIGHTFLYPLANNING_H

#include <QObject>
#include <ardupilotmega/mavlink.h>
#include <Mavlink/mavlink_helpers.h>
#include <VehicleManager/CommLink/myserialport.h>
#include <common/mavlink.h>
#include <ardupilotmega/mavlink.h>
#include <Mavlink/mavlink_helpers.h>
#include <QtDebug>
#include "VehicleManager/CommLink/readdatabase.h"
#include "FlightLogs/Logs/GCSLogs.h"

class Flightflyplanning :public QObject
{
    Q_OBJECT
    static Flightflyplanning *m_instance;
    int m_altitude = 0;
    ReadDatabase m_readDatabase;

public:
    explicit Flightflyplanning(QObject *parent = nullptr);
    static Flightflyplanning *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    double m_missionSpeed, m_fileSpeed;

    Q_INVOKABLE void sendTakeOff(int altitude);
    Q_INVOKABLE void flightLand();
    Q_INVOKABLE void setFlightArmed();
    Q_INVOKABLE void setFlightDisarmed();
    Q_INVOKABLE void setGuidedFlightMode();
    Q_INVOKABLE void setGuidedFlightMode(int baseModeValue);
    Q_INVOKABLE void setAutoFlightMode(int lastCustomeMode);
    Q_INVOKABLE void setLandFlightMode();
    Q_INVOKABLE void setMissionReturnToLaunch();
    Q_INVOKABLE void setMissionToContinueState();
    Q_INVOKABLE void emergencyStop();


    Q_INVOKABLE void changeFlightMode(int index);

    Q_INVOKABLE int changeFlightModePopupIndex(QString currentMode);

    Q_INVOKABLE void setDefaultSpeedToMission(double);

    Q_INVOKABLE double getDefaultSpeedToMission();
    Q_INVOKABLE void setBrakeFlightMode(int doSeBrakeMode);

private slots:
    void delayTakeOff();
};

#endif // FLIGHTFLYPLANNING_H

