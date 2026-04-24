#include "mavrally.h"
#include "mainwindowglobalcontext.h"

MavRally::MavRally(QObject *parent) : QObject(parent)
{

}
MavRally* MavRally:: rally_instance;

MavRally* MavRally::getInstance()
{
    if (MavRally::rally_instance == nullptr)
    {
        MavRally::rally_instance = new MavRally(nullptr);
    }
    return MavRally::rally_instance;
}


/*************************************************************************************************************
* @brief               This function will write rally points count into device.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               none
* @return              none
**************************************************************************************************************/
void MavRally::sendRallyCount(){

    int count = MainWindowGlobalContext::getInstance()->rallyPointList.rallyPointCoordinateList.count();
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];

    MavlinkAdapter::getInstance()->sendMavlinkMessage("RALLY_TOTAL",count);

    mavlink_message_t message;
    mavlink_msg_mission_count_pack_chan(MySerialPort::getInstance()->m_MSID,
                                        MySerialPort::getInstance()->getComponentID(),
                                        MySerialPort::getInstance()->getMavLinkChannel(),
                                        &message,
                                        1,
                                        0,
                                        count,
                                        2);

    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);

    sendRP();
}


/*************************************************************************************************************
* @brief               This function will clear rally points from device.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               none
* @return              none
**************************************************************************************************************/
void MavRally :: clearRallyMission(){
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t message;

    mavlink_msg_mission_clear_all_pack_chan(MySerialPort::getInstance()->m_MSID,
                                            MySerialPort::getInstance()->getComponentID(),
                                            MySerialPort::getInstance()->getMavLinkChannel(),
                                            &message,
                                            1,
                                            MAV_COMP_ID_AUTOPILOT1,
                                            2);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
}


/*************************************************************************************************************
* @brief               This function will write rally points into device.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               none
* @return              none
**************************************************************************************************************/
void MavRally::sendRP()
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    for(int i=0; i<MainWindowGlobalContext::getInstance()->rallyPointList.rallyPointCoordinateList.count(); i++)
    {
        double lat = MainWindowGlobalContext::getInstance()->rallyPointList.rallyPointCoordinateList[i].getRPLatitude().toDouble();
        double longi = MainWindowGlobalContext::getInstance()->rallyPointList.rallyPointCoordinateList[i].getRPLongitude().toDouble();
        double alt = MainWindowGlobalContext::getInstance()->rallyPointList.rallyPointCoordinateList[i].getRPAltitude().toDouble();
        mavlink_msg_mission_item_int_pack_chan(MySerialPort::getInstance()->m_MSID,
                                               MySerialPort::getInstance()->getComponentID(),
                                               MySerialPort::getInstance()->getMavLinkChannel(),
                                               &msg,            // Outgoing message
                                               1,               // vehichle id
                                               0,               // target component
                                               i,             // Sequence no
                                               MAV_FRAME_GLOBAL_RELATIVE_ALT,            // frame
                                               MAV_CMD_NAV_RALLY_POINT,          //command
                                               1,           //current
                                               0,           // autocontinue
                                               0,           //param1
                                               0,           //param2
                                               0,           //param3
                                               0,           //param 4
                                               lat * pow(10,7),      //x coordinate
                                               longi * pow(10,7),      //y co-coorinate
                                               alt,         //altitude
                                               2);      //mission type

        messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
        MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    }

}
