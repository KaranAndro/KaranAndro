
/*
 *  myserialport.cpp
 *
 *  Created on: 28-Apr-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : MySerialPort class has the responsibility to configure and connect the serial port using the user selected parameters.
 *                This class performs all the read/write operations of MAVLink messages via various communication protocol such as serial port,
 *                TCP(Transmission Control Protocol) and UDP (User Datagram Protocol).
 *                This class handles the operations like Connect, Autoconnect, Disconnect, Reading data via serial port, writing data via serial port etc.
 *   Copyright: PDRL@2019
 */

#include "myserialport.h"
#include <QObject>
#include <QDebug>
#include <VehicleManager/CommLink/commlinksettings.h>
#include <stdlib.h>
#include <QMultiMap>
#include <qfile.h>
#include <QDateTime>
#include "mainwindowglobalcontext.h"
#include "RPAConf/Safety/Terrain/filemanager.h"
#include "GCSStyleControl/GlobalStyle/styleglobalsconsts.h"

#define GET_BIT_VAL(X,bitNum)  ((X>>bitNum)&0x1)

MySerialPort* MySerialPort::m_serialPort = nullptr;

double MySerialPort::m_headAngle;
double MySerialPort::m_desiredHeadAngle;

double MySerialPort::m_gimRoll;
double MySerialPort::m_gimPitch;
double MySerialPort::m_gimYaw;

QByteArray MySerialPort::message;
static const char V_TAG[] {"MySerialPort"};

uint8_t MySerialPort::m_MSID = 1;

MySerialPort* MySerialPort::getInstance()
{
    if (MySerialPort::m_serialPort == nullptr)
    {
        MySerialPort::m_serialPort = new MySerialPort(nullptr);
    }
    return MySerialPort::m_serialPort;
}

MySerialPort::MySerialPort(QObject *parent) :
    QObject(parent),
    m_uiupdater(UIUpdater::getInstance()),
    m_timer(new QTimer),
    m_telemTimer(new QTimer),
    m_paramDownloadTimer(new QTimer),
    m_waitParamReqTimer(new QTimer)
{
    loadSettings();
    if(m_serial == nullptr)
    {
        m_serial = new QSerialPort;
        if(QFile::exists("logfile.json"))
        {
            QFile::remove("logfile.json");
        }
    }
    if(m_socket == nullptr)
    {
        m_socket = new QTcpSocket;
    }


    if(m_bluetoothLink == nullptr)
    {
        m_bluetoothLink = BluetoothLink::getInstance();
    }

    setMavlinkSystemID(255);
    setComponentID(MAV_COMP_ID_MISSIONPLANNER);

    for (uint8_t mavlinkChannel = 0; mavlinkChannel < MAVLINK_COMM_NUM_BUFFERS; mavlinkChannel++) {
        if (!(2 & 1 << mavlinkChannel)) {
            mavlink_reset_channel_status(mavlinkChannel);
            // Start the channel on Mav 1 protocol
            mavlink_status_t* mavlinkStatus = mavlink_get_channel_status(mavlinkChannel);
            mavlinkStatus->flags |= MAVLINK_STATUS_FLAG_OUT_MAVLINK1;
            qDebug() << "allocateMavlinkChannel" << mavlinkChannel;
            setMavLinkChannel(mavlinkChannel);
            break;
        }
    }
    _current_version = 100; //mav version
    MySerialPort::m_serialPort = this;
    m_autoConnectTimer = new QTimer(this);
    m_heartBeatTimer = new QTimer(this);
    m_heartBeatTimer->start();
    m_heartBeatTimer->setInterval(1000);
    connect(m_heartBeatTimer, SIGNAL(timeout()), this, SLOT(sendHeartbeatMessage()),Qt::UniqueConnection);
    m_heartBeatTimer->start();
    setFirmwareVersion("NA");
    connect(this, SIGNAL(firmwareVersionSignal(mavlink_message_t)),this, SLOT(receiveFirmwareVersion(mavlink_message_t)));
    connect(FileManager::getInstance(), SIGNAL(listCommandComplete()),this, SLOT(checkDirectory()));
    connect(m_bluetoothLink, SIGNAL(connected()),this, SLOT(openSerialPort()));
}

void MySerialPort::setRCrawChn(quint16 ch1,quint16 ch2,quint16 ch3,quint16 ch4,quint16 ch5,quint16 ch6,quint16 ch7,quint16 ch8,quint16 ch9,quint16 ch10,quint16 ch11,quint16 ch12,quint16 ch13,quint16 ch14,quint16 ch15,quint16 ch16,quint16 ch17,quint16 ch18){
    mavlink_message_t msg;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];

    mavlink_rc_channels_override_t m_rcUpdatedChannels;

    m_rcUpdatedChannels.chan1_raw = (uint16_t)ch1;
    m_rcUpdatedChannels.chan2_raw = (uint16_t)ch2;
    m_rcUpdatedChannels.chan3_raw = (uint16_t)ch3;
    m_rcUpdatedChannels.chan4_raw = (uint16_t)ch4;
    m_rcUpdatedChannels.chan5_raw = (uint16_t)ch5;
    m_rcUpdatedChannels.chan6_raw = (uint16_t)ch6;
    m_rcUpdatedChannels.chan7_raw = (uint16_t)ch7;
    m_rcUpdatedChannels.chan8_raw = (uint16_t)ch8;
    m_rcUpdatedChannels.chan9_raw = (uint16_t)ch9;
    m_rcUpdatedChannels.chan10_raw = (uint16_t)ch10;
    m_rcUpdatedChannels.chan11_raw = (uint16_t)ch11;
    m_rcUpdatedChannels.chan12_raw = (uint16_t)ch12;
    m_rcUpdatedChannels.chan13_raw = (uint16_t)ch13;
    m_rcUpdatedChannels.chan14_raw = (uint16_t)ch14;
    m_rcUpdatedChannels.chan15_raw = (uint16_t)ch15;
    m_rcUpdatedChannels.chan16_raw = (uint16_t)ch16;
    m_rcUpdatedChannels.chan17_raw = (uint16_t)ch17;
    m_rcUpdatedChannels.chan18_raw = (uint16_t)ch18;
    m_rcUpdatedChannels.target_system = 1;
    m_rcUpdatedChannels.target_component = 0;

    mavlink_msg_rc_channels_override_encode(MySerialPort::getInstance()->m_MSID,
                                            MySerialPort::getInstance()->getComponentID(),
                                            &msg,
                                            &m_rcUpdatedChannels);

    len = mavlink_msg_to_send_buffer(buf, &msg);

    MySerialPort::getInstance()->write((char *)buf, len);
}

/// @brief This function will return that is serial port open or not.
bool MySerialPort::isSerialPortOpen()
{
    return serialPortIsOpenFlag1;
}

/// @brief This function is responsible to Open the serial port using user selected configurations.
void MySerialPort::openSerialPort()
{
    if(isOpen() && selectedInterface != INTERFACE_BLUETOOTH)
    {
        close();
    }
    if(selectedInterface == INTERFACE_SERIAL)
    {
        // read data from Settings structure assigned by user
        serialPortSettings = CommLinkSettings::getInstance()->settings();
        const CommLinkSettings::SerialParam serialParam = CommLinkSettings::getInstance()->serialParam();
        m_serial->setPortName(serialPortSettings.name);
        qDebug() << "COM Port : "<< serialPortSettings.name;
        m_serial->setBaudRate(serialPortSettings.baudRate);
        qDebug() << "Baud Rate : "<< serialPortSettings.baudRate;
        m_serial->setDataBits(serialPortSettings.dataBits);
        qDebug() << "Data Bits :" << serialPortSettings.dataBits;
        m_serial->setParity(serialPortSettings.parity);
        qDebug() << "Parity :" << serialPortSettings.parity;
        m_serial->setFlowControl(serialPortSettings.flowControl);
        qDebug() << "Flow Control :" << serialPortSettings.flowControl;
        GCSLog::getInstance()->i("myserialportLogs","Com Port : Serial Serial Port : "+serialPortSettings.name+" Baud Rate : "+QString::number(serialPortSettings.baudRate)+" Data Bits : "+QString::number(serialPortSettings.dataBits)+" Parity : "+QString::number(serialPortSettings.parity));
        m_serialNumber = serialParam.serialNumber;
    }
    if (open(QIODevice::ReadWrite))
    {
        saveSettings();
        serialPortIsOpenFlag = " Connected ";
        serialPortIsOpenFlag1 = true;
        emit connectionPropertyChanged();
        m_ProgressBarvalue = 0;

        setDroneIdProperty(m_serialNumber);
        qDebug()<<"setDroneIdProperty "<< m_serialNumber;


        if(m_autoConnectTimer->isActive())
        {
            m_autoConnectTimer->stop();
        }
        if(selectedInterface == INTERFACE_SERIAL)
        {
            m_serial->clearError();
        }
        sendHeartbeatMessage(true);
        // disconnect device if data not received over serial port
        m_timer->start();
        m_timer->setInterval(m_fcHeartBeatTimeOut * 1000);
        connect(m_timer, SIGNAL(timeout()), this, SLOT(disconnectDevice()),Qt::UniqueConnection);
        connect(m_telemTimer, SIGNAL(timeout()), this, SLOT(commDataLost()),Qt::UniqueConnection);

        // timer to check that all parameters are downloaded or not
        m_paramDownloadTimer->start();
        m_paramDownloadTimer->setInterval(5000);
        connect(m_paramDownloadTimer, SIGNAL(timeout()), this, SLOT(isParamDownload()),Qt::UniqueConnection);
        qDebug()<<"Connection Data Received";
        emit showMessageBoxToConnectSerialPort();
       // emit serialPortConnected("");
        showStatusMessage("Connected");
        connect(m_serial, SIGNAL(readyRead()), this, SLOT(readData()),Qt::UniqueConnection);
        connect(this, &MySerialPort::handleRequestNextWaypoint,MavlinkAdapter().getInstance(), &MavlinkAdapter::requestMissionItem, Qt::UniqueConnection);
        connect(this, &MySerialPort::handleMissionUploadItems,MavlinkAdapter().getInstance(),&MavlinkAdapter::writeMissionIatems, Qt::UniqueConnection);
        connect(this, &MySerialPort::handleWaypointDownloadFinish,this, &MySerialPort::storeWaypointsInFile, Qt::UniqueConnection);
        paramIDMap.clear();
        paramValueMap.clear();
        paramCountMAp.clear();
        paramTypeMap.clear();
        _waitingReadParamIndexMap.clear();
        //        MavlinkAdapter::getInstance()->refreshParameters();
        sendAutopilotVersionMessage(m_MSID,MySerialPort::getInstance()->getComponentID());
        sendSetMessageIntervalMessage();
        sendDataStreamMessage(0,3);

        updateStreamRateRawSensors(1);
        FileManager::getInstance()->listDirectory("APM");       // get the list of files and directories in APM folder
        MavlinkAdapter::getInstance()->refreshParameters(); // modification
    }
    // }
    else{
        if(m_autoConnectTimer->isActive())
        {
            closeSerialPort(0);
        }
        else if(isSerialPortOpen())
        {
            emit showMessageBoxSerialPortAlreadyConnected();
        }
        else{
            emit showMessageBoxUnableToConnectSeralPort();
            showStatusMessage(tr("Open error"));
            serialPortIsOpenFlag = " Please Connect device ";
        }

        qDebug()<<"serialPortIsOpenFlag "<<serialPortIsOpenFlag<<"serialPortIsOpenFlag1"<<serialPortIsOpenFlag1;
    }
}
/// @brief This function is responsible to close the serial port and display popup message on UI.
/// @param showPopup : it decides that need to show popup message on ui or not. 1:show popup   0: dont show popup
void MySerialPort::closeSerialPort(int showPopup)
{
    qDebug()<<"called from closeSerialPort";
    serialPortIsOpenFlag1 = false;
    emit connectionPropertyChanged();
    m_paramDownloadTimer->stop();
    m_telemTimer->stop();
    m_timer->stop();
    MavlinkAdapter::getInstance()->setIsParamRefreshSent(false);

    if (isOpen())
    {
        close();
        if(!m_autoConnectTimer->isActive())
        {
            if(showPopup)
                emit showMessageBoxSerialPortDisconnected();
            //MainWindowGlobalContext::getInstance()->addMessageBox("Serial Port","Serial Port Disconnected",INFO);
            showStatusMessage(tr("Disconnected"));
        }
        serialPortIsOpenFlag=" Disconnected ";

    }
    else {
        showStatusMessage(tr("Serial Port not Connected"));
        serialPortIsOpenFlag=" not connected ";
    }
}

/// @brief this function is used to write data over serial port
/// @param data : data need to be write on serial port
void MySerialPort::writeData(const QByteArray &data)
{
    m_serial->write(data);
}

void MySerialPort::readDataBluetooth(QByteArray inData)
{
    readData(inData);
}
/// @brief This function is responsible to read the data from serial port and handle various operations depends on that data.
void MySerialPort::readData()
{
    readData(readAll());
}

/// @brief This function is responsible to read the data from serial port and handle various operations depends on that data.
void MySerialPort::readData(QByteArray mdata)
{
    if(mdata.count() <= 0)
        return;

    mavlink_message_t msg;
    mavlink_status_t status;
    int count = mdata.size();

    if(count == 0)
    {
        return;
    }
    else
    {
        for (int i = 0; i < mdata.size(); i++)          // read message byte by byte
        {
            if(mavlink_parse_char(MAVLINK_COMM_0, mdata.at(i), &msg, &status))
            {

                // Got a valid message
                if (!decodedFirstMavlinkPacket()) {
                    setDecodedFirstMavlinkPacket(true);
                    mavlink_status_t* mavlinkStatus = mavlink_get_channel_status(getMavLinkChannel());
                    if (!(mavlinkStatus->flags & MAVLINK_STATUS_FLAG_IN_MAVLINK1) && (mavlinkStatus->flags & MAVLINK_STATUS_FLAG_OUT_MAVLINK1)) {
                        qDebug() << "Switching outbound to mavlink 2.0 due to incoming mavlink 2.0 packet:" << mavlinkStatus << getMavLinkChannel() << mavlinkStatus->flags;
                        mavlinkStatus->flags &= ~MAVLINK_STATUS_FLAG_OUT_MAVLINK1;
                        // Set all links to v2
                        setVersion(200);
                        sendHeartbeatMessage();
                    }
                }

#ifdef __android__
                VideoManager::getInstance()->videoSreamControl()->_mavlinkMessageReceived(msg);
#endif

                //FileManager::getInstance()->receiveMessage(msg);

                if(msg.msgid == MAVLINK_MSG_ID_COMMAND_ACK)
                {
                    mavlink_msg_command_ack_decode(&msg, &m_commandAckMsg);
                    qDebug() << "Command :" << m_commandAckMsg.command;
                    qDebug() << "Result :" << m_commandAckMsg.result;
                    emit mavlinkCommandResult(m_commandAckMsg.command, m_commandAckMsg.result);

                }

                else if(msg.msgid == MAVLINK_MSG_ID_RC_CHANNELS){
                    mavlink_msg_rc_channels_decode(&msg , &m_rcChannels);
                    uint16_t pwmRawValues[18];
                    pwmRawValues[0] =  m_rcChannels.chan1_raw;
                    pwmRawValues[1] =  m_rcChannels.chan2_raw;
                    pwmRawValues[2] =   m_rcChannels.chan3_raw;
                    pwmRawValues[3] =   m_rcChannels.chan4_raw;
                    pwmRawValues[4] =    m_rcChannels.chan5_raw;
                    pwmRawValues[5] =      m_rcChannels.chan6_raw;
                    pwmRawValues[6] =     m_rcChannels.chan7_raw;
                    pwmRawValues[7] =   m_rcChannels.chan8_raw;
                    pwmRawValues[8] =    m_rcChannels.chan9_raw;
                    pwmRawValues[9] =    m_rcChannels.chan10_raw;
                    pwmRawValues[10] =   m_rcChannels.chan11_raw;
                    pwmRawValues[11] =    m_rcChannels.chan12_raw;
                    pwmRawValues[12] =    m_rcChannels.chan13_raw;
                    pwmRawValues[13] =    m_rcChannels.chan14_raw;
                    pwmRawValues[14] =    m_rcChannels.chan15_raw;
                    pwmRawValues[15] =    m_rcChannels.chan16_raw;
                    pwmRawValues[16] =     m_rcChannels.chan17_raw;
                    pwmRawValues[17] =     m_rcChannels.chan18_raw;
                    //For RC Channel RSSI Strength
                    //                    qDebug()<<"RSSI Value:"<<m_rcChannels.rssi;
                    int rssi = m_rcChannels.rssi;
                    rssi = (rssi / 255.0 ) * 100;	//converting to percent
                    emit rssiStrength(rssi);

                    UIUpdater::getInstance()->setRCPWMChanDataToUpdater(pwmRawValues);
                    RCCalibrationController::getInstance()->setRCPWMChanDataToUpdater(pwmRawValues);
                    RCCalibrationController::getInstance()->getRCRollPitchYawUpdatedChannels();
                    UIUpdater::getInstance()->setRCChannelCounts(m_rcChannels.chancount);

                    RCCalibrationController::getInstance()->setAllChannelsPWMValue(pwmRawValues);
                    UIUpdater::getInstance()->setRCThrottlePWMDataToUpdater(m_rcChannels.chan1_raw,m_rcChannels.chan2_raw,
                                                                            m_rcChannels.chan3_raw,m_rcChannels.chan4_raw,
                                                                            m_rcChannels.chan5_raw, m_rcChannels.chan6_raw,
                                                                            m_rcChannels.chan7_raw,m_rcChannels.chan8_raw);
                    UIUpdater::getInstance()->setRCRollPWMDataToUpdater(m_rcChannels.chan1_raw,m_rcChannels.chan2_raw,
                                                                        m_rcChannels.chan3_raw,m_rcChannels.chan4_raw,
                                                                        m_rcChannels.chan5_raw, m_rcChannels.chan6_raw,
                                                                        m_rcChannels.chan7_raw,m_rcChannels.chan8_raw);
                    UIUpdater::getInstance()->setRCPitchPWMDataToUpdater(m_rcChannels.chan1_raw,m_rcChannels.chan2_raw,
                                                                         m_rcChannels.chan3_raw,m_rcChannels.chan4_raw,
                                                                         m_rcChannels.chan5_raw, m_rcChannels.chan6_raw,
                                                                         m_rcChannels.chan7_raw,m_rcChannels.chan8_raw);
                    UIUpdater::getInstance()->setRCYawPWMDataToUpdater(m_rcChannels.chan1_raw,m_rcChannels.chan2_raw,
                                                                       m_rcChannels.chan3_raw,m_rcChannels.chan4_raw,
                                                                       m_rcChannels.chan5_raw, m_rcChannels.chan6_raw,
                                                                       m_rcChannels.chan7_raw,m_rcChannels.chan8_raw);
                    FlightModesController::getInstance()->setRcChannelPWMValue(m_rcChannels.chan1_raw,m_rcChannels.chan2_raw,
                                                                               m_rcChannels.chan3_raw,m_rcChannels.chan4_raw,
                                                                               m_rcChannels.chan5_raw, m_rcChannels.chan6_raw,
                                                                               m_rcChannels.chan7_raw,m_rcChannels.chan8_raw);

                    emit rcPWMChannelSignal();
                }

                else if(msg.msgid == MAVLINK_MSG_ID_MAG_CAL_PROGRESS)
                {
                    mavlink_msg_mag_cal_progress_decode(&msg,&m_magCalProgress);
                    UIUpdater::getInstance()->sendMagCalibrationProgress(m_magCalProgress.compass_id,
                                                                         m_magCalProgress.cal_status,
                                                                         m_magCalProgress.completion_pct);

                }

                else if(msg.msgid == MAVLINK_MSG_ID_AUTOPILOT_VERSION)
                {
                    mavlink_msg_autopilot_version_decode(&msg, &m_autopilotVersion);
                    //  bool ftpCap = GET_BIT_VAL(m_autopilotVersion.capabilities, 5);      // check that firmware version capable for file transfer protocol
                    // bool terrainCap = GET_BIT_VAL(m_autopilotVersion.capabilities, 9);   // check that firmware version capable for terrain following
                    emit firmwareVersionSignal(msg);
                }
                else if(msg.msgid == MAVLINK_MSG_ID_MISSION_ITEM_INT)
                {
                    // MavlinkAdapter::getInstance()->requestMissionItem();
                    mavlink_msg_mission_item_int_decode(&msg, &m_msgItem);
                    QString alt = QString::number(m_msgItem.z);
                    QString speed = QString::number(Flightflyplanning::getInstance()->getDefaultSpeedToMission(), 'f', 10);
                    double  latC = m_msgItem.x/pow(10,7);
                    double longC = m_msgItem.y/pow(10,7);
                    //                    qDebug()<<"speed:"<<(Flightflyplanning::getInstance()->getDefaultSpeedToMission());
                    //   qDebug()<<"command:: "<<m_msgItem.command<<m_msgItem.seq<<m_msgItem.x<<m_msgItem.y;
                    if(m_msgItem.seq == 0){//skip first wp which is takeoff wp
                    }
                    else if(m_msgItem.command == 16 && m_msgItem.x != 0 && m_msgItem.y != 0)
                    {
                        // qDebug()<<"inn serial port readData function....."<<m_msgItem.x<<"long:"<<m_msgItem.y<<"command:"<<m_msgItem.command<<"speed:"<<speed<<alt;
                        MainWindowGlobalContext::getInstance()->model.addAsset(QGeoCoordinate(latC,longC),alt,speed,"","","","","","","","");
                        MainWindowGlobalContext::getInstance()->controller.addGeoCoordinates(QGeoCoordinate(latC,longC));
                        if(MainWindowGlobalContext::getInstance()->model.getListCount() == 1)
                            SettingsHandler::getInstance()->setFlightAltitude(m_msgItem.z);

                    }
                    //  qDebug()<<"m_MissionDownloadProgress "<<m_MissionDownloadProgress;

                    m_MissionDownloadProgress = (float)m_msgItem.seq/(float)missionCount;
                    if(m_msgItem.seq == missionCount-1)
                    {
                        m_MissionDownloadProgress = 1;
                        emit handleWaypointDownloadFinish();     // send signal to send next waypoint using mavlink message
                    }
                    else
                    {
                        emit handleRequestNextWaypoint(m_msgItem.seq+1);
                    }
                }

                else if(msg.msgid == MAVLINK_MSG_ID_MISSION_ACK )
                {
                    mavlink_msg_mission_ack_decode(&msg, &m_missionAck);
                    QJsonObject jObjectMissionAck;
                    jObjectMissionAck.insert("Message ID :", MAVLINK_MSG_ID_MISSION_REQUEST);
                    jObjectMissionAck.insert("Timestamp :", QDateTime::currentMSecsSinceEpoch());
                    jObjectMissionAck.insert("Mission type", m_missionAck.mission_type);
                    jObjectMissionAck.insert("Mission ack type" ,  m_missionAck.type);
                    jObjectMissionAck.insert("Mission Target system" , m_missionAck.target_system);
                }
                else if((msg.msgid ==  MAVLINK_MSG_ID_MISSION_REQUEST_INT) || (msg.msgid ==  MAVLINK_MSG_ID_MISSION_REQUEST))
                {
                    mavlink_msg_mission_request_int_decode(&msg,&xy);
                    QJsonObject jObjectMissionRequest;
                    jObjectMissionRequest.insert("Message ID :", MAVLINK_MSG_ID_MISSION_REQUEST);
                    jObjectMissionRequest.insert("Timestamp :", QDateTime::currentMSecsSinceEpoch());
                    jObjectMissionRequest.insert("Requested Sequnce no ", xy.seq);
                    jObjectMissionRequest.insert("Request Mission type" , xy.mission_type);
                    int sequenceNumber = (int)xy.seq;
                    UIUpdater::getInstance()->setSequenceNumberOfMissionWaypoint(sequenceNumber);
                    //  MainWindowGlobalContext::getInstance()->model.updatePlanUplaodProgressvalue(sequenceNumber);
                    emit handleMissionUploadItems(xy.seq);
                }
                //                if(msg.msgid == MAVLINK_MSG_ID_MISSION_REQUEST_LIST_LEN)
                //                {
                //                    mavlink_msg_mission_request_list_decode (&msg, &m_reqestMisson);
                //                }
                //                if(msg.msgid == MAVLINK_MSG_ID_TERRAIN_REQUEST)
                //                {
                //                    mavlink_msg_terrain_request_decode(&msg, &m_terrainRequest);
                //                    qDebug() << "Terrain request....................";
                //                    qDebug() << "lat :" << m_terrainRequest.lat;
                //                    qDebug() << "lon :" << m_terrainRequest.lon;
                //                    qDebug() << "mask :" << m_terrainRequest.mask;
                //                    qDebug() << "grid_spacing :" << m_terrainRequest.grid_spacing;


                //                    for (uint8_t i = 0; i < 56; i++)
                //                    {
                //                        // check to see if the ap requested this box.
                //                        if ((m_terrainRequest.mask & ((ulong) 1 << i)) > 0)
                //                        {
                //                            qDebug() << "mask decode :" << (m_terrainRequest.mask & ((ulong) 1 << i));
                //                            // get the requested lat and lon
                //                            double lat = m_terrainRequest.lat/1e7;
                //                            double lon = m_terrainRequest.lon/1e7;

                //                            // get the distance between grids
                //                            int bitgridspacing = m_terrainRequest.grid_spacing * 4;

                //                            qDebug() << "lat1 :" << lat;
                //                            qDebug() << "lon1 :" << lon;
                //                            qDebug() << "bitgridspacing :" << bitgridspacing;

                //                            //sendTerrainData(m_terrainRequest.lat, m_terrainRequest.lon, m_terrainRequest.grid_spacing, i);

                //                            //                            // get the new point, based on our current bit.
                //                            //                            var newplla = new PointLatLngAlt(lat, lon).gps_offset(bitgridspacing*(i%8),
                //                            //                                                                                  bitgridspacing*(int) Math.Floor(i/8.0));

                //                            //                            // send a 4*4 grid, based on the lat lon of the bitmask
                //                            //                            SendGrid(newplla.Lat, newplla.Lng, lastrequest.grid_spacing, i);

                //                            //                            // 12hz = (43+6) * 12 = 588 bps
                //                            //                            System.Threading.Thread.Sleep(1000/12);
                //                        }
                //                    }
                //                }
                //                if(msg.msgid == MAVLINK_MSG_ID_TERRAIN_DATA)
                //                {
                //                    mavlink_msg_terrain_data_decode(&msg, &m_terrainData);
                //                    qDebug() << "terrain data.......................";
                //                    qDebug() << "lat :" << m_terrainData.lat;
                //                    qDebug() << "lon :" << m_terrainData.lon;
                //                    qDebug() << "data :" << m_terrainData.data;
                //                    qDebug() << "gridbit :" << m_terrainData.gridbit;
                //                    qDebug() << "grid_spacing :" << m_terrainData.grid_spacing;

                //                    //m_terrainData.data = new short[16];
                //                }
                //                if(msg.msgid == MAVLINK_MSG_ID_TERRAIN_CHECK)
                //                {
                //                    mavlink_msg_terrain_check_decode(&msg, &m_terrainCheck);
                //                    qDebug() << "Terrain check.......................";
                //                    qDebug() << "lat :" << m_terrainCheck.lat;
                //                    qDebug() << "lon :" << m_terrainCheck.lon;
                //                }
                //                if(msg.msgid == MAVLINK_MSG_ID_TERRAIN_REPORT)
                //                {
                //                    mavlink_msg_terrain_report_decode(&msg, &m_terrainReport);
                //                    qDebug() << "Terrain report.......................";
                //                    //                    qDebug() << "lat : " << m_terrainReport.lat;
                //                    //                    qDebug() << "lon : " << m_terrainReport.lon;
                //                    //                    qDebug() << "loaded : " << m_terrainReport.loaded;
                //                    //                    qDebug() << "pending : " << m_terrainReport.pending;
                //                    //                    qDebug() << "spacing : " << m_terrainReport.spacing;
                //                    //                    qDebug() << "current height : " << m_terrainReport.current_height;
                //                    //                    qDebug() << "terrain height : " << m_terrainReport.terrain_height;
                //                }
                else if(msg.msgid == MAVLINK_MSG_ID_FILE_TRANSFER_PROTOCOL)
                {
                    FileManager::getInstance()->receiveMessage(msg);
                }
                else if(msg.msgid == MAVLINK_MSG_ID_STATUSTEXT)
                {
                    memset(&m_statusTextMsg,0,sizeof (m_statusTextMsg));
                    mavlink_msg_statustext_decode(&msg, &m_statusTextMsg);
                    QString statusTextMsg;
                    if(m_statusTextMsg.text[49] != 0)
                        statusTextMsg = QString::fromLocal8Bit(m_statusTextMsg.text,50);
                    else
                        statusTextMsg = QString::fromLocal8Bit(m_statusTextMsg.text);
                    emitStatusTextMessage(statusTextMsg);
                    QJsonObject jObjectStatusText;
                    jObjectStatusText.insert("Message ID :", MAVLINK_MSG_ID_STATUSTEXT);
                    jObjectStatusText.insert("Timestamp :", QDateTime::currentMSecsSinceEpoch());
                    jObjectStatusText.insert("Severity :", m_statusTextMsg.severity);
                    jObjectStatusText.insert("Text :", statusTextMsg);

                    qDebug()<<"Status txt"<<statusTextMsg;
                    if(QString(statusTextMsg) == "NPNT Fence breach")
                    {
                        if(logFenceBreach)
                            FlightNotifications::getInstance()->addFlightLogs(getDroneId(), "","NPNT", "", "Fence Breach, RTL triggered Lat:"+ QString::number(UIUpdater::getInstance()->getGPSLatitudeValue(), 'f', 15)+" Long:"+QString::number(UIUpdater::getInstance()->getGPSLongitudeValue(), 'f', 15));
                        logFenceBreach = 0;
                    }
                    else if(QString(statusTextMsg) == "NPNT Time breach")
                    {
                        if(logTimeBreach)
                            FlightNotifications::getInstance()->addFlightLogs(getDroneId(), "","NPNT", "", "Time Breach, RTL triggered Lat:"+ QString::number(UIUpdater::getInstance()->getGPSLatitudeValue(), 'f', 15)+" Long:"+QString::number(UIUpdater::getInstance()->getGPSLongitudeValue(), 'f', 15));
                        logTimeBreach = 0;
                    }
                    else if( QString(statusTextMsg).contains("Ag++") || QString(statusTextMsg).contains("fmuv") ||  QString(statusTextMsg).contains("fmuv ") ||   QString(statusTextMsg).contains("fmuv2") || QString(statusTextMsg).contains("fmuv3") || QString(statusTextMsg).contains("fmuv5") || QString(statusTextMsg).contains("mindpx-v2") || QString(statusTextMsg).contains("erlebrain2") || QString(statusTextMsg).contains("navigator") || QString(statusTextMsg).contains("navio") || QString(statusTextMsg).contains("navio2") || QString(statusTextMsg).contains("edge") || QString(statusTextMsg).contains("pxf") || QString(statusTextMsg).contains("pxfmini") || QString(statusTextMsg).contains("KakuteF4") || QString(statusTextMsg).contains("KakuteF7") || QString(statusTextMsg).contains("KakuteH7") || QString(statusTextMsg).contains("KakuteF7Mini") || QString(statusTextMsg).contains("KakuteF4Mini") || QString(statusTextMsg).contains("MambaF405v2") || QString(statusTextMsg).contains("MatekF405") || QString(statusTextMsg).contains("MatekF405-bdshot") || QString(statusTextMsg).contains("MatekF405-STD") || QString(statusTextMsg).contains("MatekF405-Wing") || QString(statusTextMsg).contains("MatekF765-Wing") || QString(statusTextMsg).contains("MatekF765-SE") || QString(statusTextMsg).contains("MatekF405-CAN") || QString(statusTextMsg).contains("MatekH743") || QString(statusTextMsg).contains("MatekH743-bdshot") || QString(statusTextMsg).contains("OMNIBUSF7V2") || QString(statusTextMsg).contains("sparky2") || QString(statusTextMsg).contains("omnibusf4") || QString(statusTextMsg).contains("omnibusf4pro") || QString(statusTextMsg).contains("omnibusf4pro-bdshot") || QString(statusTextMsg).contains("omnibusf4v6") || QString(statusTextMsg).contains("OmnibusNanoV6") || QString(statusTextMsg).contains("OmnibusNanoV6-bdshot") || QString(statusTextMsg).contains("mini-pix") || QString(statusTextMsg).contains("airbotf4") || QString(statusTextMsg).contains("revo-mini") || QString(statusTextMsg).contains("revo-mini-bdshot") || QString(statusTextMsg).contains("revo-mini-i2c") || QString(statusTextMsg).contains("revo-mini-i2c-bdshot") || QString(statusTextMsg).contains("CubeBlack") || QString(statusTextMsg).contains("CubeBlack+") || QString(statusTextMsg).contains("CubePurple") || QString(statusTextMsg).contains("Pixhawk1") || QString(statusTextMsg).contains("Pixhawk1-1M") || QString(statusTextMsg).contains("Pixhawk4") || QString(statusTextMsg).contains("Pixhawk4-bdshot") || QString(statusTextMsg).contains("Pix32v5") || QString(statusTextMsg).contains("PH4-mini") || QString(statusTextMsg).contains("CUAVv5") || QString(statusTextMsg).contains("CUAVv5-bdshot") || QString(statusTextMsg).contains("CUAVv5Nano") || QString(statusTextMsg).contains("CUAVv5Nano-bdshot") || QString(statusTextMsg).contains("CUAV-Nora") || QString(statusTextMsg).contains("CUAV-X7") || QString(statusTextMsg).contains("CUAV-X7-bdshot") || QString(statusTextMsg).contains("mRoX21") || QString(statusTextMsg).contains("Pixracer") || QString(statusTextMsg).contains("Pixracer-bdshot") || QString(statusTextMsg).contains("F4BY") || QString(statusTextMsg).contains("mRoX21-777") || QString(statusTextMsg).contains("mRoControlZeroF7") || QString(statusTextMsg).contains("mRoNexus") || QString(statusTextMsg).contains("mRoPixracerPro") || QString(statusTextMsg).contains("mRoPixracerPro-bdshot") || QString(statusTextMsg).contains("mRoControlZeroOEMH7") || QString(statusTextMsg).contains("mRoControlZeroClassic") || QString(statusTextMsg).contains("mRoControlZeroH7") || QString(statusTextMsg).contains("mRoControlZeroH7-bdshot") || QString(statusTextMsg).contains("F35Lightning") || QString(statusTextMsg).contains("speedybeef4") || QString(statusTextMsg).contains("SuccexF4") || QString(statusTextMsg).contains("DrotekP3Pro") || QString(statusTextMsg).contains("VRBrain-v51") || QString(statusTextMsg).contains("VRBrain-v52") || QString(statusTextMsg).contains("VRUBrain-v51") || QString(statusTextMsg).contains("VRCore-v10") || QString(statusTextMsg).contains("VRBrain-v54") || QString(statusTextMsg).contains("TBS-Colibri-F7") || QString(statusTextMsg).contains("Durandal") || QString(statusTextMsg).contains("Durandal-bdshot") || QString(statusTextMsg).contains("CubeOrange") || QString(statusTextMsg).contains("CubeOrange-bdshot") || QString(statusTextMsg).contains("CubeYellow") || QString(statusTextMsg).contains("R9Pilot") || QString(statusTextMsg).contains("QioTekZealotF427") || QString(statusTextMsg).contains("QioTekZealotH743") || QString(statusTextMsg).contains("BeastH7") || QString(statusTextMsg).contains("BeastF7") || QString(statusTextMsg).contains("FlywooF745") || QString(statusTextMsg).contains("FlywooF745Nano") || QString(statusTextMsg).contains("luminousbee5") || QString(statusTextMsg).contains("MambaF405US-I2C") || QString(statusTextMsg).contains("Swan-K1") || QString(statusTextMsg).contains("obal") ||  QString(statusTextMsg).contains("DESKTOP") || QString(statusTextMsg).contains("LAPTOP") )
                    {
                        QString datastr(statusTextMsg);
                        QList<QString> datalst = datastr.split(" ");
                        qDebug() << "datalst.size() : " << datalst.size();
                        //                            if(datalst.size() >= 4)
                        {
                            char droneIdArray[4][30];
                            QString did;
                            if(QString(statusTextMsg).contains("DESKTOP")|| QString(statusTextMsg).contains("LAPTOP")  )
                            {
#ifdef __android__
                                did = "P0000SIM_ANDR_"+QString(statusTextMsg);
#else
                                did = "AG000SIM_DESK_"+QString(statusTextMsg);
#endif
                            }
                            else
                            {
                                sscanf(m_statusTextMsg.text,"%s %s %s %s",(char*)&droneIdArray[0],(char*)&droneIdArray[1],(char*)&droneIdArray[2],(char*)&droneIdArray[3]);
                                if(datalst.size() >= 4)
                                    did = QString(droneIdArray[1])+ QString(droneIdArray[2])+ QString(droneIdArray[3]);//QString("AG000")+droneIdArray[1]+droneIdArray[2]+droneIdArray[3];
                            }
                            qDebug()<<"Drone ID: " << did;
                            setDroneIdProperty(did);
                        }
                    }
                    if(QString(statusTextMsg).contains("AGPilot") || QString(statusTextMsg).contains("BhuMI") ||  QString(statusTextMsg).contains("AgPilot")){
                        //qDebug()<<"called from if loop";
                        VehicleTypeManager::getInstance()->setVehicleType(statusTextMsg);
                        setFirmwareVersion(statusTextMsg);
                        VehicleTypeManager::getInstance()->setVehicleType();

                    }

                }

                else if(msg.msgid == MAVLINK_MSG_ID_MISSION_COUNT)
                {
                    mavlink_msg_mission_count_decode(&msg,&m_missionCount);
                    if(missionCountRequested == true)
                    {
                        m_MissionDownloadProgress = 0;
                        missionCountRequested = false;
                        missionCount = m_missionCount.count;
                        MavlinkAdapter::getInstance()->setMissionCount(missionCount);
                        if(missionCount > 0) //request next waypoint if mission count is more than 0
                        {
                            m_MissionDownloadProgress = 1;
                            emit handleRequestNextWaypoint(0);
                        }
                        QJsonObject jObjectMissionCount;
                        jObjectMissionCount.insert("Message ID :", MAVLINK_MSG_ID_MISSION_COUNT);
                        jObjectMissionCount.insert("Timestamp :", QDateTime::currentMSecsSinceEpoch());
                        jObjectMissionCount.insert("Mission type:",m_missionCount.mission_type);
                        jObjectMissionCount.insert(" Mission Target :", m_missionCount.target_system);
                        jObjectMissionCount.insert(" Mission count :",  m_missionCount.count);
                    }
                }

                else if(msg.msgid == MAVLINK_MSG_ID_SET_MODE){
                    mavlink_msg_set_mode_decode(&msg, &m_setMode);
                    //  qDebug()<<"setMode :: "<<m_setMode.base_mode<<m_setMode.custom_mode<<m_setMode.target_system;

                }
                else if(msg.msgid == MAVLINK_MSG_ID_HEARTBEAT)
                {
                    if( (msg.sysid == 1) && (msg.compid == 1))
                    {
                        heartbeatHash.insert(MAVLINK_MSG_ID_HEARTBEAT, QDateTime::currentMSecsSinceEpoch());
                        emit heartbeatSignal(msg);
                        mavlink_msg_heartbeat_decode(&msg, &m_heartbeatMsg);

                        // check that the heartbeat message received after every 1 second. if not then your connection with device is lost.
                        m_timer->stop();
                        m_telemTimer->stop();
                        if(getSerialPortConnectFlag() == 1)
                        {
                            qDebug()<<"getSerialPortConnectFlag"<<getSerialPortConnectFlag();
                            emit resendheartbeatSignal();
                            setSerialPortConnectFlag(0);
                        }

                        serialPortIsOpenFlag1 = true;
                        emit connectionPropertyChanged();
                        isDeviceDisconnected = true;
                        m_timer->start();
                        m_telemTimer->start();
                        m_telemTimer->setInterval(m_telemTimeOut * 1000);

                        m_uiupdater->sendHeartbeatDataToUpdater(m_heartbeatMsg.type,
                                                                m_heartbeatMsg.autopilot,
                                                                m_heartbeatMsg.base_mode,
                                                                m_heartbeatMsg.custom_mode,
                                                                m_heartbeatMsg.system_status,
                                                                m_heartbeatMsg.mavlink_version);

                        //  qDebug()<<"custom"<<m_heartbeatMsg.custom_mode<<"system"<<m_heartbeatMsg.system_status<<"base"<<m_heartbeatMsg.base_mode;

                        if(m_heartbeatMsg.base_mode == 217 || m_heartbeatMsg.base_mode == 209)
                        {
                            if(m_armStatus == 0)
                            {
                                emit vehicleArmed();
                                m_armStatus = 1;
                                FlightNotifications :: getInstance()->addFlightLogs(getDroneId(), "","Flight", ProjectStructure::getInstance()->getFlightId(), LocalStrings::getInstance()->getLocalTextValue("armSts"));
                                AudioModule::getInstance()->speak(LocalStrings::getInstance()->getLocalTextValue("armSts"), true);
                                HandleMavlinkResponse::getInstance()->errorMessages();
                            }
                        }
                        else if(m_heartbeatMsg.base_mode == 89 || m_heartbeatMsg.base_mode == 81)
                        {
                            if(m_armStatus == 1)
                            {
                                emit vehicleDisArmed();
                                m_armStatus = 0;
                                FlightNotifications :: getInstance()->addFlightLogs(getDroneId(), "","Flight", ProjectStructure::getInstance()->getFlightId(), LocalStrings::getInstance()->getLocalTextValue("disarmSts"));
                                AudioModule::getInstance()->speak(LocalStrings::getInstance()->getLocalTextValue("disarmSts"), true);
                                HandleMavlinkResponse::getInstance()->errorMessages();
                            }
                        }
                    }
                }
                else if(msg.msgid == MAVLINK_MSG_ID_GPS_RAW_INT)
                {
                    m_timer->start();
                    gpsHash.insert(MAVLINK_MSG_ID_GPS_RAW_INT, QDateTime::currentMSecsSinceEpoch());
                    emit gpsSignal(msg);
                    mavlink_msg_gps_raw_int_decode(&msg, &m_gpsRawInt);

                    // qDebug()<<"m_gpsRawInt.eph "<<m_gpsRawInt.eph<<"m_gpsRawInt.epv "<<m_gpsRawInt.epv;
                    double lat = (m_gpsRawInt.lat* (0.0000001));
                    double lon = (m_gpsRawInt.lon * (0.0000001));
                    m_uiupdater->sendGPSDataToUpdater(lat,lon,m_gpsRawInt.alt, m_gpsRawInt.vel,m_gpsRawInt.satellites_visible, m_gpsRawInt.epv,m_gpsRawInt.eph);
                }

                else if(msg.msgid == MAVLINK_MSG_ID_ATTITUDE)
                {
                    if((QDateTime::currentMSecsSinceEpoch() - m_unixTimeStamp) > 800)
                    {
                        emit attitudeSignal(msg);
                        mavlink_msg_attitude_decode(&msg, &m_attitudeMsg);
                        attitudeHash.insert(MAVLINK_MSG_ID_ATTITUDE, QDateTime::currentMSecsSinceEpoch());
                        m_uiupdater->sendAttitudeDataToUpdater(m_attitudeMsg.roll,
                                                               m_attitudeMsg.pitch,
                                                               m_attitudeMsg.yaw,
                                                               m_attitudeMsg.rollspeed,
                                                               m_attitudeMsg.pitchspeed,
                                                               m_attitudeMsg.yawspeed);

                    }
                }

                else if(msg.msgid == MAVLINK_MSG_ID_GIMBAL_DEVICE_ATTITUDE_STATUS){
                    mavlink_msg_gimbal_device_attitude_status_decode(&msg, &m_gimbalAttitude);

                    QQuaternion quaternion(m_gimbalAttitude.q[0],m_gimbalAttitude.q[1],m_gimbalAttitude.q[2],m_gimbalAttitude.q[3]);
                    // Extract individual components of the quaternion
                    double x = quaternion.x();
                    double y = quaternion.y();
                    double z = quaternion.z();
                    double w = quaternion.scalar();
                    double pitch, yaw, roll;

                    // Calculate pitch, yaw, and roll
                    pitch = qAtan2(2.0 * (y * z + w * x), w * w - x * x - y * y + z * z);
                    yaw = qAsin(-2.0 * (x * z - w * y));
                    roll = qAtan2(2.0 * (x * y + w * z), w * w + x * x - y * y - z * z);

                    // Convert angles from radians to degrees if needed
                    pitch = qRadiansToDegrees(pitch);
                    yaw = qRadiansToDegrees(yaw);
                    roll = qRadiansToDegrees(roll);
                    m_gimPitch = fmod(yaw + 90.0, 90.0);
                    m_gimRoll  = roll;
                    m_gimYaw = roll;/*fmod(roll + 90.0, 90.0);;*/
                    void gimbalDataChanged();
                }

                else if(msg.msgid == MAVLINK_MSG_ID_NAV_CONTROLLER_OUTPUT){
                    mavlink_msg_nav_controller_output_decode(&msg, &m_projection);

                   double navBearing = m_projection.nav_bearing;
                   double targetBearing = m_projection.target_bearing;

                    navBearing += 180;
                    if(navBearing >=360)
                    {
                        navBearing = navBearing - 360;
                    }

                    m_headAngle = navBearing;
                    targetBearing += 180;
                    if(targetBearing >=360)
                    {
                        targetBearing = targetBearing - 360;
                    }
                    m_desiredHeadAngle = targetBearing;
                    emit headDataChanged();
                }


                else if(msg.msgid == MAVLINK_MSG_ID_BATTERY_STATUS){
                    if((QDateTime::currentMSecsSinceEpoch() - m_unixTimeStamp) > 800)
                    {
                        batteryHash.insert(MAVLINK_MSG_ID_BATTERY_STATUS, QDateTime::currentMSecsSinceEpoch());
                        emit batteryStatusSignal(msg);
                        mavlink_msg_battery_status_decode(&msg,&m_batteryStatus);
                        //qDebug() << "--------Battery Status Message Received------";
                        QJsonObject jObjectBattery;
                        jObjectBattery.insert("Message ID :", MAVLINK_MSG_ID_BATTERY_STATUS);
                        jObjectBattery.insert("Timestamp :", QDateTime::currentMSecsSinceEpoch());
                        jObjectBattery.insert("Battery ID :", m_batteryStatus.id);
                        jObjectBattery.insert("Battery Type :", m_batteryStatus.type);
                        jObjectBattery.insert("Battery Voltages :", m_batteryStatus.voltages[0]);
                        jObjectBattery.insert("Battery Temperature :", m_batteryStatus.temperature);
                        jObjectBattery.insert("Charge State :", m_batteryStatus.charge_state);
                        jObjectBattery.insert("Time Remaining :", m_batteryStatus.time_remaining);
                        jObjectBattery.insert("Current Battery :", m_batteryStatus.current_battery);
                        jObjectBattery.insert("Energy Consumed :", m_batteryStatus.energy_consumed);
                        jObjectBattery.insert("Battery Function :", m_batteryStatus.battery_function);
                        jObjectBattery.insert("Current Consumed", m_batteryStatus.current_consumed);
                        jObjectBattery.insert("Battery Remaining :", m_batteryStatus.battery_remaining);

                        double batteryVoltage = m_batteryStatus.voltages[0] * 0.001;
                        double batteryCurrent = m_batteryStatus.current_battery*0.001 ;
                        m_uiupdater->sendBatteryDataToUpdater(m_batteryStatus.temperature,
                                                              batteryVoltage,
                                                              batteryCurrent,
                                                              m_batteryStatus.battery_remaining,
                                                              m_batteryStatus.time_remaining,m_batteryStatus.current_consumed);

                    }
                }

                else if(msg.msgid == MAVLINK_MSG_ID_VFR_HUD)
                {
                    if((QDateTime::currentMSecsSinceEpoch() - m_unixTimeStamp) > 800)
                    {
                        vfrHash.insert(MAVLINK_MSG_ID_VFR_HUD, QDateTime::currentMSecsSinceEpoch());
                        //qDebug() << "-----------VFRHUD Message Received----------";
                        emit vfrSignal(msg);
                        mavlink_msg_vfr_hud_decode(&msg, &m_vfrhudMsg);
                        QJsonObject jObjectVfr;
                        jObjectVfr.insert("Message ID :", MAVLINK_MSG_ID_VFR_HUD);
                        jObjectVfr.insert("Timestamp :", QDateTime::currentMSecsSinceEpoch());
                        jObjectVfr.insert("AirSpeed :", QJsonValue::fromVariant(m_vfrhudMsg.airspeed));
                        jObjectVfr.insert("GroundSpeed :", QJsonValue::fromVariant(m_vfrhudMsg.groundspeed));
                        jObjectVfr.insert("Altitude :", QJsonValue::fromVariant(m_vfrhudMsg.alt));
                        jObjectVfr.insert("Climb :", QJsonValue::fromVariant(m_vfrhudMsg.climb));
                        jObjectVfr.insert("Heading :", m_vfrhudMsg.heading);
                        jObjectVfr.insert("Throttle :", m_vfrhudMsg.throttle);

                        m_uiupdater->sendVFRDataToUpdater(m_vfrhudMsg.airspeed,
                                                          m_vfrhudMsg.groundspeed,
                                                          m_vfrhudMsg.alt,
                                                          m_vfrhudMsg.climb,
                                                          m_vfrhudMsg.throttle,
                                                          m_vfrhudMsg.heading);
                    }
                }

                else if(msg.msgid == MAVLINK_MSG_ID_SYS_STATUS){
                    if((QDateTime::currentMSecsSinceEpoch() - m_unixTimeStamp) > 800)
                    {
                        systemStatusHash.insert(MAVLINK_MSG_ID_SYS_STATUS, QDateTime::currentMSecsSinceEpoch());
                        //qDebug() << "-----------System Status Message Received----------";
                        emit systemStatusSignal(msg);
                        mavlink_msg_sys_status_decode(&msg, &m_systemStatusMsg);

                        QJsonObject jObjectSystemStatus;
                        jObjectSystemStatus.insert("Message ID :", MAVLINK_MSG_ID_SYS_STATUS);
                        jObjectSystemStatus.insert("Timestamp :", QDateTime::currentMSecsSinceEpoch());
                        jObjectSystemStatus.insert("Load :", m_systemStatusMsg.load);
                        jObjectSystemStatus.insert("Current Battery :", m_systemStatusMsg.current_battery);
                        jObjectSystemStatus.insert("Voltage Battery :", m_systemStatusMsg.voltage_battery);
                        jObjectSystemStatus.insert("Battery Remaining :", m_systemStatusMsg.battery_remaining);
                        jObjectSystemStatus.insert("Onboard Control Sensor Health :", QJsonValue::fromVariant(m_systemStatusMsg.onboard_control_sensors_health));
                        jObjectSystemStatus.insert("Onboard Control Sensor Enabled :", QJsonValue::fromVariant(m_systemStatusMsg.onboard_control_sensors_enabled));
                        jObjectSystemStatus.insert("Onboard Control Sensor Present :", QJsonValue::fromVariant(m_systemStatusMsg.onboard_control_sensors_present));
                        jObjectSystemStatus.insert("Communication Drop Rate :", m_systemStatusMsg.drop_rate_comm);
                        jObjectSystemStatus.insert("Errors in Communication :", m_systemStatusMsg.errors_comm);
                        jObjectSystemStatus.insert("Error Count 1 :", m_systemStatusMsg.errors_count1);
                        jObjectSystemStatus.insert("Error Count 2 :", m_systemStatusMsg.errors_count2);

                        double battteryVoltage = m_systemStatusMsg.voltage_battery * 0.001;
                        m_uiupdater->sendSystemStatusDataToUpdater(m_systemStatusMsg.load,
                                                                   m_systemStatusMsg.onboard_control_sensors_present,
                                                                   m_systemStatusMsg.onboard_control_sensors_enabled,
                                                                   m_systemStatusMsg.onboard_control_sensors_health,
                                                                   battteryVoltage,
                                                                   m_systemStatusMsg.battery_remaining);
                    }
                }

                else if(msg.msgid == MAVLINK_MSG_ID_GLOBAL_POSITION_INT)
                {
                    if((QDateTime::currentMSecsSinceEpoch() - m_unixTimeStamp) > 800)
                    {
                        emit globalPositioningSignal(msg);
                        mavlink_msg_global_position_int_decode(&msg, &m_globalPositionMsg);
                        QJsonObject jObjectGlobalPositioning;
                        jObjectGlobalPositioning.insert("Message ID :", MAVLINK_MSG_ID_GLOBAL_POSITION_INT);
                        jObjectGlobalPositioning.insert("Timestamp :", QDateTime::currentMSecsSinceEpoch());
                        jObjectGlobalPositioning.insert("X-Speed :", m_globalPositionMsg.vx);
                        jObjectGlobalPositioning.insert("Y-Speed :", m_globalPositionMsg.vy);
                        jObjectGlobalPositioning.insert("Z-Speed :", m_globalPositionMsg.vz);
                        jObjectGlobalPositioning.insert("Altitude :", m_globalPositionMsg.alt);
                        jObjectGlobalPositioning.insert("Heading :", m_globalPositionMsg.hdg);
                        jObjectGlobalPositioning.insert("Latitude :", m_globalPositionMsg.lat);
                        jObjectGlobalPositioning.insert("Longitude :", m_globalPositionMsg.lon);
                        jObjectGlobalPositioning.insert("Relative Altitude :", m_globalPositionMsg.relative_alt);

                        m_uiupdater->sendGlobalPositionDataToUpdater(m_globalPositionMsg.vx,
                                                                     m_globalPositionMsg.vy,
                                                                     m_globalPositionMsg.vz,
                                                                     m_globalPositionMsg.relative_alt);

                    }
                }

                //                else if(msg.msgid == MAVLINK_MSG_ID_AHRS2)
                //                {
                //                        mavlink_msg_global_position_int_decode(&msg, &m_ahrs2Msg);
                //                        QJsonObject jObjectGlobalPositioning;
                //                        m_uiupdater->setAhrs2Data(m_ahrs2Msg.alt);
                //                }
                else if(msg.msgid == MAVLINK_MSG_ID_LOCAL_POSITION_NED)
                {
                    mavlink_msg_local_position_ned_decode(&msg, &m_localPositionMsg);
                }


                else if(msg.msgid == MAVLINK_MSG_ID_SET_MODE)
                {
                    mavlink_msg_set_mode_decode(&msg, &m_flightModeMsg);
                }

                else if(msg.msgid == MAVLINK_MSG_ID_PARAM_SET)
                {
                    mavlink_msg_param_set_decode(&msg, &m_paramSetMessage);
                }

                else if(msg.msgid == MAVLINK_MSG_ID_RAW_IMU)
                {
                    if((QDateTime::currentMSecsSinceEpoch() - m_unixTimeStamp) > 800)
                    {
                        emit mavlinkRawImu(msg);
                        mavlink_msg_raw_imu_decode(&msg, &m_rawImuMsg);
                    }
                }
                else if(msg.msgid == MAVLINK_MSG_ID_SCALED_IMU)
                {
                    emit mavlinkScaledImu1(msg);
                    qDebug() << "Scaled IMU Message";
                    mavlink_msg_scaled_imu_decode(&msg, &m_scaledImuMsg);
                }
                else if(msg.msgid == MAVLINK_MSG_ID_SCALED_IMU2)
                {
                    emit mavlinkScaledImu2(msg);
                }
                else if(msg.msgid == MAVLINK_MSG_ID_SCALED_IMU3)
                {
                    emit mavlinkScaledImu3(msg);
                }
                else if(msg.msgid == MAVLINK_MSG_ID_PARAM_VALUE)
                {
                    mavlink_msg_param_value_decode(&msg,&m_parameterValue);
                    QString paramIdStr = "";
                    char *str = m_parameterValue.param_id;
                    int i;
                    for (i = 0; i < (int)sizeof(m_parameterValue.param_id); ++i)
                    {
                        if(!(str[i] >= 'a' && str[i] <= 'z') && !(str[i] >= 'A' && str[i] <= 'Z') && !(str[i] >= '0' &&  str[i] <= '9')  && !(str[i] == '_') && !(str[i] == '-'))
                        {
                            str[i] = 0;
                        }
                        else
                            paramIdStr.append(str[i]);
                    }
                    //qDebug()<< "PARAM ID" << paramIdStr<<", PARAM COUNT" << m_parameterValue.param_count << ", PARAM INDEX" <<m_parameterValue.param_index << ", PARAM VALUE" <<m_parameterValue.param_value << ", PARAM TYPE"  <<m_parameterValue.param_type;
                    // Read all the parameters from device when its connected
                    if(MavlinkAdapter::getInstance()->getIsParamRefreshSent())
                    {
                        //                        m_paramDownloadTimer->start();
                        handleParamValue(paramIdStr,m_parameterValue.param_value,m_parameterValue.param_count,(int)m_parameterValue.param_index);
                    }
                    emit paramUpdated(paramIdStr,m_parameterValue.param_value);
                }
                else if(msg.msgid == MAVLINK_MSG_ID_CAMERA_FEEDBACK){
                    mavlink_msg_camera_feedback_decode(&msg,&m_cameraFeedback);
                    if(lastCamTriggUSEC != m_cameraFeedback.time_usec){
                        lastCamTriggUSEC = m_cameraFeedback.time_usec;
                        emit addCametaMarker((double)m_cameraFeedback.lat/1e7,(double)m_cameraFeedback.lng/1e7);
                    }
                }

                else if(msg.msgid == MAVLINK_MSG_ID_DATA_TRANSFER)
                {

                }
                else if(msg.msgid == MAVLINK_MSG_ID_COMMAND_TRANSFER)
                {
                    //if(MainWindowGlobalContext::getInstance()->getNPNTFlagStatus() == 1){
                    emit mavlinkCommandTransfer(msg);
                    // }

                }
                else if(msg.msgid == MAVLINK_MSG_ID_ACK_FOR_COMMAND)
                {

                }
                else if(msg.msgid == MAVLINK_MSG_ID_FENCE_FETCH_POINT)
                {
                    qDebug() << "********************Received Fencce point";
                }
                else if(msg.msgid == MAVLINK_MSG_ID_HOME_POSITION)
                {
                    mavlink_msg_home_position_decode(&msg,&m_homePosition);
                    double lat = (double)m_homePosition.latitude/1e7;
                    double lon = (double)m_homePosition.longitude/1e7;
                    double alt = (double)m_homePosition.altitude/1000;
                    SettingsHandler::getInstance()->setHomeLatLongAlt(lat,lon,alt);
                    emit homePositionRcv(msg);
                    qDebug() << "Home Location From Device : lat:" <<lat<< " lon:"<<lon << " alt:" <<alt;
                }
                else if(msg.msgid == MAVLINK_MSG_ID_LOG_ENTRY)
                {
                    emit logRequestList(msg);
                }
                else if(msg.msgid == MAVLINK_MSG_ID_LOG_DATA)
                {
                    emit logDataResponce(msg);
                }
                else if(msg.msgid == MAVLINK_MSG_ID_MOUNT_ORIENTATION)
                {
                    CameraGimbleController::getInstance()->_handleGimbalOrientation((void*)&msg);
                }
                else if(msg.msgid == MAVLINK_MSG_ID_VIBRATION) //To read vibration levels
                {
                    mavlink_msg_vibration_decode(&msg, &m_vibration);
                    //                    qDebug()<<"Vibration are x:"<<m_vibration.vibration_x<<"y:"<<m_vibration.vibration_y<<"z:"<<m_vibration.vibration_z;
                    m_uiupdater->setVibrationDataToUpdater(m_vibration.vibration_x, m_vibration.vibration_y, m_vibration.vibration_z, m_vibration.clipping_0, m_vibration.clipping_1, m_vibration.clipping_2);
                    if(m_vibration.vibration_x >= 60 || m_vibration.vibration_y >= 60|| m_vibration.vibration_z >= 60) {
                        MavlinkAdapter::getInstance()->sendMavlinkMessage("FS_VIBE_ENABLE",1); //enables vibration failsafe
                    }
                }
            }
        }
    }
}


/// @brief emit signal when status text message received.
/// @param message : message received from device as status
void MySerialPort::emitStatusTextMessage(const QString &message)
{
    emit mavlinkStatusText(MAV_SEVERITY_INFO, message);

    /*---------------------- Set current mission command count---------------------------------*/
    MavlinkAdapter::getInstance()->setLatestCommandCount(message);
    const QString content = message;

    /*-------------------- Set Flight End flag after receiving Land/RTL text messages ---------------------------*/
    if( content.contains( "Land" )) {
        qDebug()<<"Land message from if loop "<<message;
        MavlinkAdapter::getInstance()->setFlightEndFlag(1);
    }
    else if(content.contains( "RTL" )) {
        qDebug()<<"RTL message from if loop "<<message;
        MavlinkAdapter::getInstance()->setFlightEndFlag(1);
    }
}


void MySerialPort::showStatusMessage(const QString &message)
{
    qDebug() << message;
}

/// @brief This function will set the device system id
void MySerialPort::setMavlinkSystemID(uint8_t MSID)
{
    this->m_MSID = MSID;
}


/// @brief This function will set the component id.
void MySerialPort::setComponentID(uint8_t CID)
{
    this->m_CID = CID;
}

/// @brief This function will return component id
uint8_t MySerialPort::getComponentID()
{
    return m_CID;
}

/// @brief This function will set the Mavlink Channel.
void MySerialPort::setMavLinkChannel(uint8_t m_channel)
{
    this->m_mavChannel = m_channel;
}

/// @brief This function will return Mavlink Channel
uint8_t MySerialPort::getMavLinkChannel()
{
    return m_mavChannel;
}


/// @brief This fnction will set the status of serial port.
void MySerialPort::setSerialPortConnectFlag(int serialPortStatusFlag)
{
    m_serialPortStatusFlag = serialPortStatusFlag;
}

/// @brief This function will return the status of serial port
int MySerialPort::getSerialPortConnectFlag()
{
    return m_serialPortStatusFlag;
}


/// @brief This function is called when heartbit missing while telementry is connected
void MySerialPort::commDataLost()
{
    qDebug()<<"called from commDataLost ";
    if(selectedInterface ==  INTERFACE_SERIAL)
    {
        if(m_serial->error() == 0){
            if(isDeviceDisconnected == true)
            {
                emit commLostFromTransmitter();
                isDeviceDisconnected = true;
                serialPortIsOpenFlag1 = false;
                emit connectionPropertyChanged();
                setSerialPortConnectFlag(1);
            }
        }
    }
    else if(selectedInterface ==  INTERFACE_BLUETOOTH)
    {
        if(m_bluetoothLink->_connectState == false){
            qDebug()<<"called from bluetooth commDataLost";
            emit commLostFromTransmitter();
            isDeviceDisconnected = false;
            serialPortIsOpenFlag1 = false;
            emit connectionPropertyChanged();
            setSerialPortConnectFlag(1);
        }
    }
    else
    {
        qDebug()<<"called from commDataLost";
        emit commLostFromTransmitter();
        isDeviceDisconnected = false;
        serialPortIsOpenFlag1 = false;
        emit connectionPropertyChanged();
        setSerialPortConnectFlag(1);
    }
    m_timer->stop();
    m_telemTimer->stop();
}

/// @brief This function checks that parameter are downloading or not. If not then it will throw an error.
void MySerialPort::isParamDownload()
{
    //    qDebug()<<"called from isParamDownload"<<getSerialPortParamFlag();
    if(getSerialPortParamFlag() == 0){
        if(selectedInterface ==  INTERFACE_UDP)
        {
            paramIDMap.clear();
            paramValueMap.clear();
            paramCountMAp.clear();
            paramTypeMap.clear();
            sendDataStreamMessage(0,3);
            updateStreamRateRawSensors(1);
            //            FileManager::getInstance()->listDirectory("APM");       // get the list of files and directories in APM folder
            sendAutopilotVersionMessage(m_MSID,MySerialPort::getInstance()->getComponentID());
            sendSetMessageIntervalMessage();
            MavlinkAdapter::getInstance()->refreshParameters(); // modification
            m_paramDownloadTimer->start();
            return;
        }
        commLinkError();
        m_paramDownloadTimer->stop();
    }
}

/// brief This function is called when user wants to disconnect the device
void MySerialPort::disconnectDevice()
{
    if(selectedInterface == INTERFACE_SERIAL)
    {
        if(m_serial->error() > 0)
        {
            m_serial->clearError();
            showStatusMessage("Device is Disconnected");
            if(isOpen())
                close();
            if(isDeviceDisconnected == true)
            {
#ifdef __android__
                emit showMessageBoxSerialPortDisconnected();

#else
                if(SettingsHandler::getInstance()->getManualRebootFlag() == 0){
                    emit showMessageBoxSerialPortDisconnected();
                }
                else{
                    emit manualRebootSignal();
                }
#endif
                isDeviceDisconnected = false;
                serialPortIsOpenFlag1 = false;
                emit connectionPropertyChanged();
                m_paramDownloadTimer->stop();
                m_telemTimer->stop();
            }
        }
    }
    else if(selectedInterface == INTERFACE_TCP)
    {
        m_socket->close();
    }
    else if(selectedInterface == INTERFACE_UDP)
    {
        close();
    }

    else if(selectedInterface == INTERFACE_BLUETOOTH)
    {
        qDebug()<<"isDeviceDisconnected"<<isDeviceDisconnected;
        if(isDeviceDisconnected == true && m_bluetoothLink->isConnected()){
            isDeviceDisconnected = false;
            serialPortIsOpenFlag1 = false;
            qDebug()<<"called from INTERFACE_BLUETOOTH  disconnectDevice......";
            m_bluetoothLink->_disconnect();
            isDeviceDisconnected = false;
            serialPortIsOpenFlag1 = false;
            emit connectionPropertyChanged();
            m_paramDownloadTimer->stop();
            m_telemTimer->stop();
            AudioModule::getInstance()->speak("Drone Disconnected", true);
        }
    }
    m_timer->stop();
}

/// @brief This function is responsible to send heartbeat mavlink message to the device.
void MySerialPort::sendHeartbeatMessage(bool sendFirst)
{
    if((serialPortIsOpenFlag1 == true) || sendFirst)
    {

        mavlink_message_t msg;
        uint16_t len;
        uint8_t buf[MAVLINK_MAX_PACKET_LEN];
        mavlink_msg_heartbeat_pack_chan(m_MSID,
                                        getComponentID(),
                                        getMavLinkChannel(),
                                        &msg,
                                        MAV_TYPE_GCS,            // MAV_TYPE
                                        MAV_AUTOPILOT_INVALID,   // MAV_AUTOPILOT
                                        MAV_MODE_MANUAL_ARMED,   // MAV_MODE
                                        0,                       // custom mode
                                        MAV_STATE_ACTIVE);       // MAV_STATE

        len = mavlink_msg_to_send_buffer(buf, &msg);
        write((char *)buf, len);
    }
}


void MySerialPort::sendNoFlyZoneCircle(
    quint64 time_usec,
    uint8_t id,
    uint8_t area_type,
    uint8_t zone_type,
    const QList<QPair<double, double>>& points,
    uint32_t radius_cm,
    uint16_t alt_max)
{
    qDebug() << "=== Sending NO_FLY_ZONE ===";
    qDebug() << "Time:" << time_usec << "ID:" << id << "Type:" << area_type << "Zone:" << zone_type;
    qDebug() << "Radius (cm):" << radius_cm << "Alt Max:" << alt_max;

    double latArray[12] = {0};
    double lngArray[12] = {0};

    int pointCount = qMin(points.size(), 12);
    for (int i = 0; i < pointCount; ++i) {
        latArray[i] = points[i].first;
        lngArray[i] = points[i].second;
        qDebug() << "Point" << i << ":" << latArray[i] << "," << lngArray[i];
    }

    mavlink_message_t msg;
    mavlink_msg_no_fly_zone_pack(
        m_MSID,
        getComponentID(),
        &msg,
        time_usec,
        id,
        area_type,
        zone_type,
        latArray,
        lngArray,
        radius_cm,
        alt_max);

    uint8_t buf[MAVLINK_MAX_PACKET_LEN];
    uint16_t len = mavlink_msg_to_send_buffer(buf, &msg);
    write((char *)buf, len);
}

void MySerialPort::sendNoFlyZonePolygon(
    quint64 time_usec,
    uint8_t id,
    uint8_t zone_type,
    const QList<QPair<double, double>>& points,
    uint16_t alt_max)
{
    qDebug() << "=== Sending NO_FLY_ZONE_POLYGON ===";
    qDebug() << "Time:" << time_usec << "ID:" << id << "Zone Type:" << zone_type;
    qDebug() << "Alt Max:" << alt_max;
    qDebug() << "Total Points:" << points.size();

    int pointCount = points.size();

    for (int i = 0; i < pointCount; ++i)
    {
        const auto& point = points[i];
        double lat = point.first;
        double lon = point.second;

        qDebug() << "Sending Point" << i << ":" << lat << "," << lon;

        mavlink_message_t msg;
        mavlink_msg_no_fly_zone_polygon_pack(
            m_MSID,
            getComponentID(),
            &msg,
            time_usec,
            id,
            static_cast<uint16_t>(pointCount), // total points
            static_cast<uint16_t>(i),          // current index
            lat,
            lon,
            zone_type,
            alt_max);

        uint8_t buf[MAVLINK_MAX_PACKET_LEN];
        uint16_t len = mavlink_msg_to_send_buffer(buf, &msg);
        write((char *)buf, len);

        QThread::msleep(10);  // Delay to allow receiver to process messages
    }

    qDebug() << "Polygon zone sent with" << pointCount << "points";
}





/// @brief This function is responsible to send status text mavlink message to device.
//void MySerialPort::sendStatusTextMessage()
//{
//    mavlink_message_t msg;
//    uint16_t len;
//    uint8_t buf[MAVLINK_MAX_PACKET_LEN];
//    mavlink_msg_statustext_pack(m_MSID, 7, &msg, 6, "asdf");
//    len = mavlink_msg_to_send_buffer(buf, &msg);
//    write((char *)buf, len);
//}

void MySerialPort::setDataStreamRate(int streamRawSensors,
                                     int streamRcChannel,
                                     int streamPosition,
                                     int streamAttitude,
                                     int streamExtendedStatus,
                                     int streamExtra3){

    m_streamRawSensors = streamRawSensors;
    m_streamRcChannel= streamRcChannel;
    m_streamPosition = streamPosition;
    m_streamAttitude = streamAttitude;
    m_streamExtendedStatus = streamExtendedStatus;
    m_streamExtra3 =  streamExtra3;
}

void MySerialPort::updateStreamRateRawSensors(int value)
{
    Q_UNUSED(value);
#ifdef __android__
    //    VideoManager::getInstance()->setToolbox();
    VideoManager::getInstance()->videoSreamControl()->_startVideoStreaming();
    VideoManager::getInstance()->videoSreamControl()-> _requestVideoStreamInfo();
    VideoManager::getInstance()->videoSreamControl()->_requestCameraInfo();
#endif
    sendDataStreamMessage(MAV_DATA_STREAM_RAW_SENSORS, m_streamRawSensors); // sensor

    sendDataStreamMessage(MAV_DATA_STREAM_RC_CHANNELS, m_streamRcChannel); // rc channel

    sendDataStreamMessage(MAV_DATA_STREAM_POSITION, m_streamPosition); // position

    sendDataStreamMessage(MAV_DATA_STREAM_RAW_CONTROLLER, m_streamAttitude); // attitude data

    sendDataStreamMessage(MAV_DATA_STREAM_EXTENDED_STATUS, 1); // mode status

    sendDataStreamMessage(MAV_DATA_STREAM_EXTRA1, 10);
    sendDataStreamMessage(MAV_DATA_STREAM_EXTRA2, 10);
    sendDataStreamMessage(MAV_DATA_STREAM_EXTRA3, 3);

}



/// @brief This function is used to sent the Data stream message which sets the rate of data streaming over MAVLink protocol
/// @param stream_id : Id if streaming
/// @param rate : message receiving rate
void MySerialPort::sendDataStreamMessage(int stream_id,int rate)
{
    mavlink_message_t               msg;
    mavlink_request_data_stream_t   dataStream;
    memset(&dataStream, 0, sizeof(dataStream));
    dataStream.req_stream_id = (uint8_t)stream_id;
    dataStream.req_message_rate = (uint8_t)rate;
    dataStream.start_stop = 1;  // start
    dataStream.target_system = 1;
    dataStream.target_component = 0;

    mavlink_msg_request_data_stream_encode_chan(MySerialPort::getInstance()->m_MSID,
                                                MySerialPort::getInstance()->getComponentID(),
                                                MySerialPort::getInstance()->getMavLinkChannel(),
                                                &msg,
                                                &dataStream);
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];
    len = mavlink_msg_to_send_buffer(buf, &msg);
    write((char *)buf, len);
}

/// @brief This function is responsible to send Autopilot version message while in response we get the Autopilot capabilities.
void MySerialPort::sendAutopilotVersionMessage(uint8_t system_id, uint8_t component_id)
{
    Q_UNUSED(system_id);
    Q_UNUSED(component_id);
    mavlink_message_t       msg;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];

    mavlink_msg_command_long_pack_chan(m_MSID,
                                       getComponentID(),
                                       getMavLinkChannel(),
                                       &msg,
                                       1,
                                       1,
                                       MAV_CMD_REQUEST_MESSAGE,
                                       0,
                                       MAVLINK_MSG_ID_AUTOPILOT_VERSION,
                                       0,
                                       0,
                                       0,
                                       0,
                                       0,
                                       0);

    len = mavlink_msg_to_send_buffer(buf, &msg);
    MySerialPort::getInstance()->write((char *)buf, len);
}


/// @brief This function is responsible to send Autopilot version message while in response we get the Autopilot capabilities.
void MySerialPort::sendSetMessageIntervalMessage()
{
    mavlink_message_t       msg;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];

    mavlink_msg_command_long_pack_chan(m_MSID,
                                       getComponentID(),
                                       getMavLinkChannel(),
                                       &msg,
                                       1,
                                       1,
                                       MAV_CMD_REQUEST_MESSAGE,
                                       0,
                                       MAV_CMD_SET_MESSAGE_INTERVAL,
                                       1000000,
                                       0,
                                       0,
                                       0,
                                       0,
                                       0);

    len = mavlink_msg_to_send_buffer(buf, &msg);
    MySerialPort::getInstance()->write((char *)buf, len);
}

/// @brief This function is responsible to convert received firmware version into user understandable firmware version.
void MySerialPort::receiveFirmwareVersion(mavlink_message_t message)
{
    QString firmwareVersion;
    int supportedMajorVersion = 1;
    int supportedMinorVersion = 4;
    int supportedPatchVersion = 1;
    mavlink_autopilot_version_t version;
    mavlink_msg_autopilot_version_decode(&message, &version);
    bool notifyUser = false;
    if (version.flight_sw_version != 0) {
        int majorVersion, minorVersion, patchVersion;
        majorVersion = (version.flight_sw_version >> (8*3)) & 0xFF;
        minorVersion = (version.flight_sw_version >> (8*2)) & 0xFF;
        patchVersion = (version.flight_sw_version >> (8*1)) & 0xFF;
        if (majorVersion < supportedMajorVersion) {
            notifyUser = true;
        } else if (majorVersion == supportedMajorVersion) {
            if (minorVersion < supportedMinorVersion) {
                notifyUser = true;
            } else if (minorVersion == supportedMinorVersion) {
                notifyUser = patchVersion < supportedPatchVersion;
            }
        }

        firmwareVersion = QString::number(majorVersion) + QString(".") + QString::number(minorVersion) + QString(".")
                + QString::number(patchVersion);

        setFirmwareVersion(firmwareVersion);

        m_firmwareMinorVersion = QString::number(majorVersion) + QString(".") + QString::number(minorVersion);
        qDebug() << "Firmware version :" <<majorVersion<<"."<<minorVersion<<"."<<patchVersion<<"........."<<firmwareVersion;
    }

    else {
        notifyUser = true;
        setFirmwareVersion("NA");
    }
}

/// @brief This function is called after all the parameters are received over serial port.
void MySerialPort::callAfterParameterDownload()
{
#ifdef __android__
    VideoManager::getInstance()->videoSreamControl()->_startVideoStreaming();
    VideoManager::getInstance()->videoSreamControl()-> _requestVideoStreamInfo();
    VideoManager::getInstance()->videoSreamControl()->_requestCameraInfo();
#endif

}

/// @brief This function will return the current progress of parameter downloading
float MySerialPort::updateProgressBarValue()
{
    return  m_ProgressBarvalue ;
}

/// @brief This function will return the current progress of mission downloading
float MySerialPort::getMissiDownloadProgress()
{
    return  m_MissionDownloadProgress ;
}

/// @brief This function is responsible to autoconnect the device using the previous settings. It will reconnect the device after 6 seconds while user wants to reconnect.
void MySerialPort::autoConnect()
{
    m_autoConnectTimer->stop();
    m_autoConnectTimer->setInterval(1000*6);
    connect(m_autoConnectTimer,SIGNAL(timeout()),this,SLOT(openSerialPort()));
    m_autoConnectTimer->start();
}

/// @brief This function connects the device if not connected using previous settings.
void MySerialPort::connectIfNotConnected()
{
    if(!isOpen())
    {
        closeSerialPort(0);
        openSerialPort();
    }
}

void MySerialPort::storeWaypointsInFile()
{
    qDebug("Waypoints Donwloaded from slot");
    QJsonDocument doc1(waypointArray);

#ifdef __android__
    QFile missionWaypointsJsonHandler(getAndroidFolderPath() + "/MissionWaypoints.json");
#else
    QFile missionWaypointsJsonHandler("MissionWaypoints.json");
#endif
    missionWaypointsJsonHandler.open(QFile::WriteOnly);
    missionWaypointsJsonHandler.write(doc1.toJson());
    missionWaypointsJsonHandler.close();
    MavlinkAdapter::getInstance()->sendMissionDownloadAck(); //send ack for download finished

}



/// @brief This function is responsible to check that currently serial port is open or not.
bool MySerialPort::isOpen()
{
    if(selectedInterface == INTERFACE_SERIAL)
    {
        return m_serial->isOpen();
    }
    else if(selectedInterface == INTERFACE_TCP)
    {
        return m_socket->isOpen();
    }
    else if(selectedInterface == INTERFACE_UDP)
    {
        return isOpendUdp;
        // return m_udpSocket->isOpen();
    }
    else if(selectedInterface == INTERFACE_BLUETOOTH)
    {
        // qDebug()<<"called from INTERFACE_BLUETOOTH"<<m_bluetoothLink->isConnected();
        return m_bluetoothLink->isConnected();
    }
    return false;
}

bool MySerialPort::_isIpLocal(const QHostAddress& add)
{
    for (int i=0; i<_localAddresses.count(); i++) {
        QHostAddress &address = _localAddresses[i];
        if (address == add) {
            // This is a local address of the same host
            return true;
        }
    }
    return false;
}

static bool contains_target(const QList<UDPCLient*> list, const QHostAddress& address, quint16 port)
{
    for (int i=0; i<list.count(); i++) {
        UDPCLient* target = list[i];
        if (target->address == address && target->port == port) {
            return true;
        }
    }
    return false;
}

/// @brief This function is responsible to write data over serial port using varioys protocols.
quint64 MySerialPort::write(char *m_data, qint64 len)
{
    for(int i=0;i<len;i++)
    {
        m_data[i] = m_data[i] ^ 223;
    }

    QMutexLocker locker(&writemutex);
    if(selectedInterface == INTERFACE_SERIAL)
    {
        if(isSerialPortOpen())
            return m_serial->write(m_data,len);
    }
    else if(selectedInterface == INTERFACE_TCP)
    {
        if(isSerialPortOpen())
            return m_socket->write(m_data,len);
    }
    else if(selectedInterface == INTERFACE_UDP)
    {
        QMutexLocker locker(&_sessionTargetsMutex);
        QByteArray databuf = QByteArray((char*)m_data, len);

        qint64 retVal = 0;
        if (!m_udpSocket && isSerialPortOpen()) {
            open(QIODevice::ReadWrite);
        }

        for(int ind = 0; ind < _sessionTargets.count(); ind++)
        {
            UDPCLient* target = _sessionTargets[ind];
            if(m_paramDownloadFlag && (target->port == 14550))
                continue;

            if( (retVal = m_udpSocket->writeDatagram(databuf,target->address,target->port)) < 0) {
                qDebug() << "Error writing to count:" <<retVal<<" "<< target->address.toString() <<":"<< target->port;
            }
        }
        return retVal;
    }
    else if(selectedInterface == INTERFACE_BLUETOOTH)
    {
        m_bluetoothLink->_writeBytes(m_data,len);
    }
    return  0;
}
/// @brief This function is responsible to open the Serial port connection on various modes or interfaces such as serial interface, TCP interfave or UDP interface.
bool MySerialPort::open(QIODevice::OpenModeFlag mode)
{
    setDecodedFirstMavlinkPacket(false);
    if(selectedInterface == INTERFACE_SERIAL)
    {
        m_fcHeartBeatTimeOut = 3;
        connect(m_serial, SIGNAL(readyRead()), this, SLOT(readData()));
        return m_serial->open(mode);
    }
    else if(selectedInterface == INTERFACE_TCP)
    {
        m_fcHeartBeatTimeOut = 3;
        connect(m_socket, SIGNAL(readyRead()), this, SLOT(readData()));
        m_socket->connectToHost(QHostAddress(tcpHostAddr),tcpPort);
        qDebug() << "tcp Host address :"<< tcpHostAddr;
        qDebug() << "tcp port :" << tcpPort;
        GCSLog::getInstance()->i("myserialportLogs", "Com Port : TCP Host Address : " + tcpHostAddr + " Listening Port : " + QString::number(tcpPort));
    }
    else if(selectedInterface == INTERFACE_UDP)
    {
        m_fcHeartBeatTimeOut = 6;
        if (m_udpSocket != nullptr) {
            m_udpSocket->close();
            delete m_udpSocket;
            m_udpSocket = nullptr;
        }
        _sessionTargets.clear();
        _localAddresses.clear();
        qDebug() << "udp Host address :"<< tcpHostAddr;
        qDebug() << "udp port :" << tcpPort;
        GCSLog::getInstance()->i("myserialportLogs", "Com Port : UDP Host Address : " + tcpHostAddr + " Listening Port : " + QString::number(tcpPort));
        sender = QHostAddress(tcpHostAddr);
        senderPort = tcpPort;

        auto allAddresses = QNetworkInterface::allAddresses();
        for (int i=0; i<allAddresses.count(); i++) {
            QHostAddress &address = allAddresses[i];
            _localAddresses.append(QHostAddress(address));
        }

        QHostAddress host = QHostAddress::AnyIPv4;
        m_udpSocket = new QUdpSocket(this);
        m_udpSocket->setProxy(QNetworkProxy::NoProxy);
        bool _connectState = m_udpSocket->bind(host, tcpPort,QAbstractSocket::ReuseAddressHint | QUdpSocket::ShareAddress);
        if (_connectState) {
            m_udpSocket->joinMulticastGroup(QHostAddress("224.0.0.1"));
            //-- Make sure we have a large enough IO buffers
            m_udpSocket->setSocketOption(QAbstractSocket::SendBufferSizeSocketOption,     64 * 1024);
            m_udpSocket->setSocketOption(QAbstractSocket::KeepAliveOption,1);
            m_udpSocket->setSocketOption(QAbstractSocket::ReceiveBufferSizeSocketOption, 128 * 1024);
            connect(m_udpSocket, SIGNAL(readyRead()), this, SLOT(readData()),Qt::UniqueConnection);
            //            connect(m_udpSocket, SIGNAL(bytesWritten(qint64)), this, SLOT(bytesWritten(qint64)),Qt::UniqueConnection);
            qDebug() << "Success to open socket!!!!";
            isOpendUdp = true;

            //            if(!contains_target(_sessionTargets, sender, tcpPort)) {
            //                UDPCLient* newTarget = new UDPCLient(sender, tcpPort);
            //                _sessionTargets.append(newTarget);
            //            }
        } else {
            isOpendUdp = false;
            qDebug() << "Failed to open UDP socket !!!!" << tr("Error binding UDP port: %1").arg(m_udpSocket->errorString());
        }
        return _connectState;
    }
    else if(selectedInterface == INTERFACE_BLUETOOTH)
    {
        m_fcHeartBeatTimeOut = 6;
        qDebug()<<"called from open loop :";
        //          m_bluetoothLink->_connect();
    }

    return true;
}

void MySerialPort::bytesWritten(qint64 bytes)
{
    qDebug() << "bytesWritten : "<<bytes;
}

/// @brief This function is responsible to close the serial port connection for all interfaces.
void MySerialPort::close()
{
    if(selectedInterface == INTERFACE_SERIAL)
    {
        disconnect(m_serial, SIGNAL(readyRead()), this, SLOT(readData()));
        return m_serial->close();
    }
    else if(selectedInterface == INTERFACE_TCP)
    {
        disconnect(m_socket, SIGNAL(readyRead()), this, SLOT(readData()));
        return m_socket->close();
    }
    else if(selectedInterface == INTERFACE_UDP)
    {
        disconnect(m_socket, SIGNAL(readyRead()), this, SLOT(readData()));
        isOpendUdp = false;
        if (m_udpSocket) {
            disconnect(m_udpSocket, SIGNAL(readyRead()), this, SLOT(readData()));
            m_udpSocket->close();
            m_udpSocket->deleteLater();
            m_udpSocket = nullptr;
        }
        qDeleteAll(_sessionTargets);
        _sessionTargets.clear();
    }
    else if(selectedInterface == INTERFACE_BLUETOOTH)
    {
        m_bluetoothLink->_disconnect();
    }
}

MySerialPort::~MySerialPort()
{
    close();
}

/// @brief This function is responsible to read data from serial port
QByteArray MySerialPort::readAll()
{
    if(selectedInterface == INTERFACE_SERIAL)
    {
        return m_serial->readAll();
    }
    else if(selectedInterface == INTERFACE_TCP)
    {
        return m_socket->readAll();
    }
    else if(selectedInterface == INTERFACE_UDP)
    {
        return readAllUDPBytes();
    }
    else if(selectedInterface == INTERFACE_BLUETOOTH)
    {
        return m_message;
    }
    return QByteArray();
}

/// @brief This function is responsible to read data over UDP protocol
QByteArray MySerialPort::readAllUDPBytes()
{
    QMutexLocker locker(&_sessionTargetsMutex);
    QByteArray tempBuff;
    if (!m_udpSocket) {
        return tempBuff;
    }
    while (m_udpSocket->hasPendingDatagrams())
    {
        QByteArray datagram;
        datagram.resize(m_udpSocket->pendingDatagramSize());
        //QHostAddress sender;

        qint64 slen = m_udpSocket->readDatagram(datagram.data(), datagram.size(), &sender, &senderPort);
        if (slen == -1) {
            break;
        }
        udpDatabuffer.append(datagram);
        //-- Wait a bit before sending it over
        if (udpDatabuffer.size() > 20 * 1024) {
            //            tempBuff = udpDatabuffer;
            //            udpDatabuffer.clear();
            //            return tempBuff;
            break;
        }
        QHostAddress asender = sender;
        if(_isIpLocal(sender))
        {
            asender = QHostAddress(QString("127.0.0.1"));
        }

        if (!contains_target(_sessionTargets, asender, senderPort)) {
            qDebug() << "Adding target" << asender << senderPort;
            UDPCLient* target = new UDPCLient(asender, senderPort);
            _sessionTargets.append(target);
        }
        //        locker.unlock();
    }
    //-- Send whatever is left
    tempBuff = udpDatabuffer;
    udpDatabuffer.clear();
    //    qDebug() << "UDP dat a read "+QString::number(tempBuff.count())+" "+sender.toString()+" : "+QString::number(senderPort);
    return tempBuff;
}

/// @brief This function is responsible to set the interface i.e. serial, tcp or udp
void MySerialPort::setInterFace(int interfaceNum)
{
    close();
    selectedInterface = (COMM_INTERFACE)interfaceNum;
    if(selectedInterface == INTERFACE_SERIAL)
    {
        connect(m_serial, SIGNAL(readyRead()), this, SLOT(readData()));
    }
    else if(selectedInterface == INTERFACE_TCP)
    {
        connect(m_socket, SIGNAL(readyRead()), this, SLOT(readData()));
    }
    else if(selectedInterface == INTERFACE_UDP)
    {
        connect(m_udpSocket, SIGNAL(readyRead()), this, SLOT(readData()));
    }
    else if(selectedInterface == INTERFACE_BLUETOOTH)
    {
        connect(m_bluetoothLink, SIGNAL(bytesReceived(QByteArray)), this, SLOT(readDataBluetooth(QByteArray)));
    }
}

/// @brief This function will return selected interface
int MySerialPort::getInterFace()
{
    return (int)selectedInterface;
}


void MySerialPort::handleParamValue(QString parameterName, float parameterValue, int parameterCount, int parameterIndex)
{
    int missParam = false;
    if(missParam)
        return;

    if (parameterIndex == 65535) {
        return;
    }

    setSerialPortParamFlag(1);
    m_waitParamReqTimer->start();
    m_waitParamReqTimer->setInterval(100);
    connect(m_waitParamReqTimer, SIGNAL(timeout()), this, SLOT(readWaitingParams()),Qt::UniqueConnection);

    if(parameterIndex == (parameterCount-1))
        _startParamSelfReques = true;

    if((parameterIndex == 0)
            || ((_waitingReadParamIndexMap.count() == 0)
                && (parameterCount !=0)
                && (0==paramIDMap.count())))
    {
        m_ProgressBarvalue = 0;
        paramIDMap.clear();
        paramValueMap.clear();
        paramCountMAp.clear();
        paramTypeMap.clear();
        _waitingReadParamIndexMap.clear();
        _startParamSelfReques = false;
        for(int i = 0 ; i < parameterCount;i++)
            _waitingReadParamIndexMap[i] = i;
    }

    if(paramIDMap.values().contains(parameterName)) //param already exist in list
        return;

    paramIDMap.insert(m_parameterValue.param_index,parameterName);
    paramTypeMap.insert(m_parameterValue.param_index,QString::number(m_parameterValue.param_type ));
    paramCountMAp.insert(m_parameterValue.param_index,QString::number(m_parameterValue.param_count));
    paramValueMap.insert(m_parameterValue.param_index,QString::number(m_parameterValue.param_value));

    if (_waitingReadParamIndexMap.contains(parameterIndex))
        _waitingReadParamIndexMap.remove(parameterIndex);

    if(_waitingReadParamIndexMap.count() == 0)
    {
        _startParamSelfReques = false;
        m_waitParamReqTimer->stop();
        emit paramDownloadSuccessfully();
        VehicleTypeManager::getInstance()->setVehicleType();
        m_ProgressBarvalue = 1;
        MavlinkAdapter::getInstance()->setIsParamRefreshSent(false);
    }
    else
    {
        m_ProgressBarvalue = (float)(parameterCount-_waitingReadParamIndexMap.count()) / (float)parameterCount;
        if(_startParamSelfReques)
            readWaitingParams();
    }
}

void MySerialPort::readWaitingParams()
{
    if(_waitingReadParamIndexMap.count())
    {
        int16_t val = (int16_t)_waitingReadParamIndexMap.begin().value();
        readParameterRaw("",val);
    }
}

/*------ Serial port param download detection flag------*/
void MySerialPort:: setSerialPortParamFlag(int paramflag){
    m_paramDownloadFlag = paramflag;
}

int MySerialPort:: getSerialPortParamFlag(){
    return m_paramDownloadFlag;
}

/*************************************************************************************************************
* @brief               Set flag when serial port will connect in New project creation flow.
* @author              Sujata Sirsat
* @date                17/03/2021
* @param               int
* @return              none
**************************************************************************************************************/

void MySerialPort :: setNewProjSerialPortConnectFlag(int paramflag){
    m_newProjSerialPortConnectFlag = paramflag;
}

/*************************************************************************************************************
* @brief               Get flag value when serial port will connect in New project creation flow
* @author              Sujata Sirsat
* @date                18/03/2021
* @param               none
* @return              int
**************************************************************************************************************/

int MySerialPort :: getNewProjSerialPortConnectFlag() {
    return m_newProjSerialPortConnectFlag;
}

/// @brief This function will return folder path for android environment. It will create the AeroGCS folder at mobile phones internal memory.
/// @return path of AeroGCS folder in android device.
QString MySerialPort::getAndroidFolderPath()
{
    QString androidFolderPath(QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation) + "/" + LocalStrings::getInstance()->getLocalTextValue("gcs_title"));
    QDir androidHomePath(QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation));
    QDir* dir=new QDir(androidFolderPath);
    if (!dir->exists()) {
        qWarning("creating new folder");
        dir->mkpath(".");
    }
    return dir->absolutePath();
}

/// @brief This function is check that the Terrain directory is exist at device's SD card location or not.
///        If not exist then it will create new folder name 'TERRAIN' in device SD card.
void MySerialPort::checkDirectory()
{
    qDebug() << "isDirCreated :" << isDirCreated;
    if(isDirCreated == false)
    {
        bool directoryAvailable = false;
        QList<FileDetails> filesList = FileManager::getInstance()->getFilesList();
        for(int i = 0; i < filesList.count(); i++)
        {
            if(filesList.at(i).fileName == "DTERRAIN")
            {
                directoryAvailable = true;
                isDirCreated = true;
            }
        }
        qDebug() << "directoryAvailable :" << directoryAvailable;
        if(directoryAvailable == false)
        {
            qDebug() << "creating terrain directory";
            FileManager::getInstance()->createDirectory("APM/TERRAIN");
            isDirCreated = true;
        }
    }
}

/*************************************************************************************************************
* @brief               Save telemetry disconnection time into generalSettings.json file
* @author              Sujata Sirsat
* @date                18/03/2021
* @param               int
* @return              none
**************************************************************************************************************/
void MySerialPort::setTelemTimeOut(int telemTimeout){


    QByteArray val;
#ifdef __android__
    QString fileName = MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json";
#else
    QString fileName = "generalSettings.json";
#endif

    qDebug()<<"theme="<<telemTimeout;
    m_telemTimeOut = telemTimeout;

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
        QJsonObject jsonRootObj = array[3].toObject();
        jsonRootObj["disconnectTime"] = telemTimeout;
        array.replace(2, jsonRootObj);
        QJsonDocument doc2(array);
        if(file.open(QFile::WriteOnly)){
            file.write(doc2.toJson());
            file.close();
            qDebug() << "Added value to json";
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

/*************************************************************************************************************
* @brief               Get telemetry disconnection time from generalSettings.json file
* @author              Sujata Sirsat
* @date                18/03/2021
* @param               none
* @return              int
**************************************************************************************************************/
int MySerialPort::getTelemTimeOut(){

    QByteArray val;

#ifdef __android__
    QString fileName = MySerialPort::getInstance()->getAndroidFolderPath() + "/generalSettings.json";
#else
    QString fileName = "generalSettings.json";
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
        QJsonObject jsonRootObj = array[3].toObject();
        qDebug() << "theme value="<<jsonRootObj.value("disconnectTime");
        m_telemTimeOut = jsonRootObj.value("disconnectTime").toInt();
    }
    else
    {
        m_telemTimeOut = 5000;
    }
    return m_telemTimeOut;

}

void MySerialPort::setVersion(unsigned version)
{
    mavlink_status_t* mavlinkStatus = mavlink_get_channel_status(getMavLinkChannel());

    // Set flags for version
    if (version < 200) {
        mavlinkStatus->flags |= MAVLINK_STATUS_FLAG_OUT_MAVLINK1;
    } else {
        mavlinkStatus->flags &= ~MAVLINK_STATUS_FLAG_OUT_MAVLINK1;
    }

    _current_version = version;
}

void MySerialPort::readParameterRaw( const QString& paramName, int16_t paramIndex)
{
    mavlink_message_t       msg;
    char                    fixedParamName[MAVLINK_MSG_PARAM_REQUEST_READ_FIELD_PARAM_ID_LEN];
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];
    strncpy(fixedParamName, paramName.toStdString().c_str(), sizeof(fixedParamName));
    mavlink_msg_param_request_read_pack_chan(m_MSID,   // QGC system id
                                             getComponentID(),     // QGC component id
                                             getMavLinkChannel(),
                                             &msg,                           // Pack into this mavlink_message_t
                                             1,                 // Target system id
                                             1,                    // Target component id
                                             fixedParamName,                 // Named parameter being requested
                                             paramIndex);                    // Parameter index being requested, -1 for named

    len = mavlink_msg_to_send_buffer(buf, &msg);
    MySerialPort::getInstance()->write((char *)buf, len);
}

void MySerialPort::saveSettings()
{
    QSettings m_settings;
    m_settings.beginGroup("CommLinkSettings");
    m_settings.setValue("interface",selectedInterface);
    m_settings.setValue("parity",serialPortSettings.parity);
    m_settings.setValue("baudRate",serialPortSettings.baudRate);
    m_settings.setValue("dataBits",serialPortSettings.dataBits);
    m_settings.setValue("flowControl",serialPortSettings.flowControl);
    m_settings.setValue("stopBits",serialPortSettings.stopBits);
    m_settings.setValue("name",serialPortSettings.name);
    m_settings.setValue("hostAddress",tcpHostAddr);
    m_settings.setValue("hostPort",tcpPort);

}

void MySerialPort::loadSettings()
{
    QSettings m_settings;
    m_settings.beginGroup("CommLinkSettings");
    selectedInterface = static_cast<COMM_INTERFACE>(m_settings.value("interface",0).toInt());
    serialPortSettings.parity = static_cast<QSerialPort::Parity>(m_settings.value("parity",0).toInt());
    serialPortSettings.baudRate = m_settings.value("baudRate",9600).toUInt();
    serialPortSettings.dataBits = static_cast<QSerialPort::DataBits>(m_settings.value("dataBits",8).toInt());
    serialPortSettings.flowControl = static_cast<QSerialPort::FlowControl>(m_settings.value("flowControl",0).toInt());
    serialPortSettings.name = m_settings.value("name","Select Comm Port").toString();
    serialPortSettings.stopBits = static_cast<QSerialPort::StopBits>(m_settings.value("stopBits",1).toInt());
    tcpHostAddr = m_settings.value("hostAddress","127.0.0.1").toString();
    tcpPort = m_settings.value("hostPort",14550).toUInt();
}

int UDPThread::currState = 0;

void UDPThread::run()
{
    if (m_udpSocket) {
        m_udpSocket->close();
        delete m_udpSocket;
        m_udpSocket = nullptr;
    }
    qDebug() << "udp Host address :"<< udpHost;
    qDebug() << "udp port :" << udpPort;
    sender = QHostAddress(udpHost);
    senderPort = udpPort;

    QHostAddress host = QHostAddress::AnyIPv4;
    m_udpSocket = new QUdpSocket(this);
    m_udpSocket->setProxy(QNetworkProxy::NoProxy);
    bool _connectState = m_udpSocket->bind(host, udpPort,QAbstractSocket::ReuseAddressHint | QUdpSocket::ShareAddress);
    if (_connectState) {
        m_udpSocket->joinMulticastGroup(QHostAddress("224.0.0.1"));
        //-- Make sure we have a large enough IO buffers
        m_udpSocket->setSocketOption(QAbstractSocket::SendBufferSizeSocketOption,     64 * 1024);
        m_udpSocket->setSocketOption(QAbstractSocket::KeepAliveOption,1);
        m_udpSocket->setSocketOption(QAbstractSocket::ReceiveBufferSizeSocketOption, 128 * 1024);
        connect(m_udpSocket, SIGNAL(readyRead()), this, SLOT(readData()),Qt::UniqueConnection);
        qDebug() << "Success to open socket!!!!";
        isOpendUdp = true;

        if(!contains_target(_sessionTargets, sender, udpPort)) {
            UDPCLient* newTarget = new UDPCLient(sender, udpPort);
            _sessionTargets.append(newTarget);
        }
    } else {
        isOpendUdp = false;
        qDebug() << "Failed to open UDP socket !!!!" << tr("Error binding UDP port: %1").arg(m_udpSocket->errorString());
    }

    currState = 3;
    MavlinkAdapter::getInstance()->refreshParameters(); // modification
    while(1)
    {
        switch(currState)
        {
        case 0 : //receive case
        {
            mutex.lock();
            QByteArray tempBuff;
            if (!m_udpSocket) {
                break;
            }
            while (m_udpSocket->hasPendingDatagrams())
            {
                QByteArray datagram;
                datagram.resize(m_udpSocket->pendingDatagramSize());
                qint64 slen = m_udpSocket->readDatagram(datagram.data(), datagram.size(), &sender, &senderPort);
                if (slen == -1) {
                    break;
                }
                qDebug() << "UDP data read "+sender.toString()+" : "+QString::number(senderPort);
                udpDatabuffer.append(datagram);
                //-- Wait a bit before sending it over
                if (udpDatabuffer.size() > 10 * 1024) {
                    break;
                }

                QHostAddress asender = sender;
                if(_isIpLocal(sender))
                {
                    asender = QHostAddress(QString("127.0.0.1"));
                }

                if (!contains_target(_sessionTargets, asender, senderPort)) {
                    qDebug() << "Adding target" << asender << senderPort;
                    UDPCLient* target = new UDPCLient(asender, senderPort);
                    _sessionTargets.append(target);
                }
            }
            //-- Send whatever is left
            tempBuff = udpDatabuffer;
            udpDatabuffer.clear();
            emit resultReady(tempBuff);
            mutex.unlock();
        }
            break;

        case 1 : // send case
        {
            mutex.lock();
            qint64 retVal = 0;
            if (!m_udpSocket || (sendBuffer.count() <=0)) {
                currState = 3;
                mutex.unlock();
                break;
            }
            for(int ind = 0; ind < _sessionTargets.count(); ind++)
            {
                UDPCLient* target = _sessionTargets[ind];
                if( (retVal = m_udpSocket->writeDatagram(sendBuffer,target->address,target->port)) < 0) {
                    qDebug() << "Error writing to count:" <<retVal<<" "<< target->address.toString() <<":"<< target->port;
                }
            }
            sendBuffer.clear();
            currState = 3;
            mutex.unlock();
        }
            break;
        case 2:
            isOpendUdp = false;
            if (m_udpSocket) {
                disconnect(m_udpSocket, SIGNAL(readyRead()), this, SLOT(readData()));
                m_udpSocket->close();
                m_udpSocket->deleteLater();
                m_udpSocket = nullptr;
            }
            qDeleteAll(_sessionTargets);
            _sessionTargets.clear();
            quit();
            wait();
            break;
        case 3: //Ideal
            break;
        }
    }
}

void UDPThread::readData()
{
    currState = 0;
}

bool UDPThread::_isIpLocal(const QHostAddress& add)
{
    for (int i=0; i<_localAddresses.count(); i++) {
        QHostAddress &address = _localAddresses[i];
        if (address == add) {
            // This is a local address of the same host
            return true;
        }
    }
    return false;
}

void UDPThread::setHostPort(QString addrs, quint16 mport)
{
    Q_UNUSED(addrs);
    Q_UNUSED(mport);

}

UDPThread::~UDPThread()
{
    quit();
    wait();
}
