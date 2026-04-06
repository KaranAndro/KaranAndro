#ifndef READERTHREAD_H
#define READERTHREAD_H

#include <QThread>
#include <ardupilotmega/mavlink.h>
#include <VehicleManager/CommLink/readdatabase.h>
#include <RPAConf/uiupdater.h>
#include <QtCore/QByteArray>
#include <QSqlDatabase>
#include <QQmlProperty>
#include <QQuickItem>

class ReaderThread : public QThread
{
    Q_OBJECT
    UIUpdater *m_uiupdater;
    QSqlDatabase m_dbHandle;

    QString ParamId;
    int count;
    int index;
    float value;
    int type;
    int missionCount=0;
    float m_ProgressBarvalue = 0.0001;
    int counter=0;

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
    mavlink_mission_item_t  m_msgItem;
    mavlink_gps_raw_int_t  m_gpsRawInt;
    mavlink_battery_status_t m_batteryStatus;
    mavlink_vfr_hud_t m_vfrhudMsg;
    mavlink_local_position_ned_t m_localPositionMsg;
    mavlink_global_position_int_t m_globalPositionMsg;
    mavlink_mission_request_int_t m_intMission;
    mavlink_mission_request_list_t m_reqestMisson;
    mavlink_mission_request_list_t m_requestList;
    mavlink_mission_ack_t m_missionAck;
    mavlink_mission_count_t m_missionCount;
    QByteArray m_message;

public:
    explicit ReaderThread(QObject *parent = nullptr);
    void run();
    static ReaderThread *m_readerthread;
    static ReaderThread *getThreadInstance();
    void setByteArray(QByteArray message);
    Q_INVOKABLE void connectToDatabase();

    void createParameterTable();
    void createHeartBeatTable();
    void createSystemStatusTable();
    void createGPSRawIntTable();
    void createAttitudeTable();
    void createBatteryStatusTable();
    void createPositionTable();
    void createVFRHUDTable();
    void createGlobalPositionTable();

    void loadIntoDatabase(char * param,int paramIndex,float paramValue,
                          int paramCount,int paramType);
    Q_INVOKABLE void readFromDatabase(QString param_ID);

    Q_INVOKABLE void readSerialPortFromDatabase(QString PARAM_INDEX);
    Q_INVOKABLE QString getParamId();
    Q_INVOKABLE int getParamCount();
    Q_INVOKABLE float getParamValue();
    Q_INVOKABLE int getParamIndex();
    Q_INVOKABLE int getParamType();
   // Q_INVOKABLE double getPogressBarValue();


    void insertheartBeat(int custom_mode,int mtype,int autopilot,int base_mode,
                         int system_status,int mavlink_version);

    void insertAttitude(float roll, float pitch, float yaw, float rollSpeed,
                                    float pitchSpeed, float yawSpeed);

    void insertStatusSystem(int load, int OBCSP, int OBCSE, int OBCSH);

    void insertGPSRawInt(int lat,int lng,int alt,float velocity, unsigned char satellite);

    void insertBatteryStatus(short Batt_temp, unsigned short Batt_vtg, short Batt_current,
                                         int Batt_per, int time_remaining);

    void insertGlobalPosition(int vx, int vy, int vz);

    void insertVFRHUD(float airSpeed, float groundSpeed, float altitude, float climb,
                                  int throttle, int heading);

    bool readHeartBeatFromDatabase(mavlink_heartbeat_t* msg);
    void readAttitudeDataFromDatabase(mavlink_attitude_t* msg);

signals:
    void mavlinkRawImu(mavlink_message_t msg);
    void mavlinkScaledImu1(mavlink_message_t msg);
    void mavlinkScaledImu2(mavlink_message_t msg);
    void mavlinkScaledImu3(mavlink_message_t msg);
    void mavlinkStatusText(int vehicleId, int compId, int severity, QString text);
    void setupCompleteChanged(bool setupComplete);
    void handleMissionItem();
    void handleMissionUploadItems();
    void attitudeSignal(mavlink_message_t message);
    void vfrSignal(mavlink_message_t message);
    void progressBarHandler();

public slots:
   Q_INVOKABLE float updateProgressBarValue();

private:
    QMutex dbMutex;

};

#endif // READERTHREAD_H
