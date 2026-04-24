/*
 *  settingsHandler.cpp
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

#include "settingshandler.h"
#include <QFile>
#include <QJsonObject>
#include <QJsonDocument>
#include <QJsonArray>
#include <QDebug>
#include <QJsonValue>
#include <QByteArray>
#include <QtDebug>
#include <QtGlobal>
#include <QDateTime>
#include <QCryptographicHash>
#include <QDataStream>
#include <VehicleManager/CommLink/myserialport.h>
#include "mainwindowglobalcontext.h"
#include <QScreen>
#include <QPixmap>
#include <QImage>
#include <QFileInfoList>
#include <QUrl>
#include <QDir>

/*************************************************************************************************************
 * @brief               This is a constructor of SettingsHandler class. It will create generalSettings file and
 *                      add default value into it.
 * @date                12/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              none
**************************************************************************************************************/
SettingsHandler::SettingsHandler(QObject *parent) : QObject(parent), ffmpegProcess(new QProcess(this)) //m_speedUnit(nullptr)
{
    connect(ffmpegProcess, &QProcess::started, this, []() {
        //qDebug() << "Screen recording started.";
    });

    connect(ffmpegProcess, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
            this, [](int exitCode, QProcess::ExitStatus exitStatus) {
                if (exitStatus == QProcess::CrashExit) {
                    //qDebug() << "FFmpeg crashed with exit code:" << exitCode;
                } else {
                   // qDebug() << "Screen recording finished successfully.";
                }
            });

    connect(ffmpegProcess, &QProcess::readyReadStandardError, this, [this]() {
        //qDebug() << "FFmpeg error output:" << ffmpegProcess->readAllStandardError();
    });

    connect(ffmpegProcess, &QProcess::readyReadStandardOutput, this, [this]() {
       // qDebug() << "FFmpeg output:" << ffmpegProcess->readAllStandardOutput();
    });
    // create generalSettings file and add default parameters to it.
#ifdef __android__
    QFile file(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
    QFile file("generalSettings.json");
#endif
    if(!file.exists())
    {
        m_distance = "Meters";
        m_area = "Square Meters";
        m_speed = "Meters/Seconds";
        m_temperature = "Celsius";
#ifdef __android__
        QFile settingsFile(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
        QFile settingsFile("generalSettings.json");
#endif
        // DA5 FIX: Check if file opened successfully before writing
        if(!settingsFile.open(QIODevice::WriteOnly)) {
            qWarning() << "Failed to open settings file for writing";
            return;
        }

        QJsonObject generalSettingsData;
        generalSettingsData.insert("Distance", m_distance);
        generalSettingsData.insert("Area", m_area);
        generalSettingsData.insert("Speed", m_speed);
        generalSettingsData.insert("Temperature", m_temperature);
        m_jsonObj.insert("generalSettings", generalSettingsData);
        //    m_jsonObj.insert("themeValue", 1);
        m_jsonArray.append(m_jsonObj);

        QJsonObject temp;
        temp.insert("themeValue", 1);
        m_jsonArray.append(temp);

        QJsonObject teams;
        teams.insert("defaultTeam","");
        m_jsonArray.append(teams);

        QJsonObject temp2;
        temp2.insert("disconnectTime", 5000);
        m_jsonArray.append(temp2);

        QJsonObject initialsetup;
        initialsetup.insert("initialSetupFlag", 0);
        m_jsonArray.append(initialsetup);

        QString versionNum = LocalStrings::getInstance()->getLocalTextValue("versionNo");
        QJsonObject versionNumberObj;
        versionNumberObj.insert("versionNumber", versionNum);
        m_jsonArray.append(versionNumberObj);

        QJsonDocument doc1(m_jsonArray);
        settingsFile.write(doc1.toJson());
        settingsFile.close();
    }
    else {
    }
}

SettingsHandler* SettingsHandler::m_instance;

/*************************************************************************************************************
 * @brief               This function will return the object of SettingsHandler class
 * @date                12/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              SettingsHandler instance
**************************************************************************************************************/
SettingsHandler* SettingsHandler::getInstance()
{
    if (SettingsHandler::m_instance == nullptr)
    {
        SettingsHandler::m_instance = new SettingsHandler(nullptr);
    }
    return SettingsHandler::m_instance;
}

void SettingsHandler::createDefaultGeneralSettingsData(){

#ifdef __android__
    QFile settingsFile(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
    QFile settingsFile("generalSettings.json");
#endif

    settingsFile.remove();

#ifdef __android__
    QFile defaultFile(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
    QFile defaultFile("generalSettings.json");
#endif

    QJsonObject jsonObj;
    QJsonArray jsonArray;

    m_distance = "Meters";
    m_area = "Square Meters";
    m_speed = "Meters/Seconds";
    m_temperature = "Celsius";

    // DA5 FIX: Check if file opened successfully before writing
    if(!defaultFile.open(QIODevice::WriteOnly)) {
        qWarning() << "Failed to open default settings file for writing";
        return;
    }

    QJsonObject generalSettingsData;
    generalSettingsData.insert("Distance", m_distance);
    generalSettingsData.insert("Area", m_area);
    generalSettingsData.insert("Speed", m_speed);
    generalSettingsData.insert("Temperature", m_temperature);
    jsonObj.insert("generalSettings", generalSettingsData);

    jsonArray.append(jsonObj);

    QJsonObject temp;
    temp.insert("themeValue", 1);
    jsonArray.append(temp);

    QJsonObject teams;
    teams.insert("defaultTeam","");
    jsonArray.append(teams);

    QJsonObject temp2;
    temp2.insert("disconnectTime", 5000);
    jsonArray.append(temp2);

    QJsonObject initialsetup;
    initialsetup.insert("initialSetupFlag", 0);
    jsonArray.append(initialsetup);

    QString versionNum = LocalStrings::getInstance()->getLocalTextValue("versionNo");
    QJsonObject versionNumberObj;
    versionNumberObj.insert("versionNumber", versionNum);
    jsonArray.append(versionNumberObj);

    QJsonDocument doc1(jsonArray);
    defaultFile.write(doc1.toJson());
    defaultFile.close();
}

/*************************************************************************************************************
 * @brief               This function will return the object of SettingsHandler class
 * @date                12/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              SettingsHandler instance
**************************************************************************************************************/
void SettingsHandler::saveGeneralSettingsData(QString distance, QString area, QString speed, QString temperature)
{
#ifdef __android__
    QFile settingsFile(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
    QFile settingsFile("generalSettings.json");
#endif
    QByteArray val;
    {
        if(!settingsFile.isOpen())
        {
            settingsFile.open(QIODevice::ReadOnly | QIODevice::Text);
            val = settingsFile.readAll();
            settingsFile.close();
            QJsonParseError jspe{};
            const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
            if (doc.isNull())
            {
                qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
            }
            QJsonArray array = doc.array();
            settingsFile.open(QIODevice::WriteOnly);//(QIODevice::ReadWrite | QIODevice::Truncate | QIODevice::Text);
            QJsonObject generalSettingsData;
            generalSettingsData.insert("Distance", distance);
            generalSettingsData.insert("Area", area);
            generalSettingsData.insert("Speed", speed);
            generalSettingsData.insert("Temperature", temperature);
            m_jsonObj.insert("generalSettings", generalSettingsData);
            array.replace(0, m_jsonObj);
           // qDebug()<<"\njson array="<<array;
            QJsonDocument doc1(array);
            settingsFile.write(doc1.toJson());
            settingsFile.close();
        }
    }
}


/*************************************************************************************************************
 * @brief               This function is used to read the unit settings related data from generalSettings.json file.
 *                      After reading it will assign the data to local variables.
 * @date                12/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              none
**************************************************************************************************************/

void SettingsHandler::readGeneralSettingsData()
{
    QByteArray val;
#ifdef __android__
    QFile file(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
    QFile file("generalSettings.json");
#endif
    if(!file.exists())
    {
        m_distance = "Meters";
        m_area = "Square Meters";
        m_speed = "Meters/Seconds";
        m_temperature = "Celsius";
    }
    else
    {
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();
        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        jsonArray = doc.array();
        QJsonObject temp = jsonArray.at(0).toObject();
        m_distance = temp.value("generalSettings").toObject().value("Distance").toString();
        m_area = temp.value("generalSettings").toObject().value("Area").toString();
        m_speed = temp.value("generalSettings").toObject().value("Speed").toString();
        m_temperature = temp.value("generalSettings").toObject().value("Temperature").toString();
    }
    updateUnits();
}

/*************************************************************************************************************
 * @brief               This function is used to get the latest units from file.
 * @date                12/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              none
**************************************************************************************************************/
void SettingsHandler::updateUnits()
{
    getDistanceUnit();
    getAreaUnit();
    getTemperatureUnit();
    getSpeedUnit();
}

/*************************************************************************************************************
 * @brief               This function will return the distance unit index selected by user.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              selected index of distance by user
**************************************************************************************************************/
int SettingsHandler::getDistanceUnit()
{
    if(m_distance == QStringLiteral("Meters"))
    {
        m_distanceIndex = 0;
    }
    if(m_distance == QStringLiteral("Feets"))
    {
        m_distanceIndex = 1;
    }
    setUnitDistance(m_distanceIndex);
    return m_distanceIndex;
}

/*************************************************************************************************************
 * @brief               This function will return the area unit index selected by user.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              selected index of area by user
**************************************************************************************************************/
int SettingsHandler::getAreaUnit()
{
    if(m_area == QStringLiteral("Square Feet"))
    {
        m_areaIndex = 0;
    }
    if(m_area == QStringLiteral("Square Meters"))
    {
        m_areaIndex = 1;
    }
    if(m_area == QStringLiteral("Square Kilometers"))
    {
        m_areaIndex = 2;
    }
    if(m_area == QStringLiteral("Hecteres"))
    {
        m_areaIndex = 3;
    }
    if(m_area == QStringLiteral("Acres"))
    {
        m_areaIndex = 4;
    }
    if(m_area == QStringLiteral("Square Miles"))
    {
        m_areaIndex = 5;
    }
    setUnitArea(m_areaIndex);
    return m_areaIndex;
}

/*************************************************************************************************************
 * @brief               This function will return the speed unit index selected by user.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              selected index of speed by user
**************************************************************************************************************/
int SettingsHandler::getSpeedUnit()
{
    if(m_speed == QStringLiteral("Meters/Seconds"))
    {
        m_speedIndex = 0;
    }
    if(m_speed == QStringLiteral("Feet/Seconds"))
    {
        m_speedIndex = 1;
    }
    if(m_speed == QStringLiteral("Miles/Hour"))
    {
        m_speedIndex = 2;
    }
    if(m_speed == QStringLiteral("Kilometers/Hour"))
    {
        m_speedIndex = 3;
    }
    if(m_speed == QStringLiteral("Knots"))
    {
        m_speedIndex = 4;
    }
    setUnitSpeed(m_speedIndex);
    return m_speedIndex;
}

/*************************************************************************************************************
 * @brief               This function will return the temperature unit index selected by user.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              selected index of temperature by user
**************************************************************************************************************/
int SettingsHandler::getTemperatureUnit()
{
    if(m_temperature == QStringLiteral("Celsius"))
    {
        m_temperatureIndex = 0;
    }
    if(m_temperature == QStringLiteral("Fahrenheit"))
    {
        m_temperatureIndex = 1;
    }
    setUnitTemperature(m_temperatureIndex);
    return m_temperatureIndex;
}

/*************************************************************************************************************
 * @brief               This function is used to set the speed of flight to the local variable
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               value set by user
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setFlightSpeed(double speed)
{
    m_speedVal = speed;
}

/*************************************************************************************************************
 * @brief               This function will return the flight speed. It will convert the value of speed as per
 *                      the unit selected by user.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              value of speed as per unit selected by user
**************************************************************************************************************/
double SettingsHandler::getFlightSpeed()
{
    if(m_SpeedUnitParamaters == SPEED_METER_PER_SECONDS)
    {
        m_speedInMeterPerSeconds = m_speedVal;
    }
    if(m_SpeedUnitParamaters == SPEED_FEET_PER_SECONDS)
    {
        m_speedInMeterPerSeconds = feetPerSecondToMeterPerSecond(m_speedVal);
        m_speedInFeetPerSeconds = meterPerSecondToFeetPerSecond(m_speedVal);
    }
    if(m_SpeedUnitParamaters == SPEED_MILES_PER_HOUR)
    {
        m_speedInMeterPerSeconds = milesPerHourToMetersPerSecond(m_speedVal);
        m_speedInMilesPerHour = metersPerSecondToMilesPerHour(m_speedVal);
    }
    if(m_SpeedUnitParamaters == SPEED_KILOMETERS_PER_HOUR)
    {
        m_speedInMeterPerSeconds = kilometersPerHourToMetersPerSecond(m_speedVal);
        m_speedInKilometersPerHour = metersPerSecondToKilometersPerHour(m_speedVal);
    }
    if(m_SpeedUnitParamaters == SPEED_KNOTS)
    {
        m_speedInMeterPerSeconds = knotsToMetersPerSecond(m_speedVal);
        m_speedInKnots = metersPerSecondToKnots(m_speedVal);
    }
    return m_speedVal;
}

/*************************************************************************************************************
 * @brief               This function will return the value of flight speed converted into m/s.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              value of speed converted into m/s
**************************************************************************************************************/
double SettingsHandler::getSpeedInMPS()
{
    return m_speedInMeterPerSeconds;
}


/*************************************************************************************************************
 * @brief               This function is used to convert the meter per second value into feets per second value.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               meter per second value
 * @return              converted feets per second value
**************************************************************************************************************/
double SettingsHandler::convertMPSIntoFPS(double val)
{
    double val1 = meterPerSecondToFeetPerSecond(val);
    return val1;
}

/*************************************************************************************************************
 * @brief               This function is used to convert the meter per second value into miles per hour value.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               meter per second value
 * @return              converted miles per hour value
**************************************************************************************************************/
double SettingsHandler::convertMPSIntoMPH(double val)
{
    double val1 = metersPerSecondToMilesPerHour(val);
    return val1;
}

/*************************************************************************************************************
 * @brief               This function is used to convert the meter per second value into kilometers per hour value.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               meter per second value
 * @return              converted kilometers per hour value
**************************************************************************************************************/
double SettingsHandler::convertMPSIntoKMPH(double val)
{
    double val1 = metersPerSecondToKilometersPerHour(val);
    return val1;
}

/*************************************************************************************************************
 * @brief               This function is used to convert the meter per second value into knots value.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               meter per second value
 * @return              converted knots value
**************************************************************************************************************/
double SettingsHandler::convertMPSIntoKnots(double val)
{
    double val1 = metersPerSecondToKnots(val);
    return val1;
}

/*************************************************************************************************************
 * @brief               This function is used to set the altitude of flight to the local variable
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               value set by user
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setFlightAltitude(double altitude)
{
    m_altitudeVal = altitude;
}

/*************************************************************************************************************
 * @brief               This function will return the flight altitude. It will convert the value of altitude as per
 *                      the unit selected by user.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              value of altitude as per unit selected by user
**************************************************************************************************************/
double SettingsHandler::getFlightAltitude()
{
    return m_altitudeVal;
}

/*************************************************************************************************************
 * @brief               This function will return the value of flight altitude converted into meters.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              value of altitude converted into meter.
**************************************************************************************************************/
double SettingsHandler::getAltitudeInMeters()
{
    return m_altitudeInMeters;
}

/*************************************************************************************************************
 * @brief               This function is used to convert the value of altitude. If the unit is meter then it
 *                      didnt convert it and return the value as it is. But, if the unit is feets then it will
 *                      convert the value into meters.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              value of altitude in meter.
**************************************************************************************************************/
double SettingsHandler::convertMetersIntoFeets(QString unitStr, double val)
{
    if(unitStr == "fts")
        val = metersToFeet(val);
    return val;
}

/*************************************************************************************************************
 * @brief               This function is used to convert the value of altitude into feets to meters.
 * @date                13/01/2020
 * @author              Hemant Suryawanshi
 * @param               value into feets
 * @return              value of altitude in meter.
**************************************************************************************************************/
double SettingsHandler::convertFeetsIntoMeters(double val)
{
    double val1 = feetToMeters(val);
    return val1;
}

/*************************************************************************************************************
 * @brief               This function is used to set the current unit selected by user. This unit will be
 *                      displayed on UI.
 * @date                15/01/2020
 * @author              Hemant Suryawanshi
 * @param               name of unit
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setUnit(QString unit)
{
    if(m_unitSettings == DISTANCE)
    {
        m_distanceUnit = unit;
    }
    if(m_unitSettings == SPEED)
    {
        m_speedUnit = unit;
    }
    if(m_unitSettings == AREA)
    {
        m_areaUnit = unit;
    }
    if(m_unitSettings == TEMPERATURE)
    {
        m_tempeartureUnit = unit;
    }
    emit speedUnitChanged();
}

/*************************************************************************************************************
 * @brief               This function will return the current speed unit selected by user.
 *                      This unit will be displayed on UI.
 * @date                15/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              unit of speed
**************************************************************************************************************/
QString SettingsHandler::getUnitSpeed()
{
    return m_speedUnit;
}

/*************************************************************************************************************
 * @brief               This function will return the current distance unit selected by user.
 *                      This unit will be displayed on UI.
 * @date                15/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              unit of distance
**************************************************************************************************************/
QString SettingsHandler::getUnitDistance()
{
    return m_distanceUnit;
}

/*************************************************************************************************************
 * @brief               This function will return the current area unit selected by user.
 *                      This unit will be displayed on UI.
 * @date                15/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              unit of area
**************************************************************************************************************/
QString SettingsHandler::getUnitArea()
{
    return m_areaUnit;
}

/*************************************************************************************************************
 * @brief               This function will return the current temperature unit selected by user.
 *                      This unit will be displayed on UI.
 * @date                15/01/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              unit of temperature
**************************************************************************************************************/
QString SettingsHandler::getUnitTemperature()
{
    return m_tempeartureUnit;
}

/*************************************************************************************************************
 * @brief               This function is used to set the unit of distance selected by user.
 * @date                18/01/2020
 * @author              Hemant Suryawanshi
 * @param               index of distance selector combobox selected by user
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setUnitDistance(int distanceIndex)
{
    m_unitSettings = DISTANCE;
    if(distanceIndex == 0)
    {
        m_DistanceUnitParamaters = DISTANCE_METERS;
        setUnit("m");
        setDUnit("Meters");
    }
    if(distanceIndex == 1)
    {
        m_DistanceUnitParamaters = DISTANCE_FEETS;
        setUnit("fts");
        setDUnit("Feets");
    }
}
void SettingsHandler::setDUnit(QString unit)
{
    d = unit;
}

/*************************************************************************************************************
 * @brief               This function is used to set the unit of area selected by user.
 * @date                18/01/2020
 * @author              Hemant Suryawanshi
 * @param               index of area selector combobox selected by user
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setUnitArea(int areaIndex)
{
    m_unitSettings = AREA;
    if(areaIndex == 0)
    {
        setUnit("Sq.fts");
        setAUnit("Square Feet");
    }
    if(areaIndex == 1)
    {
        setUnit("Sq.m");
        setAUnit("Square Meters");
    }
    if(areaIndex == 2)
    {
        setUnit(" Sq.Km");
        setAUnit("Square Kilometers");
    }
    if(areaIndex == 3)
    {
        setUnit("Hect.");
        setAUnit("Hecteres");
    }
    if(areaIndex == 4)
    {
        setUnit("Acres");
        setAUnit("Acres");
    }
    if(areaIndex == 5)
    {
        setUnit("Sq.Miles");
        setAUnit("Square Miles");
    }
}
void SettingsHandler::setAUnit(QString unit)
{
    a = unit;
}

/*************************************************************************************************************
 * @brief               This function is used to set the unit of temperature selected by user.
 * @date                18/01/2020
 * @author              Hemant Suryawanshi
 * @param               index of temperature selector combobox selected by user
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setUnitTemperature(int temperatureIndex)
{
    m_unitSettings = TEMPERATURE;
    if(temperatureIndex == 0)
    {
        setUnit("C");
        setTUnit("Celsius");
    }
    if(temperatureIndex == 1)
    {
        setUnit("F");
        setTUnit("Fahrenheit");
    }
}
void SettingsHandler::setTUnit(QString unit)
{
    t = unit;
}

/*************************************************************************************************************
 * @brief               This function is used to set the unit of speed selected by user.
 * @date                18/01/2020
 * @author              Hemant Suryawanshi
 * @param               index of speed selector combobox selected by user
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setUnitSpeed(int speedIndex)
{
    m_unitSettings = SPEED;
    if(speedIndex == 0)
    {
        m_SpeedUnitParamaters = SPEED_METER_PER_SECONDS;
        setUnit("m/s");
        setSUnit("Meters/Seconds");
    }
    if(speedIndex == 1)
    {
        m_SpeedUnitParamaters = SPEED_FEET_PER_SECONDS;
        setUnit("ft/s");
        setSUnit("Feet/Seconds");
    }
    if(speedIndex == 2)
    {
        m_SpeedUnitParamaters = SPEED_MILES_PER_HOUR;
        setUnit("mph");
        setSUnit("Miles/Hour");
    }
    if(speedIndex == 3)
    {
        m_SpeedUnitParamaters = SPEED_KILOMETERS_PER_HOUR;
        setUnit("km/h");
        setSUnit("Kilometers/Hour");
    }
    if(speedIndex == 4)
    {
        m_SpeedUnitParamaters = SPEED_KNOTS;
        setUnit("kn");
        setSUnit("Knots");
    }
}
void SettingsHandler::setSUnit(QString unit)
{
    s = unit;
}

/*************************************************************************************************************
 * @brief               Below functions are responsible for conversion and calculation of values as per distance units.
 * @date                18/01/2020
 * @author              Hemant Suryawanshi
 * @param               value to be converted
 * @return              converted value after calculations.
**************************************************************************************************************/

double SettingsHandler::metersToFeet(double meters)
{
    return meters * 3.281;
}

double SettingsHandler::feetToMeters(const QVariant& feet)
{
    return (feet.toDouble() * 0.3048);
}


/*************************************************************************************************************
 * @brief               Below functions are responsible for conversion and calculation of values as per area units.
 * @date                18/01/2020
 * @author              Hemant Suryawanshi
 * @param               value to be converted
 * @return              converted value after calculations.
**************************************************************************************************************/
double SettingsHandler::squareMetersToSquareKilometers(const QVariant& squareMeters)
{
    return (squareMeters.toDouble() * 0.000001);
}

double SettingsHandler::squareKilometersToSquareMeters(const QVariant& squareKilometers)
{
    return (squareKilometers.toDouble() * 1000000.0);
}

double SettingsHandler::squareMetersToHectares(const QVariant& squareMeters)
{
    return (squareMeters.toDouble() * 0.0001);
}

double SettingsHandler::hectaresToSquareMeters(const QVariant& hectares)
{
    return (hectares.toDouble() * 1000.0);
}

double SettingsHandler::squareMetersToSquareFeet(const QVariant& squareMeters)
{
    return (squareMeters.toDouble() * 10.7639);
}

double SettingsHandler::squareFeetToSquareMeters(const QVariant& squareFeet)
{
    return (squareFeet.toDouble() * 0.0929);
}

double SettingsHandler::squareMetersToAcres(const QVariant& squareMeters)
{
    return (squareMeters.toDouble() * 0.000247105);
}

double SettingsHandler::acresToSquareMeters(const QVariant& acres)
{
    return (acres.toDouble() * 4046.86);
}

double SettingsHandler::squareMetersToSquareMiles(const QVariant& squareMeters)
{
    return (squareMeters.toDouble() * 3.86102e-7);
}

double SettingsHandler::squareMilesToSquareMeters(const QVariant& squareMiles)
{
    return (squareMiles.toDouble() * 258999039.98855);
}

/*************************************************************************************************************
 * @brief               Below functions are responsible for conversion and calculation of values as per speed units.
 * @date                18/01/2020
 * @author              Hemant Suryawanshi
 * @param               value to be converted
 * @return              converted value after calculations.
**************************************************************************************************************/
double SettingsHandler:: meterPerSecondToFeetPerSecond(const QVariant& metersPerSecond){
    return (metersPerSecond.toDouble()*3.28084);
}
double SettingsHandler:: feetPerSecondToMeterPerSecond(const QVariant& feetPerSecond){
    return (feetPerSecond.toDouble()*0.3048);
}

double SettingsHandler::metersPerSecondToMilesPerHour(const QVariant& metersPerSecond)
{
    return (metersPerSecond.toDouble()*2.23694);
}

double SettingsHandler::milesPerHourToMetersPerSecond(const QVariant& milesPerHour)
{
    return (milesPerHour.toDouble()*0.44704);
}

double SettingsHandler::metersPerSecondToKilometersPerHour(const QVariant& metersPerSecond)
{
    return (metersPerSecond.toDouble()*3.6);
}

double SettingsHandler::kilometersPerHourToMetersPerSecond(const QVariant& kilometerPerHour)
{
    return (kilometerPerHour.toDouble()*0.277778);
}

double SettingsHandler::metersPerSecondToKnots(const QVariant& metersPerSecond)
{
    return (metersPerSecond.toDouble()*1.94384);
}

double SettingsHandler::knotsToMetersPerSecond(const QVariant& knots){
    return (knots.toDouble()*0.514444);
}

/*************************************************************************************************************
 * @brief               Below functions are responsible for conversion and calculation of values as per temperature units.
 * @date                18/01/2020
 * @author              Hemant Suryawanshi
 * @param               value to be converted
 * @return              converted value after calculations.
**************************************************************************************************************/
double SettingsHandler::celsiusToFarenheit(const QVariant& celsius)
{
    return (celsius.toDouble() * (9.0 / 5.0) + 32);
}

double SettingsHandler::farenheitToCelsius(const QVariant& farenheit)
{
    return ((farenheit.toDouble() - 32) * (5.0 / 9.0));
}

//****** check the data ******/
double SettingsHandler::setFromUserDistance(double meter){
    if(index==0){
        return  feetToMeters(valueDistance);
    }
    else if(index==1){
        return metersToFeet(valueDistance);
    }
    else{
        return meter;
    }
}

double SettingsHandler::setFromUserArea(double squaremeter){
    if(index==0)
    {
        return squareMetersToSquareFeet (valueArea);
    }
    else if(index==1){
        return squareFeetToSquareMeters (valueArea);
    }
    else if(index==2){
        return squareMetersToSquareKilometers (valueArea);
    }
    else if(index==3){
        return squareMetersToHectares (valueArea);
    }
    else if (index==4){
        return squareMetersToAcres(valueArea);
    }
    else if(index==5){
        return squareMetersToSquareMiles(valueArea);
    }
    else {
        return  squaremeter;
    }
}

double SettingsHandler::setFromUserSpeed(double meterpersecond){
    if (index==0) {
        return meterPerSecondToFeetPerSecond(valueSpeed);
    }
    else if(index==1){
        return feetPerSecondToMeterPerSecond(valueSpeed);
    }
    else if (index==2) {
        return metersPerSecondToMilesPerHour(valueSpeed);
    }
    else if(index==3){
        return metersPerSecondToKilometersPerHour(valueSpeed);
    }
    else if(index==4){
        return  metersPerSecondToKnots(valueSpeed);
    }
    else{
        return meterpersecond;
    }
}

double SettingsHandler::setFromUserTemperature(double celsius){
    if(index==0)
    {
        return farenheitToCelsius(valueTemperature);
    }
    else if(index==1)
    {
        return celsiusToFarenheit(valueTemperature);
    }
    else{
        return celsius;
    }
}
void SettingsHandler::setCameraAction(int index)
{
    if(index == 1)
    {
        m_cameraAction = 1;
    }
    else
    {
        m_cameraAction = 0;
    }
}

bool SettingsHandler::getCameraAction()
{
    return m_cameraAction;
}

void SettingsHandler::setObjectDropAction(int index)
{
    if(index == 1)
    {
        m_objectDrop = 1;
    }
    else
    {
        m_objectDrop = 0;
    }
}

bool SettingsHandler::getObjectDropAction()
{
    return m_objectDrop;
}

void SettingsHandler::setGimbalAction(int value)
{
    if(value == 1)
    {
        m_gimbalAction = 1;
    }
    else
    {
        m_gimbalAction = 0;
    }
}

bool SettingsHandler::getGimbalAction()
{
    return  m_gimbalAction;
}

void SettingsHandler::setDoDelayAction(int value)
{
    if(value == 1)
    {
        m_doDelayAction = 1;
    }
    else
    {
        m_doDelayAction = 0;
    }
}

bool SettingsHandler::getDoDelayAction()
{
    return  m_doDelayAction;
}

/*************************************************************************************************************
 * @brief               Set the camera trigger.
 * @date                23/03/2020
 * @author              Sujata Sirsat
 * @param               int
 * @return              none
**************************************************************************************************************/

void SettingsHandler :: setCameraTriggAtDistance(int cameraTriggerAtDistance )
{
    m_cameraTriggerAtDistance = cameraTriggerAtDistance;
}
/*************************************************************************************************************
 * @brief               Get the value of camera trigger distance.
 * @date                23/03/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              int
**************************************************************************************************************/
int SettingsHandler::getCameraTriggAtDistance()
{
    return  m_cameraTriggerAtDistance;
}

/*************************************************************************************************************
 * @brief               Set the value of mission plan type.
 * @date                23/03/2020
 * @author              Sujata Sirsat
 * @param               int
 * @return              none
**************************************************************************************************************/

void SettingsHandler :: setMissionPlanType(int missionPlanTypeIndex){
    m_missionPlanTypeIndex = missionPlanTypeIndex;
    emit currentMissionChanged();
}
/*************************************************************************************************************
 * @brief               Get the value of mission plan type.
 * @date                23/03/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              int
**************************************************************************************************************/

int SettingsHandler :: getMissionPlanType(){
    return  m_missionPlanTypeIndex;
}

/*************************************************************************************************************
 * @brief               Set the map zoomlevel value.
 * @date                13/05/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              int
**************************************************************************************************************/
void SettingsHandler :: setMapZoomLevel(int zoomLevel){
    m_zoomLevel = zoomLevel;
}
/*************************************************************************************************************
 * @brief               Get the map zoomlevel value.
 * @date                13/05/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              int
**************************************************************************************************************/

int SettingsHandler :: getMapZoomLevel(){
    return  m_zoomLevel;
}
/*************************************************************************************************************
 * @brief               Set the survey camera type valye.
 * @date                18/07/2020
 * @author              Sujata Sirsat
 * @param               int
 * @return              none
**************************************************************************************************************/

void SettingsHandler ::setSurveyCameraType(int surveyCameraTypeIndex)
{
    m_surveyCameraTypeIndex = surveyCameraTypeIndex;
}
/*************************************************************************************************************
 * @brief               Get the survey camera type valye.
 * @date                18/09/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              int
**************************************************************************************************************/

int SettingsHandler :: getSurveyCameraType()
{
    return m_surveyCameraTypeIndex;
}

/*************************************************************************************************************
 * @brief               Set the survey camera name.
 * @date                21/08/2023
 * @author              Pawan Chendhalane
 * @param               QString
 * @return              none
**************************************************************************************************************/

void SettingsHandler :: setSurveyCameraName(QString surveyCameraName)
{
    m_surveyCameraName = surveyCameraName;
}


/*************************************************************************************************************
 * @brief               Get the survey camera name.
 * @date                21/08/2023
 * @author              Pawan Chendhalane
 * @param               none
 * @return              QString
**************************************************************************************************************/

QString SettingsHandler :: getSurveyCameraName()
{
    return m_surveyCameraName;
}
/*************************************************************************************************************
 * @brief               This function is used to set home latitude to local variable.
 * @date                18/09/2020
 * @author              Hemant Suryawanshi
 * @param               latitude value of home GeoCoordinate
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setHomeLatitude(double homeLatitude)
{
    m_homeLatitude = homeLatitude;
}

/*************************************************************************************************************
 * @brief               This function is used to set home longitude to local variable.
 * @date                18/09/2020
 * @author              Hemant Suryawanshi
 * @param               longitude value of home GeoCoordinate
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setHomeLongitude(double homeLongitude)
{
    m_homeLongitude = homeLongitude;
}

/*************************************************************************************************************
 * @brief               This function will return the latitude of home coordinate
 * @date                18/09/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              latitude value of home GeoCoordinate
**************************************************************************************************************/
double SettingsHandler::getHomeLatitude()
{
    return m_homeLatitude;
}

/*************************************************************************************************************
 * @brief               This function will return the longitude of home coordinate
 * @date                18/09/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              longitude value of home GeoCoordinate
**************************************************************************************************************/
double SettingsHandler::getHomeLongitude()
{
    return m_homeLongitude;
}

/*************************************************************************************************************
 * @brief               This function is used to set home longitude to local variable.
 * @date                18/09/2020
 * @author              Hemant Suryawanshi
 * @param               longitude value of home GeoCoordinate
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setHomeLatLongAlt(double homeLatitude,double homeLongitude, double altitude)
{
    m_homeLatitude = homeLatitude;
    m_homeLongitude = homeLongitude;
    m_homeAltitude = altitude;
    emit homeCoordChanged();
}
/*************************************************************************************************************
 * @brief               This function returns vehicle current location.
 * @date                28/07/2022
 * @author              kunal Suryawanshi
 * @param               none
 * @return              none
**************************************************************************************************************/
QGeoCoordinate SettingsHandler::homeLatLong()
{
    QGeoCoordinate coord(m_homeLatitude,m_homeLongitude,m_homeAltitude);
    return coord;
}
/*************************************************************************************************************
 * @brief               This function is used to set Region of interest latitude to local variable.
 * @date                18/09/2020
 * @author              Hemant Suryawanshi
 * @param               Region of interest latitude value of GeoCoordinate
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setROILatitude(double roiLatitude){
    m_roiLatitude = roiLatitude;
}

/*************************************************************************************************************
 * @brief               This function will return the latitude of ROI (Region of Interest) coordinate.
 * @date                18/09/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              latitude of ROI coordinate
**************************************************************************************************************/
double SettingsHandler::getROILatitude(){
    return m_roiLatitude;
}

/*************************************************************************************************************
 * @brief               This function is used to set Region of interest longitude to local variable.
 * @date                18/09/2020
 * @author              Hemant Suryawanshi
 * @param               Region of interest longitude value of GeoCoordinate
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setROILongitude(double roiLongitude){
    m_roiLongitude = roiLongitude;
}

/*************************************************************************************************************
 * @brief               This function will return the longitude of ROI (Region of Interest) coordinate.
 * @date                18/09/2020
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              longitude of ROI coordinate
**************************************************************************************************************/
double SettingsHandler::getROILongitude(){
    return m_roiLongitude;
}

/*************************************************************************************************************
 * @brief               This function is used to set the flag that KML file is loaded or not.
 * @date                02/01/2021
 * @author              Hemant Suryawanshi
 * @param               KML flag
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setLoadKML(int loadKMLVal)
{
    m_loadKML = loadKMLVal;
}


void SettingsHandler::setLoadKMLFence(int loadKMLVal)
{
    m_loadKMLFence = loadKMLVal;
}

/*************************************************************************************************************
 * @brief               This function will return the flag that KML file is loaded or not.
 * @date                02/01/2021
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              KML flag
**************************************************************************************************************/
int SettingsHandler::getLoadKML()
{
    return m_loadKML;
}

int SettingsHandler::getLoadKMLFence()
{
    return m_loadKMLFence;
}

/*************************************************************************************************************
 * @brief               This function will return that current development platform is android or not
 * @date                02/01/2021
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              if current development platform is android then return true else false
**************************************************************************************************************/
bool SettingsHandler::isAndroid()
{
#ifdef Q_OS_ANDROID
    return true;
#else
    return false;
#endif
}

/*************************************************************************************************************
 * @brief               This function is used to set the value of home altitude. Home altitude is altitude
 *                      of home coordinate.
 * @date                25/03/2021
 * @author              Hemant Suryawanshi
 * @param               value of altitude
 * @return              none
**************************************************************************************************************/
void SettingsHandler::setHomeAltitude(double homeAltitude)
{
    m_homeAltitude = homeAltitude;
}

/*************************************************************************************************************
 * @brief               This function will return the value of home altitude.
 * @date                25/03/2021
 * @author              Hemant Suryawanshi
 * @param               none
 * @return              value of altitude
**************************************************************************************************************/
double SettingsHandler::getHomeAltitude()
{
    return m_homeAltitude;
}

void SettingsHandler:: setManualRebootFlag(int manualRebootFlag){
    m_manualRebootFlag = manualRebootFlag;
}

int SettingsHandler:: getManualRebootFlag(){
    return m_manualRebootFlag;
}

void SettingsHandler:: setCoveredDistance(double dist){
    m_coveredDist = dist;
}
double SettingsHandler::getCoveredDistance(){
    return m_coveredDist;
}

/*************************************************************************************************************
* @brief               Set Software Initial Setup Flag into generalSettings.json file
* @author              Sujata Sirsat
* @date                16/12/2021
* @param               int
* @return              none
**************************************************************************************************************/
void SettingsHandler::setSoftwareInitialSetupFlag(int initialSetupFlag){

    m_initialSetupFlag = initialSetupFlag;

    QByteArray val;
#ifdef __android__
    QString fileName(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
    QString fileName("generalSettings.json");
#endif

    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();
        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        QJsonArray array = doc.array();
        QJsonObject jsonRootObj = array[4].toObject();
        jsonRootObj["initialSetupFlag"] = initialSetupFlag;
        array.replace(4, jsonRootObj);
        QJsonDocument doc2(array);
        if(file.open(QFile::WriteOnly)){
            file.write(doc2.toJson());
            file.close();
        }
        else {
        }
    }
    else
    {
    }
}



/*************************************************************************************************************
* @brief               Get Software Initial Setup Flag from generalSettings.json file
* @author              Sujata Sirsat
* @date                16/12/2021
* @param               none
* @return              int
**************************************************************************************************************/
int SettingsHandler::getSoftwareInitialSetupFlag(){

    QByteArray val;
#ifdef __android__
    QString fileName(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
    QString fileName("generalSettings.json");
#endif

    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();

        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        QJsonArray array = doc.array();
        QJsonObject jsonRootObj = array[4].toObject();
        m_initialSetupFlag = jsonRootObj.value("initialSetupFlag").toInt();
    }
    else
    {
        m_initialSetupFlag = 0;
    }
    return m_initialSetupFlag;
}

/*************************************************************************************************************
* @brief               Get Software Version Number from generalSettings.json file
* @author              Sujata Sirsat
* @date                16/12/2021
* @param               none
* @return              QString
**************************************************************************************************************/
QString SettingsHandler::getSoftwareVersionFlag(){

    QByteArray val;

#ifdef __android__
    QString fileName(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
    QString fileName("generalSettings.json");
#endif

    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();

        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        QJsonArray array = doc.array();
        QJsonObject jsonRootObj = array[5].toObject();
        m_versionNumber = jsonRootObj.value("versionNumber").toString();
    }
    else
    {
        m_versionNumber = "0";
    }
    return m_versionNumber;
}


/*************************************************************************************************************
* @brief               This function is used to read the CameraConfig.json file.
* @author              Snehal Jadhav
* @date                19/02/2022
* @param               none
* @return              none
**************************************************************************************************************/
QJsonArray SettingsHandler::readCameraConfigData(){
    QByteArray val;
    QJsonObject jsonRootObj;
    QJsonArray tempArray,tempArray1;
    QString fileName = ":/LocalFiles/CameraConfig.json";
    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();
        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        jsonRootObj = doc.object();
        tempArray = jsonRootObj.value("cameras").toArray();
    }

    fileName = "NewCamera.json";
    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();
        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        jsonRootObj = doc.object();
        tempArray1 = jsonRootObj.value("cameras").toArray();
    }
    if(tempArray1.size() > 0)
    {
        for(const QJsonValue& value : tempArray1)
        {
            tempArray.append(value);
        }
    }
    return tempArray;

}

/*************************************************************************************************************
* @brief               This function is used to save the user through Camera details
* @author              Pawan Chendhalane
* @date                21/08/2023
* @param               none
* @return              none
**************************************************************************************************************/
void SettingsHandler::newCameraValues(QString name, QString sensorHeight, QString sensorWidth, QString focalLength, QString imageHeight, QString imageWidth)
{
    if (name.isEmpty()) {
        return;
    }
    QJsonArray camArray = readCameraConfigData();

    for (const QJsonValue& value : camArray) {
        QJsonObject obj = value.toObject();
        if (obj["name"].toString() == name) {
            emit camNameSignals();
            return;
        }
    }
    //    const QString planName = SelectPlanBackend::getInstance()->getPlanName();
    //    if (planName.isEmpty()) {
    //        return;
    ////    }
    //    const QString workspaceDir = "AeroGCSWorkspace/";
    const QString reportPath = "NewCamera.json";
    //    QDir planDir(workspaceDir);
    //    if (!planDir.exists() && !planDir.mkpath(".")) {
    //        return;
    //    }
    emit camNameAddSignals();
    // Check if the report file exists, and if not, create it

    if (!QFile::exists(reportPath)) {
        QFile newReportFile(reportPath);
        if (!newReportFile.open(QFile::WriteOnly)) {
            //qDebug() << "Failed to create report file.";
            return;
        }
        newReportFile.write("{}"); // Write an empty JSON object to the file
        newReportFile.close();
    }

    // Read the existing JSON file
    QFile jsonReportFile(reportPath);
    if (!jsonReportFile.open(QFile::ReadWrite)) {
       // qDebug() << "Failed to open report file for reading and writing.";
        return;
    }
    QJsonParseError reportParseError{};
    QJsonDocument doc = QJsonDocument::fromJson(jsonReportFile.readAll(), &reportParseError);
    if (doc.isNull() || !doc.isObject()) {
        qWarning() << "Error loading report JSON:" << reportParseError.errorString() << "@" << reportParseError.offset;
        return;
    }
    jsonReportFile.close();
    // Get the root object (an array of camera details)
    QJsonArray cameraArray = doc.object().value("cameras").toArray();

    // Create a new camera object
    QJsonObject camJsonObj;
    camJsonObj.insert("name", name);
    camJsonObj.insert("sensor_height", sensorHeight);
    camJsonObj.insert("sensor_width", sensorWidth);
    camJsonObj.insert("focal_length", focalLength);
    camJsonObj.insert("image_height", imageHeight);
    camJsonObj.insert("image_width", imageWidth);
    cameraArray.append(camJsonObj);
    // Update the root object with the new array
    QJsonObject rootObject;
    rootObject.insert("cameras", cameraArray);
    QJsonDocument updatedDoc(rootObject);
    // Write the updated JSON document to the file
    if (!jsonReportFile.open(QFile::Truncate | QFile::WriteOnly)) {
        return;
    }

    jsonReportFile.write(updatedDoc.toJson());
    jsonReportFile.close();
}

void SettingsHandler:: setPlaneFlightMinSpeed(double speed){
    m_planeMinSpeed = speed;
}

double SettingsHandler::getPlaneFlightMinSpeed(){
    return m_planeMinSpeed;
}

void SettingsHandler:: setPlaneFlightMaxSpeed(double speed){
    m_planeMaxSpeed = speed;
}

double SettingsHandler::getPlaneFlightMaxSpeed(){
    return m_planeMaxSpeed;
}

void SettingsHandler:: setVehicleTypeFromUI(int index){
    if(index == 0){
        m_setVehicleType = "QuadCopter";
    }
    else if(index == 1){
        m_setVehicleType = "Plane";
    }
    else if(index == 2){
        m_setVehicleType =  "QuadPlane";
    }
}

void SettingsHandler::setVehicleTypeFromMissionStat(QString vehicleType){
    m_setVehicleType = vehicleType;
}

QString SettingsHandler::getVehicleTypeSetFromUI(){
    return m_setVehicleType;
}

QString SettingsHandler::getCurrentTeamName(){

    QByteArray val;

#ifdef __android__
    QString fileName(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
    QString fileName("generalSettings.json");
#endif

    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();

        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        QJsonArray array = doc.array();
        QJsonObject jsonRootObj = array[2].toObject();
        m_currentTeam = jsonRootObj.value("defaultTeam").toString();
    }
    else
    {
        m_currentTeam = "";
    }
    return m_currentTeam;
}

void SettingsHandler:: saveCurrentTeamName(QString teamName){
    m_currentTeam = teamName;

    QByteArray val;

#ifdef __android__
    QString fileName(MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json");
#else
    QString fileName("generalSettings.json");
#endif

    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();
        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        QJsonArray array = doc.array();
        QJsonObject jsonRootObj = array[2].toObject();
        jsonRootObj["defaultTeam"] = m_currentTeam;
        array.replace(2, jsonRootObj);
        QJsonDocument doc2(array);
        if(file.open(QFile::WriteOnly)){
            file.write(doc2.toJson());
            file.close();
        }
        else {
            qDebug() << "Unable to open file";
        }
    }
    else
    {
        qDebug() << " general settings file not exits" << endl;
    }
}


void SettingsHandler:: setTakeOffAltitude(double alt){
    m_takeOffAlt = alt;
}
double SettingsHandler:: getTakeOffAltitude(){
    return m_takeOffAlt;
}


void SettingsHandler:: setLandAltitude(double alt){
    m_landAlt = alt;
}
double SettingsHandler:: getLandAltitude(){
    return m_landAlt;
}

void SettingsHandler:: setTakeOffCoord(QGeoCoordinate takeOffCoord,QGeoCoordinate extraCoord){
    m_takeOffCoord = takeOffCoord;
    m_takeoddExtraCoord = extraCoord;
}

QGeoCoordinate SettingsHandler:: getTakeOffCoord(){
    return m_takeOffCoord;
}

QGeoCoordinate SettingsHandler :: getTakeoffEntryCoord(){
    return m_takeoddExtraCoord;
}

void SettingsHandler::setLandCoord(QGeoCoordinate landCoord){
    m_landCoord = landCoord;
}

QGeoCoordinate SettingsHandler::getLandCoord(){
    return m_landCoord;
}

void SettingsHandler::setLandAltCoord(QGeoCoordinate landAltCoord){
    m_landAltCoord = landAltCoord;
}

QGeoCoordinate SettingsHandler::getLandAltCoord(){
    return m_landAltCoord;
}

QList<QGeoCoordinate> SettingsHandler::vtolSequenceCoords()
{
    QList<QGeoCoordinate> vtolSequenceCoords;
    vtolSequenceCoords.clear();
    vtolSequenceCoords.append(m_takeOffCoord);
    vtolSequenceCoords.append(m_takeoddExtraCoord);
    vtolSequenceCoords.append(m_landAltCoord);
    vtolSequenceCoords.append(m_landCoord);
    return vtolSequenceCoords;
}

void SettingsHandler::setTakeoffPoint(QGeoCoordinate homecoord)
{
    m_homecoord = homecoord;
}

QGeoCoordinate SettingsHandler::getTakeoffPoint(){
    return m_homecoord;
}
//***********CameraName*****************************
void SettingsHandler::setCameraValue(const QString &key, const QVariant &value) {
    m_camsettings.setValue(key, value);
}

QVariant SettingsHandler::getCameraValue(const QString &key, const QVariant &defaultValue) const {
    return m_camsettings.value(key, defaultValue);
}

//***********SensorHeight*****************************
void SettingsHandler::setSHValue(const QString &key, const QVariant &value) {
    m_sensorHeight.setValue(key, value);
}

QVariant SettingsHandler::getSHValue(const QString &key, const QVariant &defaultValue) const {
    return m_sensorHeight.value(key, defaultValue);
}

//***********SensorWidth*****************************
void SettingsHandler::setSWValue(const QString &key, const QVariant &value) {
    m_sensoeWidth.setValue(key, value);
}

QVariant SettingsHandler::getSWValue(const QString &key, const QVariant &defaultValue) const {
    return m_sensoeWidth.value(key, defaultValue);
}

//***********FocalLength*****************************
void SettingsHandler::setFLValue(const QString &key, const QVariant &value) {
    m_sFocalLength.setValue(key, value);
}

QString SettingsHandler::getFLValue(const QString &key, const QVariant &defaultValue) const {
    return m_sFocalLength.value(key, defaultValue).toString();
}

// bool SettingsHandler::loadMapSettFile()
// {
//     QFile file("mapPath.json");
//     if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
//         return false;
//     }

//     QByteArray jsonData = file.readAll();
//     file.close();
//     m_vectorMapList.clear();
//     m_rasterMapList.clear();

//     QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData);
//     m_jsonMapsDocument = jsonDocument;
//     if (jsonDocument.isArray()) {
//         QJsonArray jsonArray = jsonDocument.array();

//         QString jsonValue;
//         QString tifValue;
//         QString shpValue;

//         for (const QJsonValue &value : jsonArray) {
//             if (value.isObject()) {
//                 QJsonObject jsonObject = value.toObject();
//                 QString type = jsonObject["type"].toString();
//                 bool enabled = jsonObject["enabled"].toBool();
//                 QString name = jsonObject["name"].toString();

//                 if (enabled) {
//                     QString path = jsonObject["path"].toString();
//                     if (type == "tif") {
//                         tifValue = path;
//                         m_rasterMapList.append(name);
//                     } else if (type == "shp" || type.contains("json")) {
//                         shpValue = path;
//                         m_vectorMapList.append(name);
//                     }
//                 }
//             }
//         }
//         m_rasterMapList.prepend("None");
//         m_vectorMapList.prepend("None");
//         emit selectedMapsLoaded();

//         return true;
//     }

//     return false;
// }

bool SettingsHandler::loadMapSettFile()
{
    QFile file("mapPath.json");
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        return false;
    }

    QByteArray jsonData = file.readAll();
    file.close();
    m_vectorMapList.clear();
    m_rasterMapList.clear();

    QJsonParseError mapLoadParseError{};
    QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData, &mapLoadParseError);
    if (jsonDocument.isNull()) {
        qWarning() << "Error loading map settings JSON:" << mapLoadParseError.errorString() << "@" << mapLoadParseError.offset;
        return false;
    }
    m_jsonMapsDocument = jsonDocument;
    if (jsonDocument.isArray()) {
        QJsonArray jsonArray = jsonDocument.array();

        for (const QJsonValue &value : jsonArray) {
            if (value.isObject()) {
                QJsonObject jsonObject = value.toObject();
                QString type = jsonObject["type"].toString();
                bool enabled = jsonObject["enabled"].toBool();
                QString name = jsonObject["name"].toString();

                // Always add the map name to the respective list based on its type.
                if (type == "tif") {
                    m_rasterMapList.append(name);
                } else if (type == "shp" || type.contains("json")) {
                    m_vectorMapList.append(name);
                }
            }
        }
        m_rasterMapList.prepend("None");
        m_vectorMapList.prepend("None");
        emit selectedMapsLoaded();

        return true;
    }

    return false;
}



// Function to update the status of a specific `shp` file
bool SettingsHandler::updateShpFileStatus(const QString &selectedMap) {
    QFile file("mapPath.json");
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        qDebug() << "Failed to open file.";
        return false;
    }

    QByteArray jsonData = file.readAll();
    file.close();

    QJsonParseError shpParseError{};
    QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData, &shpParseError);
    if (jsonDocument.isNull()) {
        qWarning() << "Error parsing SHP JSON:" << shpParseError.errorString() << "@" << shpParseError.offset;
        return false;
    }
    if (!jsonDocument.isArray()) {
        qDebug() << "JSON is not an array.";
        return false;
    }

    QJsonArray jsonArray = jsonDocument.array();

    for (int i = 0; i < jsonArray.size(); ++i) {
        QJsonObject jsonObject = jsonArray[i].toObject();
        QString type = jsonObject["type"].toString();
        QString name = jsonObject["name"].toString();

        if (type == "shp") {
            if (name == selectedMap) {
                bool currentEnabled = jsonObject["enabled"].toBool();
                jsonObject["enabled"] = !currentEnabled; // Toggle the enabled status
                qDebug() << "Toggled enabled status for shp map:" << name << ", New enabled status:" << !currentEnabled;
            } else {
                jsonObject["enabled"] = false; // Disable other `shp` maps
                qDebug() << "Disabled shp map:" << name;
            }
            jsonArray[i] = QJsonValue(jsonObject); // Update the array
        }
    }

    QFile saveFile("mapPath.json");
    if (!saveFile.open(QIODevice::WriteOnly | QIODevice::Text)) {
        qDebug() << "Failed to open file for writing.";
        return false;
    }

    QJsonDocument updatedJsonDocument(jsonArray);
    saveFile.write(updatedJsonDocument.toJson());
    saveFile.close();

    qDebug() << "Shp file status updated successfully.";
    return true;
}

// Function to update the status of a specific `tif` file
bool SettingsHandler::updateTiffFileStatus(const QString &selectedMap) {
    QFile file("mapPath.json");
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        qDebug() << "Failed to open file.";
        return false;
    }

    QByteArray jsonData = file.readAll();
    file.close();

    QJsonParseError tiffParseError{};
    QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData, &tiffParseError);
    if (jsonDocument.isNull()) {
        qWarning() << "Error parsing TIFF JSON:" << tiffParseError.errorString() << "@" << tiffParseError.offset;
        return false;
    }
    if (!jsonDocument.isArray()) {
        qDebug() << "JSON is not an array.";
        return false;
    }

    QJsonArray jsonArray = jsonDocument.array();

    for (int i = 0; i < jsonArray.size(); ++i) {
        QJsonObject jsonObject = jsonArray[i].toObject();
        QString type = jsonObject["type"].toString();
        QString name = jsonObject["name"].toString();

        if (type == "tif") {
            if (name == selectedMap) {
                bool currentEnabled = jsonObject["enabled"].toBool();
                jsonObject["enabled"] = !currentEnabled; // Toggle the enabled status
                qDebug() << "Toggled enabled status for tif map:" << name << ", New enabled status:" << !currentEnabled;
            } else {
                jsonObject["enabled"] = false; // Disable other `tif` maps
                qDebug() << "Disabled tif map:" << name;
            }
            jsonArray[i] = QJsonValue(jsonObject); // Update the array
        }
    }

    QFile saveFile("mapPath.json");
    if (!saveFile.open(QIODevice::WriteOnly | QIODevice::Text)) {
        qDebug() << "Failed to open file for writing.";
        return false;
    }

    QJsonDocument updatedJsonDocument(jsonArray);
    saveFile.write(updatedJsonDocument.toJson());
    saveFile.close();

    qDebug() << "Tiff file status updated successfully.";
    return true;
}

bool SettingsHandler::updateMapEnabledStatus(const QString &selectedMap)
{
    QFile file("mapPath.json");
    qDebug() << "Opening file: mapPath.json";

    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        qDebug() << "Failed to open file.";
        return false;
    }

    QByteArray jsonData = file.readAll();
    file.close();
    qDebug() << "File loaded successfully. Processing JSON data.";

    QJsonParseError mapToggleParseError{};
    QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData, &mapToggleParseError);
    if (jsonDocument.isNull()) {
        qWarning() << "Error parsing map toggle JSON:" << mapToggleParseError.errorString() << "@" << mapToggleParseError.offset;
        return false;
    }
    if (!jsonDocument.isArray()) {
        qDebug() << "JSON is not an array.";
        return false;
    }

    QJsonArray jsonArray = jsonDocument.array();
    QStringList selectedTypes; // To store types of selected maps
    bool mapFound = false;

    // Find the types of the selected map
    for (const QJsonValue &value : jsonArray) {
        QJsonObject jsonObject = value.toObject();
        QString name = jsonObject["name"].toString();
        if (name == selectedMap) {
            QString type = jsonObject["type"].toString();
            if (!selectedTypes.contains(type)) {
                selectedTypes.append(type);
            }
            mapFound = true;
        }
    }

    if (!mapFound) {
        qDebug() << "Map with name" << selectedMap << "not found.";
        return false;
    }

    // Update enabled status for maps of the selected types
    for (int i = 0; i < jsonArray.size(); ++i) {
        QJsonObject jsonObject = jsonArray[i].toObject();
        QString type = jsonObject["type"].toString();
        QString name = jsonObject["name"].toString();

        if (selectedTypes.contains(type)) {
            if (name == selectedMap) {
                // Toggle enabled status for the selected map
                bool currentEnabled = jsonObject["enabled"].toBool();
                jsonObject["enabled"] = !currentEnabled;
                qDebug() << "Toggled enabled status for map:" << name << ", New enabled status:" << !currentEnabled;
            } else {
                // Disable other maps of the same type
                jsonObject["enabled"] = false;
                qDebug() << "Disabled map:" << name;
            }
            jsonArray[i] = QJsonValue(jsonObject); // Update the array
        }
    }

    // Save the modified JSON back to the file
    QFile saveFile("mapPath.json");
    if (!saveFile.open(QIODevice::WriteOnly | QIODevice::Text)) {
        qDebug() << "Failed to open file for writing.";
        return false;
    }

    QJsonDocument updatedJsonDocument(jsonArray);
    saveFile.write(updatedJsonDocument.toJson());
    saveFile.close();

    qDebug() << "File updated successfully with the new enabled statuses.";
    return true;
}



// bool SettingsHandler::updateMapEnabledStatus(const QString &selectedMap)
// {
//     QFile file("mapPath.json");
//     qDebug() << "Opening file: mapPath.json";

//     if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
//         qDebug() << "Failed to open file.";
//         return false;
//     }

//     QByteArray jsonData = file.readAll();
//     file.close();
//     qDebug() << "File loaded successfully. Processing JSON data.";

//     QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData);
//     if (!jsonDocument.isArray()) {
//         qDebug() << "JSON is not an array.";
//         return false;
//     }

//     QJsonArray jsonArray = jsonDocument.array();
//     QString selectedType;
//     bool mapFound = false;

//     // Find the type of the selected map
//     for (const QJsonValue &value : jsonArray) {
//         QJsonObject jsonObject = value.toObject();
//         QString name = jsonObject["name"].toString();
//         if (name == selectedMap) {
//             selectedType = jsonObject["type"].toString();
//             mapFound = true;
//             break;
//         }
//     }

//     if (!mapFound) {
//         qDebug() << "Map with name" << selectedMap << "not found.";
//         return false;
//     }

//     // Update enabled status for maps of the same type
//     for (int i = 0; i < jsonArray.size(); ++i) {
//         QJsonObject jsonObject = jsonArray[i].toObject();
//         QString type = jsonObject["type"].toString();
//         QString name = jsonObject["name"].toString();

//         if (type == selectedType) {
//             if (name == selectedMap && type == "tif") {
//                 // Toggle enabled status for the selected map
//                 bool currentEnabled = jsonObject["enabled"].toBool();
//                 jsonObject["enabled"] = !currentEnabled;
//                 qDebug() << "Toggled enabled status for map:" << name << ", New enabled status:" << !currentEnabled;
//             } else {
//                 // Disable other maps of the same type
//                 jsonObject["enabled"] = false;
//                 qDebug() << "Disabled map:" << name;
//             }
//             jsonArray[i] = QJsonValue(jsonObject); // Update the array
//         }
//     }

//     // Save the modified JSON back to the file
//     QFile saveFile("mapPath.json");
//     if (!saveFile.open(QIODevice::WriteOnly | QIODevice::Text)) {
//         qDebug() << "Failed to open file for writing.";
//         return false;
//     }

//     QJsonDocument updatedJsonDocument(jsonArray);
//     saveFile.write(updatedJsonDocument.toJson());
//     saveFile.close();

//     qDebug() << "File updated successfully with the new enabled status.";
//     return true;
// }

QStringList SettingsHandler::getRasterMaps()
{
    return m_rasterMapList;
}

QStringList SettingsHandler::getVectorMaps()
{
    return m_vectorMapList;
}

QString SettingsHandler::getMapPath(QString nm)
{
    if (m_jsonMapsDocument.isArray()) {
        QJsonArray jsonArray = m_jsonMapsDocument.array();

        for (const QJsonValue &value : jsonArray) {
            if (value.isObject()) {
                QJsonObject jsonObject = value.toObject();
                bool enabled = jsonObject["enabled"].toBool();
                QString name = jsonObject["name"].toString();

                if (enabled) {
                    QString path = jsonObject["path"].toString();

                    if (name == nm) {
                        emit mapPathChanged(path);
                        return path;
                    }
                }
            }
        }
    }
    return "";
}
void SettingsHandler::addLocation(double latitude, double longitude, const QString& timestamp) {
    LocationData data{latitude, longitude, timestamp};
    locationData.append(data);
}

void SettingsHandler::saveToCSV() {
    const QString filepath = QDir::homePath() + "/Downloads/Report.csv";
    QFile file(filepath);
    if (file.open(QIODevice::Append | QIODevice::Text)) {
        QTextStream stream(&file);

        if (file.size() == 0) {
            stream << "Latitude,Longitude,Timestamp\n";
        }

        for (const LocationData& data : locationData) {
            stream << QString::number(data.latitude, 'g', 10) << ","
                   << QString::number(data.longitude, 'g', 10) << ","
                   << data.timestamp << "\n";
        }
        file.close();
    }
}

QString SettingsHandler::detectScreenResolution() {
    QScreen *screen = QGuiApplication::primaryScreen();
    if (screen) {
        QSize screenSize = screen->size();
        return QString("%1x%2").arg(screenSize.width()).arg(screenSize.height());
    }
    qDebug() << "Failed to detect screen resolution. Using default resolution.";
    return "1920x1080"; // Default resolution if detection fails
}

/*************************************************************************************************************
* @brief               This function is used to start Recording for window screen
* @author              Pawan Chendhalane
* @date                23/08/2024
* @param               none
* @return              none
**************************************************************************************************************/

void SettingsHandler::startRecording() {
    if (ffmpegProcess->state() == QProcess::NotRunning) {
        outputFilePath = LiveTracker::getInstance()->generateOutputFilePath();  //generateOutputFilePath();
        if (outputFilePath.isEmpty()) {
            qDebug() << "Failed to generate output file path. Recording aborted.";
            return;
        }
        QString resolution = detectScreenResolution();
        QStringList arguments;
        arguments << "-video_size" << resolution
                  << "-framerate" << "30"
                  << "-f" << "gdigrab"
                  << "-i" << "desktop"
                  << "-vcodec" << "libx264"
                  << "-preset" << "fast"  // Use a more balanced preset
                  << "-pix_fmt" << "yuv420p"  // Ensures compatibility with more players
                  << "-movflags" << "+faststart"  // Optimizes for streaming
                  << outputFilePath;
        ffmpegProcess->start("ffmpeg", arguments);
        if (!ffmpegProcess->waitForStarted()) {
            qDebug() << "Failed to start screen recording process. Error:" << ffmpegProcess->errorString();
        }
    } else {
        qDebug() << "Recording is already in progress.";
    }
}
/*************************************************************************************************************
* @brief               This function is used to stop Recording for window screen
* @author              Pawan Chendhalane
* @date                23/08/2024
* @param               none
* @return              none
**************************************************************************************************************/

void SettingsHandler::stopRecording() {
    if (ffmpegProcess->state() == QProcess::Running) {
        ffmpegProcess->write("q");  // Gracefully stop FFmpeg
        ffmpegProcess->waitForFinished();
        qDebug() << "Video saved to:" << outputFilePath;
    } else {
        qDebug() << "No recording is active.";
    }
}
/*************************************************************************************************************
* @brief               This function is used to match the video file name and flight logs name
* @author              Pawan Chendhalane
* @date                23/08/2024
* @param               none
* @return              none
**************************************************************************************************************/


QString SettingsHandler::findMatchingVideoFile(const QString &directory, const QString &planNameLabel) {
    QDir dir(directory);
    if (!dir.exists()) {
        return "";
    }

    QString pattern = planNameLabel;
    QFileInfoList files = dir.entryInfoList(QStringList() << pattern, QDir::Files);

    for (const QFileInfo &file : files) {
        if (file.fileName().contains(planNameLabel)) {
            return file.absoluteFilePath();
        }
    }
    return "";
}

QString SettingsHandler::findVideo(const QString &planNameLabel) {
    return findMatchingVideoFile(QDir::currentPath() + "/MissionRecording/", planNameLabel);
}
QString SettingsHandler::findMatchingImageFile(const QString &directory, const QString &fileName) {
    QDir dir(directory);
    if (!dir.exists()) {
        qDebug() << "Directory does not exist:" << directory;
        return "";
    }

    qDebug() << "Searching for file in directory:" << directory << "with file name:" << fileName;

    // List all files in the directory for debugging
    QFileInfoList files = dir.entryInfoList(QDir::Files);
    qDebug() << "Files in directory:" << directory;
    for (const QFileInfo &file : files) {
        qDebug() << file.fileName();  // List all files found
    }

    // Check if any file matches exactly with the provided fileName
    for (const QFileInfo &file : files) {
        qDebug() << "Checking file:" << file.fileName();
        if (file.fileName() == fileName) {
            qDebug() << "Found matching file:" << file.absoluteFilePath();
            return file.absoluteFilePath();
        }
    }
    qDebug() << "No matching file found for:" << fileName;
    return "";
}

QString SettingsHandler::findImage(const QString &fileName) {
    QString directory = QDir::currentPath() + "/MissionScreenshots/";
    QString filePath = findMatchingImageFile(directory, fileName);

    if (!filePath.isEmpty()) {
        qDebug() << "Found image file path:" << filePath;
        return QUrl::fromLocalFile(filePath).toString();  // Convert to a file URL
    }

    qDebug() << "Image file not found for:" << fileName;
    return "";
}
bool SettingsHandler::isRecording() const {
    return ffmpegProcess->state() == QProcess::Running;
}


void SettingsHandler::setWindow(QQuickWindow *window) {
    m_window = window;
}

void SettingsHandler::captureScreenshot() {
    if (!m_window) {
        qWarning() << "No window set. Cannot capture screenshot.";
        return;
    }
    qDebug() << "Generating output file path for screenshot...";
    QString filePath = LiveTracker::getInstance()->generateImageOutputFilePath(); // Update the path as needed
    qDebug() << "Output file path generated:" << filePath;

    QScreen *screen = m_window->screen();
    if (!screen) {
        qWarning() << "Unable to get screen from window.";
        return;
    }

    qDebug() << "Grabbing window content...";
    QPixmap pixmap = screen->grabWindow(m_window->winId());
    if (pixmap.isNull()) {
        qWarning() << "Failed to grab window. Pixmap is null.";
        return;
    }

    qDebug() << "Pixmap grabbed successfully. Converting to QImage...";
    QImage screenshot = pixmap.toImage();
    if (!screenshot.save(filePath)) {
        qWarning() << "Failed to save screenshot to:" << filePath;
    } else {
        qDebug() << "Screenshot saved successfully to:" << filePath;
    }
}

void SettingsHandler::setFenceArea(double missionFenceArea)
{
    m_fenceArea = missionFenceArea;
}

double SettingsHandler::getFenceArea()
{
    return m_fenceArea;
}

void SettingsHandler::setSavedComboBox(const QString &key, const QVariant &value) {
    QSettings settings;
    settings.setValue(key, value);
}

QVariant SettingsHandler::getSavedComboBox(const QString &key) const {
    QSettings settings;
    return settings.value(key);
}

void SettingsHandler::setSavedComboBoxIndex(const QString &key, int index) {
    QSettings settings;
    settings.setValue(key + "_index", index);  // Store the index with a unique key
}

int SettingsHandler::getSavedComboBoxIndex(const QString &key) const {
    QSettings settings;
    return settings.value(key + "_index", 0).toInt();  // Return 0 if not found (default)
}

void SettingsHandler::setSavedComboBoxText(const QString &key, const QString &text) {
    QSettings settings;
    settings.setValue(key + "_text", text);  // Store the text with a unique key
}

QString SettingsHandler::getSavedComboBoxText(const QString &key) const {
    QSettings settings;
    return settings.value(key + "_text", "").toString();  // Return empty string if not found (default)
}
