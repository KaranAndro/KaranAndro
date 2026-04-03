/*
 * serialparameters.cpp
 *
 *  Created on: 10-Feb-2020
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : SerialParameters class is responsible to handle the operation related to Serial parameters settings
 *                 as well as Flow settings, Land settings, fence settings etc. This class set the values to the
 *                 Serial parameters using MAVLink protocol and also read that values from parameter hashmap and display it on UI.
 *   Copyright: PDRL@2020
 */

#include "serialParameters.h"

SetFlightParameters::SetFlightParameters(QObject *parent) : QObject(parent)
{

}

/// @brief This function is used to set the value given by user to flow enable parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFlowEnable(float paramValue){
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLOW_ENABLE",  paramValue);
    m_readDatabase.updateValueInDatabase("FLOW_ENABLE", paramValue);
}

/// @brief This function is used to set the value given by user to flow x-scaler parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFlowXscaler(float paramValue){
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLOW_FXSCALER",  paramValue);
    m_readDatabase.updateValueInDatabase("FLOW_FXSCALER", paramValue);
}

/// @brief This function is used to set the value given by user to flow y-scaler parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFlowYscaler(float paramValue){
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLOW_FYSCALER",  paramValue);
    m_readDatabase.updateValueInDatabase("FLOW_FYSCALER", paramValue);
}

/// @brief This function is used to set the value given by user to flow yaw orientation parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFlowOrientedYaw(float paramValue){
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLOW_ORIENT_YAW",  paramValue);
     m_readDatabase.updateValueInDatabase("FLOW_ORIENT_YAW", paramValue);
}

/// @brief This function is used to set the value given by user to land speed parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters:: setLandSpeed(float paramValue){
    MavlinkAdapter::getInstance()->sendMavlinkMessage("LAND_SPEED",  paramValue);
    m_readDatabase.updateValueInDatabase("LAND_SPEED", paramValue);
}

/// @brief This function is used to set the value given by user to high land speed parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters:: setLandSpeedHigh(float paramValue){
  MavlinkAdapter::getInstance()->sendMavlinkMessage("LAND_SPEED_HIGH",  paramValue);
   m_readDatabase.updateValueInDatabase("LAND_SPEED_HIGH", paramValue);
}

/// @brief This function is used to set the value given by user to fence action parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFenceAction(float paramValue){
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FENCE_ACTION",  paramValue);
    m_readDatabase.updateValueInDatabase("FENCE_ACTION", paramValue);
}

/// @brief This function is used to set the value given by user to fence maximum altitude parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFenceMaximumAltitude(float paramValue){
      MavlinkAdapter::getInstance()->sendMavlinkMessage("FENCE_ALT_MAX",  paramValue);
       m_readDatabase.updateValueInDatabase("FENCE_ALT_MAX", paramValue);
}

/// @brief This function is used to set the value given by user to fence enable parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFenceEnableDisable(int paramValue){
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FENCE_ENABLE",  paramValue);
    m_readDatabase.updateValueInDatabase("FENCE_ENABLE", paramValue);
}

/// @brief This function is used to set the value given by user to fence margin parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFenceMargin(float paramValue){
   MavlinkAdapter::getInstance()->sendMavlinkMessage("FENCE_MARGIN",  paramValue);
    m_readDatabase.updateValueInDatabase("FENCE_MARGIN", paramValue);
}

/// @brief This function is used to set the value given by user to fence total parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFenceTotal(float paramValue){
   MavlinkAdapter::getInstance()->sendMavlinkMessage("FENCE_TOTAL",  paramValue);
    m_readDatabase.updateValueInDatabase("FENCE_TOTAL", paramValue);
}

/// @brief This function is used to set the value given by user to fence radius parameter. This value will be sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFenceRadius(float paramValue){
   MavlinkAdapter::getInstance()->sendMavlinkMessage("FENCE_RADIUS",  paramValue);
    m_readDatabase.updateValueInDatabase("FENCE_RADIUS", paramValue);
}

/// @brief This function is used to set the value given by user to fence type parameter.
///         The bitmask of selected value is sent using MAVLink protocol.
///         This value also get stored into parameter hashmap.
void SetFlightParameters::setFenceType(int alt,int circle,int p)
{
    uint16_t fenceVal = 0;
    if(alt)
    {
        fenceVal   |= (1<<0);
    }
    if(circle)
    {
        fenceVal   |= (1<<1);
    }
    if(p)
    {
        fenceVal   |= (1<<2);
    }
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FENCE_TYPE",  fenceVal);
    m_readDatabase.updateValueInDatabase("FENCE_TYPE", fenceVal);
}

///@Speed
void SetFlightParameters::wpSpeedUp(float wpSpeed)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("WPNAV_SPEED_UP",wpSpeed);
    m_readDatabase.updateValueInDatabase("WPNAV_SPEED_UP", wpSpeed);
}

void SetFlightParameters::wpSpeedDwn(float wpSpeed)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("WPNAV_SPEED_DN",wpSpeed);
    m_readDatabase.updateValueInDatabase("WPNAV_SPEED_DN", wpSpeed);
}

void SetFlightParameters:: pilotSpeedUP(float pilotSpeed)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("PILOT_SPEED_UP",pilotSpeed);
    m_readDatabase.updateValueInDatabase("PILOT_SPEED_UP", pilotSpeed);
}

void SetFlightParameters:: pilotSpeedDwn(float pilotSpeed)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("PILOT_SPEED_DN",pilotSpeed);
    m_readDatabase.updateValueInDatabase("PILOT_SPEED_DN", pilotSpeed);
}
void SetFlightParameters:: rtlSpeed(float rtlSpeed)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("RTL_SPEED",rtlSpeed);
    m_readDatabase.updateValueInDatabase("RTL_SPEED", rtlSpeed);
}
