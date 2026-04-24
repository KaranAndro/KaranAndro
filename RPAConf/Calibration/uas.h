/*
 * uas.h
 *
 *  Created on: 25-Aug-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : UAS class is responsible to send the start the sensor calibration and stop calibration messages using mavlink protocol.
 *  Copyright: PDRL@2019
 */


#ifndef UAS_H
#define UAS_H

#include <QObject>
#include <VehicleManager/CommLink/myserialport.h>

class UAS : public QObject
{
    Q_OBJECT
public:
    explicit UAS(QObject *parent = nullptr);

    enum StartCalibrationType {
        StartCalibrationRadio,
        StartCalibrationGyro,
        StartCalibrationMag,
        StartCalibrationAirspeed,
        StartCalibrationAccel,
        StartCalibrationLevel,
        StartCalibrationPressure,
        StartCalibrationEsc,
        StartCalibrationCopyTrims,
        StartCalibrationUavcanEsc,
        StartCalibrationCompassMot,
    };

public slots:
    void startCalibration(StartCalibrationType calType);
    void stopCalibration(void);
};

#endif // UAS_H
