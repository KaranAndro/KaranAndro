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


#include "armingcheck.h"

ArmingCheck::ArmingCheck(QObject *parent) : QObject(parent)
{

}

/*************************************************************************************************************
* @brief               Below function is responsible to set the bitmask value of Arming checks parameter to the
*                      device via MAVLink protocol.
* @date                18/01/2020
* @author              Hemant Suryawanshi
* @param               boolean values that checked by user on arming checks window.
* @return              none
**************************************************************************************************************/
void ArmingCheck::sendArmingCheckMsg(bool allVal, bool baroVal, bool compassVal,
                                     bool GPSLockVal, bool INSVal, bool parametersVal,
                                     bool RCVal, bool boardVtgVal, bool batteryLevelVal,
                                     bool airSpeedVal,bool loggingAvailableVal, bool HSSVal,
                                     bool GPSConfVal)
{
    uint16_t tempArmCheck = 0;
    if(allVal == true)
    {
        tempArmCheck   |= (1<<0);
    }
    if(baroVal == true)
    {
        tempArmCheck   |= (1<<1);
    }
    if(compassVal == true)
    {
        tempArmCheck   |= (1<<2);
    }
    if(GPSLockVal == true)
    {
        tempArmCheck   |= (1<<3);
    }
    if(INSVal == true)
    {
        tempArmCheck   |= (1<<4);
    }
    if(parametersVal == true)
    {
        tempArmCheck |= (1<<5);
    }
    if(RCVal == true)
    {
        tempArmCheck   |= (1<<6);
    }
    if(boardVtgVal == true)
    {
        tempArmCheck   |= (1<<7);
    }
    if(batteryLevelVal == true)
    {
       tempArmCheck   |= (1<<8);
    }
    if(airSpeedVal == true)
    {
        tempArmCheck   |= (1<<9);
    }
    if(loggingAvailableVal == true)
    {
        tempArmCheck   |= (1<<10);
    }
    if(HSSVal == true)
    {
        tempArmCheck   |= (1<<11);
    }
    if(GPSConfVal == true)
    {
        tempArmCheck   |= (1<<12);
    }

    MavlinkAdapter::getInstance()->sendMavlinkMessage("ARMING_CHECK", tempArmCheck);
    m_readDatabase.updateValueInDatabase("ARMING_CHECK", tempArmCheck);
}
