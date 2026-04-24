#include "mavlinkadapter.h"
#include "VehicleManager/CommLink/myserialport.h"
#include "mainwindowglobalcontext.h"
#include "RPAConf/Safety/Terrain/terrainsettings.h"
#include "camera.h"

MavlinkAdapter::MavlinkAdapter(QObject *parent) : QObject(parent)
{
}
MavlinkAdapter* MavlinkAdapter::m_instance;

MavlinkAdapter* MavlinkAdapter::getInstance()
{
    if (MavlinkAdapter::m_instance == nullptr)
    {
        MavlinkAdapter::m_instance = new MavlinkAdapter(nullptr);
    }
    return MavlinkAdapter::m_instance;
}

bool MavlinkAdapter::getIsParamRefreshSent() const
{
    return isParamRefreshSent;
}

void MavlinkAdapter::setIsParamRefreshSent(bool newIsParamRefreshSent)
{
    isParamRefreshSent = newIsParamRefreshSent;
}

void MavlinkAdapter::setMissionCount(int count)
{
    missionCount = count;
}

void MavlinkAdapter::sendMavlinkMessage(QString paramName, float paramValue,uint8_t paramType )
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];

    mavlink_param_set_t mavlinkObject;
    memset(&mavlinkObject, 0, sizeof(mavlinkObject));
    mavlinkObject.param_value = paramValue;
    mavlinkObject.param_type = paramType;

    strncpy(mavlinkObject.param_id, paramName.toStdString().c_str(), sizeof(mavlinkObject.param_id));

    mavlink_message_t message;

    mavlink_msg_param_set_encode_chan(MySerialPort::getInstance()->m_MSID,
                                      MySerialPort::getInstance()->getComponentID(),
                                      MySerialPort::getInstance()->getMavLinkChannel(),
                                      &message,
                                      &mavlinkObject);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
}

void MavlinkAdapter::refreshParameters()
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_msg_param_request_list_pack_chan(MySerialPort::getInstance()->m_MSID,
                                             MySerialPort::getInstance()->getComponentID(),
                                             MySerialPort::getInstance()->getMavLinkChannel(),
                                             &msg,
                                             1,
                                             0);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    setIsParamRefreshSent(true);
}

void MavlinkAdapter::requestHomePosition()
{
    /*---------------- restoreParameters command send ---------------*/
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  requestHomePos;

    memset(&requestHomePos, 0, sizeof(requestHomePos));
    requestHomePos.target_system =     1;
    requestHomePos.target_component =  1;
    requestHomePos.command =          MAV_CMD_GET_HOME_POSITION ;
    requestHomePos.confirmation =      1;   // showError
    requestHomePos.param1 =            0;   // Reset params to default
    requestHomePos.param2 =            0;  // Don't do anything with mission storage
    requestHomePos.param3 =            0;
    requestHomePos.param4 =            0;
    requestHomePos.param5 =            0;
    requestHomePos.param6 =            0;
    requestHomePos.param7 =            0;
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &requestHomePos);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
}

void MavlinkAdapter::requestMissionCount()
{
    missionCount = 0;
    m_requestMissionFlag = 1;
    MainWindowGlobalContext::getInstance()->model.clearDataMarkers();
    mavlink_message_t message;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    uint16_t messageLength;
    mavlink_msg_mission_request_list_pack_chan(MySerialPort::getInstance()->m_MSID,
                                               MySerialPort::getInstance()->getComponentID(),
                                               MySerialPort::getInstance()->getMavLinkChannel(),
                                               &message,
                                               1,
                                               MAV_COMP_ID_AUTOPILOT1,
                                               MAV_MISSION_TYPE_MISSION);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
}

void MavlinkAdapter::requestMissionItem(int seqToRequest)
{
    if(m_requestMissionFlag == 1){
        if(missionCount == 0 )
        {
            qDebug("There is no mission in flight");
        }

        if(seqToRequest == (missionCount-1)) //finish mission download
        {
            m_requestMissionFlag = 0;
        }

        if(seqToRequest < missionCount)
        {
            // qDebug()<<"mission in flight from requestMissionItem"<<missionCount<<seqToRequest;
            mavlink_message_t message;
            uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
            uint16_t messageLength;
            mavlink_msg_mission_request_int_pack_chan(MySerialPort::getInstance()->m_MSID,
                                                      MySerialPort::getInstance()->getComponentID(),
                                                      MySerialPort::getInstance()->getMavLinkChannel(),
                                                      &message,
                                                      1,
                                                      MAV_COMP_ID_AUTOPILOT1,
                                                      seqToRequest,
                                                      MAV_MISSION_TYPE_MISSION);

            messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
            MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
        }
    }
}

void MavlinkAdapter::stopRequestMission()
{
    m_requestMissionFlag = 0;
}

void MavlinkAdapter::sendMissionDownloadAck()
{
    mavlink_message_t message;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    uint16_t messageLength;
    mavlink_msg_mission_ack_pack_chan(MySerialPort::getInstance()->m_MSID,
                                      MySerialPort::getInstance()->getComponentID(),
                                      MySerialPort::getInstance()->getMavLinkChannel(),
                                      &message,
                                      1,
                                      MAV_COMP_ID_AUTOPILOT1,
                                      MAV_MISSION_ACCEPTED,
                                      MAV_MISSION_TYPE_MISSION);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
}

void MavlinkAdapter:: setRCPWMChannelValueFromSlider(uint16_t *channels)
{
    mavlink_message_t msg;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];
    mavlink_rc_channels_override_t m_rcUpdatedChannels;

    m_rcUpdatedChannels.chan1_raw = channels[0];
    m_rcUpdatedChannels.chan2_raw = channels[1];
    m_rcUpdatedChannels.chan3_raw = channels[2];
    m_rcUpdatedChannels.chan4_raw = channels[3];
    m_rcUpdatedChannels.chan5_raw = channels[4];
    m_rcUpdatedChannels.chan6_raw = channels[5];
    m_rcUpdatedChannels.chan7_raw = channels[6];
    m_rcUpdatedChannels.chan8_raw = channels[7];
    m_rcUpdatedChannels.chan9_raw = channels[8];
    m_rcUpdatedChannels.chan10_raw = channels[9];
    m_rcUpdatedChannels.chan11_raw = channels[10];
    m_rcUpdatedChannels.chan12_raw = channels[11];
    m_rcUpdatedChannels.chan13_raw = channels[12];
    m_rcUpdatedChannels.chan14_raw = channels[13];
    m_rcUpdatedChannels.chan15_raw = channels[14];
    m_rcUpdatedChannels.chan16_raw = channels[15];
    m_rcUpdatedChannels.chan17_raw = channels[16];
    m_rcUpdatedChannels.chan18_raw = channels[17];
    m_rcUpdatedChannels.target_system = 1;
    m_rcUpdatedChannels.target_component = 0;

    mavlink_msg_rc_channels_override_encode(MySerialPort::getInstance()->m_MSID,
                                            MySerialPort::getInstance()->getComponentID(),
                                            &msg,
                                            &m_rcUpdatedChannels);

    len = mavlink_msg_to_send_buffer(buf, &msg);
    MySerialPort::getInstance()->write((char *)buf, len);
}


void MavlinkAdapter::writeMissionCount(QList<MyListItem> cordinateList){
    m_cordinateList = cordinateList;
    this->setMavlinkMessagesIntoList();

    uint16_t cordCount = MissionList.count() + 1;

    setMissionCount(MissionList.count());
    if(cordCount <= 0)
    {
        qDebug("Error: Please enter correct waypoint count");
    }
    else
    {
        mavlink_message_t message;
        uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
        uint16_t messageLength;
        mavlink_msg_mission_count_pack_chan(MySerialPort::getInstance()->m_MSID,
                                            MySerialPort::getInstance()->getComponentID(),
                                            MySerialPort::getInstance()->getMavLinkChannel(),
                                            &message,
                                            1,
                                            0,
                                            cordCount,
                                            0);

        messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
        MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    }

    MavRally::getInstance()->sendRallyCount();
    resumeMissionList.clear();

}

void MavlinkAdapter::writeMissionIatems(int currentCordinateSequenceNo)
{
    mavlink_message_t message;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    uint16_t messageLength;

    if( (missionCount <= 0 ) && (m_cordinateList.count()>0))
    {
        return;
    }

    else{
        if(currentCordinateSequenceNo==0)
        {
            mavlink_msg_mission_item_int_pack_chan(MySerialPort::getInstance()->m_MSID,
                                                   MySerialPort::getInstance()->getComponentID(),
                                                   MySerialPort::getInstance()->getMavLinkChannel(),
                                                   &message,            // Outgoing message
                                                   1,               // vehichle id
                                                   0,               // target component
                                                   currentCordinateSequenceNo,             // Sequence no
                                                   0,            // frame
                                                   MAV_CMD_NAV_WAYPOINT,          //command
                                                   0,        //current
                                                   1,           // autocontinue
                                                   0,           //param1
                                                   0,           //param2
                                                   0,           //param3
                                                   0,           //param 4
                                                   0,   //x coordinate
                                                   0,
                                                   altitude,         //altitude
                                                   0);         //mission type
            messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
            MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
        }

        else
        {
            if(MissionList.count() == currentCordinateSequenceNo)
            {
                SettingsHandler::getInstance()->setCameraAction(0); //After uploding all waypoints with camera we set camera action to zero
                SettingsHandler::getInstance()->setGimbalAction(0);
                SettingsHandler::getInstance()->setObjectDropAction(0);
            }
            int index = currentCordinateSequenceNo-1;
            uint16_t cmdType = MissionList.at(index).getCommand();
            if( (cmdType ==  MAV_CMD_NAV_WAYPOINT)
                || (cmdType == MAV_CMD_DO_SET_ROI)
                || (cmdType == MAV_CMD_NAV_RETURN_TO_LAUNCH)
                || (cmdType == MAV_CMD_NAV_TAKEOFF)
                || (cmdType == MAV_CMD_NAV_VTOL_TAKEOFF)
                || (cmdType == MAV_CMD_NAV_LAND))
            {
                mavlink_msg_mission_item_int_pack_chan(MissionList.at(index).getSystemID(), // system id
                                                       MissionList.at(index).getComponentId(), //component id,
                                                       MissionList .at(index).getChannel(), // channel
                                                       &message,            // Outgoing message
                                                       MissionList.at(index).getVehicleId(),               // vehichle id
                                                       MissionList.at(index).getTargetComponent(),               // target component
                                                       currentCordinateSequenceNo,             // Sequence no
                                                       MissionList.at(index).getFrame(),            // frame
                                                       MissionList.at(index).getCommand(),          //command
                                                       MissionList.at(index).getCurrent(),           //current
                                                       MissionList.at(index).getAutocontinue(),           // autocontinue
                                                       MissionList.at(index).getParam1(),           //param1
                                                       MissionList.at(index).getParam2(),           //param2
                                                       MissionList.at(index).getParam3(),           //param3
                                                       MissionList.at(index).getParam4(),           //param 4
                                                       MissionList.at(index).getParam5() * pow(10,7),      //x coordinate
                                                       MissionList.at(index).getParam6() * pow(10,7),      //y co-coorinate
                                                       MissionList.at(index).getParam7(),         //altitude
                                                       MissionList.at(index).getMissionType());      //mission type
                messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
            }
            else
            {
                mavlink_msg_mission_item_int_pack_chan(MissionList.at(index).getSystemID(), // system id
                                                       MissionList.at(index).getComponentId(), //component id,
                                                       MissionList .at(index).getChannel(), // channel
                                                       &message,            // Outgoing message
                                                       MissionList.at(index).getVehicleId(),               // vehichle id
                                                       MissionList.at(index).getTargetComponent(),               // target component
                                                       currentCordinateSequenceNo,             // Sequence no
                                                       MissionList.at(index).getFrame(),            // frame
                                                       MissionList.at(index).getCommand(),          //command
                                                       MissionList.at(index).getCurrent(),           //current
                                                       MissionList.at(index).getAutocontinue(),           // autocontinue
                                                       MissionList.at(index).getParam1(),           //param1
                                                       MissionList.at(index).getParam2(),           //param2
                                                       MissionList.at(index).getParam3(),           //param3
                                                       MissionList.at(index).getParam4(),           //param 4
                                                       MissionList.at(index).getParam5(),      //x coordinate
                                                       MissionList.at(index).getParam6(),      //y co-coorinate
                                                       MissionList.at(index).getParam7(),         //altitude
                                                       MissionList.at(index).getMissionType());      //mission type
                messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
            }
            MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
        }
    }

}

void MavlinkAdapter::writeFenceItems(int sequnceNo)
{
    mavlink_message_t message;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    uint16_t messageLength;
    mavlink_msg_fence_point_pack_chan(MySerialPort::getInstance()->m_MSID,
                                      MySerialPort::getInstance()->getComponentID(),
                                      MySerialPort::getInstance()->getMavLinkChannel(),
                                      &message,
                                      1,               // vehichle id
                                      0,            // target component
                                      (uint8_t)sequnceNo,
                                      static_cast<uint8_t>(m_fenceList.count()),
                                      static_cast<float>(m_fenceList.at(sequnceNo).latitude()),
                                      static_cast<float>(m_fenceList.at(sequnceNo).longitude())
                                      );
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    // qDebug()<< "Send geofene ["<<sequnceNo<<"]Lat:"<<m_fenceList.at(sequnceNo).latitude() <<" Long:"<< m_fenceList.at(sequnceNo).longitude();
}

void MavlinkAdapter::writeFenceCordinates(QList<QGeoCoordinate> cordinateList)
{
    mavlink_message_t message;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    uint16_t messageLength;

    for(int index = 0 ; index < cordinateList.count() ; index++)
    {
        mavlink_msg_fence_point_pack_chan(MySerialPort::getInstance()->m_MSID,
                                          MySerialPort::getInstance()->getComponentID(),
                                          MySerialPort::getInstance()->getMavLinkChannel(),
                                          &message,
                                          1,               // vehichle id
                                          0,            // target component
                                          (uint8_t)index,
                                          static_cast<uint8_t>( cordinateList.count()),
                                          static_cast<float>(cordinateList.at(index).latitude()),
                                          static_cast<float>(cordinateList.at(index).longitude())
                                          );
        messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
        MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
        //  qDebug()<< "Send geofene ["<<index<<"]Lat:"<<cordinateList.at(index).latitude() <<" Long:"<< cordinateList.at(index).longitude();
    }
    for(int index = 0 ; index < cordinateList.count();index++)
    {
        mavlink_msg_fence_fetch_point_pack_chan(MySerialPort::getInstance()->m_MSID,
                                                MySerialPort::getInstance()->getComponentID(),
                                                MySerialPort::getInstance()->getMavLinkChannel(),
                                                &message,
                                                1,               // vehichle id
                                                0,            // target component
                                                (uint8_t)index
                                                );
        messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
        MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    }
}

void MavlinkAdapter::clearMissionAll()
{
    mavlink_message_t message;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    uint16_t messageLength;
    mavlink_msg_mission_clear_all_pack_chan(MySerialPort::getInstance()->m_MSID,
                                            MySerialPort::getInstance()->getComponentID(),
                                            MySerialPort::getInstance()->getMavLinkChannel(),
                                            &message,
                                            1,
                                            MAV_COMP_ID_AUTOPILOT1,
                                            0);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
}

void MavlinkAdapter::clearGeofenceAll()
{
    mavlink_message_t message;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    uint16_t messageLength;
    mavlink_msg_mission_clear_all_pack_chan(MySerialPort::getInstance()->m_MSID,
                                            MySerialPort::getInstance()->getComponentID(),
                                            MySerialPort::getInstance()->getMavLinkChannel(),
                                            &message,
                                            1,
                                            MAV_COMP_ID_AUTOPILOT1,
                                            MAV_MISSION_TYPE_FENCE);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &message);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
}

void MavlinkAdapter::setMavlinkMessagesIntoList()
{
    MissionList.clear();
    int camTrigg = 0;
    QString vehicleType = "";
    double defaultMissionAltitude = 0;
    double defaultMissionTakeOffAlt = 0;
    double defaultMissionLandAlt = 0;
    vehicleType = VehicleTypeManager::getInstance()->getVehicleType();

    QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
    if(altUnit == "fts"){
        defaultMissionAltitude = SettingsHandler::getInstance()->convertFeetsIntoMeters(SettingsHandler::getInstance()->getFlightAltitude());
    }
    else{
        defaultMissionAltitude = SettingsHandler::getInstance()->getFlightAltitude();
    }

    uint8_t targetSystemID = MySerialPort::m_MSID;
    uint8_t componentId = MySerialPort::getInstance()->getComponentID();
    uint8_t mavChan = MySerialPort::getInstance()->getMavLinkChannel();

    AdapterMissionUpload waypoint;
    waypoint.setSystemID(targetSystemID);
    waypoint.setComponentId(componentId);
    waypoint.setChannel(mavChan);
    waypoint.setVehicleId(1);
    waypoint.setTargetComponent(0);
    if(TerrainSettings::getInstance()->getAltitudeMode() == "Terrain")
    {
        waypoint.setFrame(MAV_FRAME_GLOBAL_TERRAIN_ALT);
    }
    else{
        waypoint.setFrame(MAV_FRAME_GLOBAL_RELATIVE_ALT);
    }
    waypoint.setCommand(VehicleTypeManager::getInstance()->vehicleTakeOffCommand());
    waypoint.setCurrent(0);
    waypoint.setAutocontinue(1);
    waypoint.setParam1(0);
    waypoint.setParam2(0);
    waypoint.setParam3(0);
    waypoint.setParam4(0);
    waypoint.setParam5(UIUpdater::getInstance()->getGPSLatitudeValue());
    waypoint.setParam6(UIUpdater::getInstance()->getGPSLongitudeValue());
    if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("plane"))
    {
        if(altUnit == "fts"){
            defaultMissionTakeOffAlt = SettingsHandler::getInstance()->convertFeetsIntoMeters(SettingsHandler::getInstance()->getTakeOffAltitude());
        }
        else{
            defaultMissionTakeOffAlt = SettingsHandler::getInstance()->getTakeOffAltitude();
        }

        waypoint.setParam7(defaultMissionTakeOffAlt);
    }
    else{
        waypoint.setParam7(m_cordinateList.at(0).getFileAltitude().toDouble());
    }

    waypoint.setMissionType(0);
    MissionList.append(waypoint);


    if(RegionOfInterest::getInstance()->isRoiAdded())
    {
        AdapterMissionUpload roi;
        roi.setSystemID(targetSystemID);
        roi.setComponentId(componentId);
        roi.setChannel(mavChan);
        roi.setVehicleId(1);
        roi.setTargetComponent(0);
        if(TerrainSettings::getInstance()->getAltitudeMode() == "Terrain")
        {
            roi.setFrame(MAV_FRAME_GLOBAL_TERRAIN_ALT);
        }
        else{
            roi.setFrame(MAV_FRAME_GLOBAL_RELATIVE_ALT);
        }
        roi.setCommand(MAV_CMD_DO_SET_ROI);
        roi.setCurrent(0);
        roi.setAutocontinue(1);
        roi.setParam1(4);
        roi.setParam2(0);
        roi.setParam3(0);
        roi.setParam4(0);
        roi.setParam5(RegionOfInterest::getInstance()->getROILatitude());
        roi.setParam6(RegionOfInterest::getInstance()->getROILongitude());
        roi.setParam7(m_cordinateList.at(0).getFileAltitude().toDouble());
        roi.setMissionType(0);
        MissionList.append(roi);
    }


    if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("plane"))
    {
        AdapterMissionUpload speed;
        speed.setSystemID(targetSystemID);
        speed.setComponentId(componentId);
        speed.setChannel(mavChan);
        speed.setVehicleId(1);
        speed.setTargetComponent(0);
        if(TerrainSettings::getInstance()->getAltitudeMode() == "Terrain")
        {
            speed.setFrame(MAV_FRAME_GLOBAL_TERRAIN_ALT);
        }
        else
        {
            speed.setFrame(MAV_FRAME_GLOBAL_RELATIVE_ALT);
        }
        speed.setCommand(MAV_CMD_DO_CHANGE_SPEED);
        speed.setCurrent(0);
        speed.setAutocontinue(1);
        speed.setParam1(0);
        speed.setParam2(SettingsHandler::getInstance()->getSpeedInMPS());
        speed.setParam3(0);
        speed.setParam4(0);
        speed.setParam5(0);
        speed.setParam6(0);
        speed.setParam7(0);
        speed.setMissionType(0);
        MissionList.append(speed);

        AdapterMissionUpload extraPoint;
        QGeoCoordinate extraPtCoord = SettingsHandler::getInstance()->getTakeoffEntryCoord();
        extraPoint.setSystemID(targetSystemID);
        extraPoint.setComponentId(componentId);
        extraPoint.setChannel(mavChan);
        extraPoint.setVehicleId(1);
        extraPoint.setTargetComponent(0);
        if(TerrainSettings::getInstance()->getAltitudeMode() == "Terrain")
        {
            extraPoint.setFrame(MAV_FRAME_GLOBAL_TERRAIN_ALT);
        }
        else{
            extraPoint.setFrame(MAV_FRAME_GLOBAL_RELATIVE_ALT);
        }
        extraPoint.setCommand(MAV_CMD_NAV_WAYPOINT);
        extraPoint.setCurrent(0);
        extraPoint.setAutocontinue(1);
        extraPoint.setParam1(0);
        extraPoint.setParam2(0);
        extraPoint.setParam3(0);
        extraPoint.setParam4(0);
        extraPoint.setParam5(extraPtCoord.latitude());
        extraPoint.setParam6(extraPtCoord.longitude());
        extraPoint.setParam7(defaultMissionAltitude);
        extraPoint.setMissionType(0);
        MissionList.append(extraPoint);
    }
    trigger = 1;
    for(int i = 0 ;i < m_cordinateList.count(); i++)
    {

        // ------------------------------Add Waypoint into list ----------------------//
        AdapterMissionUpload waypoint;
        waypoint.setSystemID(targetSystemID);
        waypoint.setComponentId(componentId);
        waypoint.setChannel(mavChan);
        waypoint.setVehicleId(1);
        waypoint.setTargetComponent(0);
        if(TerrainSettings::getInstance()->getAltitudeMode() == "Terrain")
        {
            waypoint.setFrame(MAV_FRAME_GLOBAL_TERRAIN_ALT);
        }
        else{
            waypoint.setFrame(MAV_FRAME_GLOBAL_RELATIVE_ALT);
        }
        waypoint.setCommand(MAV_CMD_NAV_WAYPOINT);
        waypoint.setCurrent(0);
        waypoint.setAutocontinue(1);
        waypoint.setParam1(0);
        waypoint.setParam2(0);
        waypoint.setParam3(0);
        waypoint.setParam4(0);
        waypoint.setParam5(m_cordinateList.at(i).getLatitude().toDouble());
        waypoint.setParam6(m_cordinateList.at(i).getLongitude().toDouble());
        waypoint.setParam7(m_cordinateList.at(i).getFileAltitude().toDouble()); // getFileAltitude  getAltitude
        waypoint.setMissionType(0);
        MissionList.append(waypoint);




        if(SettingsHandler::getInstance()->getMissionPlanType() == 0){
            if(m_cordinateList.at(i).getCameraAction().toUInt() >0){
                AdapterMissionUpload wpCam;
                wpCam.setSystemID(targetSystemID);
                wpCam.setComponentId(componentId);
                wpCam.setChannel(mavChan);
                wpCam.setVehicleId(1);
                wpCam.setTargetComponent(0);
                if(TerrainSettings::getInstance()->getAltitudeMode() == "Terrain")
                {
                    wpCam.setFrame(MAV_FRAME_GLOBAL_TERRAIN_ALT);
                }
                else{
                    wpCam.setFrame(MAV_FRAME_GLOBAL_RELATIVE_ALT);
                }
                if(m_cordinateList.at(i).getCameraAction().toUInt() == 1){
                    wpCam.setCommand(MAV_CMD_DO_DIGICAM_CONTROL); // cam capture
                }
                else  if(m_cordinateList.at(i).getCameraAction().toUInt() == 2){
                    //  wpCam.setCommand(MAV_CMD_VIDEO_START_CAPTURE); //video start
                }
                else  if(m_cordinateList.at(i).getCameraAction().toUInt() == 3){
                    //   wpCam.setCommand(MAV_CMD_VIDEO_STOP_CAPTURE); // video stop
                }
                wpCam.setCurrent(0);
                wpCam.setAutocontinue(1);
                wpCam.setParam1(0);
                wpCam.setParam2(0);
                wpCam.setParam3(0);
                wpCam.setParam4(0);
                wpCam.setParam5(1);
                wpCam.setParam6(0);
                wpCam.setParam7(0);
                wpCam.setMissionType(0);
                MissionList.append(wpCam);
            }

        }

        if(SettingsHandler::getInstance()->getGimbalAction())
        {
            AdapterMissionUpload gimbal;
            gimbal.setSystemID(targetSystemID);
            gimbal.setComponentId(componentId);
            gimbal.setChannel(mavChan);
            gimbal.setVehicleId(1);
            gimbal.setTargetComponent(0);
            gimbal.setFrame(0);
            gimbal.setCommand(MAV_CMD_DO_MOUNT_CONTROL);
            gimbal.setCurrent(0);
            gimbal.setAutocontinue(1);
            gimbal.setParam1(m_cordinateList.at(i).getGimbalPitch().toDouble());
            gimbal.setParam2(m_cordinateList.at(i).getGimbalYaw().toDouble());
            gimbal.setParam3(m_cordinateList.at(i).getGimbalRoll().toDouble());
            gimbal.setParam4(0);
            gimbal.setParam5(0);
            gimbal.setParam6(0);
            gimbal.setParam7(0);
            gimbal.setMissionType(0);
            MissionList.append(gimbal);
        }

        //-------------- Add Do Delay for Camera action --------------------------//
        if(SettingsHandler::getInstance()->getDoDelayAction() && SettingsHandler::getInstance()->getCameraAction() && (m_cordinateList.at(i).getDoDelay().toDouble()>0))
        {
            AdapterMissionUpload doDelayPoint;
            doDelayPoint.setSystemID(targetSystemID);
            doDelayPoint.setComponentId(componentId);
            doDelayPoint.setChannel(mavChan);
            doDelayPoint.setVehicleId(1);
            doDelayPoint.setTargetComponent(0);
            doDelayPoint.setFrame(0);
            doDelayPoint.setCommand(MAV_CMD_CONDITION_DELAY);
            doDelayPoint.setCurrent(0);
            doDelayPoint.setAutocontinue(1);
            doDelayPoint.setParam1(ceil(m_cordinateList.at(i).getDoDelay().toDouble()/2));
            doDelayPoint.setParam2(0);
            doDelayPoint.setParam3(0);
            doDelayPoint.setParam4(0);
            doDelayPoint.setParam5(0);
            doDelayPoint.setParam6(0);
            doDelayPoint.setParam7(0);
            doDelayPoint.setMissionType(0);
            MissionList.append(doDelayPoint);
        }

        //-------------- Add actual delay commadn ------------------------------
        if(SettingsHandler::getInstance()->getDoDelayAction() && (m_cordinateList.at(i).getDoDelay().toDouble()>0))
        {
            AdapterMissionUpload delayPoint;
            delayPoint.setSystemID(targetSystemID);
            delayPoint.setComponentId(componentId);
            delayPoint.setChannel(mavChan);
            delayPoint.setVehicleId(1);
            delayPoint.setTargetComponent(0);
            delayPoint.setFrame(0);
            delayPoint.setCommand(MAV_CMD_NAV_DELAY);
            delayPoint.setCurrent(0);
            delayPoint.setAutocontinue(1);
            delayPoint.setParam1(m_cordinateList.at(i).getDoDelay().toDouble());
            delayPoint.setParam2(0);
            delayPoint.setParam3(0);
            delayPoint.setParam4(0);
            delayPoint.setParam5(0);
            delayPoint.setParam6(0);
            delayPoint.setParam7(0);
            delayPoint.setMissionType(0);
            MissionList.append(delayPoint);
        }

        //-------------- Add Speed cmd into mission ------------------------------//

        if(SettingsHandler::getInstance()->getSpeedInMPS() != m_cordinateList.at(i).getMissionSpeed().toDouble())
        {
            double missionSpeed = 0;
            int speedUnit =  SettingsHandler::getInstance()->getSpeedUnit();
            if(speedUnit == 0)
            {
                missionSpeed = m_cordinateList.at(i).getMissionSpeed().toDouble();
            }
            if(speedUnit == 1)
            {
                missionSpeed = SettingsHandler::getInstance()->feetPerSecondToMeterPerSecond(m_cordinateList.at(i).getMissionSpeed());
            }
            if(speedUnit == 2)
            {
                missionSpeed = SettingsHandler::getInstance()->milesPerHourToMetersPerSecond(m_cordinateList.at(i).getMissionSpeed());
            }
            if(speedUnit == 3)
            {
                missionSpeed = SettingsHandler::getInstance()->kilometersPerHourToMetersPerSecond(m_cordinateList.at(i).getMissionSpeed());
            }
            if(speedUnit == 4)
            {
                missionSpeed = SettingsHandler::getInstance()->knotsToMetersPerSecond(m_cordinateList.at(i).getMissionSpeed());
            }

            AdapterMissionUpload speed;
            speed.setSystemID(targetSystemID);
            speed.setComponentId(componentId);
            speed.setChannel(mavChan);
            speed.setVehicleId(1);
            speed.setTargetComponent(0);
            speed.setFrame(0);
            speed.setCommand(MAV_CMD_DO_CHANGE_SPEED);
            speed.setCurrent(0);
            speed.setAutocontinue(1);
            speed.setParam1(0);
            speed.setParam2(missionSpeed);
            speed.setParam3(-1);
            speed.setParam4(0);
            speed.setParam5(0);
            speed.setParam6(0);
            speed.setParam7(0);
            speed.setMissionType(0);
            MissionList.append(speed);
        }

        //-------------- Add Object drop cmd into mission -----------------------//

        if(m_cordinateList.at(i).getObjectDropAction().toUInt() == 1){
            qDebug()<<"Object drop successfully";
            int objDropServo = CameraGimbleController::getInstance()->loadAuxObjDropTrigger();

            AdapterMissionUpload delayPoint;
            delayPoint.setSystemID(targetSystemID);
            delayPoint.setComponentId(componentId);
            delayPoint.setChannel(mavChan);
            delayPoint.setVehicleId(1);
            delayPoint.setTargetComponent(0);
            delayPoint.setFrame(0);
            delayPoint.setCommand(MAV_CMD_NAV_DELAY);
            delayPoint.setCurrent(0);
            delayPoint.setAutocontinue(1);
            delayPoint.setParam1(3);
            delayPoint.setParam2(0);
            delayPoint.setParam3(0);
            delayPoint.setParam4(0);
            delayPoint.setParam5(0);
            delayPoint.setParam6(0);
            delayPoint.setParam7(0);
            delayPoint.setMissionType(0);
            MissionList.append(delayPoint);

            AdapterMissionUpload objDrop;
            objDrop.setSystemID(targetSystemID);
            objDrop.setComponentId(componentId);
            objDrop.setChannel(mavChan);
            objDrop.setVehicleId(1);
            objDrop.setTargetComponent(0);
            objDrop.setFrame(0);
            objDrop.setCommand(MAV_CMD_DO_SET_SERVO);
            objDrop.setCurrent(0);
            objDrop.setAutocontinue(1);
            objDrop.setParam1(objDropServo);
            objDrop.setParam2(1600);
            objDrop.setParam3(0);
            objDrop.setParam4(0);
            objDrop.setParam5(0);
            objDrop.setParam6(0);
            objDrop.setParam7(0);
            objDrop.setMissionType(0);
            MissionList.append(objDrop);
        }

        if( i == m_cordinateList.count()-1)
        {
            if(vehicleType == LocalStrings::getInstance()->getLocalTextValue("quadPlane") || vehicleType == LocalStrings::getInstance()->getLocalTextValue("plane"))
            {
                if(SettingsHandler::getInstance()->getMissionPlanType() == 1 || SettingsHandler::getInstance()->getMissionPlanType() == 3)
                {
                    AdapterMissionUpload cameraDistanceTrigg;
                    cameraDistanceTrigg.setSystemID(targetSystemID);
                    cameraDistanceTrigg.setComponentId(componentId);
                    cameraDistanceTrigg.setChannel(mavChan);
                    cameraDistanceTrigg.setVehicleId(1);
                    cameraDistanceTrigg.setTargetComponent(0);
                    cameraDistanceTrigg.setFrame(0);
                    cameraDistanceTrigg.setCommand(MAV_CMD_DO_SET_CAM_TRIGG_DIST);
                    cameraDistanceTrigg.setCurrent(0);
                    cameraDistanceTrigg.setAutocontinue(1);
                    cameraDistanceTrigg.setParam1(0);  // Camera trigger distance. 0 to stop triggering.	min:0	m
                    cameraDistanceTrigg.setParam2(0);  // camera shutter integration time
                    cameraDistanceTrigg.setParam3(1);  // Trigger camera once immediately. (0 = no trigger, 1 = trigger)	min:0 max:1 increment:1
                    cameraDistanceTrigg.setParam4(0);  //
                    cameraDistanceTrigg.setParam5(0);  //
                    cameraDistanceTrigg.setParam6(0);  //
                    cameraDistanceTrigg.setParam7(0);  //
                    cameraDistanceTrigg.setMissionType(0);
                    MissionList.append(cameraDistanceTrigg);
                }


                AdapterMissionUpload missionLand;
                QGeoCoordinate landCoord = SettingsHandler::getInstance()->getLandCoord();
                QGeoCoordinate landAltCoord = SettingsHandler::getInstance()->getLandAltCoord();

                //                qDebug()<<"landCoord..."<<landCoord.latitude()<<landCoord.longitude()<<landCoord<<landAltCoord<<vehicleType<<i;

                missionLand.setSystemID(targetSystemID);
                missionLand.setComponentId(componentId);
                missionLand.setChannel(mavChan);
                missionLand.setVehicleId(1);
                missionLand.setTargetComponent(0);
                missionLand.setFrame(MAV_FRAME_GLOBAL);
                missionLand.setCommand(MAV_CMD_DO_LAND_START); //MAV_CMD_NAV_RETURN_TO_LAUNCH
                missionLand.setCurrent(0);
                missionLand.setAutocontinue(1);
                missionLand.setParam1(0);
                missionLand.setParam2(0);
                missionLand.setParam3(0);
                missionLand.setParam4(0);
                missionLand.setParam5(0);
                missionLand.setParam6(0);
                missionLand.setParam7(0);
                missionLand.setMissionType(0);
                MissionList.append(missionLand);

                missionLand.setSystemID(targetSystemID);
                missionLand.setComponentId(componentId);
                missionLand.setChannel(mavChan);
                missionLand.setVehicleId(1);
                missionLand.setTargetComponent(0);
                if(TerrainSettings::getInstance()->getAltitudeMode() == "Terrain")
                {
                    missionLand.setFrame(MAV_FRAME_GLOBAL_TERRAIN_ALT);
                }
                else{
                    missionLand.setFrame(MAV_FRAME_GLOBAL_RELATIVE_ALT);
                }
                missionLand.setCommand(MAV_CMD_NAV_WAYPOINT);
                missionLand.setCurrent(0);
                missionLand.setAutocontinue(1);
                missionLand.setParam1(0);
                missionLand.setParam2(0);
                missionLand.setParam3(0);
                missionLand.setParam4(1);
                missionLand.setParam5(landAltCoord.latitude());
                missionLand.setParam6(landAltCoord.longitude());
                missionLand.setParam7(m_cordinateList.at(0).getFileAltitude().toDouble());
                missionLand.setMissionType(0);
                MissionList.append(missionLand);

                missionLand.setSystemID(targetSystemID);
                missionLand.setComponentId(componentId);
                missionLand.setChannel(mavChan);
                missionLand.setVehicleId(1);
                missionLand.setTargetComponent(0);
                missionLand.setFrame(MAV_FRAME_GLOBAL_RELATIVE_ALT);
                missionLand.setCommand(MAV_CMD_NAV_LAND); //MAV_CMD_NAV_RETURN_TO_LAUNCH
                missionLand.setCurrent(0);
                missionLand.setAutocontinue(1);
                missionLand.setParam1(0);
                missionLand.setParam2(0);
                missionLand.setParam3(0);
                missionLand.setParam4(1);
                missionLand.setParam5(landCoord.latitude());
                missionLand.setParam6(landCoord.longitude());

                if(altUnit == "fts"){
                    defaultMissionLandAlt = SettingsHandler::getInstance()->convertFeetsIntoMeters(SettingsHandler::getInstance()->getLandAltitude());
                }
                else{
                    defaultMissionLandAlt = SettingsHandler::getInstance()->getLandAltitude();
                }

                missionLand.setParam7(defaultMissionLandAlt);
                missionLand.setMissionType(0);
                MissionList.append(missionLand);
            }
            else{

                if(SettingsHandler::getInstance()->getMissionPlanType() == 1 || SettingsHandler::getInstance()->getMissionPlanType() == 3)
                {
                    AdapterMissionUpload cameraDistanceTrigg;
                    cameraDistanceTrigg.setSystemID(targetSystemID);
                    cameraDistanceTrigg.setComponentId(componentId);
                    cameraDistanceTrigg.setChannel(mavChan);
                    cameraDistanceTrigg.setVehicleId(1);
                    cameraDistanceTrigg.setTargetComponent(0);
                    cameraDistanceTrigg.setFrame(0);
                    cameraDistanceTrigg.setCommand(MAV_CMD_DO_SET_CAM_TRIGG_DIST);
                    cameraDistanceTrigg.setCurrent(0);
                    cameraDistanceTrigg.setAutocontinue(1);
                    cameraDistanceTrigg.setParam1(0);  // Camera trigger distance. 0 to stop triggering.	min:0	m
                    cameraDistanceTrigg.setParam2(0);  // camera shutter integration time
                    cameraDistanceTrigg.setParam3(1);  // Trigger camera once immediately. (0 = no trigger, 1 = trigger)	min:0 max:1 increment:1
                    cameraDistanceTrigg.setParam4(0);  //
                    cameraDistanceTrigg.setParam5(0);  //
                    cameraDistanceTrigg.setParam6(0);  //
                    cameraDistanceTrigg.setParam7(0);  //
                    cameraDistanceTrigg.setMissionType(0);
                    MissionList.append(cameraDistanceTrigg);
                }

                AdapterMissionUpload missiontakeoff;
                missiontakeoff.setSystemID(targetSystemID);
                missiontakeoff.setComponentId(componentId);
                missiontakeoff.setChannel(mavChan);
                missiontakeoff.setVehicleId(1);
                missiontakeoff.setTargetComponent(0);
                missiontakeoff.setFrame(MAV_FRAME_GLOBAL_RELATIVE_ALT);
                missiontakeoff.setCommand(MAV_CMD_NAV_RETURN_TO_LAUNCH); //MAV_CMD_NAV_RETURN_TO_LAUNCH
                missiontakeoff.setCurrent(0);
                missiontakeoff.setAutocontinue(1);
                missiontakeoff.setParam1(0);
                missiontakeoff.setParam2(0);
                missiontakeoff.setParam3(0);
                missiontakeoff.setParam4(0);
                missiontakeoff.setParam5(m_cordinateList.at(i).getLatitude().toDouble());
                missiontakeoff.setParam6(m_cordinateList.at(i).getLongitude().toDouble());
                missiontakeoff.setParam7(m_cordinateList.at(i).getFileAltitude().toDouble());
                missiontakeoff.setMissionType(0);
                MissionList.append(missiontakeoff);
            }


        }
    }

    m_preMissionList.clear();
    m_preMissionList = MissionList;
}

void MavlinkAdapter::writeGeoFence(QList<QGeoCoordinate> m_fenceCordList,double rtlLat,double rtlLong)
{
    m_fenceList = m_fenceCordList;
    MavlinkAdapter *m_mavlinkAdapter = MavlinkAdapter::getInstance();
    QGeoCoordinate tempCordinate;

    tempCordinate.setLatitude(rtlLat);
    tempCordinate.setLongitude(rtlLong);
    m_fenceList.insert(0,tempCordinate);

    m_mavlinkAdapter->sendMavlinkMessage("FENCE_TOTAL",m_fenceList.count(),2);
    m_mavlinkAdapter->writeFenceCordinates(m_fenceList);
}

void MavlinkAdapter :: setLatestCommandCount(QString commandString)
{
    for (auto &letter : commandString) {
        if (letter == '#')
        {
            QString data = commandString;
            QRegExp separator("[#]");
            QStringList list = data.split(separator);
            int count  =  list.last().toInt();
        }
    }
}

int MavlinkAdapter :: getLatestCommandCount(){
    return m_commandCount;
}

void MavlinkAdapter :: resumeMissionfromRTLCoord(QString commandString){
    for (auto &letter : commandString) {
        if (letter == 'R'){
            QString data = commandString;
            QRegExp separator("[R]");
            QStringList list = data.split(separator);
            QString latestString  =  list.last();
            latestString = "R" +latestString;
            m_rtlCommand = latestString;
        }
    }
}

void MavlinkAdapter :: setFlightEndFlag(int flightEnd){
    m_flightEndFlag = flightEnd;
}

int MavlinkAdapter :: getMissionListCount()
{
    return (MissionList.count()-1);
}

void MavlinkAdapter::startMotorTest()
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  missiontakeoff;

    m_readDatabase.readFromDatabase("FRAME_CLASS");
    int frame =m_readDatabase.getParamValue();

    int frameCount = 2; // Default Hex frame is given
    switch (frame) {
    case 1: frameCount = 4; break; // Quad frame
    case 2: frameCount = 6; break; // Hex frame
    case 3: frameCount = 8; break; // Octa frame
    }
    memset(&missiontakeoff, 0, sizeof(missiontakeoff));
    missiontakeoff.target_system =     1;
    missiontakeoff.target_component =  1;
    missiontakeoff.command =          MAV_CMD_DO_MOTOR_TEST;
    missiontakeoff.confirmation =      1;
    missiontakeoff.param1 = 1; // MOTOR INSTANCE NUMBER
    missiontakeoff.param2 = MOTOR_TEST_THROTTLE_PERCENT;
    missiontakeoff.param3 = 20; // THROTTLE_VALUE 20%
    missiontakeoff.param4 = 2;  // Timeout between tests
    missiontakeoff.param5 = frameCount; // MOTOR COUNT
    missiontakeoff.param6 = 2;
    missiontakeoff.param7 = 0;
    mavlink_msg_command_long_encode_chan(255,
                                         0,
                                         1 ,
                                         &msg,
                                         &missiontakeoff);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    qDebug()<<"Sending motor test command";
}

//void MavlinkAdapter::sendServoCommand(int servoChannel, bool turnOn)
//{
//    int pwmValue = turnOn ? 1600 : 800;

//    uint16_t messageLength;
//    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
//    mavlink_message_t msg;
//    mavlink_command_long_t delayCmd = {};

//    delayCmd.target_system = 1;
//    delayCmd.target_component = 1;
//    delayCmd.command = MAV_CMD_NAV_DELAY;
//    delayCmd.param1 = static_cast<float>(1);
//    delayCmd.param2 = static_cast<float>(0);

//    qDebug() << "[delayCmd] Preparing MAV_CMD_NAV_DELAY";

//    mavlink_msg_command_long_encode_chan(
//        MySerialPort::getInstance()->m_MSID,
//        MySerialPort::getInstance()->getComponentID(),
//        MySerialPort::getInstance()->getMavLinkChannel(),
//        &msg,
//        &delayCmd
//        );

//    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
//   // MySerialPort::getInstance()->write(reinterpret_cast<char *>(mavlinkBuffer), messageLength);
//    qDebug() << "[delayCmd] Sent to Drone";


//    /*********************** Servo CMD sent **********************/
//    uint16_t messageLength1;
//    uint8_t mavlinkBuffer1[MAVLINK_MAX_PACKET_LEN];
//    mavlink_message_t msg1;
//    mavlink_command_long_t servoCommand = {};



//    servoCommand.target_system = 1;
//    servoCommand.target_component = 1;
//    servoCommand.command = MAV_CMD_DO_SET_SERVO;
//    servoCommand.param1 = static_cast<float>(servoChannel);
//    servoCommand.param2 = static_cast<float>(pwmValue);

//    mavlink_msg_command_long_encode_chan(
//        MySerialPort::getInstance()->m_MSID,
//        MySerialPort::getInstance()->getComponentID(),
//        MySerialPort::getInstance()->getMavLinkChannel(),
//        &msg1,
//        &servoCommand
//        );

//    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer1, &msg1);
//    MySerialPort::getInstance()->write(reinterpret_cast<char *>(mavlinkBuffer1), messageLength1);
//    qDebug() << "[ServoCommand] Sent to SERVO" << servoChannel << (turnOn ? "ON (1600)" : "OFF (800)");
//}

//void MavlinkAdapter::sendServoToggle() {
//    int objDropServo = CameraGimbleController::getInstance()->loadAuxObjDropTrigger();
//    qDebug()<<"objDropServo"<<objDropServo;
//    ledState = !ledState;
//    sendServoCommand(objDropServo,ledState);
//}

bool MavlinkAdapter::getObjectDropPwmValues(){
    return m_PWMValue;
}
void MavlinkAdapter::sendServoCommand(int servoChannel, bool turnOn)
{
    int pwmValue = turnOn ? 1600 : 800;
     m_PWMValue = turnOn;
    qDebug() << "[ServoCommand] Preparing MAV_CMD_DO_SET_SERVO";
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t servoCommand = {};

    servoCommand.target_system = 1;
    servoCommand.target_component = 1;
    servoCommand.command = MAV_CMD_DO_SET_SERVO;
    servoCommand.param1 = static_cast<float>(servoChannel);
    servoCommand.param2 = static_cast<float>(pwmValue);

    mavlink_msg_command_long_encode_chan(
        MySerialPort::getInstance()->m_MSID,
        MySerialPort::getInstance()->getComponentID(),
        MySerialPort::getInstance()->getMavLinkChannel(),
        &msg,
        &servoCommand
    );

    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write(reinterpret_cast<char *>(mavlinkBuffer), messageLength);
    qDebug() << "[ServoCommand] Sent to SERVO" << servoChannel << (turnOn ? "ON (1600)" : "OFF (800)");
}

void MavlinkAdapter::sendServoToggle() {
    int objDropServo = CameraGimbleController::getInstance()->loadAuxObjDropTrigger();
    qDebug()<<"objDropServo"<<objDropServo;
    ledState = !ledState;
    sendServoCommand(objDropServo,ledState);
}
