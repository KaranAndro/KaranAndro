/*************************************************************************************************************
 * camera.cpp
 * @date                06/01/2020
 * @author              Kanchan Borade
 * @email               kanchan.borade@pdrl.in
 * @description         camera mavlink commands functions
 *
 * @copyrights PDRL 2020

**************************************************************************************************************/

#include "camera.h"
#include "MissionManager/Mission/MissionUpload/mavlinkadapter.h"
#include "ardupilotmega/mavlink.h"
#include "Mavlink/mavlink_helpers.h"
#include "VehicleManager/CommLink/myserialport.h"
#include "common/mavlink.h"
#include "ardupilotmega/mavlink.h"
#include "Mavlink/mavlink_helpers.h"
#include "mainwindowglobalcontext.h"

CameraTriggerController::CameraTriggerController()
{

}



/*************************************************************************************************************
 * @brief               sendCameraStopVideoCap() Stop the current video capture (recording).
 *
 * @date                10/02/2021
 * @author              Sujata Sirsat
 * @param               none
 * @return              none
**************************************************************************************************************/
void CameraTriggerController::sendCameraCaptureStatusRequest()
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  camcap;

    memset(&camcap, 0, sizeof(camcap));
    camcap.target_system =     255;
    camcap.target_component =  0;
    camcap.command =          MAV_CMD_REQUEST_CAMERA_CAPTURE_STATUS;
    camcap.confirmation =      1;
    camcap.param1 =            1; //Capture status 0: no Action  1:Request camera capture status
    camcap.param2 =            0; //reserved (all remaining params)
    camcap.param3 =            0; //
    camcap.param4 =            0; //
    camcap.param5 =            0; //
    camcap.param6 =            0;
    camcap.param7 =            0;
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                      MySerialPort::getInstance()->getComponentID(),
                                      MySerialPort::getInstance()->getMavLinkChannel() , &msg,&camcap);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    //qDebug()<<"camera capture status message request sent ";

}
/*************************************************************************************************************
 * @brief               sendCameraStartVideoCap() Start the current video capture (recording).
 *
 * @date                06/01/2020
 * @author              Kanchan Borade
 * @param               none
 * @return              none
**************************************************************************************************************/
void CameraTriggerController::sendCameraStartVideoCap()
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  camcap;

    memset(&camcap, 0, sizeof(camcap));
    camcap.target_system =     255;
    camcap.target_component =  0;
    camcap.command =          MAV_CMD_VIDEO_START_CAPTURE;
    camcap.confirmation =      1;
    camcap.param1 =            0; //stream ID	Video Stream ID (0 for all streams)	min:0 increment:1
    camcap.param2 =            0; //Status Frequency	Frequency CAMERA_CAPTURE_STATUS messages should be sent while recording (0 for no messages, otherwise frequency)	min:0
    camcap.param3 =            0; //Reserved (all remaining params)
    camcap.param4 =            0; //
    camcap.param5 =            0; //
    camcap.param6 =            0;
    camcap.param7 =            0;
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                      MySerialPort::getInstance()->getComponentID(),
                                      MySerialPort::getInstance()->getMavLinkChannel() , &msg,&camcap);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    //qDebug()<<"started capturing the video";

}

/*************************************************************************************************************
 * @brief               sendCameraTriggDist() Mission command to set camera trigger distance for this flight.
 *                      The camera is triggered each time this distance is exceeded.
 *                      This command can also be used to set the shutter integration time for the camera.
 *                      command after a mode change if the camera supports video streaming.
 *
 * @date                06/01/2020
 * @author              Kanchan Borade
 * @param               none
 * @return              none
**************************************************************************************************************/
void CameraTriggerController::sendCameraTriggDist()
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  camcap;

    memset(&camcap, 0, sizeof(camcap));
    camcap.target_system =     255;
    camcap.target_component =  0;
    camcap.command =          MAV_CMD_DO_SET_CAM_TRIGG_DIST;
    camcap.confirmation =      1;
    camcap.param1 =            0; //Distance	Camera trigger distance. 0 to stop triggering.	min:0	m
    camcap.param2 =            -1; //Shutter	Camera shutter integration time. -1 or 0 to ignore	min: -1 increment:1	ms
    camcap.param3 =            0; //rigger	Trigger camera once immediately. (0 = no trigger, 1 = trigger)	min:0 max:1 increment:1
    camcap.param4 =            0; //EMPTY
    camcap.param5 =            0; //EMPTY
    camcap.param6 =            0;//EMPTY
    camcap.param7 =            0; //EMPTY
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                      MySerialPort::getInstance()->getComponentID(),
                                      MySerialPort::getInstance()->getMavLinkChannel() , &msg,&camcap);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    //qDebug()<<"Camera mode set";
}


void CameraTriggerController::resetCameraTriggDist(){
    if(MySerialPort::getInstance()->isSerialPortOpen()){
        MavlinkAdapter::getInstance()->sendMavlinkMessage( "CAM_TRIGG_DIST", 0.0);
        m_readDatabase.updateValueInDatabase("CAM_TRIGG_DIST", 0.0);
    }
}


/*************************************************************************************************************
 * @brief              sendCameraTriggNowMsg() Send a camera_trigger message
 * @param              chan MAVLink channel to send the message
 *
 * @param              time_usec [us] Timestamp for image frame (UNIX Epoch time or time since system boot). The receiving end can infer timestamp format (since 1.1.1970 or since system boot) by checking for the magnitude the number.
 * @param              seq  Image frame sequence
 *
 * @date                14/01/2020
 * @author              Kanchan Borade
 * @param               none
 * @return              none
**************************************************************************************************************/
void CameraTriggerController::sendCameraTriggNowMsg()
{
    uint16_t messageLength;
    uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
    mavlink_message_t msg;
    mavlink_command_long_t  camcap;

    memset(&camcap, 0, sizeof(camcap));
    camcap.target_system =     1;
    camcap.target_component =  1;
    camcap.command =           MAV_CMD_DO_DIGICAM_CONTROL;
    camcap.confirmation =      0;
    camcap.param1 =            0; //Distance	Camera trigger distance. 0 to stop triggering.	min:0	m
    camcap.param2 =            0; //Shutter	Camera shutter integration time. -1 or 0 to ignore	min: -1 increment:1	ms
    camcap.param3 =            0; //Trigger Cmera once immediately. (0 = no trigger, 1 = trigger)	min:0 max:1 increment:1
    camcap.param4 =            0; //EMPTY
    camcap.param5 =            1; //EMPTY
    camcap.param6 =            0; //EMPTY
    camcap.param7 =            0; //EMPTY
    mavlink_msg_command_long_encode_chan(MySerialPort::getInstance()->m_MSID,
                                      MySerialPort::getInstance()->getComponentID(),
                                      MySerialPort::getInstance()->getMavLinkChannel() , &msg,&camcap);
    messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
    MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    //qDebug()<<"Camera capture";
}




/*************************************************************************************************************
 * @brief               setCamRelayPin();
 *
 * @date                13/01/2020
 * @author              Kanchan Borade
 * @param               QString paramName, float paramValue, uint8_t paramType
 * @return              none
**************************************************************************************************************/
void CameraTriggerController::setCamRelayPin()
{
    MavlinkAdapter *m_mavlinkAdapter = MavlinkAdapter::getInstance();
    //qDebug()<< "sending camera settings to ardupilot" ;
    m_mavlinkAdapter->sendMavlinkMessage("RELAY_PIN",54,2);

}

void CameraTriggerController::stepZoom(int direction)
{
    Q_UNUSED(direction);
}
