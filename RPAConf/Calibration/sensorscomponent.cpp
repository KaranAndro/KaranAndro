/*
 * sensorcomponent.cpp
 *
 *  Created on: 23-Aug-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : SensorComponent class is responsible to check that the sensors are already calibrated or not.
 *                This class is mainly used to get the status of sensors(compass sensor and accelerometer sensor) before calibration.
 *                It reads all the parameters of sensors and then check that the sensor is calibrated or not.
 *   Copyright: PDRL@2019
 */

#include "sensorscomponent.h"

SensorsComponent::SensorsComponent(QObject *parent) : QObject(parent)
{

}

/// @brief This function is used to set that setup is required for this sensor.
bool SensorsComponent::requiresSetup(void)
{
    return true;
}

/// @brief This function is used to get the status os sensor calibration. It first read the status of both sensors and then return the overall status.
/// @return if the flag return by functions, either one of them or both is true then function returns false.
///         if both functions return false then the function will return true.
bool SensorsComponent::setupComplete(void)
{
    return !compassSetupNeeded() && !accelSetupNeeded();
}

/// @brief below function returns the list of parameters which are use to check the status of sensors is calibrated or not.
/// @return It returns list of parameters.
QStringList SensorsComponent::setupCompleteChangedTriggerList(void)
{
    QStringList triggers;

    // Compass triggers
    triggers << QStringLiteral("COMPASS_DEV_ID")
             << QStringLiteral("COMPASS_DEV_ID2")
             << QStringLiteral("COMPASS_DEV_ID3")
             << QStringLiteral("COMPASS_USE")
             << QStringLiteral("COMPASS_USE2")
             << QStringLiteral("COMPASS_USE3")
             << QStringLiteral("COMPASS_OFS_X")
             << QStringLiteral("COMPASS_OFS_X")
             << QStringLiteral("COMPASS_OFS_X")
             << QStringLiteral("COMPASS_OFS2_X")
             << QStringLiteral("COMPASS_OFS2_X")
             << QStringLiteral("COMPASS_OFS2_X")
             << QStringLiteral("COMPASS_OFS3_X")
             << QStringLiteral("COMPASS_OFS3_X")
             << QStringLiteral("COMPASS_OFS3_X");

    // Accelerometer triggers
    triggers << QStringLiteral("INS_ACCOFFS_X")
             << QStringLiteral("INS_ACCOFFS_Y")
             << QStringLiteral("INS_ACCOFFS_Z");

    return triggers;
}

/// @brief This function will return that compass setup is needed or not.
///         It will read all the value of all compass calibration related parameters from parameter hashmap.
///         Then it will compare all the values. There could be multiple compass on the board.
///         If the X,Y,Z offsets value of any of mounted compass on board are 0 then the compass is not calibrated else compass is calibrated.
/// @return If there are multiple compass on the board and any one of them is calibrated then it will return false else return true.
bool SensorsComponent::compassSetupNeeded(void) const
{
    ReadDatabase m_readParameter;
    float compassDevId1;
    float compassDevId2;
    float compassDevId3;
    float compassUse1;
    float compassUse2;
    float compassUse3;
    float compassOfs1X;
    float compassOfs1Y;
    float compassOfs1Z;
    float compassOfs2X;
    float compassOfs2Y;
    float compassOfs2Z;
    float compassOfs3X;
    float compassOfs3Y;
    float compassOfs3Z;

    bool isCompass1Calibrated = false;
    bool isCompass2Calibrated = false;
    bool isCompass3Calibrated = false;

    m_readParameter.readFromDatabase("COMPASS_DEV_ID");
    compassDevId1 = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_DEV_ID2");
    compassDevId2 = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_DEV_ID3");
    compassDevId3 = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_USE");
    compassUse1 = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_USE2");
    compassUse2 = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_USE3");
    compassUse3 = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_OFS_X");
    compassOfs1X = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_OFS_Y");
    compassOfs1Y = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_OFS_Z");
    compassOfs1Z = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_OFS2_X");
    compassOfs2X = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_OFS2_Y");
    compassOfs2Y = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_OFS2_Z");
    compassOfs2Z = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_OFS3_X");
    compassOfs3X = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_OFS3_Y");
    compassOfs3Y = m_readParameter.getParamValue();
    m_readParameter.readFromDatabase("COMPASS_OFS3_Z");
    compassOfs3Z = m_readParameter.getParamValue();

    if((compassDevId1 != 0) && (compassUse1 != 0))
    {
        if((compassOfs1X != 0.0f) && (compassOfs1Y != 0.0f) && (compassOfs1Z != 0.0f))
        {
            isCompass1Calibrated = true;
        }
        else{
            isCompass1Calibrated = false;
        }
    }

    if((compassDevId2 != 0) && (compassUse2 != 0))
    {
        if((compassOfs2X != 0.0f) && (compassOfs2Y != 0.0f) && (compassOfs2Z != 0.0f))
        {
            isCompass2Calibrated = true;
        }
        else{
            isCompass2Calibrated = false;
        }
    }

    if((compassDevId3 != 0) && (compassUse3 != 0))
    {
        if((compassOfs3X != 0.0f) && (compassOfs3Y != 0.0f) && (compassOfs3Z != 0.0f))
        {
            isCompass3Calibrated = true;
        }
        else{
            isCompass3Calibrated = false;
        }
    }
//    qDebug() << "isCompass1Calibrated :" << isCompass1Calibrated;
//    qDebug() << "isCompass2Calibrated :" << isCompass2Calibrated;
//    qDebug() << "isCompass3Calibrated :" << isCompass3Calibrated;

    if( isCompass1Calibrated || isCompass2Calibrated || isCompass3Calibrated )
        return false;
    return true;
}

/// @brief This function will return that accelerometer setup is needed or not.
///         It first read all the parameter values ralated to accelerometer calibration.
///         It checks all X,Y,Z offsets value of accelemeter sensor. If any value of them is 0
///         then accelerometer is not calibrated else accelerometer is calibrated.
/// @return If any offset value if 0(means accelerometer not calibrated) then it returns true
///         else it returns false.
bool SensorsComponent::accelSetupNeeded(void) const
{
    ReadDatabase m_readParameters;
    float accelX, accelY, accelZ;

    m_readParameters.readFromDatabase("INS_ACCOFFS_X");
    accelX = m_readParameters.getParamValue();
    m_readParameters.readFromDatabase("INS_ACCOFFS_Y");
    accelY = m_readParameters.getParamValue();
    m_readParameters.readFromDatabase("INS_ACCOFFS_Z");
    accelZ = m_readParameters.getParamValue();

    if((accelX == 0.0f) || (accelY == 0.0f) || (accelZ == 0.0f))
        return true;
    return false;
}
