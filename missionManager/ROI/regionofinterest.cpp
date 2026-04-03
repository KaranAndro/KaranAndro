/*
 *  regionofinterest.cpp
 *
 *  Created on: 07-Jul-2021
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : RegionOfInterest class is responsible to handle the operations like adding and removing
 *                an extra waypoint of Region Of Interest. This class is used to store the coordinates of
 *                ROI waypoint.
 *  Copyright: PDRL@2021
 */


#include "regionofinterest.h"

RegionOfInterest* RegionOfInterest::m_instance;

/// @brief This function will return the instance of RegionOfInterest class.
RegionOfInterest* RegionOfInterest::getInstance()
{
    if (RegionOfInterest::m_instance == nullptr)
    {
        RegionOfInterest::m_instance = new RegionOfInterest(nullptr);
    }
    return RegionOfInterest::m_instance;
}

RegionOfInterest::RegionOfInterest(QObject *parent) : QObject(parent)
{

}

/// @brief This function is used to set the latitude to the ROI coordinate.
/// @param latitude of ROI waypoint.
void RegionOfInterest::setROILatitude(double roiLatitude)
{
    m_roiLatitude = roiLatitude;
}

/// @brief This function will return the latitude of ROI waypoint.
double RegionOfInterest::getROILatitude()
{
    return m_roiLatitude;
}

/// @brief This function is used to set the longitude to the ROI coordinate.
/// @param longitude of ROI waypoint.
void RegionOfInterest::setROILongitude(double roiLongitude)
{
    m_roiLongitude = roiLongitude;
}

/// @brief This function will return the longitude of ROI waypoint.
double RegionOfInterest::getROILongitude()
{
    return m_roiLongitude;
}

/// @brief This function will add the flag that ROI waypoint is added or not.
/// @param true : if ROI waypoint is added on UI. false : not added.
void RegionOfInterest::setIsROIAdded(bool isAdded)
{
    m_isROIAdded = isAdded;
}

/// @brief This function will return the flag that ROI waypoint is added or not.
bool RegionOfInterest::isRoiAdded(){
    return m_isROIAdded;
}
