/*
 * safetycontroller.cpp
 *
 *  Created on: 18-Sept-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : SafetyController class is responsible to handle all the operations related to Safety parameters such as Battery failsefe,
 *                Return to Launch, Geofence, etc. It will send the safety parameters value through MAVLink protocol to the device.
 *                It will also read the safety parameters values from device and display it on UI.
 *   Copyright: PDRL@2019
 */


#include "safetycontroller.h"
#include "VehicleManager/CommLink/myserialport.h"

SafetyController::SafetyController(QObject *parent) : QObject(parent)
{

}

/// @brief This function is responsible for read all the safety related values from ReadDatabase class
///         and store that values into local variables.
void SafetyController:: getUpdatedSafetyController(){
    valueFromDB valueDb;

    valueDb = m_readDatabase.readFromDatabaseSt("BATT_FS_LOW_ACT");
    m_lowActionEnable = (int)valueDb.m_value;

    valueDb = m_readDatabase.readFromDatabaseSt("BATT_FS_CRT_ACT");
    m_criticleActionEnable = (int)valueDb.m_value;

    valueDb = m_readDatabase.readFromDatabaseSt("BATT_LOW_VOLT");
    m_lowActionThreshold = (double)valueDb.m_value;

    valueDb = m_readDatabase.readFromDatabaseSt("BATT_CRT_VOLT");
    m_criticalActionThreshold = (double)valueDb.m_value;

    valueDb = m_readDatabase.readFromDatabaseSt("FS_THR_ENABLE");
    m_rcFailsafeStatus = (int)valueDb.m_value;

    valueDb = m_readDatabase.readFromDatabaseSt("FS_THR_VALUE");
    m_failsafeTrottleValue = (double)valueDb.m_value;

    valueDb = m_readDatabase.readFromDatabaseSt("FS_GCS_ENABLE");
    m_gcsFailsafeStatus = (double)valueDb.m_value;
}

/// @brief This function is responsible to send the parameters values related to Battery failsafe trigger safety settings to the device via MAVLink protocol.
/// @param all the values set by user in Battery failsafev window.
void SafetyController::battery1FailSafeTriggers(int index1,int index2, float lowVoltageThresh,float lowCRTVolt,float battLowMah, float battCRTMah )
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT_FS_LOW_ACT",index1);
    m_readDatabase.updateValueInDatabase("BATT_FS_LOW_ACT",index1);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT_FS_CRT_ACT",index2);
    m_readDatabase.updateValueInDatabase("BATT_FS_CRT_ACT",index2);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT_LOW_VOLT",lowVoltageThresh);
    m_readDatabase.updateValueInDatabase("BATT_LOW_VOLT",lowVoltageThresh);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT_CRT_VOLT",lowCRTVolt);
    m_readDatabase.updateValueInDatabase("BATT_CRT_VOLT",lowCRTVolt);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT_LOW_MAH",battLowMah);
    m_readDatabase.updateValueInDatabase("BATT_LOW_MAH",battLowMah);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT_CRT_MAH",battCRTMah);
    m_readDatabase.updateValueInDatabase("BATT_CRT_MAH",battCRTMah);
}

/// @brief This function is responsible to send the parameters values related to Battery failsafe trigger safety settings to the device via MAVLink protocol.
/// @param all the values set by user in Battery failsafev window.
void SafetyController::battery2FailSafeTriggers(int index1,int index2,float lowVoltageThresh2,float lowCRTVolt2,float battLowMah2, float battCRTMah2 )
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT2_FS_LOW_ACT",index1);
    m_readDatabase.updateValueInDatabase("BATT2_FS_LOW_ACT",index1);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT2_FS_CRT_ACT",index2);
    m_readDatabase.updateValueInDatabase("BATT2_FS_CRT_ACT",index2);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT2_LOW_VOLT",lowVoltageThresh2);
    m_readDatabase.updateValueInDatabase("BATT2_LOW_VOLT",lowVoltageThresh2);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT2_CRT_VOLT",lowCRTVolt2);
    m_readDatabase.updateValueInDatabase("BATT2_CRT_VOLT",lowCRTVolt2);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT2_LOW_MAH",battLowMah2);
    m_readDatabase.updateValueInDatabase("BATT2_LOW_MAH",battLowMah2);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BATT2_CRT_MAH",battCRTMah2);
    m_readDatabase.updateValueInDatabase("BATT2_CRT_MAH",battCRTMah2);
}

/// @brief This function is responsible to send the parameters values related to general failsafe trigger safety settings to the device via MAVLink protocol.
/// @param all the values set by user in general failsafe window.
void SafetyController::generalFailsafeTrigger(int index1,int index2, float pwmValue)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FS_GCS_ENABLE",index1);
    m_readDatabase.updateValueInDatabase("FS_GCS_ENABLE", index1);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FS_THR_ENABLE",index2);
    m_readDatabase.updateValueInDatabase("FS_THR_ENABLE", index2);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FS_THR_VALUE",pwmValue);
    m_readDatabase.updateValueInDatabase("FS_THR_VALUE", pwmValue);
}

/// @brief This function will return the RC failsafe throttle value
int SafetyController :: getRcFailsafeTrottleValue(){
    return m_failsafeTrottleValue;
}

/// @brief This function will return the RC failsafe enable status
int SafetyController :: getRcFailsafeEnableStatus(){
    return m_rcFailsafeStatus;
}

/// @brief This function will return the GCS failsafe enable status
int SafetyController :: getGCSFailsafeEnableStatus(){
    return m_gcsFailsafeStatus;
}

/// @brief This function will return low action enable status.
int SafetyController :: getLowActionEnableStatus(){
    return m_lowActionEnable;
}

/// @brief This function will return the Critical action enable status
int SafetyController :: getCriticalActionEnableStatus(){
    return m_criticleActionEnable;
}

/// @brief This function will return the low action threshold value
double SafetyController :: getLowActionThresholdValue(){
    return m_lowActionThreshold;
}

/// @brief This function will return the critical action threshold value
double SafetyController ::  getCriticalActionThresholdValue(){
    return m_criticalActionThreshold;
}

/// @brief This function is responsible to send the parameters values related to geofence safety settings to the device via MAVLink protocol.
/// @param all the values set by user in geofence safety window.
void SafetyController::geoFence( float fenceValue,float maxRadius, float maxAltitude)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FENCE_ACTION",fenceValue);
    m_readDatabase.updateValueInDatabase("FENCE_ACTION", fenceValue);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FENCE_RADIUS",maxRadius);
    m_readDatabase.updateValueInDatabase("FENCE_RADIUS", maxRadius);
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FENCE_ALT_MAX",maxAltitude);
    m_readDatabase.updateValueInDatabase("FENCE_ALT_MAX", maxAltitude);
}

/// @brief This function is used to set Return to Launch altitude to 0. It sends the value to the device through MAVLink protocol
///         and also store the value into parameter hashmap.
void SafetyController::returnCurrentAltitude()
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("RTL_ALT",0);
    m_readDatabase.updateValueInDatabase("RTL_ALT", 0);
}

/// @brief This function is used to set Return to Launch altitude value given by user. It sends the value to the device through MAVLink protocol
///         and also store the value into parameter hashmap.
/// @param return to launch altitude value set by user.
void SafetyController::returnSpecificAltitude(float returnAltitude)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("RTL_ALT",returnAltitude);
    m_readDatabase.updateValueInDatabase("RTL_ALT",returnAltitude);
}

/// @brief This function is used to set Return to Launch loiter time value given by user. It sends the value to the device through MAVLink protocol
///         and also store the value into parameter hashmap.
/// @param Return to Launch loiter time value set by user.
void SafetyController::loiterHomeAbove(float rtlLoitTime)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("RTL_LOIT_TIME",rtlLoitTime);
    m_readDatabase.updateValueInDatabase("RTL_LOIT_TIME",rtlLoitTime);
}

/// @brief This function is used to set landspeed value given by user. It sends the value to the device through MAVLink protocol
///         and also store the value into parameter hashmap.
/// @param landspeed value set by user.
void SafetyController::landWithDescend(float landSpeed)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("LAND_SPEED",landSpeed);
    m_readDatabase.updateValueInDatabase("LAND_SPEED",landSpeed);
}

/// @brief This function is used to set final loiter altitude value given by user. It sends the value to the device through MAVLink protocol
///         and also store the value into parameter hashmap.
/// @param final loiter altitude value set by user.
void SafetyController::finalLoiterAltitude(float finalAltitude)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("RTL_ALT_FINAL",finalAltitude);
    m_readDatabase.updateValueInDatabase("RTL_ALT_FINAL",finalAltitude);
}

int SafetyController::getSafetyStatus()
{
    if(MySerialPort::getInstance()->isSerialPortOpen())
    {
        return 1;
    }
    else
    {
        return 0;
    }
}

/// @brief This function is used to set the value of "SAFETY_ENABLE" parameter. It will send the value using mavlink protovol.
/// @param safety enable value set by user.
void SafetyController::setSafetyEnable(int safetyEnable)
{
    m_safetyEnable = safetyEnable;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("BRD_SAFETY_DEFLT", m_safetyEnable);
    m_readDatabase.updateValueInDatabase("BRD_SAFETY_DEFLT", m_safetyEnable);
}
void SafetyController::battLowTimer(float timer){
    MavlinkAdapter::getInstance()->sendMavlinkMessage( "BATT_LOW_TIMER", timer);
    m_readDatabase.updateValueInDatabase("BATT_LOW_TIMER", timer);
}
void SafetyController::loiterSpeed(float loitSpeed)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("LOIT_SPEED",loitSpeed);
    m_readDatabase.updateValueInDatabase("LOIT_SPEED", loitSpeed);
}
