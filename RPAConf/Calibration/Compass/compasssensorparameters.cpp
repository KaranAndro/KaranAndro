/*
 *  compasssensorparameters.cpp
 *
 *  Created on: 17-Feb-2020
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : CompassSensorParameters class is responsible to handle all the settings related to compass sensor.
 *                It is used to send the parameter values to device like compass declination angle and compass fitness index.
 *   Copyright: PDRL@2020
 */


#include "compasssensorparameters.h"
#include "mainwindowglobalcontext.h"

CompassSensorParameters::CompassSensorParameters(QObject *parent) : QObject(parent)
{

}

CompassSensorParameters* CompassSensorParameters:: m_instance;

/// @brief This function returns the instance of CompassSensorParameters class.
///        if CompassSensorParameters instance didnt exist then it will create new object of CompassSensorParameters class
///        else return the previous object.
/// @return returns the object of CompassSensorParameters class.
CompassSensorParameters* CompassSensorParameters::getInstance()
{
    if (CompassSensorParameters::m_instance == nullptr)
    {
        CompassSensorParameters::m_instance = new CompassSensorParameters(nullptr);
    }
    return CompassSensorParameters::m_instance;
}

/// @brief This function is used to read the parameters value from database and assign it to local variables.
void CompassSensorParameters :: getUpdatedCompassSensorParameters()
{
    valueFromDB valueDb;

    // read compass declination angle value from database
    valueDb = m_readParameter.readFromDatabaseSt("COMPASS_DEC");
    m_compassDec = (double)valueDb.m_value;

    // read compass fitness value from database
    valueDb = m_readParameter.readFromDatabaseSt("COMPASS_CAL_FIT");
    m_compassFitness = (int)valueDb.m_value;
}

/// @brief This function will return the value of compass declination angle.
double CompassSensorParameters :: getCompassDeclinationAngle(){
    return m_compassDec;
}

/// @brief This function is used to set the compass declination angle value set by user.
///        It will send the parameter value to the device via MAVLink protocol.
///        It also stores the value into database.
/// @param compass declination value set by user.
void CompassSensorParameters :: setCompassDeclinationAngle(double compassDec){
    m_compassDec = compassDec;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("COMPASS_DEC",  m_compassDec);
    m_readParameter.updateValueInDatabase("COMPASS_DEC", m_compassDec);
}

/// @brief This function is used to set the compass fitness index set by user.
///        It will send the parameter value to the device via MAVLink protocol.
///        It also stores the value into database.
/// @param compass fitness index value set by user.
void CompassSensorParameters :: setCompassFitnessIndex(int compassFitness ){
    if(compassFitness == 0){
        m_compassFitness = 4;
    }
    else if (compassFitness == 1) {
        m_compassFitness = 8;
    }
    else if (compassFitness == 2) {
        m_compassFitness = 16;
    }
    else if (compassFitness == 3){
        m_compassFitness = 32;
    }

    MavlinkAdapter::getInstance()->sendMavlinkMessage("COMPASS_CAL_FIT",  m_compassFitness);
    m_readParameter.updateValueInDatabase("COMPASS_CAL_FIT", m_compassFitness);
}

/// @brief This function will return the compass fitness index value.
int CompassSensorParameters :: getCompassFitnessIndex(){

    if(m_compassFitness == 4){
        return 0;
    }
    else if (m_compassFitness == 8) {
        return 1;
    }
    else if (m_compassFitness == 16) {
        return 2;
    }
    else if (m_compassFitness == 32){
        return 3;
    }
    else{return 0;}
}
