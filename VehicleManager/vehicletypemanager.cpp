
#include "vehicletypemanager.h"
#include "mainwindowglobalcontext.h"

VehicleTypeManager::VehicleTypeManager(QObject *parent) : QObject(parent)
{

}

VehicleTypeManager* VehicleTypeManager::m_instance;

VehicleTypeManager* VehicleTypeManager::getInstance()
{
    if (VehicleTypeManager::m_instance == nullptr)
    {
        VehicleTypeManager::m_instance = new VehicleTypeManager(nullptr);
    }
    return VehicleTypeManager::m_instance;
}
void VehicleTypeManager ::setVehicleType(QString vehicleType){
    if(QString(vehicleType).contains(LocalStrings::getInstance()->getLocalTextValue("arduPlane"))){
        m_firmwareType = LocalStrings::getInstance()->getLocalTextValue("arduPlane");
    }
    else if(QString(vehicleType).contains("AgPilot")){
        m_firmwareType = "AgPilot";
    }

}


void VehicleTypeManager ::setVehicleType(){
    QString vType = "";
    if(m_firmwareType == LocalStrings::getInstance()->getLocalTextValue("arduPlane")){

        if(!(m_firmwareType.contains("Plane") && m_vehicleType.contains("Plane"))){
             emit vehicleChanged();
        }
        valueFromDB valueDb;
        valueDb = m_readData.readFromDatabaseSt("Q_ENABLE");
        int qEnableVal = (int)valueDb.m_value;

        if(qEnableVal == 1){
            m_vehicleType = "QuadPlane";
            SettingsHandler::getInstance()->setVehicleTypeFromUI(2);
            emit vehicleTypeChanged();

        }
        else{
            m_vehicleType = "Plane";
            SettingsHandler::getInstance()->setVehicleTypeFromUI(1);
            emit vehicleTypeChanged();
        }
    }
    else if(m_firmwareType == "AgPilot")
    {
        if(!(m_firmwareType.contains("Copter") && m_vehicleType.contains("Copter"))){
             emit vehicleChanged();
        }
        m_vehicleType = "QuadCopter";
        SettingsHandler::getInstance()->setVehicleTypeFromUI(0);
        emit vehicleTypeChanged();

    }
    else{
        emit vehicleTypeChanged();
    }
}

void VehicleTypeManager ::setVehicleTypeFromMissionStat(QString vehicleType){
    m_vehicleType = vehicleType;
    emit vehicleTypeChanged();
}

QString VehicleTypeManager :: getVehicleType(){
    return m_vehicleType;
}


void VehicleTypeManager :: setVTOLEnableParam(int paramValue)
{
    MavlinkAdapter::getInstance()->sendMavlinkMessage("Q_ENABLE",  paramValue);
    m_readData.updateValueInDatabase("Q_ENABLE", paramValue);
}

/*************************************************************************************************************
 * @brief               This function will set the WP radius
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               double
 * @return              none
**************************************************************************************************************/
void VehicleTypeManager ::setWPRadiusParam(double paramValue){
    //  qDebug()<<"setWPRadiusParam : "<<paramValue;
    m_wpRadius = paramValue;
}

/*************************************************************************************************************
 * @brief               This function will return WP radius
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              double
**************************************************************************************************************/
double VehicleTypeManager :: getWPRadius(){
    // qDebug()<<"getWPRadius "<<m_wpRadius;
    return m_wpRadius;
}

/*************************************************************************************************************
 * @brief               This function will write the WP radius into device
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              none
**************************************************************************************************************/
void VehicleTypeManager ::sendWPRadius(){
    QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
    double wpRadius = 0.0;
    if(altUnit == "fts"){
        int defaultMissionAltitude = SettingsHandler::getInstance()->convertFeetsIntoMeters(m_wpRadius);
        wpRadius = (double)defaultMissionAltitude;
    }
    else {
        wpRadius = m_wpRadius;
    }
    //  qDebug()<<"called from sendWPRadius"<<wpRadius;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("WP_RADIUS",  wpRadius);
    m_readData.updateValueInDatabase("WP_RADIUS", wpRadius);
}



/*************************************************************************************************************
 * @brief               This function will return the takeoff command according to vehicle type
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              none
**************************************************************************************************************/
uint16_t VehicleTypeManager :: vehicleTakeOffCommand(){
    if(m_firmwareType == "AgPilot"){
        m_takeOffCmd  = MAV_CMD_NAV_TAKEOFF;
        qDebug()<<" vehicleTakeOffCommand Quad : ";
    }
    else if(m_firmwareType == LocalStrings::getInstance()->getLocalTextValue("arduPlane")){
        m_takeOffCmd = MAV_CMD_NAV_VTOL_TAKEOFF;
        qDebug()<<" vehicleTakeOffCommand Plane : ";
    }
    return m_takeOffCmd;
}

/*************************************************************************************************************
 * @brief               This function will return the land command according to vehicle type
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              none
**************************************************************************************************************/
uint16_t VehicleTypeManager :: vehicleLandCommand(){
    if(m_firmwareType == "AgPilot"){
        m_landCmd  = MAV_CMD_NAV_LAND;
    }
    else if(m_firmwareType == LocalStrings::getInstance()->getLocalTextValue("arduPlane")){
        m_landCmd = MAV_CMD_NAV_VTOL_LAND;
    }
    return m_landCmd;

}

/*************************************************************************************************************
 * @brief               This function will write the RTL mode value for VTOL into device
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               int
 * @return              none
**************************************************************************************************************/
void VehicleTypeManager ::setRTLModeValue(int paramValue){

    MavlinkAdapter::getInstance()->sendMavlinkMessage("Q_RTL_MODE",  paramValue);
    m_readData.updateValueInDatabase("Q_RTL_MODE", paramValue);
}

/*************************************************************************************************************
 * @brief               This function will write the min max speed param for VTOL into device
 * @date                16/09/2020
 * @author              Sujata Sirsat
 * @param               none
 * @return              none
**************************************************************************************************************/
void VehicleTypeManager :: setPlaneSpeed(){
    MavlinkAdapter::getInstance()->sendMavlinkMessage("ARSPD_FBW_MIN",  SettingsHandler::getInstance()->getPlaneFlightMinSpeed());
    m_readData.updateValueInDatabase("ARSPD_FBW_MIN", SettingsHandler::getInstance()->getPlaneFlightMinSpeed());

    MavlinkAdapter::getInstance()->sendMavlinkMessage("ARSPD_FBW_MAX",  SettingsHandler::getInstance()->getPlaneFlightMaxSpeed());
    m_readData.updateValueInDatabase("ARSPD_FBW_MAX", SettingsHandler::getInstance()->getPlaneFlightMaxSpeed());
}


void VehicleTypeManager ::setVehicleTypeFromUI(int index){
    if(index == 0){
        m_vehicleType = LocalStrings::getInstance()->getLocalTextValue("quadCopter");
    }
    else if(index == 1){
        m_vehicleType = LocalStrings::getInstance()->getLocalTextValue("plane");
    }
    else if(index == 2){
        m_vehicleType = LocalStrings::getInstance()->getLocalTextValue("quadPlane");
    }
}

void VehicleTypeManager::setInitialIndex(int index){
    m_initialIndex = index;
}

int VehicleTypeManager:: getInitialIndex(){
    return m_initialIndex;
}

QGeoCoordinate VehicleTypeManager::calcLandAltCoord(){
    QGeoCoordinate landAltCoord;
    int listCount = MainWindowGlobalContext::getInstance()->model.getListCount();

    if(listCount > 0){
        double lat = MainWindowGlobalContext::getInstance()->model.getLatitudeFromList(listCount-1);
        double lng = MainWindowGlobalContext::getInstance()->model.getLongitudeFromList(listCount-1);

        QGeoCoordinate coord(lat, lng);
        m_calcLandAltCoord =  MissionHelper::getInstance()->calcDestinationGeocoordFromHeading(coord, 100, 0);
        m_initialIndex = 1;
        return m_calcLandAltCoord;
    }

    return m_calcLandAltCoord;
}
//*************************************************************************************************************
//* @brief               Function calculates TakeOff Entry Point Coordinate
//* @date                10/05/2022
//* @author              Pawan Chendhalane
//* @param               none
//* @return              QGeoCoordinate
//*************************************************************************************************************
QGeoCoordinate VehicleTypeManager :: calcTakeoffEntryptCoord(){
    QGeoCoordinate takeoffEntryptCoord;
    int listCount = MainWindowGlobalContext::getInstance()->model.getListCount();
    if(listCount > 0){
        double lat = MainWindowGlobalContext::getInstance()->model.getLatitudeFromList(0);
        double lng = MainWindowGlobalContext::getInstance()->model.getLongitudeFromList(0);

        QGeoCoordinate coord(lat, lng);
        m_calcTakeoffEntryptCoord =  MissionHelper::getInstance()->calcDestinationGeocoordFromHeading(coord, 120, 0);
        return m_calcTakeoffEntryptCoord;
    }
    return m_calcTakeoffEntryptCoord;
}


QGeoCoordinate VehicleTypeManager :: calcWPFirstCoord(){
    double lat = SettingsHandler::getInstance()->getHomeLatitude();
    double lng = SettingsHandler::getInstance()->getHomeLongitude();

    QGeoCoordinate homecoord(lat,lng);

    QGeoCoordinate coord = MissionHelper::getInstance()->calcDestinationGeocoordFromHeading(homecoord, 30,30);
    return coord;
}


