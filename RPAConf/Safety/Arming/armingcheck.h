/*
 *  armingcheck.h
 *
 *  Created on: 18-Jan-2020
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : ArmingCheck class is responsible to handle all the settings related to Arming checks.
 *                Arming checks are the Checks prior to arming motor. This is a bitmask of checks that will be performed before allowing arming.
 *                For most users it is recommended to leave this at the default of 1 (all checks enabled).
 *                You can select whatever checks you prefer by adding together the values of each check type to set this parameter.
 *   Copyright: PDRL@2020
 */


#ifndef ARMINGCHECK_H
#define ARMINGCHECK_H

#include <QObject>
#include <QDebug>
#include <ardupilotmega/mavlink.h>
#include <Mavlink/mavlink_helpers.h>
#include <VehicleManager/CommLink/myserialport.h>
#include <MissionManager/Mission/MissionUpload/mavlinkadapter.h>
#include <VehicleManager/CommLink/readdatabase.h>

class ArmingCheck : public QObject
{
    Q_OBJECT

public:
    explicit ArmingCheck(QObject *parent = nullptr);

signals:

public slots:
    Q_INVOKABLE void sendArmingCheckMsg(bool allVal, bool baroVal, bool compassVal,
                                        bool GPSLockVal, bool INSVal, bool parametersVal,
                                        bool RCVal, bool boardVtgVal, bool batteryLevelVal,
                                        bool airSpeedVal,bool loggingAvailableVal, bool HSSVal,
                                        bool GPSConfVal);

private:
    ReadDatabase m_readDatabase;
};

#endif // ARMINGCHECK_H
