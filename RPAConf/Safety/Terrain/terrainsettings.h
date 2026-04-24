/*
 * terrainsettings.h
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


#ifndef TERRAINSETTINGS_H
#define TERRAINSETTINGS_H
#include <QDebug>
#include <QObject>
#include <QQuickItem>
#include <QQmlProperty>
#include <VehicleManager/CommLink/readdatabase.h>

class TerrainSettings : public QObject
{
    Q_OBJECT
public:
      ReadDatabase m_readParameter;
    explicit TerrainSettings(QObject *parent = nullptr);
    static TerrainSettings *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void setTerrainEnable(int terrainEnable);
    Q_INVOKABLE void setTerrainFollow(int terrainFollow);
    Q_INVOKABLE void setTerrainRadius(int terrainRadius);
    Q_INVOKABLE void setFollowingTerrain(bool followingTerrain);
    Q_INVOKABLE void setAltitudeMode(QString altitudeMode);
    Q_INVOKABLE void setIsTerrainUploaded(bool);

    Q_INVOKABLE int getTerrainEnable();
    Q_INVOKABLE int getTerrainFollow();
    Q_INVOKABLE int getTerrainRadius();
    Q_INVOKABLE bool isFollowingTerrain();
    Q_INVOKABLE QString getAltitudeMode();
    Q_INVOKABLE bool getIsTerrainUploaded();
private:
    static TerrainSettings *m_instance;
    int m_terrainEnable;
    int m_terrainFollow;
    int m_terrainRadius;
    bool m_followingTerrain;
    QString m_altitudeMode;
    bool m_isTerrainUploaded = false;
};

#endif // TERRAINSETTINGS_H
