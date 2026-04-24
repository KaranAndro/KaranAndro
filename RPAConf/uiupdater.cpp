#include "uiupdater.h"
#include "mainwindowglobalcontext.h"
#include <QDebug>

float UIUpdater::m_rollValue;
float UIUpdater::m_pitchValue;
float UIUpdater::m_yawValue;
float UIUpdater::m_rollSpeedValue;
float UIUpdater::m_pitchSpeedValue;
float UIUpdater::m_yawSpeedValue;
float UIUpdater::m_rollAngleValue;
float UIUpdater::m_pitchAngleValue;
float UIUpdater::m_yawAngleValue;

float UIUpdater::m_airSpeed;
float UIUpdater::m_groundSpeed;
float UIUpdater::m_altitude;
float UIUpdater::m_climb;
int UIUpdater::m_throttle;
int UIUpdater::m_heading;

int UIUpdater::m_customMode;
int UIUpdater::m_type;
int UIUpdater::m_autoPilot;
int UIUpdater::m_baseMode;
int UIUpdater::m_systemStatus;
int UIUpdater::m_mavlinkVersion;

int UIUpdater::m_load;
int UIUpdater::m_OBCSP;
int UIUpdater::m_OBCSE;
int UIUpdater::m_OBCSH;
double UIUpdater::m_sysBatteryVoltage;
int UIUpdater::m_sysBatteryRemaining;

double UIUpdater::m_lat;
double UIUpdater::m_lon;
double UIUpdater::m_alt;
int UIUpdater::m_velocity;
int UIUpdater::m_satelliteVisible;
double UIUpdater::m_gpsHDOP;
uint16_t UIUpdater::m_gpsVDOP;

double UIUpdater::m_headAngle;

int UIUpdater::m_batteryTemperature;
double UIUpdater::m_batteryVoltage;
double UIUpdater::m_batteryCurrent;
int UIUpdater::m_batteryPercentage;
int UIUpdater::m_timeRemaining;
int UIUpdater::m_currentConsumed;

int UIUpdater::m_vx;
int UIUpdater::m_vy;
int UIUpdater::m_vz;
double UIUpdater::m_relativeAlt;

double m_ahrs2AltInm;

int UIUpdater::m_magStatus;
int UIUpdater::m_magId;
int UIUpdater::m_magCalPercentage;

double UIUpdater::distanceToHome = 0;
double UIUpdater::headingToHomeFact = 0;

float UIUpdater::m_vibe_x;
float UIUpdater::m_vibe_y;
float UIUpdater::m_vibe_z;
int UIUpdater::m_clip_0;
int UIUpdater::m_clip_1;
int UIUpdater::m_clip_2;


QString UIUpdater::lastKnownMode;

QString UIUpdater::armingStatus;
UIUpdater* UIUpdater::m_uiupdater = nullptr;

const QStringList UIUpdater::customeModeString =
{
    "STABILIZE",  // = 0 // hold level position
    "ACRO",//        = 1,   // rate control
    "ALT HOLD",//    = 2,   // AUTO control
    "AUTO",//        = 3,   // AUTO control
    "GUIDED",//      = 4,   // AUTO control
    "LOITER",//      = 5,   // Hold a single location
    "RTL",//         = 6,   // AUTO control
    "CIRCLE",//      = 7,   // AUTO control
    "POSITION",//    = 8,   // Deprecated
    "LAND",//        = 9,   // AUTO control
    "OF LOITER",//   = 10,  // Deprecated
    "DRIFT",//       = 11,  // Drift 'Car Like' mode
    "RESERVED 12",// = 12,  // RESERVED FOR FUTURE USE
    "SPORT",//       = 13,
    "FLIP",//        = 14,
    "AUTOTUNE",//    = 15,
    "POS HOLD",//    = 16, // HYBRID LOITER.
    "BRAKE",//       = 17,
    "THROW",//       = 18,
    "AVOID ADSB",//  = 19,
    "GUIDED NOGPS",//= 20,
    "SMART_RTL",//   = 21,  // SMART_RTL returns to home by retracing its steps
    "FLOWHOLD",//    = 22,  // FLOWHOLD holds position with optical flow without rangefinder
    "FOLLOW",//      = 23,  // follow attempts to follow another vehicle or ground station
    "ZIGZAG"//       = 24,  // ZIGZAG mode is able to fly in a zigzag manner with predefined point A and point B
};
UIUpdater::UIUpdater(QObject *parent) :
    QObject(parent)
{

}

UIUpdater* UIUpdater::getInstance()
{
    if (UIUpdater::m_uiupdater == nullptr)
    {
        UIUpdater::m_uiupdater = new UIUpdater(nullptr);

    }

    return UIUpdater::m_uiupdater;
}
bool UIUpdater :: getArmedStatus(){
    if(m_baseMode == 217 || m_baseMode == 209){
        return true;
    }
    else if(m_baseMode == 89 || m_baseMode == 81){
        return false;
    }
    return false;
}

QStringList UIUpdater ::getCustomeModeList(){
    if(VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("quadCopter")){
        QStringList copterModeString{
            "STABILIZE",  // = 0 // hold level position
            "ACRO",//        = 1,   // rate control
            "ALT HOLD",//    = 2,   // AUTO control
            "AUTO",//        = 3,   // AUTO control
            "GUIDED",//      = 4,   // AUTO control
            "LOITER",//      = 5,   // Hold a single location
            "RTL",//         = 6,   // AUTO control
            "CIRCLE",//      = 7,   // AUTO control
            "POSITION",//    = 8,   // Deprecated
            "LAND",//        = 9,   // AUTO control
            "OF LOITER",//   = 10,  // Deprecated
            "DRIFT",//       = 11,  // Drift 'Car Like' mode
            "RESERVED 12",// = 12,  // RESERVED FOR FUTURE USE
            "SPORT",//       = 13,
            "FLIP",//        = 14,
            "AUTOTUNE",//    = 15,
            "POS HOLD",//    = 16, // HYBRID LOITER.
            "BRAKE",//       = 17,
            "THROW",//       = 18,
            "AVOID ADSB",//  = 19,
            "GUIDED NOGPS",//= 20,
            "SMART_RTL",//   = 21,  // SMART_RTL returns to home by retracing its steps
            "FLOWHOLD",//    = 22,  // FLOWHOLD holds position with optical flow without rangefinder
            "FOLLOW",//      = 23,  // follow attempts to follow another vehicle or ground station
            "ZIGZAG"//       = 24,  // ZIGZAG mode is able to fly in a zigzag manner with predefined point A and point B
            //   "SYSTEMID",   // 25,  // System ID mode produces automated system identification signals in the controllers
            //    "AUTOROTATE",  //  26,  // Autonomous autorotation
            //   "AUTO_RTL",    //  27,  // Auto RTL, this is not a true mode, AUTO will report as this mode if entered to perform a DO_LAND_START Landing sequence
            //   "TURTLE"     //  28,  // Flip over after crash
        };
        m_customeModeList = copterModeString;
    }

    else if(VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("quadPlane") ||  VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("plane")){
        {
            QStringList planeModeString{
                "MANUAL" ,       //= 0,
                "CIRCLE",    //    = 1,
                "STABILIZE",   //  = 2,
                "TRAINING",    //  = 3,
                "ACRO",        //  = 4,
                "FBW A", //= 5,
                "FBW B", //= 6,
                "CRUISE",        //= 7,
                "AUTOTUNE",      //= 8,
                "RESEVED",   //9
                "AUTO",          //= 10,
                "RTL",            //= 11,
                "LOITER",       // = 12,
                "TAKEOFF",      // = 13,
                "AVOID_ADSB",   // = 14,
                "GUIDED",       // = 15,
                "INITIALISING", // = 16,
                "QSTABILIZE",   // = 17,
                "QHOVER",       // = 18,
                "QLOITER",      // = 19,
                "QLAND",        // = 20,
                "QRTL",         // = 21,
                "QAUTOTUNE",    // = 22,
                "QACRO",       // = 23,
                "THERMAL"    //  = 24,
            };
            m_customeModeList = planeModeString;
        }
        return m_customeModeList;
    }
    return m_customeModeList;
}

QStringList UIUpdater ::getModeList(){
    return m_customeModeList;
}


void UIUpdater::sendHeartbeatDataToUpdater(uint8_t type, uint8_t autoPilot, uint8_t baseMode,
                                           uint32_t customMode, uint8_t systemStatus,
                                           uint8_t mavlinkVersion)
{
    m_type = (int)type;
    m_autoPilot = (int)autoPilot;
    m_baseMode = (int)baseMode;
    m_customMode = (int)customMode;
    m_systemStatus = (int)systemStatus;
    m_mavlinkVersion = (int)mavlinkVersion;
    getFlightArmedDisArmedStatus();

}

QString UIUpdater :: getFlightArmedDisArmedStatus(){
    if(m_baseMode == 217 || m_baseMode == 209){
        armingStatus = "Arm";
        emit armingStatusChanged();
        return armingStatus;
    }
    else if(m_baseMode == 89 || m_baseMode == 81){
        armingStatus = "Disarm";
        emit armingStatusChanged();
        return armingStatus;
    }
    return "";
}

int UIUpdater::getBaseModeValue()
{
    return m_baseMode;
}

int UIUpdater::getCustomModeValue()
{
    return m_customMode;
}

int UIUpdater::getSystemStatusValue()
{
    return m_systemStatus;
}


void UIUpdater::sendSystemStatusDataToUpdater(uint16_t load, uint32_t OBCSP,
                                              uint32_t OBCSE, uint32_t OBCSH,
                                              double batteryVolatge, uint16_t batteryRemaining)
{
    m_load = load;
    m_OBCSP = OBCSP;
    m_OBCSE = OBCSE;
    m_OBCSH = OBCSH;
    m_sysBatteryVoltage = batteryVolatge;
    m_sysBatteryRemaining = batteryRemaining;
    emit systemStatusDataChanged();
}

double UIUpdater :: getSystemBatteryVoltage(){
    return m_sysBatteryVoltage;
}

void UIUpdater::sendGPSDataToUpdater(double lat, double lon, double alt,
                                     uint16_t velocity, uint8_t satelliteVisible, uint16_t vdop, double hdop)
{
    m_lat = lat;
    m_lon = lon;
    m_alt = alt;
    m_velocity = velocity;
    m_satelliteVisible = satelliteVisible;
    m_gpsVDOP = vdop;
    m_gpsHDOP = hdop;

    double hDop = (double) m_gpsHDOP;
    m_gpsHDOP = (hDop * 0.01);

    emit gpsDataChanged();
}

double UIUpdater::getGPSLatitudeValue()
{
    return m_lat;
}

double UIUpdater::getGPSLongitudeValue()
{
    return m_lon;
}

double UIUpdater::getGPSAltitudeValue()
{

    return m_alt;
}

double UIUpdater::getGPS_HDOPValue()
{
    return m_gpsHDOP;
}
double UIUpdater::getGPS_VDOPValue()
{

    int hDop = (int) m_gpsVDOP;
    return (hDop * 0.01);
}

int UIUpdater::getGPSVelocityValue()
{
    return m_velocity;
}

int UIUpdater::getGPSSatelliteVisibleValue()
{
    return m_satelliteVisible;
}

void UIUpdater::sendVFRDataToUpdater(float airSpeed, float groundSpeed, float altitude, float climb,
                                     int throttle, int heading)
{
    m_airSpeed = airSpeed;

    int speedUnit =  SettingsHandler::getInstance()->getSpeedUnit();
    if(speedUnit == 0)
    {
        m_groundSpeed = groundSpeed;
    }
    if(speedUnit == 1)
    {
        m_groundSpeed = SettingsHandler::getInstance()->convertMPSIntoFPS(groundSpeed);
    }
    if(speedUnit == 2)
    {
        m_groundSpeed = SettingsHandler::getInstance()->convertMPSIntoMPH(groundSpeed);
    }
    if(speedUnit == 3)
    {
        m_groundSpeed = SettingsHandler::getInstance()->convertMPSIntoKMPH(groundSpeed);
    }
    if(speedUnit == 4)
    {
        m_groundSpeed = SettingsHandler::getInstance()->convertMPSIntoKnots(groundSpeed);
    }

   // m_groundSpeed = groundSpeed;
    m_altitude = altitude;
    m_climb = climb;
    m_throttle = throttle;
    m_heading = heading;

    heading += 180;
    if(heading >=360)
    {
        heading = heading - 360;
    }
    m_headAngle = heading;

    emit vfrDataChanged();
}

float UIUpdater::getVFRGroundSpeedValue()
{
    return m_groundSpeed;
}


int UIUpdater::getVFRHeadingValue()
{
    return m_heading;
}

double UIUpdater::limitAngleToPMPIf(double angle)
{
    if (angle > -20*M_PI && angle < 20*M_PI)
    {
        if (angle < -M_PI)
        {
            while (angle < -M_PI)
            {
                angle += 2.0f * M_PI;
            }
        }
        else if (angle > M_PI)
        {
            while (angle > M_PI)
            {
                angle -= 2.0f * M_PI;
            }
        }
    }
    else
    {
        // Approximate
        angle = fmod(angle, M_PI);
    }

    return angle;
}


void UIUpdater::sendAttitudeDataToUpdater(float roll, float pitch, float yaw, float rollSpeed,
                                          float pitchSpeed, float yawSpeed)
{
    m_rollValue = roll;
    m_pitchValue = pitch;
    m_yawValue = yaw;
    m_rollSpeedValue = rollSpeed;
    m_pitchSpeedValue = pitchSpeed;
    m_yawSpeedValue = yawSpeed;

    double rollLim, pitchLim, yawLim;

    rollLim = limitAngleToPMPIf((double)m_rollValue);
    pitchLim = limitAngleToPMPIf((double)m_pitchValue);
    yawLim = limitAngleToPMPIf((double)m_yawValue);

    m_rollAngleValue = qRadiansToDegrees(rollLim);
    m_pitchAngleValue = qRadiansToDegrees(pitchLim);
    m_yawAngleValue = qRadiansToDegrees(yawLim);

    if (m_yawAngleValue < 0.0) {
        m_yawAngleValue += 360.0;
    }
    // truncate to integer so widget never displays 360
    m_yawAngleValue = trunc(m_yawAngleValue);
    emit attitudeDataChanged();
}

float UIUpdater::getRollValue()
{
    return m_rollValue;
}

float UIUpdater::getPitchValue()
{
    return m_pitchValue;
}

float UIUpdater::getYawValue()
{
    return m_yawValue;
}


void UIUpdater::sendBatteryDataToUpdater(int16_t BattTemp, double BattVtg,
                                         double BattCurrent, int BattPer,
                                         int timeRemaining,int current_consumed)
{
    m_batteryTemperature = BattTemp;
    m_batteryVoltage = BattVtg;
    m_batteryCurrent = BattCurrent;
    m_batteryPercentage = BattPer;
    m_timeRemaining = timeRemaining;
    m_currentConsumed = current_consumed;
    emit batteryDataChanged();
}


double UIUpdater::getBatteryCurrentValue()
{
    return m_batteryCurrent;
}


void UIUpdater::sendGlobalPositionDataToUpdater(int16_t vx, int16_t vy, int16_t vz, double relaviteAlt)
{
    m_vx = vx;
    m_vy = vy;
    m_vz = vz;
    m_relativeAlt = relaviteAlt;
    FlightStatestics::getInstance()->getFlightCurrentAltitude();
}

void UIUpdater::setAhrs2Data(int32_t altM)
{
    m_ahrs2AltInm = altM;
}

double UIUpdater::getRelativeAltitudeValue(){
    return m_relativeAlt;
}


QString UIUpdater::getCustomeMode()
{
    getCustomeModeList();

    if(m_customeModeList.count() > m_customMode)
    {
        lastKnownMode = m_customeModeList.at(m_customMode);
        emit lastKnownModeChanged();
        return m_customeModeList.at(m_customMode);
    }
    emit lastKnownModeChanged();
    return lastKnownMode;
}


void  UIUpdater:: setRCPWMChanDataToUpdater(uint16_t  rcChannels[18])
{

    for(int i = 0; i<18; i++){
        m_rcChannelsPWM[i] = rcChannels[i];
        if(m_rcChannelCount > 0){
            CameraGimbalSettings::getInstance()->m_rcUpdatedChannels[i] = rcChannels[i];
        }
    }
}

uint16_t * UIUpdater:: getRCPWMChanDataToUpdater(){
    return m_rcChannelsPWM;
}


void  UIUpdater:: setRCThrottlePWMDataToUpdater(uint16_t rcChan1, uint16_t rcChan2,uint16_t rcChan3 ,uint16_t rcChan4, uint16_t rcChan5,uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8)
{
    int rcmapThrottleChan = RCCalibrationController::getInstance()->getRCThrottleChannels();


    if(rcmapThrottleChan == 1){
        m_rcThrottleChannelsPWM = rcChan1;
    }
    else if(rcmapThrottleChan == 2){
        m_rcThrottleChannelsPWM = rcChan2;
    }
    if(rcmapThrottleChan == 3){
        m_rcThrottleChannelsPWM = rcChan3;
    }
    if(rcmapThrottleChan == 4){
        m_rcThrottleChannelsPWM = rcChan4;
    }
    if(rcmapThrottleChan == 5){
        m_rcThrottleChannelsPWM = rcChan5;
    }
    if(rcmapThrottleChan == 6){
        m_rcThrottleChannelsPWM = rcChan6;
    }
    if(rcmapThrottleChan == 7){
        m_rcThrottleChannelsPWM = rcChan7;
    }
    if(rcmapThrottleChan == 8){
        m_rcThrottleChannelsPWM = rcChan8;
    }

}

void  UIUpdater:: setRCRollPWMDataToUpdater(uint16_t rcChan1, uint16_t rcChan2,uint16_t rcChan3 ,uint16_t rcChan4, uint16_t rcChan5,uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8)
{
    int rcmapRollChan = RCCalibrationController::getInstance()->getRCRollChannel();


    if(rcmapRollChan == 1){
        m_rcRollChannelsPWMValue = rcChan1;
    }
    else if(rcmapRollChan == 2){
        m_rcRollChannelsPWMValue = rcChan2;
    }
    if(rcmapRollChan == 3){
        m_rcRollChannelsPWMValue = rcChan3;
    }
    if(rcmapRollChan == 4){
        m_rcRollChannelsPWMValue = rcChan4;
    }
    if(rcmapRollChan == 5){
        m_rcRollChannelsPWMValue = rcChan5;
    }
    if(rcmapRollChan == 6){
        m_rcRollChannelsPWMValue = rcChan6;
    }
    if(rcmapRollChan == 7){
        m_rcRollChannelsPWMValue = rcChan7;
    }
    if(rcmapRollChan == 8){
        m_rcRollChannelsPWMValue = rcChan8;
    }
}

void  UIUpdater:: setRCPitchPWMDataToUpdater(uint16_t rcChan1, uint16_t rcChan2,uint16_t rcChan3 ,uint16_t rcChan4, uint16_t rcChan5,uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8)
{
    int rcmapPitchChan = RCCalibrationController::getInstance()->getRCPitchChannel();

    if(rcmapPitchChan == 1){
        m_rcPitchChannelsPWMValue = rcChan1;
    }
    else if(rcmapPitchChan == 2){
        m_rcPitchChannelsPWMValue = rcChan2;
    }
    if(rcmapPitchChan == 3){
        m_rcPitchChannelsPWMValue = rcChan3;
    }
    if(rcmapPitchChan == 4){
        m_rcPitchChannelsPWMValue = rcChan4;
    }
    if(rcmapPitchChan == 5){
        m_rcPitchChannelsPWMValue = rcChan5;
    }
    if(rcmapPitchChan == 6){
        m_rcPitchChannelsPWMValue = rcChan6;
    }
    if(rcmapPitchChan == 7){
        m_rcPitchChannelsPWMValue = rcChan7;
    }
    if(rcmapPitchChan == 8){
        m_rcPitchChannelsPWMValue = rcChan8;
    }
}

void  UIUpdater:: setRCYawPWMDataToUpdater(uint16_t rcChan1, uint16_t rcChan2,uint16_t rcChan3 ,uint16_t rcChan4, uint16_t rcChan5,uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8)
{
    int rcmapYawChan = RCCalibrationController::getInstance()->getRCYawChannel();

    if(rcmapYawChan == 1){
        m_rcYawChannelsPWMValue = rcChan1;
    }
    else if(rcmapYawChan == 2){
        m_rcYawChannelsPWMValue = rcChan2;
    }
    if(rcmapYawChan == 3){
        m_rcYawChannelsPWMValue = rcChan3;
    }
    if(rcmapYawChan == 4){
        m_rcYawChannelsPWMValue = rcChan4;
    }
    if(rcmapYawChan == 5){
        m_rcYawChannelsPWMValue = rcChan5;
    }
    if(rcmapYawChan == 6){
        m_rcYawChannelsPWMValue = rcChan6;
    }
    if(rcmapYawChan == 7){
        m_rcYawChannelsPWMValue = rcChan7;
    }
    if(rcmapYawChan == 8){
        m_rcYawChannelsPWMValue = rcChan8;
    }
}

void UIUpdater:: setRCChannelCounts(uint8_t chanCount){
    m_rcChannelCount = (int)chanCount;
}

int UIUpdater:: getRCChannelCounts(){
    return m_rcChannelCount;
}
int UIUpdater::getRCThrottlePWMValue(){
    return m_rcThrottleChannelsPWM;
}
int UIUpdater::getRCRollPWMValue(){
    return  m_rcRollChannelsPWMValue;
}
int UIUpdater:: getRCPitchPWMValue(){
    return  m_rcPitchChannelsPWMValue;
}
int UIUpdater:: getRCYawPWMValue(){
    return  m_rcYawChannelsPWMValue;

}

int UIUpdater:: getRCPWMChannelValue(int channelNumber){
    Q_UNUSED(channelNumber);
    return m_rcThrottleChannelsPWM;
}


void UIUpdater:: sendMagCalibrationProgress(uint8_t magId, uint8_t magStatus, uint8_t magCalPercentage)
{
    m_magId = magId;
    m_magStatus = magStatus;
    m_magCalPercentage = magCalPercentage;
}

int UIUpdater:: getMagCalPercentage(){
    return (int)m_magCalPercentage;
}


int UIUpdater:: getSequenceNumberOfMissionWaypoint(){
    return m_sequenceNumber;
}

void UIUpdater:: setSequenceNumberOfMissionWaypoint(int sequencenumber){
    m_sequenceNumber = sequencenumber;
}
//For setting all vibrations values
void UIUpdater::setVibrationDataToUpdater(float vibration_x, float vibration_y, float vibration_z, uint32_t clipping_0, uint32_t clipping_1, uint32_t clipping_2)
{
    m_vibe_x = vibration_x;
    m_vibe_y = vibration_y;
    m_vibe_z = vibration_z;
    m_clip_0 = clipping_0;
    m_clip_1 = clipping_1;
    m_clip_2 = clipping_2;
    emit vibeXYZChanged();
}
