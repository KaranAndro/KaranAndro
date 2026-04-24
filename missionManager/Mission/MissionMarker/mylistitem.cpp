#include "mylistitem.h"
#include "RPAConf/settingshandler.h"

QString MyListItem::getGimbalPitch() const
{
    return m_gimbalPitch;
}

void MyListItem::setCoordType(const QString &coordType)
{
    m_coordType = coordType;
}

void MyListItem::setGimbalPitch(const QString &gimbalPitch)
{
    m_gimbalPitch = gimbalPitch;
}

QString MyListItem::getCameraAction() const
{
    return m_cameraAction;
}

void MyListItem::setCameraAction(const QString &cameraAction)
{
    m_cameraAction = cameraAction;
}

QString MyListItem::getObjectDropAction() const
{
    return m_objectDrop;
}
void MyListItem::setObjectDropAction(const QString &objectDrop)
{
    m_objectDrop = objectDrop;
}

QString MyListItem::getGimbalYaw() const
{
    return m_gimbalYaw;
}

void MyListItem::setGimbalYaw(const QString &gimbalYaw)
{
    m_gimbalYaw = gimbalYaw;
}

QString MyListItem::getGimbalRoll() const
{
    return m_gimbalRoll;
}

void MyListItem::setGimbalRoll(const QString &gimbalRoll)
{
    m_gimbalRoll = gimbalRoll;
}

QString MyListItem::getDoDelay() const
{
    return m_doDelay;
}

void MyListItem::setDoDelay(const QString &doDelay)
{
    m_doDelay = doDelay;
}

MyListItem::MyListItem(){

}
QString MyListItem::getLatitude() const {
    return m_latitude;
}
void MyListItem::setLatitude(const QString &latitude) {
    m_latitude = latitude;
}
QString MyListItem::getLongitude() const {
    return m_longitude;
}
void MyListItem::setLongitude(const QString &longitude) {
    m_longitude = longitude;
}

void MyListItem::setIndex(const  QString &index){
    m_index = index;
}
QString MyListItem::getIndex() const{
    return m_index;
}

void MyListItem :: setAltitude(const  QString &missionAltitude, int altUnit){
    if(altUnit == 0)
    {
        m_missionAltitude = missionAltitude;
        m_fileAltitude = missionAltitude;
    }
    if(altUnit == 1)
    {
        m_missionAltitude = QString::number(SettingsHandler::getInstance()->convertFeetsIntoMeters(missionAltitude.toDouble()));
        m_fileAltitude = QString::number(SettingsHandler::getInstance()->convertFeetsIntoMeters(missionAltitude.toDouble()));
    }
}

QString MyListItem :: getAltitude() const{

    QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
    QString altitudeToReturn = m_missionAltitude;

    if (altUnit == "fts") {
        altitudeToReturn = QString::number(SettingsHandler::getInstance()->convertMetersIntoFeets("fts", m_missionAltitude.toDouble()));
    }

    return altitudeToReturn;
}

QString MyListItem :: getCoordType() const{
    return m_coordType;
}

QString MyListItem::getFileAltitude() const
{
    return m_fileAltitude;
}

void MyListItem :: setMissionSpeed(const  QString &missionSpeed, int speedUnit){
    if(speedUnit == 0)
    {
        m_missionSpeed = missionSpeed;
        m_fileSpeed = missionSpeed;
    }
    if(speedUnit == 1)
    {
        m_missionSpeed = QString::number(SettingsHandler::getInstance()->feetPerSecondToMeterPerSecond(missionSpeed));
        m_fileSpeed = QString::number(SettingsHandler::getInstance()->feetPerSecondToMeterPerSecond(missionSpeed));
    }
    if(speedUnit == 2)
    {
        m_missionSpeed = QString::number(SettingsHandler::getInstance()->milesPerHourToMetersPerSecond(missionSpeed));
        m_fileSpeed = QString::number(SettingsHandler::getInstance()->milesPerHourToMetersPerSecond(missionSpeed));
    }
    if(speedUnit == 3)
    {
        m_missionSpeed = QString::number(SettingsHandler::getInstance()->kilometersPerHourToMetersPerSecond(missionSpeed));
        m_fileSpeed = QString::number(SettingsHandler::getInstance()->kilometersPerHourToMetersPerSecond(missionSpeed));
    }
    if(speedUnit == 4)
    {
        m_missionSpeed = QString::number(SettingsHandler::getInstance()->knotsToMetersPerSecond(missionSpeed));
        m_fileSpeed = QString::number(SettingsHandler::getInstance()->knotsToMetersPerSecond(missionSpeed));
    }
}

QString MyListItem :: getMissionSpeed() const{
    int speedUnit =  SettingsHandler::getInstance()->getSpeedUnit();
    QString speedToReturn = m_missionSpeed;
    if(speedUnit == 0)
    {
        speedToReturn = speedToReturn;
    }
    if(speedUnit == 1)
    {
        speedToReturn = QString::number(SettingsHandler::getInstance()->convertMPSIntoFPS(speedToReturn.toDouble()));
    }
    if(speedUnit == 2)
    {
        speedToReturn = QString::number(SettingsHandler::getInstance()->convertMPSIntoMPH(speedToReturn.toDouble()));
    }
    if(speedUnit == 3)
    {
        speedToReturn = QString::number(SettingsHandler::getInstance()->convertMPSIntoKMPH(speedToReturn.toDouble()));
    }
    if(speedUnit == 4)
    {
        speedToReturn = QString::number(SettingsHandler::getInstance()->convertMPSIntoKnots(speedToReturn.toDouble()));
    }

    return speedToReturn;
}

QString MyListItem::getFileSpeed() const
{
    return m_fileSpeed;
}
