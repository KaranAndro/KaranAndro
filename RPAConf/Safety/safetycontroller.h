/*
 * safetycontroller.h
 *
 *  Created on: 18-Sept-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : SafetyController class is responsible to handle all the operations related to Safety parameters such as Battery failsefe,
 *                Return to Launch, Geofence, etc. It will send the safety parameters value through MAVLink protocol to the device.
 *                It will also read the safety parameters values from device and display it on UI.
 *   Copyright: PDRL@2019
 */


#ifndef SAFETYCONTROLLER_H
#define SAFETYCONTROLLER_H

#include <QObject>
#include <QDebug>
#include <ardupilotmega/mavlink.h>
#include <Mavlink/mavlink_helpers.h>
#include <MissionManager/Mission/MissionUpload/mavlinkadapter.h>
#include <VehicleManager/CommLink/readdatabase.h>

class SafetyController : public QObject
{
    Q_OBJECT
public:
    explicit SafetyController(QObject *parent = nullptr);
    Q_INVOKABLE void battery1FailSafeTriggers(int,int,float,float,float,float);
    Q_INVOKABLE void battery2FailSafeTriggers(int,int,float,float,float,float);
    Q_INVOKABLE void generalFailsafeTrigger(int,int index,float pwmValue);
    Q_INVOKABLE void geoFence(float,float,float);
    Q_INVOKABLE void returnCurrentAltitude();
    Q_INVOKABLE void returnSpecificAltitude(float);
    Q_INVOKABLE void loiterHomeAbove(float);
    Q_INVOKABLE void landWithDescend(float);
    Q_INVOKABLE void finalLoiterAltitude(float);
    Q_INVOKABLE int getSafetyStatus();
    Q_INVOKABLE int getRcFailsafeTrottleValue();
    Q_INVOKABLE int getRcFailsafeEnableStatus();
    Q_INVOKABLE int getGCSFailsafeEnableStatus();
    Q_INVOKABLE int getLowActionEnableStatus();
    Q_INVOKABLE int getCriticalActionEnableStatus();
    Q_INVOKABLE double getLowActionThresholdValue();
    Q_INVOKABLE double getCriticalActionThresholdValue();
    Q_INVOKABLE void getUpdatedSafetyController();
    Q_INVOKABLE void setSafetyEnable(int safetyEnable);

    Q_INVOKABLE void loiterSpeed(float loitSpeed);
    Q_INVOKABLE void battLowTimer(float timer);
private:
    ReadDatabase m_readDatabase;
    int m_failsafeTrottleValue = 0;
    int m_rcFailsafeStatus = 0;
    int m_gcsFailsafeStatus = 0;
    int m_lowActionEnable = 0;
    int m_criticleActionEnable = 0;
    double m_lowActionThreshold = 0;
    double m_criticalActionThreshold = 0;
    int m_safetyEnable;
};

#endif // SAFETYCONTROLLER_H
