/*
 * terrainsettings.cpp
 *
 *  Created on: 28-May-2021
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : TerrainSettings class is responsible to handle all the settings related to terrain data uploading.
 *                If terrain settings is enable then only user will able to send terrain data to device.
 *                This class will used to send the terrain related parameters to the device and read from device.
 *                Terrain datasets in a geodatabase can help effectively manage, process,
 *                and integrate massive point collections of the 3D data that result from collecting high-resolution elevation observations using
 *                lidar, sonar, and other technologies.
 *   Copyright: PDRL@2021
 */


#include "terrainsettings.h"
#include "missionManager/Mission/MissionUpload/mavlinkadapter.h"

TerrainSettings* TerrainSettings::m_instance;

/// @brief This function will return the instance of Terrainsettings class.
TerrainSettings* TerrainSettings::getInstance()
{
    if (TerrainSettings::m_instance == nullptr)
    {
        TerrainSettings::m_instance = new TerrainSettings(nullptr);
    }
    return TerrainSettings::m_instance;
}

TerrainSettings::TerrainSettings(QObject *parent) : QObject(parent)
{

}

/// @brief This function is used to set the value of "TERRAIN_ENABLE" parameter. It will send the value using mavlink protovol.
/// @param terrain enable value set by user.
void TerrainSettings::setTerrainEnable(int terrainEnable)
{
    m_terrainEnable = terrainEnable;
    //qDebug()<<"terrainEnable "<<terrainEnable;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("TERRAIN_ENABLE", m_terrainEnable);
    m_readParameter.updateValueInDatabase("TERRAIN_ENABLE", m_terrainEnable);

}

/// @brief This function is used to set the value of "TERRAIN_FOLLOW" parameter. It will send the value using mavlink protovol.
/// @param terrain follow value set by user.
void TerrainSettings::setTerrainFollow(int terrainFollow)
{
    m_terrainFollow = terrainFollow;
 //   qDebug()<<" terrainFollow "<<terrainFollow;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("TERRAIN_FOLLOW", terrainFollow);
    m_readParameter.updateValueInDatabase("TERRAIN_FOLLOW", terrainFollow);
}

/// @brief This function is used to set the value of "TERRAIN_SPACING" parameter. It will send the value using mavlink protovol.
/// @param terrain spacing value set by user.
void TerrainSettings::setTerrainRadius(int terrainRadius)
{
    m_terrainRadius = terrainRadius;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("TERRAIN_SPACING", terrainRadius);
    m_readParameter.updateValueInDatabase("TERRAIN_SPACING", m_terrainRadius);
}

/// @brief This function will return the value of "TERRAIN_ENABLE" parameter
int TerrainSettings::getTerrainEnable()
{

    m_readParameter.readFromDatabase("TERRAIN_ENABLE");
    m_terrainEnable = m_readParameter.getParamValue();
    return m_terrainEnable;
}

/// @brief This function will return the value of "TERRAIN_FOLLOW" parameter
int TerrainSettings::getTerrainFollow()
{
    m_readParameter.readFromDatabase("TERRAIN_FOLLOW");
    m_terrainFollow = m_readParameter.getParamValue();
    return m_terrainFollow;
}

/// @brief This function will return the value of "TERRAIN_SPACING" parameter
int TerrainSettings::getTerrainRadius()
{
    m_readParameter.readFromDatabase("TERRAIN_SPACING");
    m_terrainRadius = m_readParameter.getParamValue();
    if(m_terrainRadius == 0)
        m_terrainRadius = 20;
    return m_terrainRadius;
}

/// @brief This function is used to set the flag that the terrain following is enable or not.
void TerrainSettings::setFollowingTerrain(bool followingTerrain)
{
    m_followingTerrain = followingTerrain;
}

/// @brief This function will return that mission will follow terrain or not.
bool TerrainSettings::isFollowingTerrain()
{
    return m_followingTerrain;
}

/// @brief This function is used to set the altitude mode.
/// @param altitude mode set by user.
void TerrainSettings::setAltitudeMode(QString altitudeMode)
{
    m_altitudeMode = altitudeMode;
}

/// @brief This function will return the altitude mode set by user.
QString TerrainSettings::getAltitudeMode()
{
    qDebug() << m_altitudeMode;
    return m_altitudeMode;
}

/// @brief This function is used to set the flag that terrain data is uploaded or not.
void TerrainSettings::setIsTerrainUploaded(bool isTerrainUploaded)
{
    m_isTerrainUploaded = isTerrainUploaded;
}

/// @brief This function will return that the terrain data is uploaded or not.
bool TerrainSettings::getIsTerrainUploaded()
{
    return m_isTerrainUploaded;
}
