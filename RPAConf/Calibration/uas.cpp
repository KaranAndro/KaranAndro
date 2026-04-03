/*
 * uas.cpp
 *
 *  Created on: 25-Aug-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : UAS class is responsible to send the start the sensor calibration and stop calibration messages using mavlink protocol.
 *   Copyright: PDRL@2019
 */


#include "uas.h"
#include <qdebug.h>
UAS::UAS(QObject *parent) : QObject(parent)
{

}

/// @brief This function will send the mavlink message for start the sensor calibration.
/// @param type of sensor for calibration.
void UAS::startCalibration(StartCalibrationType calType)
{
    int gyroCal = 0;
    int magCal = 0;
    int airspeedCal = 0;
    int radioCal = 0;
    int accelCal = 0;
    int pressureCal = 0;
    int escCal = 0;

    switch (calType) {
        case StartCalibrationGyro:
            gyroCal = 1;
            break;
        case StartCalibrationMag:
            magCal = 1;
            break;
        case StartCalibrationAirspeed:
            airspeedCal = 1;
            break;
        case StartCalibrationRadio:
            radioCal = 1;
            break;
        case StartCalibrationCopyTrims:
            radioCal = 2;
            break;
        case StartCalibrationAccel:
            accelCal = 1;
            break;
        case StartCalibrationLevel:
            accelCal = 2;
            break;
        case StartCalibrationPressure:
            pressureCal = 1;
            break;
        case StartCalibrationEsc:
            escCal = 1;
            break;
        case StartCalibrationUavcanEsc:
            escCal = 2;
            break;
        case StartCalibrationCompassMot:
            airspeedCal = 1; // ArduPilot, bit of a hack
            break;
        }

//    qDebug() << accelCal;
//    qDebug() << magCal;
//    qDebug() << pressureCal;
        mavlink_message_t msg;
        uint16_t len;
        uint8_t buf[MAVLINK_MAX_PACKET_LEN];
        mavlink_msg_command_long_pack_chan(MySerialPort::getInstance()->m_MSID,
                                           MySerialPort::getInstance()->getComponentID(),
                                           MySerialPort::getInstance()->getMavLinkChannel(),
                                           &msg,
                                           1,
                                           1,
                                           MAV_CMD_PREFLIGHT_CALIBRATION,
                                           0,
                                           gyroCal,                          // gyro cal
                                           magCal,                           // mag cal
                                           pressureCal,                      // ground pressure
                                           radioCal,                         // radio cal
                                           accelCal,                         // accel cal
                                           airspeedCal,                      // PX4: airspeed cal, ArduPilot: compass mot
                                           escCal);


        len = mavlink_msg_to_send_buffer(buf, &msg);
        MySerialPort::getInstance()->write((char *)buf, len);

}

/// @brief This function will send the mavlink message to stop the sensor calibration.
void UAS::stopCalibration()
{
    mavlink_message_t msg;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];

    mavlink_msg_command_long_pack_chan(MySerialPort::getInstance()->m_MSID,
                                       MySerialPort::getInstance()->getComponentID(),
                                       MySerialPort::getInstance()->getMavLinkChannel(),
                                       &msg,
                                       255,
                                       2,   // target component
                                       MAV_CMD_PREFLIGHT_CALIBRATION,    // command id
                                       0,                                // 0=first transmission of command
                                       0,                          // gyro cal
                                       0,                           // mag cal
                                       0,                      // ground pressure
                                       0,                         // radio cal
                                       0,                         // accel cal
                                       0,                      // PX4: airspeed cal, ArduPilot: compass mot
                                       0);

    len = mavlink_msg_to_send_buffer(buf, &msg);
    MySerialPort::getInstance()->write((char *)buf, len);
}
