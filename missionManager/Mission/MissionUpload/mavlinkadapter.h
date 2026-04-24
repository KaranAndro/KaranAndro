#ifndef MAVLINKADAPTER_H
#define MAVLINKADAPTER_H

#include <QObject>
#include <QJsonArray>
#include <QJsonObject>
#include <QDebug>
#include <ardupilotmega/mavlink.h>
#include <Mavlink/mavlink_helpers.h>
#include <mavlink.h>
#include <QtDebug>
#include <QtSerialPort/QSerialPort>
#include <QGeoCoordinate>
#include <MissionManager/Mission/MissionMarker/mylistitem.h>
#include "adaptermissionupload.h"
#include "RPAConf/settingshandler.h"
#include "RPAConf/uiupdater.h"

class MavlinkAdapter : public QObject
{
    typedef enum MAV_MISSION_RESULT
    {
        MAV_MISSION_ACCEPTED=0, /* mission accepted OK | */
        MAV_MISSION_ERROR=1, /* Generic error / not accepting mission commands at all right now. | */
        MAV_MISSION_UNSUPPORTED_FRAME=2, /* Coordinate frame is not supported. | */
        MAV_MISSION_UNSUPPORTED=3, /* Command is not supported. | */
        MAV_MISSION_NO_SPACE=4, /* Mission item exceeds storage space. | */
        MAV_MISSION_INVALID=5, /* One of the parameters has an invalid value. | */
        MAV_MISSION_INVALID_PARAM1=6, /* param1 has an invalid value. | */
        MAV_MISSION_INVALID_PARAM2=7, /* param2 has an invalid value. | */
        MAV_MISSION_INVALID_PARAM3=8, /* param3 has an invalid value. | */
        MAV_MISSION_INVALID_PARAM4=9, /* param4 has an invalid value. | */
        MAV_MISSION_INVALID_PARAM5_X=10, /* x / param5 has an invalid value. | */
        MAV_MISSION_INVALID_PARAM6_Y=11, /* y / param6 has an invalid value. | */
        MAV_MISSION_INVALID_PARAM7=12, /* z / param7 has an invalid value. | */
        MAV_MISSION_INVALID_SEQUENCE=13, /* Mission item received out of sequence | */
        AV_MISSION_DENIED=14, /* Not accepting any mission commands from this communication partner. | */
        MAV_MISSION_OPERATION_CANCELLED=15, /* Current mission operation cancelled (e.g. mission upload, mission download). | */
        MAV_MISSION_RESULT_ENUM_END=16, /*  | */
    } MAV_MISSION_RESULT;

    Q_OBJECT
    static MavlinkAdapter *m_instance;

public:
    explicit MavlinkAdapter(QObject *parent = nullptr);

    static MavlinkAdapter *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}


    bool settedResumeMarker;
    QList<MyListItem> m_cordinateList;
    QList<QGeoCoordinate> m_fenceList;
    QList<AdapterMissionUpload> MissionList;
    QList<AdapterMissionUpload> m_preMissionList;
    QList<AdapterMissionUpload> resumeMissionList;
    QGeoCoordinate m_missionRTLCoord;
    QGeoCoordinate m_listCoord;
    int m_cameraTriggCount = 1;
    bool getIsParamRefreshSent() const;
    QGeoCoordinate m_resumeMarker;
    QGeoCoordinate m_resumeCoordinate;
    double r_latitude,r_longitude;
    bool isParamRefreshSent = false;
    int trigger = 1;
    int m_newMissionCount = 0;   // mission executed coord count
    int m_listCoordIndex = 0; // index of  int m_listCoord;
    int m_commandCount = 0;
    int m_planResumeFlag = 0;
    QString m_rtlCommand = "";
    QString m_commandString = "";
    int m_flightEndFlag = 0;
    bool m_planContinuationFlag = false;
    bool m_isMissionResume = false;
    //int m_reMissionListCount = 0; // resume mission list count

    int m_requestMissionFlag = 0;
    int missionCount;
    int fenceCount;
    int altitude=5;
    ReadDatabase m_readDatabase;
    bool m_PWMValue;
    bool ledState = false;
    Q_INVOKABLE void sendMavlinkMessage(QString,float,uint8_t paramType=0);
    Q_INVOKABLE void refreshParameters();
    Q_INVOKABLE void requestHomePosition();
    Q_INVOKABLE void requestMissionCount();
    Q_INVOKABLE void stopRequestMission();
    Q_INVOKABLE void writeGeoFence(QList<QGeoCoordinate> m_fenceCordList,double rtlLat,double rtlLong);
    Q_INVOKABLE void setRCPWMChannelValueFromSlider(uint16_t *channels);
    void setIsParamRefreshSent(bool newIsParamRefreshSent);
    void sendMissionDownloadAck();
    Q_INVOKABLE void requestMissionItem(int seqToRequest=0);
    Q_INVOKABLE void setMissionCount(int);

    void writeFenceCordinates(QList<QGeoCoordinate> cordinateList);
    Q_INVOKABLE void clearMissionAll();
    void clearGeofenceAll();

    Q_INVOKABLE void setLatestCommandCount(QString commandString);
    Q_INVOKABLE int getLatestCommandCount();

    Q_INVOKABLE void resumeMissionfromRTLCoord(QString commandString);
    Q_INVOKABLE void setFlightEndFlag(int flightflag);
    Q_INVOKABLE int getMissionListCount();

    Q_INVOKABLE void startMotorTest();


  void writeMissionCount(QList<MyListItem> cordinateList);
    // static MavlinkAdapter *getInstance();
    void setMavlinkMessagesIntoList();

    //Q_INVOKABLE void sendDoSprayerCommand(int sprayTrigg);
    Q_INVOKABLE void sendServoCommand(int servoChannel, bool turnOn);
    Q_INVOKABLE void sendServoToggle();
    Q_INVOKABLE bool getObjectDropPwmValues();
signals:
    void planContinuationSignal();

public slots:
    Q_INVOKABLE void writeFenceItems(int sequnceNo);
    Q_INVOKABLE void writeMissionIatems(int sequnceNo);

};

#endif // MAVLINKADAPTER_H
