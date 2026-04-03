/*
 * sensorcomponent.h
 *
 *  Created on: 23-Aug-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : SensorComponent class is responsible to check that the sensors are already calibrated or not.
 *                This class is mainly used to get the status of sensors(compass sensor and accelerometer sensor) before calibration.
 *                It reads all the parameters of sensors and then check that the sensor is calibrated or not.
 *   Copyright: PDRL@2019
 */


#ifndef SENSORSCOMPONENT_H
#define SENSORSCOMPONENT_H

#include <QObject>
#include <VehicleManager/CommLink/readdatabase.h>

class SensorsComponent : public QObject
{
    Q_OBJECT
public:
    explicit SensorsComponent(QObject *parent = nullptr);

    Q_INVOKABLE bool compassSetupNeeded(void) const;
    Q_INVOKABLE bool accelSetupNeeded(void) const;

    QStringList setupCompleteChangedTriggerList(void);
    bool requiresSetup(void);
    bool setupComplete(void);
};

#endif // SENSORSCOMPONENT_H
