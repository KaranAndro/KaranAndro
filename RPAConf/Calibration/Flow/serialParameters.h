/*
 * serialparameters.h
 *
 *  Created on: 10-Feb-2020
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : SerialParameters class is responsible to handle the operation related to Serial parameters settings
 *                 as well as Flow settings, Land settings, fence settings etc. This class set the values to the
 *                 Serial parameters using MAVLink protocol and also read that values from parameter hashmap and display it on UI.
 *   Copyright: PDRL@2020
 */

#ifndef TEMOP_H
#define TEMOP_H

#include <QObject>
#include <QDebug>
#include "MissionManager/Mission/MissionUpload/mavlinkadapter.h"
#include "VehicleManager/CommLink/readdatabase.h"

class SetFlightParameters : public QObject
{
    Q_OBJECT
public:
    explicit SetFlightParameters(QObject *parent = nullptr);
    Q_INVOKABLE void setFlowEnable(float);
    Q_INVOKABLE void setFlowXscaler(float);
    Q_INVOKABLE void setFlowYscaler(float);
    Q_INVOKABLE void setFlowOrientedYaw(float);
    Q_INVOKABLE void setLandSpeed(float);
    Q_INVOKABLE void setLandSpeedHigh(float);
    Q_INVOKABLE void setFenceAction(float);
    Q_INVOKABLE void setFenceMaximumAltitude(float);
    Q_INVOKABLE void setFenceEnableDisable(int);
    Q_INVOKABLE void setFenceMargin(float);
    Q_INVOKABLE void setFenceTotal(float);
    Q_INVOKABLE void setFenceRadius(float);
    Q_INVOKABLE void setFenceType(int,int,int);

    Q_INVOKABLE void wpSpeedUp(float wpSpeed);
    Q_INVOKABLE void wpSpeedDwn(float wpSpeed);
    Q_INVOKABLE void pilotSpeedDwn(float pilotSpeed);
    Q_INVOKABLE void rtlSpeed(float rtlSpeed);
    Q_INVOKABLE void pilotSpeedUP(float pilotSpeed);
    ReadDatabase m_readDatabase;

};

#endif // TEMOP_H
