#include "flightflyplanning.h"
#include "mainwindowglobalcontext.h"

Flightflyplanning::Flightflyplanning(QObject *parent) : QObject(parent)
{

}

Flightflyplanning* Flightflyplanning:: m_instance;

Flightflyplanning* Flightflyplanning::getInstance()
{
    if (Flightflyplanning::m_instance == nullptr)
    {
        Flightflyplanning::m_instance = new Flightflyplanning(nullptr);
    }
    return Flightflyplanning::m_instance;
}

void Flightflyplanning::changeFlightMode(int index){
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;

    uint32_t updateCustomeMode = 0;
    int baseModeValue = UIUpdater::getInstance()->getBaseModeValue();
    QString vehicleType = "";
    vehicleType =  VehicleTypeManager::getInstance()->getVehicleType();

    if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadCopter"))
    {
        if(index == 0){
            updateCustomeMode = 0;
            baseModeValue = 81;

        }
        else if(index == 1){
            updateCustomeMode = 1;
            baseModeValue = 81;
        }
        else if(index == 2){
            updateCustomeMode = 2;
            baseModeValue = 81;
        }
        else if(index == 3){
            updateCustomeMode = 3;
            baseModeValue = 89;
        }
        else if(index == 4){
            updateCustomeMode = 4;
            baseModeValue = 89;
        }
        else if(index == 5){
            updateCustomeMode = 5;
            baseModeValue = 89;
        }
        else if(index == 6){
            updateCustomeMode = 6;
            if(baseModeValue == 217){
                baseModeValue = 217;
            }
            else{
                baseModeValue = 89;
            }
        }
        else if(index == 7){
            updateCustomeMode = 7;
            baseModeValue = 89;
        }
        else if(index == 8){
            updateCustomeMode = 8;
        }
        else if(index == 9){
            updateCustomeMode = 9;
            if(baseModeValue == 217){
                baseModeValue = 209;
            }
            else{
                baseModeValue = 81;
            }
        }
        else if(index == 10){
            updateCustomeMode = 10;
        }
        else if(index == 11){
            updateCustomeMode = 11;
            baseModeValue = 89;
        }
        else if(index == 12){
            updateCustomeMode = 12;
        }
        else if(index == 13){
            updateCustomeMode = 13;
            baseModeValue = 81;
        }
        else if(index == 14){
            updateCustomeMode = 14;
        }
        else if(index == 15){
            updateCustomeMode = 15;
        }
        else if(index == 16){
            updateCustomeMode = 16;
            baseModeValue = 89;
        }
        else if(index == 17){
            updateCustomeMode = 17;
            baseModeValue = 89;
        }
        else if(index == 18){
            updateCustomeMode = 18;
            baseModeValue = 81;
        }
        else if(index == 19){
            updateCustomeMode = 19;
            baseModeValue = 89;
        }
        else if(index == 20){
            updateCustomeMode = 20;
            baseModeValue = 89;
        }
        else if(index == 21){
            updateCustomeMode = 21;
        }
        else if(index == 22){
            updateCustomeMode = 22;
        }
        else if(index == 23){
            updateCustomeMode = 23;
        }
        else if(index == 24){
            updateCustomeMode = 24;
            baseModeValue = 81;
        }
        else if(index == 25){
            updateCustomeMode = 25;
        }
        else if(index == 26){
            updateCustomeMode = 26;
        }
        else if(index == 27){
            updateCustomeMode = 27;
        }
        else if(index == 28){
            updateCustomeMode = 28;
        }
    }

    else if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane"))
    {
        if(index == 0){
            updateCustomeMode = 0;
            baseModeValue = 81;
        }
        else if(index == 1){
            updateCustomeMode = 1;
            baseModeValue = 89;
        }
        else if(index == 2){
            updateCustomeMode = 2;
            baseModeValue = 81;
        }
        else if(index == 3){
            updateCustomeMode = 3;
            baseModeValue = 81;
        }
        else if(index == 4){
            updateCustomeMode = 4;
            baseModeValue = 81;
        }
        else if(index == 5){
            updateCustomeMode = 5;
            baseModeValue = 81;
        }
        else if(index == 6){
            updateCustomeMode = 6;
            if(baseModeValue == 217){
                baseModeValue = 217;
            }
            else{
                baseModeValue = 81;
            }
        }

        else if(index == 7){
            updateCustomeMode = 7;
            baseModeValue = 81;
        }
        else if(index == 8){
            updateCustomeMode = 8;
            baseModeValue = 81;
        }
        else if(index == 9){
        }

        else if(index == 10){
            updateCustomeMode = 10;
            baseModeValue = 89;
        }
        else if(index == 11){
            updateCustomeMode = 11;
            baseModeValue = 89;
        }
        else if(index == 12){
            updateCustomeMode = 12;
            baseModeValue = 89;
        }
        else if(index == 13){
            updateCustomeMode = 13;
            baseModeValue = 89;
        }
        else if(index == 14){
            updateCustomeMode = 14;
            baseModeValue = 89;
        }
        else if(index == 15){
            updateCustomeMode = 15;
            baseModeValue = 89;
        }
        else if(index == 16){
           // updateCustomeMode = 17;
           // baseModeValue = 81;
        }
        else if(index == 17){
            updateCustomeMode = 17;
            baseModeValue = 81;
        }
        else if(index == 18){
            updateCustomeMode = 18;
            baseModeValue = 81;
        }
        else if(index == 19){
            updateCustomeMode = 19;
            baseModeValue = 81;
        }
        else if(index == 20){
            updateCustomeMode = 20;
            baseModeValue = 81;
        }
        else if(index == 21){
               updateCustomeMode = 21;
               baseModeValue = 89;
        }
        else if(index == 22){
            updateCustomeMode = 23;
            baseModeValue = 81;
        }
        else if(index == 23){
//            updateCustomeMode = 23;
//            baseModeValue = 81;
        }
        else if(index == 24){
            //  updateCustomeMode = 21;
        }

    }

    mavlink_set_mode_t setModeMsg = { .custom_mode = (uint32_t)updateCustomeMode, .target_system =  (uint8_t)1, .base_mode = (uint8_t)baseModeValue };

    //qDebug()<<"called from changeFlightMode "<<updateCustomeMode<<baseModeValue;
    mavlink_msg_set_mode_encode_chan(MySerialPort::getInstance()->m_MSID,
                                     MySerialPort::getInstance()->getComponentID(),
                                     MySerialPort::getInstance()->getMavLinkChannel(),
                                     &msg,
                                     &setModeMsg);

    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);


}


int Flightflyplanning::changeFlightModePopupIndex(QString currentMode){

    int index = 0;
    QString vehicleType = "";
    AudioModule::getInstance()->speak(currentMode+ "flight mode", true);
    GCSLog::getInstance()->i("flightMode",currentMode+ "flight mode");
    vehicleType =  VehicleTypeManager::getInstance()->getVehicleType();

    if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadCopter"))
    {
        if(currentMode == "STABILIZE"){
            index = 0;
        }
        else if(currentMode == "ACRO"){
            index = 1;
        }
        else if(currentMode == "ALT HOLD"){
            index = 2;
        }
        else if(currentMode == "AUTO"){
            index = 3;
        }
        else if(currentMode == "GUIDED"){
            index = 4;
        }
        else if(currentMode == "LOITER"){
            index = 5;
        }
        else if(currentMode == "RTL"){
            index =6;
        }
        else if(currentMode == "CIRCLE"){
            index = 7;
        }
        else if(currentMode == "POSITION"){
            index = 8;
        }
        else if(currentMode == "LAND"){
            index = 9;
        }
        else if(currentMode == "OF LOITER"){
            index = 10;
        }
        else if(currentMode == "DRIFT"){
            index = 11;
        }
        else if(currentMode == "RESERVED 12"){
            index = 12;
        }
        else if(currentMode == "SPORT"){
            index = 13;
        }
        else if(currentMode == "FLIP"){
            index = 14;
        }
        else if(currentMode == "AUTOTUNE"){
            index = 15;
        }
        else if(currentMode == "POS HOLD"){
            index = 16;
        }
        else if(currentMode == "BRAKE"){
            index = 17;
        }
        else if(currentMode == "THROW"){
            index = 18;
        }
        else if(currentMode == "AVOID ADSB"){
            index = 19;
        }
        else if(currentMode == "GUIDED NOGPS"){
            index = 20;
        }
        else if(currentMode == "SMART_RTL"){
            index = 21;
        }
        else if(currentMode == "FLOWHOLD"){
            index = 22;
        }
        else if(currentMode == "FOLLOW"){
            index = 23;
        }
        else if(currentMode == "ZIGZAG"){
            index = 24;
        }
        return index;
    }

    else if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane"))
    {
        if(currentMode == "MANUAL"){
            index = 0;
        }
        else if(currentMode == "CIRCLE"){
            index = 1;
        }
        else if(currentMode == "STABILIZE"){
            index = 2;
        }
        else if(currentMode == "TRAINING"){
            index = 3;
        }
        else if(currentMode == "ACRO"){
            index = 4;
        }
        else if(currentMode == "FBW A"){
            index = 5;
        }
        else if(currentMode == "FBW B"){
            index =6;
        }
        else if(currentMode == "CRUISE"){
            index = 7;
        }
        else if(currentMode == "AUTOTUNE"){
            index = 8;
        }
        else if(currentMode == "RESEVED"){
            index = 9;
        }
        else if(currentMode == "AUTO"){
            index = 10;
        }
        else if(currentMode == "RTL"){
            index = 11;
        }
        else if(currentMode == "LOITER"){
            index = 12;
        }
        else if(currentMode == "TAKEOFF"){
            index = 13;
        }
        else if(currentMode == "AVOID_ADSB"){
            index = 14;
        }
        else if(currentMode == "GUIDED"){
            index = 15;
        }
        else if(currentMode == "INITIALISING"){
            index = 16;
        }
        else if(currentMode == "QSTABILIZE"){
            index = 17;
        }
        else if(currentMode == "QHOVER"){
            index = 18;
        }
        else if(currentMode == "QLOITER"){
            index = 19;
        }
        else if(currentMode == "QLAND"){
            index = 20;
        }
        else if(currentMode == "QRTL"){
            index = 21;
        }
        else if(currentMode == "QAUTOTUNE"){
            index = 22;
        }
        else if(currentMode == "QACRO"){
            index = 23;
        }
        else if(currentMode == "THERMAL"){
            index = 24;
        }

        //qDebug()<<"currentMode "<<currentMode<<"index "<<index;
        return index;
    }
    return index;
}


/*---------------- Flight Takeoff command send ---------------*/
void Flightflyplanning::sendTakeOff(int altitude)
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  missiontakeoff;

    memset(&missiontakeoff, 0, sizeof(missiontakeoff));
    missiontakeoff.target_system =     1;
    missiontakeoff.target_component =  1;
    missiontakeoff.command =           VehicleTypeManager::getInstance()->vehicleTakeOffCommand();
    missiontakeoff.confirmation =      1;
    missiontakeoff.param1 =            0;
    missiontakeoff.param2 =            0;
    missiontakeoff.param3 =            0;
    missiontakeoff.param4 =            0;
    missiontakeoff.param5 =            0;
    missiontakeoff.param6 =            0;
    missiontakeoff.param7 =            altitude;
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &missiontakeoff);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    //qDebug()<<"Sending Delay Takeoff Commmand at Altitude: "<<altitude;
    // setAutoFlightMode();

    /*----------------------- Camera Trigger Feature ---------------------------------------*/

    if(SettingsHandler::getInstance()->getMissionPlanType() == 1){
        QFile file(SelectPlanBackend::getInstance()->getPlanName() + "/Location.json");
        if(file.exists())
        {
            file.remove(SelectPlanBackend::getInstance()->getPlanName() + "/Location.json");
        }
    }

}

void Flightflyplanning:: flightLand(){

    setLandFlightMode();
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  missiontakeoff;

    memset(&missiontakeoff, 0, sizeof(missiontakeoff));
    missiontakeoff.target_system =     1;
    missiontakeoff.target_component =  1;
    missiontakeoff.command =           VehicleTypeManager::getInstance()->vehicleLandCommand();
    missiontakeoff.confirmation =      1;
    missiontakeoff.param1 =            0;
    missiontakeoff.param2 =            0;
    missiontakeoff.param3 =            0;
    missiontakeoff.param4 =            0;
    missiontakeoff.param5 =            0;
    missiontakeoff.param6 =            0;
    missiontakeoff.param7 =            0;
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &missiontakeoff);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    //qDebug()<<"Flight LAND";
}

/*------------------ Set brake flight mode -----------------*/
void Flightflyplanning:: setBrakeFlightMode(int doSeBrakeMode){
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;

    uint32_t updateCustomeMode = 0;
    QString vehicleType = "";

    vehicleType =  VehicleTypeManager::getInstance()->getVehicleType();

    if(doSeBrakeMode)
    {
        if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadCopter")){
            updateCustomeMode = 17;
        }
        else if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("plane") ){
            updateCustomeMode = 18;
        }
        mavlink_set_mode_t setModeMsg = { .custom_mode = updateCustomeMode, .target_system = 1, .base_mode = 217 };

        mavlink_msg_set_mode_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &setModeMsg);

        messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
        MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
       // qDebug()<<"Flight Mode Changed It's Brake flight mode";
    }
    else
    {
        if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadCopter")){
            updateCustomeMode = 3;
        }
        else if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane")){
            updateCustomeMode = 10;
        }
        mavlink_set_mode_t setModeMsg = { .custom_mode = updateCustomeMode, .target_system = 1, .base_mode = 217 };

        mavlink_msg_set_mode_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &setModeMsg);

        messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
        MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
        //qDebug()<<"Flight Mode Changed It's Auto mode";
    }
}

/*------------------ Set guided flight mode -----------------*/
void Flightflyplanning:: setGuidedFlightMode(){
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;

    uint32_t updateCustomeMode = 0;
    QString vehicleType = "";

    vehicleType =  VehicleTypeManager::getInstance()->getVehicleType();

    if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadCopter")){
        updateCustomeMode = 4;
    }
    else if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("plane")){
        updateCustomeMode = 15;
    }
    mavlink_set_mode_t setModeMsg = { .custom_mode = updateCustomeMode, .target_system = 1, .base_mode = 217 };

    mavlink_msg_set_mode_encode_chan(MySerialPort::getInstance()->m_MSID,
                                     MySerialPort::getInstance()->getComponentID(),
                                     MySerialPort::getInstance()->getMavLinkChannel(),
                                     &msg,
                                     &setModeMsg);

    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
  //  qDebug()<<"Flight Mode Changed It's guided mode";
}

void Flightflyplanning:: setGuidedFlightMode(int baseModeValue){
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;

    uint32_t updateCustomeMode = 0;
    QString vehicleType = "";

    vehicleType =  VehicleTypeManager::getInstance()->getVehicleType();

    if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadCopter")){
        updateCustomeMode = 4;
    }
    else if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane")  || vehicleType == LocalStrings::getInstance()->getLocalTextValue("plane")){
        updateCustomeMode = 15;
    }

    mavlink_set_mode_t setModeMsg = { .custom_mode = updateCustomeMode, .target_system = 1, .base_mode = (uint8_t)baseModeValue };

    mavlink_msg_set_mode_encode_chan(MySerialPort::getInstance()->m_MSID,
                                     MySerialPort::getInstance()->getComponentID(),
                                     MySerialPort::getInstance()->getMavLinkChannel(),
                                     &msg,
                                     &setModeMsg);

    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
}

void Flightflyplanning::emergencyStop()
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  cmd;
    cmd.target_system =     1;
    cmd.target_component =  1;
    cmd.command =           MAV_CMD_COMPONENT_ARM_DISARM;
    cmd.confirmation =      0;
    cmd.param1 =            0.0f;
    cmd.param2 =            21196.0f;
    cmd.param3 =            0;
    cmd.param4 =            0;
    cmd.param5 =            0;
    cmd.param6 =            0;
    cmd.param7 =            0;
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &cmd);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
   // qDebug()<<"Flight is Emergency stopped";
}


/*--------------------------- Set Auto Flight Mode----------------------------*/
void Flightflyplanning:: setAutoFlightMode(int lastCustomeMode){
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    uint32_t updateCustomeMode = 0;
    QString vehicleType = "";

    vehicleType = VehicleTypeManager::getInstance()->getVehicleType();

    if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadCopter")){
        updateCustomeMode = 3;
    }
    else if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("plane")){
        updateCustomeMode = 10;
    }

    mavlink_set_mode_t setModeMsg = { .custom_mode = updateCustomeMode, .target_system = 1, .base_mode = (uint8_t)lastCustomeMode };
    mavlink_msg_set_mode_encode_chan(MySerialPort::getInstance()->m_MSID,
                                     MySerialPort::getInstance()->getComponentID(),
                                     MySerialPort::getInstance()->getMavLinkChannel(),
                                     &msg,
                                     &setModeMsg);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
  //  qDebug()<<"Flight Mode Changed It's Auto mode";
}

void Flightflyplanning::delayTakeOff()
{
    sendTakeOff(m_altitude);
}

/*------------------- Flight Arm before Takeoff -----------------*/

void Flightflyplanning::setFlightArmed(){
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  cmd;
    cmd.target_system =     1;
    cmd.target_component =  1;
    cmd.command =           MAV_CMD_COMPONENT_ARM_DISARM;
    cmd.confirmation =      0;
    cmd.param1 =            1;
    cmd.param2 =            0;
    cmd.param3 =            0;
    cmd.param4 =            0;
    cmd.param5 =            0;
    cmd.param6 =            0;
    cmd.param7 =            0;
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &cmd);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
}

/*-----------------  Disarmed for Flight Emergancy stop -----------------*/

void Flightflyplanning::setFlightDisarmed(){
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  cmd;
    cmd.target_system =     1;
    cmd.target_component =  1;
    cmd.command =           MAV_CMD_COMPONENT_ARM_DISARM;
    cmd.confirmation =      0;
    cmd.param1 =            0;
    cmd.param2 =            0;
    cmd.param3 =            0;
    cmd.param4 =            0;
    cmd.param5 =            0;
    cmd.param6 =            0;
    cmd.param7 =            0;
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &cmd);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);

}

/*-----------------Mission RTL----------------*/

void Flightflyplanning::setMissionReturnToLaunch(){
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  missiontakeoff;
    uint32_t updateCustomeMode = 0;
    QString vehicleType = "";
    vehicleType =  VehicleTypeManager::getInstance()->getVehicleType();
    if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane")){
        updateCustomeMode = 21;
        mavlink_set_mode_t setModeMsg = { .custom_mode = updateCustomeMode, .target_system = 1, .base_mode = 89 };
        mavlink_msg_set_mode_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &setModeMsg);
        messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
        MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
     //   qDebug()<<"Flight Mode Changed It's Auto mode";
    }
    else{
        memset(&missiontakeoff, 0, sizeof(missiontakeoff));
        missiontakeoff.target_system =     1;
        missiontakeoff.target_component =  1;
        missiontakeoff.command =          MAV_CMD_NAV_RETURN_TO_LAUNCH ;
        missiontakeoff.confirmation =      1;
        missiontakeoff.param1 =            0;
        missiontakeoff.param2 =            0;
        missiontakeoff.param3 =            0;
        missiontakeoff.param4 =            0;
        missiontakeoff.param5 =            0;
        missiontakeoff.param6 =            0;
        missiontakeoff.param7 =            0;

        mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                             &msg,
                                             &missiontakeoff);
        messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
        MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
       // qDebug()<<"Flight RTL";
    }
}

/*----------------- Continue The Paused Mission--------------------*/

void Flightflyplanning::setMissionToContinueState(){

    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  missiontakeoff;

    memset(&missiontakeoff, 0, sizeof(missiontakeoff));
    missiontakeoff.target_system =     1;
    missiontakeoff.target_component =  1;
    missiontakeoff.command =          MAV_CMD_DO_PAUSE_CONTINUE  ;
    missiontakeoff.confirmation =      1;
    missiontakeoff.param1 =            1; // param1: Continue mission
    missiontakeoff.param2 =            0;
    missiontakeoff.param3 =            0;
    missiontakeoff.param4 =            0;
    missiontakeoff.param5 =            0;
    missiontakeoff.param6 =            0;
    missiontakeoff.param7 =            100;
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &missiontakeoff);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
  //  qDebug()<<"Flight is in  RTL";
}

double Flightflyplanning::getDefaultSpeedToMission(){

    valueFromDB valueDb;
    double resultSpeed = 0.0;
    valueDb = m_readDatabase.readFromDatabaseSt("WPNAV_SPEED");
    double val = (double)valueDb.m_value;
    val = val/100;
    int speedUnit =  SettingsHandler::getInstance()->getSpeedUnit();
    qDebug()<<"speedUnit"<<speedUnit;
    if(speedUnit == 0)
    {
        resultSpeed = val;
    }
    if(speedUnit == 1)
    {
        resultSpeed = (SettingsHandler::getInstance()->convertMPSIntoFPS(val));
    }
    if(speedUnit == 2)
    {
        resultSpeed = (SettingsHandler::getInstance()->convertMPSIntoMPH(val));
    }
    if(speedUnit == 3)
    {
        resultSpeed = (SettingsHandler::getInstance()->convertMPSIntoKMPH(val));
    }
    if(speedUnit == 4)
    {
        resultSpeed = (SettingsHandler::getInstance()->convertMPSIntoKnots(val));
    }

    return resultSpeed;
}

void Flightflyplanning::setDefaultSpeedToMission(double missionSpeed)
{
    int speedUnit =  SettingsHandler::getInstance()->getSpeedUnit();
    QString vehicleType = "";

    vehicleType = VehicleTypeManager::getInstance()->getVehicleType();

    if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadCopter")){

        m_missionSpeed = missionSpeed;
        if(speedUnit == 0)
        {
            m_fileSpeed = missionSpeed;
        }
        if(speedUnit == 1)
        {
            m_fileSpeed = (SettingsHandler::getInstance()->feetPerSecondToMeterPerSecond(missionSpeed));
        }
        if(speedUnit == 2)
        {
            m_fileSpeed = (SettingsHandler::getInstance()->milesPerHourToMetersPerSecond(missionSpeed));
        }
        if(speedUnit == 3)
        {
            m_fileSpeed = (SettingsHandler::getInstance()->kilometersPerHourToMetersPerSecond(missionSpeed));
        }
        if(speedUnit == 4)
        {
            m_fileSpeed = (SettingsHandler::getInstance()->knotsToMetersPerSecond(missionSpeed));
        }
        m_fileSpeed = m_fileSpeed * 100;
        //qDebug()<<"setDefaultSpeedToMission from Flightflyplanning ::"<<m_fileSpeed;
        MavlinkAdapter::getInstance()->sendMavlinkMessage( "WPNAV_SPEED", m_fileSpeed);
        m_readDatabase.updateValueInDatabase("WPNAV_SPEED", m_fileSpeed);
        VehicleTypeManager::getInstance()->sendWPRadius();
    }
    else if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("plane")){
        VehicleTypeManager::getInstance()->sendWPRadius();
    }
}

void Flightflyplanning:: setLandFlightMode()
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;

    uint32_t updateCustomeMode = 0;
    QString vehicleType = "";

    vehicleType = VehicleTypeManager::getInstance()->getVehicleType();

    if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadCopter")){
        updateCustomeMode = 9;
    }
    else if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("plane")){
        updateCustomeMode = 20;
    }
    mavlink_set_mode_t setModeMsg = { .custom_mode = updateCustomeMode, .target_system = 1, .base_mode = 209 };
    mavlink_msg_set_mode_encode_chan(MySerialPort::getInstance()->m_MSID,
                                     MySerialPort::getInstance()->getComponentID(),
                                     MySerialPort::getInstance()->getMavLinkChannel(),
                                     &msg,
                                     &setModeMsg);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
}
