#ifndef UIUPDATER_H
#define UIUPDATER_H

#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include "VehicleManager/CommLink/readdatabase.h"


enum Mode {
    STABILIZE   = 0,   // hold level position
    ACRO        = 1,   // rate control
    ALT_HOLD    = 2,   // AUTO control
    AUTO        = 3,   // AUTO control
    GUIDED      = 4,   // AUTO control
    LOITER      = 5,   // Hold a single location
    RTL         = 6,   // AUTO control
    CIRCLE      = 7,   // AUTO control
    POSITION    = 8,   // Deprecated
    LAND        = 9,   // AUTO control
    OF_LOITER   = 10,  // Deprecated
    DRIFT       = 11,  // Drift 'Car Like' mode
    RESERVED_12 = 12,  // RESERVED FOR FUTURE USE
    SPORT       = 13,
    FLIP        = 14,
    AUTOTUNE    = 15,
    POS_HOLD    = 16, // HYBRID LOITER.
    BRAKE       = 17,
    THROW       = 18,
    AVOID_ADSB  = 19,
    GUIDED_NOGPS= 20,
    SMART_RTL   = 21,  // SMART_RTL returns to home by retracing its steps
    FLOWHOLD    = 22,  // FLOWHOLD holds position with optical flow without rangefinder
    FOLLOW      = 23,  // follow attempts to follow another vehicle or ground station
    ZIGZAG      = 24,  // ZIGZAG mode is able to fly in a zigzag manner with predefined point A and point B
};

class UIUpdater : public QObject
{
    Q_OBJECT
    Q_DISABLE_COPY(UIUpdater)
    explicit UIUpdater(QObject *parent = nullptr);

    ReadDatabase readFromDatabase;

    Q_PROPERTY(float vibe_x MEMBER m_vibe_x NOTIFY vibeXYZChanged)
    Q_PROPERTY(float vibe_y MEMBER m_vibe_y NOTIFY vibeXYZChanged)
    Q_PROPERTY(float vibe_z MEMBER m_vibe_z NOTIFY vibeXYZChanged)

    Q_PROPERTY(float lat MEMBER m_lat NOTIFY gpsDataChanged)
    Q_PROPERTY(float lon MEMBER m_lon NOTIFY gpsDataChanged)
    Q_PROPERTY(float alt MEMBER m_alt NOTIFY gpsDataChanged)
    Q_PROPERTY(int velocity MEMBER m_velocity NOTIFY gpsDataChanged)
    Q_PROPERTY(int satelliteVisible MEMBER m_satelliteVisible NOTIFY gpsDataChanged)
    Q_PROPERTY(float gpsVDOP MEMBER m_gpsVDOP NOTIFY gpsDataChanged)
    Q_PROPERTY(double gpsHDOP MEMBER m_gpsHDOP NOTIFY gpsDataChanged)

    Q_PROPERTY(float rollValue MEMBER m_rollValue NOTIFY attitudeDataChanged())
    Q_PROPERTY(float pitchValue MEMBER m_pitchValue NOTIFY attitudeDataChanged())
    Q_PROPERTY(float yawValue MEMBER m_yawValue NOTIFY attitudeDataChanged())
    Q_PROPERTY(float rollSpeedValue MEMBER m_rollSpeedValue NOTIFY attitudeDataChanged())
    Q_PROPERTY(float pitchSpeedValue MEMBER m_pitchSpeedValue NOTIFY attitudeDataChanged())
    Q_PROPERTY(float yawSpeedValue MEMBER m_yawSpeedValue NOTIFY attitudeDataChanged())
    Q_PROPERTY(float rollAngleValue MEMBER m_rollAngleValue NOTIFY attitudeDataChanged())
    Q_PROPERTY(float pitchAngleValue MEMBER m_pitchAngleValue NOTIFY attitudeDataChanged())
    Q_PROPERTY(float yawAngleValue MEMBER m_yawAngleValue NOTIFY attitudeDataChanged())

    Q_PROPERTY(float vfrAirSpeed MEMBER m_airSpeed NOTIFY vfrDataChanged())
    Q_PROPERTY(float vfrGroundSpeed MEMBER m_groundSpeed NOTIFY vfrDataChanged())
    Q_PROPERTY(float vfrAltitude MEMBER m_altitude NOTIFY vfrDataChanged())
    Q_PROPERTY(float vfrClimb MEMBER m_climb NOTIFY vfrDataChanged())
    Q_PROPERTY(int vfrThrottle MEMBER m_throttle NOTIFY vfrDataChanged())
    Q_PROPERTY(int vfrHeading MEMBER m_heading NOTIFY vfrDataChanged())

    Q_PROPERTY(int batteryTemperature MEMBER m_batteryTemperature NOTIFY batteryDataChanged())
    Q_PROPERTY(double batteryVoltage MEMBER m_batteryVoltage NOTIFY batteryDataChanged())
    Q_PROPERTY(double batteryCurrent MEMBER m_batteryCurrent NOTIFY batteryDataChanged())
    Q_PROPERTY(int batteryPercentage MEMBER m_batteryPercentage NOTIFY batteryDataChanged())
    Q_PROPERTY(int timeRemaining MEMBER m_timeRemaining NOTIFY batteryDataChanged())
    Q_PROPERTY(int currentConsumed MEMBER m_currentConsumed NOTIFY batteryDataChanged())

    Q_PROPERTY(int load MEMBER m_load NOTIFY systemStatusDataChanged)
    Q_PROPERTY(int OBCSP MEMBER m_OBCSP NOTIFY systemStatusDataChanged)
    Q_PROPERTY(int OBCSE MEMBER m_OBCSE NOTIFY systemStatusDataChanged)
    Q_PROPERTY(int OBCSH MEMBER m_OBCSH  NOTIFY systemStatusDataChanged)
    Q_PROPERTY(double sysBatteryVoltage MEMBER m_sysBatteryVoltage NOTIFY systemStatusDataChanged)
    Q_PROPERTY(int sysBatteryRemaining MEMBER m_sysBatteryRemaining NOTIFY systemStatusDataChanged)

    Q_PROPERTY(QString vehicleArmingStatus MEMBER armingStatus NOTIFY armingStatusChanged)
    Q_PROPERTY(QString knownMode MEMBER lastKnownMode NOTIFY lastKnownModeChanged)

    Q_PROPERTY(float headAngle MEMBER m_headAngle NOTIFY vfrDataChanged)

public:
    int m_rcThrottleChannelsPWM = 0;
    int m_rcRollChannelsPWMValue = 0;
    int m_rcPitchChannelsPWMValue = 0;
    int m_rcYawChannelsPWMValue = 0;
    int m_channelNumber = 0;
    int m_rcChannelCount = 0;
    int m_sequenceNumber = 0;

    uint16_t m_rcChannelsPWM[18];

    uint16_t m_rcGimbalChanYaw;
    uint16_t m_rcGimbalChanPitch;

    uint8_t m_rcChannelsPWMValues[16];

    QStringList m_customeModeList;

    Q_INVOKABLE QStringList getCustomeModeList();

    Q_INVOKABLE QStringList getModeList();


    void setRCPWMChanDataToUpdater(uint16_t rcChannels[18]);

    void setRCChannelCounts(uint8_t chanCount);

    void setRCThrottlePWMDataToUpdater(uint16_t rcChan1, uint16_t rcChan2,uint16_t rcChan3 ,uint16_t rcChan4, uint16_t rcChan5,uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8);

    void setRCRollPWMDataToUpdater(uint16_t rcChan1, uint16_t rcChan2,uint16_t rcChan3 ,uint16_t rcChan4, uint16_t rcChan5,uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8);

    void setRCPitchPWMDataToUpdater(uint16_t rcChan1, uint16_t rcChan2,uint16_t rcChan3 ,uint16_t rcChan4, uint16_t rcChan5,uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8);

    void setRCYawPWMDataToUpdater(uint16_t rcChan1, uint16_t rcChan2,uint16_t rcChan3 ,uint16_t rcChan4, uint16_t rcChan5,uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8);

    void setVibrationDataToUpdater(float vibration_x, float vibration_y, float vibration_z, uint32_t clipping_0, uint32_t clipping_1, uint32_t clipping_2);

    static const QStringList customeModeString;
    void sendHeartbeatDataToUpdater(uint8_t type, uint8_t autoPilot, uint8_t baseMode,
                                    uint32_t customMode, uint8_t systemStatus,
                                    uint8_t mavlinkVersion);
    void sendSystemStatusDataToUpdater(uint16_t load, uint32_t OBCSP, uint32_t OBCSE,
                                       uint32_t OBCSH, double batteryVolatge, uint16_t batteryRemaining);
    void sendGPSDataToUpdater(double lat, double lon, double alt, uint16_t velocity,
                              uint8_t satelliteVisible, uint16_t vdop, double hdop);
    void sendVFRDataToUpdater(float airSpeed, float groundSpeed, float altitude, float climb,
                              int throttle, int heading);
    void sendAttitudeDataToUpdater(float roll, float pitch, float yaw, float rollSpeed,
                                   float pitchSpeed, float yawSpeed);
    void sendBatteryDataToUpdater(int16_t BattTemp, double BattVtg,
                                  double BattCurrent, int BattPer,
                                  int timeRemaining,int current_consumed);

    void sendGlobalPositionDataToUpdater(int16_t vx, int16_t vy, int16_t vz, double relaviteAlt);

    void setAhrs2Data(int32_t altM);

    void sendMagCalibrationProgress(uint8_t magId, uint8_t magStatus, uint8_t magCalPercentage);

    double limitAngleToPMPIf(double angle);

    static UIUpdater* m_uiupdater;
    static UIUpdater* getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}



signals:

    void vibeXYZChanged();
    void gpsDataChanged();
    void attitudeDataChanged();
    void vfrDataChanged();
    void batteryDataChanged();
    void systemStatusDataChanged();
    void armingStatusChanged();
    void lastKnownModeChanged();

public slots:
    Q_INVOKABLE bool getArmedStatus();

    Q_INVOKABLE QString getFlightArmedDisArmedStatus();
    Q_INVOKABLE int getCustomModeValue();
    Q_INVOKABLE int getBaseModeValue();
    Q_INVOKABLE int getSystemStatusValue();
    Q_INVOKABLE double getSystemBatteryVoltage();

    Q_INVOKABLE double getGPSLatitudeValue();
    Q_INVOKABLE double getGPSLongitudeValue();
    Q_INVOKABLE double getGPSAltitudeValue();
    Q_INVOKABLE double getGPS_HDOPValue();
    Q_INVOKABLE double getGPS_VDOPValue();
    Q_INVOKABLE int getGPSVelocityValue();
    Q_INVOKABLE int getGPSSatelliteVisibleValue();

    Q_INVOKABLE double getRelativeAltitudeValue();

    Q_INVOKABLE float getRollValue();
    Q_INVOKABLE float getPitchValue();
    Q_INVOKABLE float getYawValue();

    Q_INVOKABLE float getVFRGroundSpeedValue();
    Q_INVOKABLE int getVFRHeadingValue();

    Q_INVOKABLE double getBatteryCurrentValue();

    Q_INVOKABLE QString getCustomeMode();

    Q_INVOKABLE int getRCThrottlePWMValue();
    Q_INVOKABLE int getRCRollPWMValue();
    Q_INVOKABLE int getRCPitchPWMValue();
    Q_INVOKABLE int getRCYawPWMValue();
    Q_INVOKABLE int getRCPWMChannelValue(int channelNum);

    Q_INVOKABLE int getMagCalPercentage();
    Q_INVOKABLE int getRCChannelCounts();

    Q_INVOKABLE int getSequenceNumberOfMissionWaypoint();

    Q_INVOKABLE void setSequenceNumberOfMissionWaypoint(int);


    Q_INVOKABLE uint16_t * getRCPWMChanDataToUpdater();

public:
    static float m_rollValue;
    static float m_pitchValue;
    static float m_yawValue;
    static float m_rollSpeedValue;
    static float m_pitchSpeedValue;
    static float m_yawSpeedValue;

    static float m_rollAngleValue;
    static float m_pitchAngleValue;
    static float m_yawAngleValue;

    static float m_airSpeed;
    static float m_groundSpeed;
    static float m_altitude;
    static float m_climb;
    static int m_throttle;
    static int m_heading;

    static int m_customMode;
    static int m_type;
    static int m_autoPilot;
    static int m_baseMode;
    static int m_systemStatus;
    static int m_mavlinkVersion;

    static int m_load;
    static int m_OBCSP;
    static int m_OBCSE;
    static int m_OBCSH;
    static double m_sysBatteryVoltage;
    static int m_sysBatteryRemaining;

    static double m_lat;
    static double m_lon;
    static double m_headAngle;
    static double m_alt;
    static int m_velocity;
    static int m_satelliteVisible;
    static double m_gpsHDOP;
    static uint16_t m_gpsVDOP;

    static int m_batteryTemperature;
    static double m_batteryVoltage;
    static double m_batteryCurrent;
    static int m_batteryPercentage;
    static int m_timeRemaining;
    static int m_currentConsumed;

    static int m_vx;
    static int m_vy;
    static int m_vz;
    static double m_relativeAlt;

    static int m_magStatus;
    static int m_magId;
    static int m_magCalPercentage;

    static double distanceToHome;
    static double headingToHomeFact;
    static QString lastKnownMode;

    static float m_vibe_x;
    static float m_vibe_y;
    static float m_vibe_z;
    static int m_clip_0;
    static int m_clip_1;
    static int m_clip_2;

    static QString armingStatus;
};

#endif // UIUPDATOR_H
