/*
 *  settingsHandler.h
 *
 *  Created on: 12-Jan-2020
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description: SettingsHandler class is responsible to handle all the operations related to General settings.
 *               It is used to set the measuring units such as Area, Distance, time, temperature etc.
 *               User can set the units as per his choice and these units will get reflected throughout all the software using SettingsHandler class.
 *               User can set these units from GeneralSettings file. These units are get stored into file named "generalSettings.json".
 *               You can read those units from generalSettings file and apply into all the software.
 *               SettingsHandler class also handles all the conversions of these units. This class is also handles the user profile functionality.
 *   Copyright: PDRL@2020
 */


#ifndef SETTINGSHANDLER_H
#define SETTINGSHANDLER_H

#include <QObject>
#include <QFile>
#include <QJsonArray>
#include <QJsonObject>
#include <QJsonDocument>
#include <QQmlProperty>
#include <QQuickItem>
#include <QQmlProperty>
#include <QQuickItem>
#include <QGeoCoordinate>
#include <QProcess>
#include <QDir>
#include <QDebug>
#include <QUrl>
#include <qsettings.h>
#include "qstandardpaths.h"


#include <QScreen>
#include <QTimer>
#include <QImage>
#include <QList>
#include <QDateTime>

struct LocationData {
    double latitude;
    double longitude;
    QString timestamp;
};

class SettingsHandler : public QObject
{
    Q_OBJECT

    Q_PROPERTY(int currentMissionType MEMBER m_missionPlanTypeIndex READ getMissionPlanType WRITE setMissionPlanType NOTIFY currentMissionChanged)

    Q_PROPERTY(QString currentSpeedUnit MEMBER m_speedUnit READ getUnitSpeed WRITE setUnit NOTIFY speedUnitChanged)
    Q_PROPERTY(QString currentAltUnit MEMBER m_distanceUnit READ getUnitDistance WRITE setUnit NOTIFY speedUnitChanged)
    Q_PROPERTY(QString currentAreaUnit MEMBER m_areaUnit READ getUnitArea WRITE setUnit NOTIFY speedUnitChanged)

    Q_PROPERTY(double homeLatitude MEMBER m_homeLatitude NOTIFY homeCoordChanged)
    Q_PROPERTY(double homeLongitude MEMBER m_homeLongitude NOTIFY homeCoordChanged)
    Q_PROPERTY(double homeAltitude MEMBER m_homeAltitude NOTIFY homeCoordChanged)



public:
    explicit SettingsHandler(QObject *parent = nullptr);
    static SettingsHandler *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void createDefaultGeneralSettingsData();

    Q_INVOKABLE void saveGeneralSettingsData(QString, QString, QString, QString);

    Q_INVOKABLE void setDUnit(QString unit);
    Q_INVOKABLE void setAUnit(QString unit);
    Q_INVOKABLE void setTUnit(QString unit);
    Q_INVOKABLE void setSUnit(QString unit);
    QString d, a, t, s;
    Q_INVOKABLE QString getDUnit(){return d;}
    Q_INVOKABLE QString getAUnit(){return a;}
    Q_INVOKABLE QString getTUnit(){return t;}
    Q_INVOKABLE QString getSUnit(){return s;}


    Q_INVOKABLE void readGeneralSettingsData();
    Q_INVOKABLE void updateUnits();
    Q_INVOKABLE int getDistanceUnit();
    Q_INVOKABLE int getAreaUnit();
    Q_INVOKABLE int getSpeedUnit();
    Q_INVOKABLE int getTemperatureUnit();

    Q_INVOKABLE QGeoCoordinate homeLatLong();

    Q_INVOKABLE QString getUnitSpeed();
    Q_INVOKABLE QString getUnitDistance();
    Q_INVOKABLE QString getUnitArea();
    Q_INVOKABLE QString getUnitTemperature();

    Q_INVOKABLE void setFlightSpeed(double speed);
    Q_INVOKABLE double getFlightSpeed();
    Q_INVOKABLE void setFlightAltitude(double altitude);
    Q_INVOKABLE double getFlightAltitude();
    Q_INVOKABLE double getAltitudeInMeters();

    Q_INVOKABLE double setFromUserDistance( double meter);
    Q_INVOKABLE double setFromUserArea( double squaremeter);
    Q_INVOKABLE double setFromUserSpeed(double meterpersecond);
    Q_INVOKABLE double setFromUserTemperature(double celsius);

    Q_INVOKABLE double convertMetersIntoFeets(QString unitStr, double val);
    Q_INVOKABLE double convertFeetsIntoMeters(double val);

    Q_INVOKABLE double convertMPSIntoFPS(double val);
    Q_INVOKABLE double convertMPSIntoMPH(double val);
    Q_INVOKABLE double convertMPSIntoKMPH(double val);
    Q_INVOKABLE double convertMPSIntoKnots(double val);


    static double squareFeetToSquareMeters(const QVariant& squareFeet);
    static double squareMetersToAcres(const QVariant& squareMeters);
    static double acresToSquareMeters(const QVariant& acres);
    static double squareMetersToSquareMiles(const QVariant& squareMeters);
    static double squareMilesToSquareMeters(const QVariant& squareMiles);
    static double metersPerSecondToMilesPerHour(const QVariant& metersPerSecond);
    static double meterPerSecondToFeetPerSecond(const QVariant& metersPerSecond);
    static double feetPerSecondToMeterPerSecond(const QVariant& feetPerSecond);
    static double milesPerHourToMetersPerSecond(const QVariant& milesPerHour);
    static double metersPerSecondToKilometersPerHour(const QVariant& metersPerSecond);
    static double kilometersPerHourToMetersPerSecond(const QVariant& kilometerPerHour);
    static double metersPerSecondToKnots(const QVariant& meterpersecond);
    static double knotsToMetersPerSecond(const QVariant& knots);
    static double celsiusToFarenheit(const QVariant& celsius);
    static double farenheitToCelsius(const QVariant& farenheit);
    Q_INVOKABLE double squareMetersToSquareKilometers(const QVariant& squareMeters);
    double squareKilometersToSquareMeters(const QVariant& squareKilometers);
    double squareMetersToHectares(const QVariant& squareMeters);
    double hectaresToSquareMeters(const QVariant& hectares);
    double squareMetersToSquareFeet(const QVariant& squareMeters);
    double metersToFeet(double meters);
    double feetToMeters(const QVariant& feet);
    Q_INVOKABLE double getSpeedInMPS();
    Q_INVOKABLE void setCameraAction(int);
    bool getCameraAction();
    Q_INVOKABLE void setGimbalAction(int);
    bool getGimbalAction();
    Q_INVOKABLE void setDoDelayAction(int );
    bool getDoDelayAction();
    Q_INVOKABLE void setHomeLatitude(double homeLatitude);
    Q_INVOKABLE double getHomeLatitude();
    Q_INVOKABLE void setHomeLongitude(double homeLongitude);
    Q_INVOKABLE double getHomeLongitude();
    Q_INVOKABLE void setHomeLatLongAlt(double homeLatitude,double homeLongitude, double altitude);
    Q_INVOKABLE void setROILatitude(double roiLatitude);
    Q_INVOKABLE double getROILatitude();
    Q_INVOKABLE void setROILongitude(double roiLongitude);
    Q_INVOKABLE double getROILongitude();
    Q_INVOKABLE void setCameraTriggAtDistance(int );
    Q_INVOKABLE int getCameraTriggAtDistance();
    Q_INVOKABLE void setMissionPlanType(int);
    Q_INVOKABLE int getMissionPlanType();
    Q_INVOKABLE void setMapZoomLevel(int);
    Q_INVOKABLE int getMapZoomLevel();
    Q_INVOKABLE void setLoadKML(int);
    Q_INVOKABLE int getLoadKML();
    Q_INVOKABLE void setHomeAltitude(double);
    Q_INVOKABLE double getHomeAltitude();
    Q_INVOKABLE void setSurveyCameraType(int);
    Q_INVOKABLE int getSurveyCameraType();
    Q_INVOKABLE void setManualRebootFlag(int);
    Q_INVOKABLE int getManualRebootFlag();
    Q_INVOKABLE bool isAndroid();
    Q_INVOKABLE void setCoveredDistance(double dist);
    Q_INVOKABLE double getCoveredDistance();
    Q_INVOKABLE void setSoftwareInitialSetupFlag(int initialSetupFlag);
    Q_INVOKABLE int getSoftwareInitialSetupFlag();
    Q_INVOKABLE QString getSoftwareVersionFlag();
    Q_INVOKABLE QJsonArray readCameraConfigData();
    Q_INVOKABLE void setPlaneFlightMinSpeed(double speed);
    Q_INVOKABLE double getPlaneFlightMinSpeed();
    Q_INVOKABLE void setPlaneFlightMaxSpeed(double speed);
    Q_INVOKABLE double getPlaneFlightMaxSpeed();
    Q_INVOKABLE void setTakeOffAltitude(double alt);
    Q_INVOKABLE double getTakeOffAltitude();
    Q_INVOKABLE void setLandAltitude(double alt);
    Q_INVOKABLE double getLandAltitude();
    Q_INVOKABLE QGeoCoordinate getTakeOffCoord();
    Q_INVOKABLE void setLandCoord(QGeoCoordinate landCoord);
    Q_INVOKABLE QGeoCoordinate getLandCoord();
    Q_INVOKABLE void setLandAltCoord(QGeoCoordinate landAltCoord);
    Q_INVOKABLE QGeoCoordinate getLandAltCoord();
    Q_INVOKABLE void setVehicleTypeFromUI(int index);
    Q_INVOKABLE void setVehicleTypeFromMissionStat(QString vehicleType);
    Q_INVOKABLE QString getVehicleTypeSetFromUI();
    Q_INVOKABLE void saveCurrentTeamName(QString teamName);
    Q_INVOKABLE QString getCurrentTeamName();
    Q_INVOKABLE void addLocation(double latitude, double longitude, const QString& timestamp);
    Q_INVOKABLE void saveToCSV();
    Q_INVOKABLE void startRecording();
    Q_INVOKABLE void stopRecording();
    Q_INVOKABLE bool isRecording() const;
    // void setTargetWindow(QWidget* window);
    QJsonArray jsonArray;
    QString m_speedUnit;
    QString m_distanceUnit;
    QString m_areaUnit;
    QString m_tempeartureUnit;
    QString m_versionNumber;
    QString m_currentTeam;
    QString m_vectorMapPath = "";
    QString m_orthoPath = "";
    QString m_geoJsonPath = "";

    int m_altitudeAsUnit;
    int m_initialSetupFlag;

    QSettings m_camsettings;
    QSettings m_sensorHeight;
    QSettings m_sensoeWidth;
    QSettings m_sFocalLength;

    typedef enum {
        DISTANCE,
        AREA,
        SPEED,
        TEMPERATURE
    } UnitSettings;
    Q_ENUM(UnitSettings)

    typedef  enum{
        DISTANCE_METERS,
        DISTANCE_FEETS,
        SPEED_FEET_PER_SECONDS,
        SPEED_METER_PER_SECONDS,
        SPEED_MILES_PER_HOUR,
        SPEED_KILOMETERS_PER_HOUR,
        SPEED_KNOTS
    } UnitParameters;
    Q_ENUM(UnitParameters)
    Q_INVOKABLE int getLoadKMLFence();
    Q_INVOKABLE void setLoadKMLFence(int loadKMLVal);
    Q_INVOKABLE QGeoCoordinate getTakeoffEntryCoord();
    Q_INVOKABLE void setTakeOffCoord(QGeoCoordinate takeOffCoord, QGeoCoordinate extraCoord);
    QList<QGeoCoordinate> vtolSequenceCoords();
    Q_INVOKABLE void setTakeoffPoint(QGeoCoordinate homecoord);
    Q_INVOKABLE QGeoCoordinate getTakeoffPoint();
    Q_INVOKABLE void newCameraValues(QString name, QString sensorHeight, QString sensorWidth, QString focalLength, QString imageHeight, QString imageWidth);
    Q_INVOKABLE void setSurveyCameraName(QString surveyCameraName);
    Q_INVOKABLE QString getSurveyCameraName();
    Q_INVOKABLE bool loadMapSettFile();
    QStringList m_rasterMapList ;
    QStringList m_vectorMapList ;
    QJsonDocument m_jsonMapsDocument ;
    Q_INVOKABLE void setCameraValue(const QString &key, const QVariant &value);
    Q_INVOKABLE QVariant getCameraValue(const QString &key, const QVariant &defaultValue = QVariant()) const;
    Q_INVOKABLE QString getMapPath(QString nm);
    Q_INVOKABLE QStringList getRasterMaps();
    Q_INVOKABLE QStringList getVectorMaps();
    Q_INVOKABLE void setSHValue(const QString &key, const QVariant &value);
    Q_INVOKABLE QVariant getSHValue(const QString &key, const QVariant &defaultValue = QVariant()) const;
    Q_INVOKABLE void setSWValue(const QString &key, const QVariant &value);
    Q_INVOKABLE QVariant getSWValue(const QString &key, const QVariant &defaultValue = QVariant()) const;
    Q_INVOKABLE void setFLValue(const QString &key, const QVariant &value);
    Q_INVOKABLE QString getFLValue(const QString &key, const QVariant &defaultValue = QVariant()) const;
    QString videoFolder = QStandardPaths::writableLocation(QStandardPaths::MoviesLocation);
    QString mvideoSavePath = videoFolder + "/VIDEO";
    Q_INVOKABLE QString recVideoSavePath(){return mvideoSavePath;}
    QString findMatchingVideoFile(const QString &directory, const QString &planNameLabel);
    Q_INVOKABLE QString findVideo(const QString &planNameLabel);
    Q_INVOKABLE void captureScreenshot();
    void setWindow(QQuickWindow *window);
    Q_INVOKABLE QString findImage(const QString &planNameLabel);
    QString findMatchingImageFile(const QString &directory, const QString &planNameLabel);
    Q_INVOKABLE void setFenceArea(double missionFenceArea);
    Q_INVOKABLE double getFenceArea();
    Q_INVOKABLE void setSavedComboBoxIndex(const QString &key, int index);
    Q_INVOKABLE int getSavedComboBoxIndex(const QString &key) const;
    Q_INVOKABLE void setSavedComboBoxText(const QString &key, const QString &text);
    Q_INVOKABLE QString getSavedComboBoxText(const QString &key) const;
    Q_INVOKABLE void setSavedComboBox(const QString &key, const QVariant &value);
    Q_INVOKABLE QVariant getSavedComboBox(const QString &key) const;
    Q_INVOKABLE bool updateMapEnabledStatus(const QString &selectedMap);
    Q_INVOKABLE bool updateShpFileStatus(const QString &selectedMap);
    Q_INVOKABLE bool updateTiffFileStatus(const QString &selectedMap);
    Q_INVOKABLE void setObjectDropAction(int index);
    Q_INVOKABLE bool getObjectDropAction();
private:
    QJsonObject m_jsonObj;
    QJsonArray m_jsonArray;
    QJsonArray m_mainJsonArray;
    QFile m_settingsFile;
    int m_cameraAction = 0;
    int m_gimbalAction = 0;
    int m_doDelayAction = 0;
    int m_objectDrop = 0;
    QString m_distance;
    QString m_area;
    QString m_speed;
    QString m_temperature;
    QProcess *process;  // Process to handle FFmpeg command
    int m_distanceIndex;
    int m_areaIndex;
    int m_speedIndex;
    int m_temperatureIndex;
    int index;
    double valueTemperature;
    double valueSpeed;
    double valueArea;
    double valueDistance;
    double m_speedVal = 0;
    double m_altitudeVal = 0;
    double m_altitudeInMeters = 0;
    double m_altitudeInFeets = 0;
    double m_speedInMeterPerSeconds = 0;
    double m_speedInFeetPerSeconds = 0;
    double m_speedInMilesPerHour = 0;
    double m_speedInKilometersPerHour = 0;
    double m_speedInKnots = 0;
    double m_homeLatitude;
    double m_homeLongitude;
    double m_homeAltitude;
    double m_roiLatitude;
    double m_roiLongitude;
    double m_coveredDist;
    int m_cameraTriggerAtDistance = 0;
    int m_missionPlanTypeIndex = 0;
    int m_zoomLevel = 19;
    int m_loadKML = 0;
    int m_loadKMLFence = 0;
    int m_surveyCameraTypeIndex = 0;
    int m_manualRebootFlag = 0;
    QString m_surveyCameraName = "";
    double m_planeMinSpeed;
    double m_planeMaxSpeed;
    QString m_setVehicleType = "";
    double m_takeOffAlt = 0;
    double m_landAlt = 0;
    QGeoCoordinate m_takeOffCoord;
    QGeoCoordinate m_takeoddExtraCoord;
    QGeoCoordinate m_landCoord;
    QGeoCoordinate m_landAltCoord;
    QGeoCoordinate m_homecoord;
    double m_fenceArea;
    void setUnit(QString unit);
    void setUnitSpeed(int speedIndex);
    void setUnitDistance(int distanceIndex);
    void setUnitArea(int areaIndex);
    void setUnitTemperature(int temperatureIndex);
    UnitSettings m_unitSettings;
    UnitParameters m_DistanceUnitParamaters = DISTANCE_METERS;
    UnitParameters m_SpeedUnitParamaters = SPEED_METER_PER_SECONDS;
    static SettingsHandler *m_instance;
    QVector<LocationData> locationData;
    QProcess *ffmpegProcess;
    QString outputFilePath;
    QString detectScreenResolution();
    QQuickWindow *m_window;
signals:
    void currentMissionChanged();
    void speedUnitChanged();
    void homeCoordChanged();
    void camNameSignals();
    void camNameAddSignals();
    void selectedMapsLoaded();
    void mapPathChanged(QString path);

    // void flightSpeedChanged(double speed);
};

#endif // SETTINGSHANDLER_H
