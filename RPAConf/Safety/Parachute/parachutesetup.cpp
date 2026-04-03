/*
 * parachuteSetup.cpp
 *
 *  Created on: 08-Jun-2021
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : ParachuteSetup class is responsible to handle all the operations related to Parachute ejection settings.
 *                This class is used to send the parachute ejection settings value to the firmware through MAVLink protocol.
 *                It will also read the values of parachute ejection settings from hashmap and display it on UI.
 *   Copyright: PDRL@2021
 */


#include "parachutesetup.h"
#include "MissionManager/Mission/MissionUpload/mavlinkadapter.h"

ParachuteSetup* ParachuteSetup::m_instance;

/// @brief This function will return the instance of ParachuteSetup class. if the instance is not exist then it will return
///        the new instace of ParachuteSetup class else it will return the existing instance of same class.
/// @return return the instance of ParachuteSetup class
ParachuteSetup* ParachuteSetup::getInstance()
{
    if (ParachuteSetup::m_instance == nullptr)
    {
        ParachuteSetup::m_instance = new ParachuteSetup(nullptr);
    }
    return ParachuteSetup::m_instance;
}

/// @brief This is constructor for ParachuteSetup class
ParachuteSetup::ParachuteSetup(QObject *parent) : QObject(parent)
{

}

/// @brief this function is responsible to send the value of "CHUTE_ENABLED" parameter through MAVLink protocol.
/// @param value of "CHUTE_ENABLED" parameter set by user.
void ParachuteSetup::setParachuteEnable(int parachuteEnable)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("CHUTE_ENABLED", parachuteEnable);
    m_parachuteEnable = parachuteEnable;
    m_readParameter.updateValueInDatabase("CHUTE_ENABLED",m_parachuteEnable);
    setServoFunctionForParachute();
}

/// @brief this function is responsible to send the value of "CHUTE_TYPE" parameter through MAVLink protocol.
/// @param value of "CHUTE_TYPE" parameter set by user.
void ParachuteSetup::setParachuteType(int parachuteType)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("CHUTE_TYPE", parachuteType);
    m_parachuteType = parachuteType;
    m_readParameter.updateValueInDatabase("CHUTE_TYPE",m_parachuteType);
}

/// @brief this function is responsible to send the value of "CHUTE_SERVO_ON" parameter through MAVLink protocol.
/// @param value of "CHUTE_SERVO_ON" parameter set by user.
void ParachuteSetup::setParachuteServoPWMOn(int parachuteServoPWMOn)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("CHUTE_SERVO_ON", parachuteServoPWMOn);
    m_parachuteServoPWMOn = parachuteServoPWMOn;
    m_readParameter.updateValueInDatabase("CHUTE_SERVO_ON",m_parachuteServoPWMOn);
}

/// @brief this function is responsible to send the value of "CHUTE_SERVO_OFF" parameter through MAVLink protocol.
/// @param value of "CHUTE_SERVO_OFF" parameter set by user.
void ParachuteSetup::setParachuteServoPWMOff(int parachuteServoPWMOff)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("CHUTE_SERVO_OFF", parachuteServoPWMOff);
    m_parachuteServoPWMOff = parachuteServoPWMOff;
    m_readParameter.updateValueInDatabase("CHUTE_SERVO_OFF",m_parachuteServoPWMOff);
}

/// @brief this function is responsible to send the value of "CHUTE_DELAY_MS" parameter through MAVLink protocol.
/// @param value of "CHUTE_DELAY_MS" parameter set by user.
void ParachuteSetup::setParachuteReleaseDelay(int parachuteReleaseDelay)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("CHUTE_DELAY_MS", parachuteReleaseDelay);
    m_parachuteReleaseDelay = parachuteReleaseDelay;
    m_readParameter.updateValueInDatabase("CHUTE_DELAY_MS",m_parachuteReleaseDelay);
}

/// @brief this function is responsible to send the value of "CHUTE_ALT_MIN" parameter through MAVLink protocol.
/// @param value of "CHUTE_ALT_MIN" parameter set by user.
void ParachuteSetup::setParachuteMinimumAlitude(int parachuteMinAlt)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("CHUTE_ALT_MIN", parachuteMinAlt);
    m_parachuteMinimumAltitude = parachuteMinAlt;
    m_readParameter.updateValueInDatabase("CHUTE_ALT_MIN",m_parachuteMinimumAltitude);
}

/// @brief this function is responsible to send the value of "CHUTE_CRT_SINK" parameter through MAVLink protocol.
/// @param value of "CHUTE_CRT_SINK" parameter set by user.
void ParachuteSetup::setParachuteCriticalSinkRate(int parachuteCriticalSinkRate)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("CHUTE_CRT_SINK", parachuteCriticalSinkRate);
    m_parachuteCriticalSinkRate = parachuteCriticalSinkRate;
    m_readParameter.updateValueInDatabase("CHUTE_CRT_SINK",m_parachuteCriticalSinkRate);
}

/// @brief this function is responsible to send the value of "FS_CRASH_CHECK" parameter through MAVLink protocol.
/// @param value of "FS_CRASH_CHECK" parameter set by user.
void ParachuteSetup::setCrashCheckValue(int crashCheckValue)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FS_CRASH_CHECK", crashCheckValue);
    m_crashCheckValue = crashCheckValue;
    m_readParameter.updateValueInDatabase("FS_CRASH_CHECK",m_crashCheckValue);
}

/// @brief this function is responsible to send the value of "SERVO9_FUNCTION" parameter through MAVLink protocol.
/// @param value of "SERVO9_FUNCTION" parameter set by user.
void ParachuteSetup::setServoFunctionForParachute()
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("SERVO9_FUNCTION", 27);
    m_readParameter.updateValueInDatabase("SERVO9_FUNCTION",27);
}

/// @brief This function will read the value of "CHUTE_ENABLED" parameter from hashmap and return it to display on UI.
/// @return return the value of "CHUTE_ENABLED" parameter
int ParachuteSetup::getParachuteEnable()
{
    m_readParameter.readFromDatabase("CHUTE_ENABLED");
    m_parachuteEnable = m_readParameter.getParamValue();
    return m_parachuteEnable;
}

/// @brief This function will read the value of "CHUTE_TYPE" parameter from hashmap and return it to display on UI.
/// @return return the value of "CHUTE_TYPE" parameter
int ParachuteSetup::getParachuteType()
{
    m_readParameter.readFromDatabase("CHUTE_TYPE");
    m_parachuteType = m_readParameter.getParamValue();
    return m_parachuteType;
}

/// @brief This function will read the value of "CHUTE_SERVO_ON" parameter from hashmap and return it to display on UI.
/// @return return the value of "CHUTE_SERVO_ON" parameter
int ParachuteSetup::getParachuteServoPWMOn()
{
    m_readParameter.readFromDatabase("CHUTE_SERVO_ON");
    m_parachuteServoPWMOn = m_readParameter.getParamValue();
   // qDebug()<<" m_parachuteServoPWMOn "<<m_parachuteServoPWMOn;
    return m_parachuteServoPWMOn;
}

/// @brief This function will read the value of "CHUTE_SERVO_OFF" parameter from hashmap and return it to display on UI.
/// @return return the value of "CHUTE_SERVO_OFF" parameter
int ParachuteSetup::getParachuteServoPWMOff()
{
    m_readParameter.readFromDatabase("CHUTE_SERVO_OFF");
    m_parachuteServoPWMOff = m_readParameter.getParamValue();
    return m_parachuteServoPWMOff;
}

/// @brief This function will read the value of "CHUTE_DELAY_MS" parameter from hashmap and return it to display on UI.
/// @return return the value of "CHUTE_DELAY_MS" parameter
int ParachuteSetup::getParachuteReleaseDelay()
{
    m_readParameter.readFromDatabase("CHUTE_DELAY_MS");
    m_parachuteReleaseDelay = m_readParameter.getParamValue();
    return m_parachuteReleaseDelay;
}

/// @brief This function will read the value of "CHUTE_ALT_MIN" parameter from hashmap and return it to display on UI.
/// @return return the value of "CHUTE_ALT_MIN" parameter
int ParachuteSetup::getParachuteMinimumAltitude()
{
    m_readParameter.readFromDatabase("CHUTE_ALT_MIN");
    m_parachuteMinimumAltitude = m_readParameter.getParamValue();
    return m_parachuteMinimumAltitude;
}

/// @brief This function will read the value of "FS_CRASH_CHECK" parameter from hashmap and return it to display on UI.
/// @return return the value of "FS_CRASH_CHECK" parameter
int ParachuteSetup::getParachuteCriticalSinkRate()
{
    m_readParameter.readFromDatabase("CHUTE_CRT_SINK");
    m_parachuteCriticalSinkRate = m_readParameter.getParamValue();
    return m_parachuteCriticalSinkRate;
}

/// @brief This function will read the value of "FS_CRASH_CHECK" parameter from hashmap and return it to display on UI.
/// @return return the value of "FS_CRASH_CHECK" parameter
int ParachuteSetup::getCrashCheckValue()
{
    m_readParameter.readFromDatabase("FS_CRASH_CHECK");
    m_crashCheckValue = m_readParameter.getParamValue();
    return m_crashCheckValue;
}
