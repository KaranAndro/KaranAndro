/*
 *  myserialport.h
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


#ifndef MYSERIALPORT_H
#define MYSERIALPORT_H
#include <QApplication>
#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include <qjsonarray.h>
#include <qjsonobject.h>
#include <qjsonvalue.h>
#include <qjsondocument.h>
#include <QTimer>
#include <QDir>
#include <QTcpSocket>
#include <QUdpSocket>
#include <QMutexLocker>
#include <QMutex>
#include "Mavlink/PlatformIncludes.h"
#include "VehicleManager/CommLink/commlinksettings.h"
#include "ardupilotmega/mavlink.h"
#include "Mavlink/mavlink_helpers.h"
#include "MissionManager/Mission/MissionUpload/mavlinkadapter.h"
#include "readdatabase.h"
#include "readerthread.h"
#include "MissionManager/Mission/MissionMarker/mylistmodel.h"
#include "MissionManager/Mission/MissionMarker/mylistitem.h"
#include "RPAConf/uiupdater.h"
#include "VehicleManager/CommLink/Bluetooth/bluetoothlink.h"
#include "FlightLogs/Logs/GCSLogs.h"
#include "common.h"
#include "mavlink.h"

typedef enum COMM_INTERFACE{
    INTERFACE_SERIAL,           /// 0 connected via Serial interface
    INTERFACE_TCP,              /// 1 connected via TCP interface
    INTERFACE_UDP,              /// 2
    INTERFACE_BLUETOOTH         /// 3
}COMM_INTERFACE;

class UDPCLient {
public:
    UDPCLient(const QHostAddress& address_, quint16 port_)
        : address(address_)
        , port(port_)
    {}
    UDPCLient(const UDPCLient* other)
        : address(other->address)
        , port(other->port)
    {}
    QHostAddress    address;
    quint16         port;
};

class UDPThread:public QThread
{
    Q_OBJECT
    void run() override;
public:
    QMutex mutex;
    QUdpSocket *m_udpSocket = nullptr;
    QList<QHostAddress> _localAddresses;
    QByteArray udpDatabuffer;
    QList<UDPCLient*>   _targetHosts;
    QList<UDPCLient*>   _sessionTargets;
    QHostAddress sender;
    quint16 senderPort;

    QByteArray sendBuffer;
    QString udpHost;
    quint16 udpPort;
    bool _isIpLocal(const QHostAddress& add);
    void setHostPort(QString addrs, quint16 mport);
    static int currState;
    bool isOpendUdp = false;
    ~UDPThread();
public slots:
    void readData();
signals:
    void resultReady(QByteArray s);
};

class MySerialPort : public QObject
{
    Q_OBJECT
    Q_DISABLE_COPY(MySerialPort)

    explicit MySerialPort(QObject *parent = nullptr);

    QMutex writemutex;
public:
    // Flightflyplanning flightPlan;

    int m_telemTimeOut = 10;
    int m_fcHeartBeatTimeOut = 3;
    static uint8_t m_MSID;
    QSerialPort *m_serial = nullptr;
    CommLinkSettings::Settings serialPortSettings;
    QTcpSocket *m_socket = nullptr;
    QUdpSocket *m_udpSocket = nullptr;
    QList<QHostAddress> _localAddresses;
    QByteArray udpDatabuffer;
    QList<UDPCLient*>   _targetHosts;
    QList<UDPCLient*>   _sessionTargets;
    UDPThread *mudpThr;
    QString m_firmwareCodeChecksum="NA";
    QString m_firmwareDataChecksum="NA";
    BluetoothLink* m_bluetoothLink = nullptr;
    COMM_INTERFACE selectedInterface = INTERFACE_SERIAL;    // set default interface
    QString tcpHostAddr = "127.0.0.1";                 // set default Host address. User may change it
    quint16 tcpPort = 5762;                                 // set default port address. user may change

    uint64_t lastCamTriggUSEC = 0;
    bool isOpendUdp = false;
    uint8_t m_counter = 0;
    uint8_t m_keyBuffer[1000];
    QTimer *m_autoConnectTimer = nullptr;
    QTimer *m_heartBeatTimer = nullptr;
    int m_serialPortStatusFlag = 0;
    int missionCount=0;
    QString  serialPortIsOpenFlag = "";
    bool serialPortIsOpenFlag1 = false;
    float m_ProgressBarvalue = 0.0001;
    float m_MissionDownloadProgress = 0.0001;
    bool missionCountRequested = false;
    int logFenceTimebreach = 0;
    int logFenceBreach = 0;
    int logTimeBreach = 0;
    QJsonObject m_pointData;
    QJsonObject rootJsonObj;
    QList<MyListItem> myList;
    int newProjectFlag = 0;
    int configurationFlag = 0;
    int selectPlanFlag = 0;
    int selectDeviceFlag = 0;
    int m_paramDownloadFlag = 0;
    int m_newProjSerialPortConnectFlag = 0;
    bool    _decodedFirstMavlinkPacket  = false;
    bool _startParamSelfReques = false;
    unsigned    _current_version;
    QHash<int, QString> paramIDMap, paramValueMap, paramCountMAp, paramTypeMap;     // store parameters into Hashmap
    QHash<uint32_t, qint64> heartbeatHash;
    QHash<uint32_t, qint64> gpsHash;
    QHash<uint32_t, qint64> attitudeHash;
    QHash<uint32_t, qint64> batteryHash;
    QHash<uint32_t, qint64> vfrHash;
    QHash<uint32_t, qint64> systemStatusHash;
    QHash<uint16_t,uint16_t>  _waitingReadParamIndexMap;


    static MySerialPort* m_serialPort;
    static QByteArray message;

    static double m_headAngle;
    static double m_desiredHeadAngle;
    static double m_gimRoll;
    static double m_gimPitch;
    static double m_gimYaw;

    Q_PROPERTY (QString fmuvProperty READ getFirmwareVersion WRITE setFirmwareVersion NOTIFY firmwareVersionReceived)
    Q_PROPERTY (QString droneIdProperty READ getDroneIdProperty WRITE setDroneIdProperty NOTIFY droneIdPropertyChanged)
    Q_PROPERTY(float headAngle MEMBER m_headAngle NOTIFY headDataChanged)
    Q_PROPERTY(float desiredHeadAngle MEMBER m_desiredHeadAngle NOTIFY headDataChanged)
    Q_PROPERTY(bool isPortOpen MEMBER serialPortIsOpenFlag1 NOTIFY connectionPropertyChanged)
    Q_PROPERTY(float gimRoll MEMBER m_gimRoll NOTIFY gimbalDataChanged)
    Q_PROPERTY(float gimPitch MEMBER m_gimPitch NOTIFY gimbalDataChanged)
    Q_PROPERTY(float gimYaw MEMBER m_gimYaw NOTIFY gimbalDataChanged)
    ~MySerialPort();
    /// @brief this function will return drone Id.
    QString getDroneIdProperty(){return m_droneId;}

    /// @brief this function will set drone id and emit drone id changed signal
    void setDroneIdProperty(QString val) { m_droneId = val; emit droneIdPropertyChanged(val); }

    /// @brief this function will return drone id
    QString getDroneId(){return m_droneId;}


    /// @brief this function will return the firmware version
    QString getFirmwareVersion(){return m_firmwareVersion;}

    /// @brief this function sets the firmware version value and emits firmware version received signal.
    void setFirmwareVersion(QString val) {m_firmwareVersion = val; emit firmwareVersionReceived(val);}

    /// @brief this function returns the object of MySerialPort class.
    static MySerialPort* getInstance();

    /// @brief this function returns the object of MySerialPort class which is used in QML files.
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    /// @brief This function is responsible to autoconnect the device using previous settings.
    void autoConnect();

    /// @brief This function connects the device if not connected using previous settings.
    void connectIfNotConnected();

    /// @brief This function handles the autoconnect timer event.
    void autoConnecTimerEvent(QTimerEvent *event);

    /// @brief This function sets the status of serial port i.e. connected or not
    void setSerialPortConnectFlag(int);

    /// @brief This function returns the status of serial port i.e. connected or not.
    int getSerialPortConnectFlag();

    /// @brief This function is responsible to write data over serial port using varioys protocols.
    quint64 write(char *m_data, qint64 len);

    /// @brief This function is responsible to open the Serial port connection on various modes or interfaces such as serial interface, TCP interfave or UDP interface.
    bool open(QIODevice::OpenModeFlag mode);

    /// @brief This function is responsible to close the serial port connection.
    void close();

    /// @brief This function is responsible to check that currently serial port is open or not.
    bool isOpen();

    /// @brief This function is responsible to read data from serial port
    QByteArray readAll();

    /// @brief This function is responsible to read data over UDP protocol
    QByteArray readAllUDPBytes();

    QString getFirmwareMinorVersion(){return m_firmwareMinorVersion;}
    Q_INVOKABLE QString getFirmwareCodeChecksum(){return m_firmwareCodeChecksum;}

    Q_INVOKABLE QString getFirmwareDataChecksum(){return m_firmwareDataChecksum;}

    void setFirmwareCodeChecksum(QString codeCheck){ m_firmwareCodeChecksum = codeCheck;}

    void setFirmwareDataChecksum(QString dataCheck){ m_firmwareDataChecksum = dataCheck;}

    void handleParamValue(QString parameterName, float parameterValue, int parameterCount, int parameterIndex);

    bool    decodedFirstMavlinkPacket   (void) const { return _decodedFirstMavlinkPacket; }
    bool    setDecodedFirstMavlinkPacket(bool decodedFirstMavlinkPacket) { return _decodedFirstMavlinkPacket = decodedFirstMavlinkPacket; }
    void    setVersion(unsigned version);
    void    readParameterRaw(const QString& paramName, int16_t paramIndex);
    void    saveSettings();
    void    loadSettings();
    uint8_t getComponentID();
    uint8_t getMavLinkChannel();

    /// @brief This function will return the status of Serial port which is display on UI.
    Q_INVOKABLE void setSerialPortParamFlag(int paramflag);
    Q_INVOKABLE int getSerialPortParamFlag();
    Q_INVOKABLE void setNewProjSerialPortConnectFlag(int paramflag);
    Q_INVOKABLE int getNewProjSerialPortConnectFlag();

    /// @brief This function is responsible to set the interface i.e. serial, tcp or udp
    Q_INVOKABLE void setInterFace(int interfaceNum);

    /// @brief This function will return selected interface
    Q_INVOKABLE int getInterFace();

    /// @brief This function will set host address for TCP and UDP protocol.
    Q_INVOKABLE void setHostAddr(QString m_hostAddr){tcpHostAddr = m_hostAddr;}
    Q_INVOKABLE QString getHostAddr(){ return tcpHostAddr; }

    /// @brief This function will set host port for TCP and UDP protocol.
    Q_INVOKABLE void setHostPort(int m_portNum){tcpPort = (quint16)m_portNum;}
    Q_INVOKABLE int getHostPort(){ return (int)tcpPort; }

    /// @brief This function will set data stream rate.
    Q_INVOKABLE void setDataStreamRate(int streamRawSensors,
                                       int streamRcChannel,
                                       int streamPosition,
                                       int streamAttitude,
                                       int streamExtendedStatus,
                                       int streamExtra3);
    /// @brief This function will return folder path for android environment
    Q_INVOKABLE QString getAndroidFolderPath();

    Q_INVOKABLE void setTelemTimeOut(int telemTimeout);

    Q_INVOKABLE int getTelemTimeOut();

    Q_INVOKABLE void sendNoFlyZoneCircle(
        quint64 time_usec,
        uint8_t id,
        uint8_t area_type,
        uint8_t zone_type,
        const QList<QPair<double, double>>& points,
        uint32_t radius_cm,
        uint16_t alt_max);

    Q_INVOKABLE void sendNoFlyZonePolygon(
        quint64 time_usec,
        uint8_t id,
        uint8_t zone_type, // red/yellow
        const QList<QPair<double, double>>& points, // polygon points
        uint16_t alt_max);


    bool _isIpLocal(const QHostAddress &add);

signals:

    void gimbalDataChanged();
    void connectionPropertyChanged();
    void headDataChanged();
    void vehicleArmed();
    void vehicleDisArmed();
    void mavlinkRawImu(mavlink_message_t msg);
    void mavlinkScaledImu1(mavlink_message_t msg);
    void mavlinkScaledImu2(mavlink_message_t msg);
    void mavlinkScaledImu3(mavlink_message_t msg);
    void mavlinkStatusText(int severity, QString text);
    void setupCompleteChanged(bool setupComplete);
    void handleRequestNextWaypoint(int);
    void handleMissionUploadItems(int);
    //void serialPortConnected(QString);
    void mavlinkKeyReceive(mavlink_message_t message);
    void mavlinkCommandAckTransfer(mavlink_message_t message);
    void mavlinkCommandTransfer(mavlink_message_t message);
    void mavlinkCommandResult(int command, int result);
    void heartbeatSignal(mavlink_message_t message);
    void gpsSignal(mavlink_message_t message);
    void systemStatusSignal(mavlink_message_t message);
    void attitudeSignal(mavlink_message_t message);
    void batteryStatusSignal(mavlink_message_t message);
    void vfrSignal(mavlink_message_t message);
    void globalPositioningSignal(mavlink_message_t message);
    void handleWaypointDownloadFinish();
    void showMessageBoxToConnectSerialPort();
    void showMessageBoxUnableToConnectSeralPort();
    void showMessageBoxSerialPortAlreadyConnected();
    void showMessageBoxSerialPortDisconnected();
    void manualRebootSignal();
    void firmwareVersionSignal(mavlink_message_t message);
    void rssiStrength(int rssi);
    void firmwareVersionReceived(QString val);
    void droneIdPropertyChanged(QString val);
    void commLostFromTransmitter();
    void resendheartbeatSignal();
    void rcPWMChannelSignal();
    void paramDownloadSuccessfully();
    void commLinkError();
    void rtlCommandSend();
    void paramUpdated(QString paramId,float paramVal);
    void addCametaMarker(double lat,double lng);
    void homePositionRcv(mavlink_message_t msg);
    void logRequestList(mavlink_message_t msg);
    void logDataResponce(mavlink_message_t msg);

public slots:
    /// @brief This function is responsible to Open the serial port using user selected configurations.
    Q_INVOKABLE void openSerialPort();

    /// @brief This function is responsible to close the serial port and display popup message on UI.
    Q_INVOKABLE void closeSerialPort(int showPopup);

    Q_INVOKABLE void readDataBluetooth(QByteArray inData);

    /// @brief This function is responsible to read the data from serial port and handle various operations depends on that data.
    Q_INVOKABLE void readData();

    /// @brief This function is responsible to read the data from serial port and handle various operations depends on that data.
    Q_INVOKABLE void readData(QByteArray mdata);


    /// @brief This function is responsible to send heartbeat message to device over MAVLink protocol.
    Q_INVOKABLE void sendHeartbeatMessage(bool sendFirst=false);

    /// @brief This function is responsible to send status text message to device over MAVLink protocol.
    //    Q_INVOKABLE void sendStatusTextMessage();

    /// @brief This function will update the value of progressbar when the parameters are received from the device over MAVLink protocol.
    Q_INVOKABLE float updateProgressBarValue();

    Q_INVOKABLE float getMissiDownloadProgress();

    /// @brief This function will return that is serial port open or not.
    Q_INVOKABLE bool isSerialPortOpen();

    /// @brief This method will handle the operations after all the parameters get received from the connected device.
    Q_INVOKABLE void callAfterParameterDownload();

    void setRCrawChn(quint16 ch1,quint16 ch2,quint16 ch3,quint16 ch4,quint16 ch5,quint16 ch6,quint16 ch7,quint16 ch8,quint16 ch9,quint16 ch10,quint16 ch11,quint16 ch12,quint16 ch13,quint16 ch14,quint16 ch15,quint16 ch16,quint16 ch17,quint16 ch18);

private slots:
    /// @brief emit signal when status text message received
    void emitStatusTextMessage(const QString &message);
    void writeData(const QByteArray &data);
    void storeWaypointsInFile();

    /// brief This function is called when user wants to disconnect the device
    void disconnectDevice();

    /// @brief This function is called when heartbit missing while telementry is connected
    void commDataLost();
    void isParamDownload(); // check if param is downloading
    void receiveFirmwareVersion(mavlink_message_t message);
    void bytesWritten(qint64 bytes);
    /// check that terrain directory exist in SD card or not.
    void checkDirectory();
    void readWaitingParams();

private:
    void showStatusMessage(const QString &message);
    void setMavlinkSystemID(uint8_t MSID);
    void sendDataStreamMessage(int stream_id,int rate);
    void updateStreamRateRawSensors(int value);
    void setComponentID(uint8_t CID);
    void setMavLinkChannel(uint8_t m_channel);


    void sendAutopilotVersionMessage(uint8_t system_id, uint8_t component_id);
    void sendSetMessageIntervalMessage();

    int counter = 0;
    int m_armStatus = 0;
    qint64 m_unixTimeStamp;
    QJsonObject missionObject;
    QJsonArray waypointArray;
    QTimer *timer;
    UIUpdater *m_uiupdater;
    QHostAddress sender;
    quint16 senderPort;
    QString m_droneId;
    QString m_serialNumber;
    int m_streamRawSensors = 2;
    int m_streamRcChannel = 2;
    int m_streamPosition = 3;
    int m_streamAttitude = 4;
    int m_streamExtendedStatus = 2;
    int m_streamExtra3 = 2;
    bool isDirCreated = false;
    int fineNameCount = 7;
    int m_flightStatusFlag = 0;
    uint8_t m_CID;
    uint8_t m_mavChannel;
    QByteArray m_message;
    QString m_firmwareVersion;
    QSqlDatabase m_dbHandle;
    QTimer *m_timer = nullptr;
    QTimer *m_telemTimer = nullptr;
    QTimer *m_paramDownloadTimer = nullptr;
    QTimer *m_waitParamReqTimer = nullptr;
    bool isDeviceDisconnected = false;
    QString m_androidFolderPath;
    bool isTelemDisconnected = false;
    QMutex _sessionTargetsMutex;
    QString m_firmwareMinorVersion;

    // mavlink protocol structures used for mavlink communication.
    mavlink_heartbeat_t m_heartbeatMsg;
    mavlink_sys_status_t m_systemStatusMsg;
    mavlink_set_mode_t m_flightModeMsg;
    mavlink_statustext_t m_statusTextMsg;
    mavlink_param_set_t m_paramSetMessage;
    mavlink_data_transfer_t m_keyTransferMsg;
    mavlink_raw_imu_t m_rawImuMsg;
    mavlink_scaled_imu_t m_scaledImuMsg;
    mavlink_scaled_imu2_t m_scaledImu2Msg;
    mavlink_scaled_imu3_t m_scaledImu3Msg;
    mavlink_log_data_t m_logDataMsg;
    mavlink_data_stream_t m_dataStreamMsg;
    mavlink_request_data_stream_t m_requestDataStreamMsg;
    mavlink_param_value_t m_parameterValue;
    mavlink_attitude_t m_attitudeMsg;
    mavlink_mission_item_int_t  m_msgItem;
    mavlink_gps_raw_int_t  m_gpsRawInt;
    mavlink_battery_status_t m_batteryStatus;
    mavlink_radio_t m_radioStatus;
    mavlink_vfr_hud_t m_vfrhudMsg;
    mavlink_local_position_ned_t m_localPositionMsg;
    mavlink_global_position_int_t m_globalPositionMsg;
    mavlink_global_position_int_t m_ahrs2Msg;
    mavlink_mission_request_int_t m_intMission;
    mavlink_mission_request_list_t m_reqestMisson;
    mavlink_mission_request_list_t m_requestList;
    mavlink_mission_ack_t m_missionAck;
    mavlink_mission_count_t m_missionCount;
    mavlink_command_ack_t m_commandAckMsg;
    mavlink_mission_request_int_t xy;
    mavlink_autopilot_version_t m_autopilotVersion;
    mavlink_autopilot_version_request_t m_autopilotVersionRequest;
    mavlink_mag_cal_progress_t m_magCalProgress;
    mavlink_rc_channels_t m_rcChannels;
    mavlink_camera_status_t m_cameraStatus;
    mavlink_camera_capture_status_t m_cameraCaptureStatus;
    mavlink_mag_cal_report_t m_magCalReport;
    mavlink_terrain_request_t m_terrainRequest;
    mavlink_terrain_data_t m_terrainData;
    mavlink_terrain_check_t m_terrainCheck;
    mavlink_terrain_report_t m_terrainReport;
    mavlink_file_transfer_protocol_t m_mavftp;
    mavlink_camera_feedback_t m_cameraFeedback;
    mavlink_home_position_t m_homePosition;
    mavlink_set_mode_t m_setMode;
    mavlink_servo_output_raw_t m_servoOutput;
    mavlink_vibration_t m_vibration;
    mavlink_nav_controller_output_t m_projection;
    mavlink_gimbal_device_attitude_status_t m_gimbalAttitude;

};

#endif // MYSERIALPORT_H
