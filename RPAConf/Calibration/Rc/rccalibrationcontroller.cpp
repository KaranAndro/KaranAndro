#include "rccalibrationcontroller.h"
#include "mainwindowglobalcontext.h"

RCCalibrationController::RCCalibrationController(QObject *parent) : QObject(parent)
{

}


RCCalibrationController* RCCalibrationController::m_instance;

RCCalibrationController* RCCalibrationController::getInstance()
{
    if (RCCalibrationController::m_instance == nullptr)
    {
        RCCalibrationController::m_instance = new RCCalibrationController(nullptr);
    }

    return RCCalibrationController::m_instance;
}


void RCCalibrationController :: getRCRollPitchYawUpdatedChannels(){

    valueFromDB valueDb;

    valueDb = m_readDatabase.readFromDatabaseSt("RCMAP_ROLL");
    m_rcRollChan = (int)valueDb.m_value;

    valueDb = m_readDatabase.readFromDatabaseSt("RCMAP_PITCH");
    m_rcPitchChan = (int)valueDb.m_value;

    valueDb = m_readDatabase.readFromDatabaseSt("RCMAP_THROTTLE");
    m_rcThrottleChan = (int)valueDb.m_value;

    valueDb = m_readDatabase.readFromDatabaseSt("RCMAP_YAW");
    m_rcYawChan = (int)valueDb.m_value;
}


int  RCCalibrationController :: getRCRollChannel(){
    return m_rcRollChan;
}

int  RCCalibrationController :: getRCPitchChannel(){
    return m_rcPitchChan;
}

int  RCCalibrationController :: getRCYawChannel(){
    return m_rcYawChan;
}

int  RCCalibrationController :: getRCThrottleChannels(){
    return m_rcThrottleChan;
}


/*************************************************************************************************************
* @brief               Function sets RC Attitude(roll, pitch, yaw, trottle) channels.
* @date                21/09/2021
* @author              Sujata Sirsat
* @param               int throttle, int roll, int pitch, int yaw
* @return              none
**************************************************************************************************************/
void  RCCalibrationController :: setRCAttitudeChannels(int throttle, int roll, int pitch, int yaw){

    m_rcThrottleChan = throttle +1;
    m_rcRollChan = roll +1;
    m_rcPitchChan = pitch +1;
    m_rcYawChan = yaw +1;

    MavlinkAdapter::getInstance()->sendMavlinkMessage( "RCMAP_THROTTLE", m_rcThrottleChan);
    m_readDatabase.updateValueInDatabase("RCMAP_THROTTLE", m_rcThrottleChan);

    MavlinkAdapter::getInstance()->sendMavlinkMessage( "RCMAP_ROLL", m_rcRollChan);
    m_readDatabase.updateValueInDatabase("RCMAP_ROLL", m_rcRollChan);

    MavlinkAdapter::getInstance()->sendMavlinkMessage( "RCMAP_PITCH", m_rcPitchChan);
    m_readDatabase.updateValueInDatabase("RCMAP_PITCH", m_rcPitchChan);

    MavlinkAdapter::getInstance()->sendMavlinkMessage( "RCMAP_YAW", m_rcYawChan);
    m_readDatabase.updateValueInDatabase("RCMAP_YAW", m_rcYawChan);
}


/*************************************************************************************************************
* @brief               Function sets the RC channel PWM value.
* @date                21/09/2021
* @author              Sujata Sirsat
* @param               uint16_t rcChan1, uint16_t rcChan2, uint16_t rcChan3, uint16_t rcChan4,
*                      uint16_t rcChan5, uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8
* @return              none
**************************************************************************************************************/
void  RCCalibrationController :: setAllChannelsPWMValue(uint16_t  rcChannels[18])
{

    for(int i=0; i<18; i++){
        m_currentRC_Chan[i] = rcChannels[i];
    }

    m_rcChan1PWMValue = (int)rcChannels[0];
    m_rcChan2PWMValue = (int)rcChannels[1];
    m_rcChan3PWMValue = (int)rcChannels[2];
    m_rcChan4PWMValue = (int)rcChannels[3];
    m_rcChan5PWMValue = (int)rcChannels[4];
    m_rcChan6PWMValue = (int)rcChannels[5];
    m_rcChan7PWMValue = (int)rcChannels[6];
    m_rcChan8PWMValue = (int)rcChannels[7];
    m_rcChan9PWMValue = (int)rcChannels[8];
    m_rcChan10PWMValue = (int)rcChannels[9];
    m_rcChan11PWMValue = (int)rcChannels[10];
    m_rcChan12PWMValue = (int)rcChannels[11];
    m_rcChan13PWMValue = (int)rcChannels[12];
    m_rcChan14PWMValue = (int)rcChannels[13];
    m_rcChan15PWMValue = (int)rcChannels[14];
    m_rcChan16PWMValue = (int)rcChannels[15];
}


int RCCalibrationController :: getRCChannelValueAtIndex(int index){
    return (int)m_currentRC_Chan[index];
}

void RCCalibrationController :: setInternalRCCalibratedPWMValues(){

}


void RCCalibrationController :: saveRCCalCurrentValues(){
    for(int i = 0; i<18; i++){
        m_rcChanCalibratedMinValues[i] = m_rcChannelsRawPWM[i];
        m_rcChanCalibratedMaxValues[i] = m_rcChannelsRawPWM[i];
    }
}

void RCCalibrationController :: rcChannelsPWMChanged(){

    if(m_rcCalFlag == 0){
        m_rcCalFlag = 1;
        for(int i = 0; i<18; i++){
            m_rcChannelsSavePWM[i] =  m_rcChannelsRawPWM[i];
        }
    }

    for(int i=0; i<m_maxChanCount; i++)
    {
        if(m_rcChanCalibratedMinValues[i] > m_rcChannelsRawPWM[i]){
            m_rcChanCalibratedMinValues[i] = m_rcChannelsRawPWM[i];
        }

        if(m_rcChanCalibratedMaxValues[i] < m_rcChannelsRawPWM[i]){
            m_rcChanCalibratedMaxValues[i] = m_rcChannelsRawPWM[i];
        }
    }
}


void  RCCalibrationController:: setRCPWMChanDataToUpdater(uint16_t  rcChannels[18])
{
    for(int i = 0; i<18; i++){
        m_rcChannelsRawPWM[i] = rcChannels[i];
    }
}

uint16_t * RCCalibrationController:: getRCPWMChanDataToUpdater( ){
    return m_rcChannelsRawPWM;
}

void RCCalibrationController :: validateRCCalibratedPWMValues(){

    int currentChanCount = UIUpdater::getInstance()->getRCChannelCounts();

    for(int chan=0; chan<m_maxChanCount; chan++){
        if(chan < currentChanCount){

            if(m_rcChanCalibratedMinValues[chan] == 875)
            {
                m_rcChanCalibratedMinValues[chan] = 0;
            }
            if( m_rcChanCalibratedMaxValues[chan] == 875)
            {
                m_rcChanCalibratedMaxValues[chan] = 0;
            }
            //qDebug()<<"validateRCCalibratedPWMValues"<<chan<<currentChanCount<<"Min "<<m_rcChanCalibratedMinValues[chan]<<"Max :"<<m_rcChanCalibratedMaxValues[chan];

        }
    }
}

void RCCalibrationController :: setRCCalibratedPWMTrimValues(){
    for(int i=0; i<18; i++){
        m_rcChanCalibratedTrimValues[i]  = m_rcChannelsRawPWM[i];
    }
}

void RCCalibrationController :: writeJoysticCalibratedPWMValues(){

    for(int i=0; i<m_maxChanCount-1; i++)
    {
        m_rcChanCalibratedMinValues[i] = 1100;
        m_rcChanCalibratedMaxValues[i] = 1900;
        m_rcChanCalibratedTrimValues[i] = 1500;

    }
    writeRCCalibratedPWMValues();
}

void RCCalibrationController :: writeRCCalibratedPWMValues(){


    QString calMinPwm("RC%1_MIN");
    QString calMaxPwm("RC%1_MAX");
    QString calTrim("RC%1_TRIM");
    //qDebug()<<"m_maxChanCount "<<m_maxChanCount;

    validateRCCalibratedPWMValues();


    for(int i=0; i<m_maxChanCount-1; i++){
        int oneBasedChannel = i+1;
        if(m_rcChanCalibratedMinValues[i]==0)
            m_rcChanCalibratedMinValues[i] = 1100;
        if(m_rcChanCalibratedMaxValues[i]==0)
            m_rcChanCalibratedMaxValues[i] = 1900;
        if((m_rcChanCalibratedTrimValues[i]==0) || (m_rcChanCalibratedTrimValues[i] < m_rcChanCalibratedMinValues[i]))
            m_rcChanCalibratedTrimValues[i] = 1500;

        MavlinkAdapter::getInstance()->sendMavlinkMessage( calMinPwm.arg(oneBasedChannel), m_rcChanCalibratedMinValues[i]);
        m_readDatabase.updateValueInDatabase(calMinPwm.arg(oneBasedChannel), m_rcChanCalibratedMinValues[i]);

        MavlinkAdapter::getInstance()->sendMavlinkMessage( calMaxPwm.arg(oneBasedChannel), m_rcChanCalibratedMaxValues[i]);
        m_readDatabase.updateValueInDatabase( calMaxPwm.arg(oneBasedChannel),  m_rcChanCalibratedMaxValues[i]);

        MavlinkAdapter::getInstance()->sendMavlinkMessage( calTrim.arg(oneBasedChannel), m_rcChanCalibratedTrimValues[i]);
        m_readDatabase.updateValueInDatabase(calTrim.arg(oneBasedChannel), m_rcChanCalibratedTrimValues[i]);

    }
}

int  RCCalibrationController :: getChannel1PwmValue(){
    return m_rcChan1PWMValue;
}

int  RCCalibrationController :: getChannel2PwmValue(){
    return m_rcChan2PWMValue;
}

int  RCCalibrationController :: getChannel3PwmValue(){
    return m_rcChan3PWMValue;
}

int  RCCalibrationController :: getChannel4PwmValue(){
    return m_rcChan4PWMValue;
}

int  RCCalibrationController :: getChannel5PwmValue(){
    return m_rcChan5PWMValue;
}

int  RCCalibrationController :: getChannel6PwmValue(){
    return m_rcChan6PWMValue;
}

int  RCCalibrationController :: getChannel7PwmValue(){
    return m_rcChan7PWMValue;
}

int  RCCalibrationController :: getChannel8PwmValue(){
    return m_rcChan8PWMValue;
}

void RCCalibrationController :: clearRcSetupNeeded(){
    m_rcMinVal.clear();
    m_rcMaxVal.clear();
}

/// @brief This function is used to get the status of RC(Radio controller) that it is calibrated or not.
///        if the values of all RC channels are not in between suggested range then the RC is not calibrated else RC is calibrated.
/// @return if all the values are in between range then return false else return true.
bool RCCalibrationController :: rcSetupNeeded()
{
    bool isRcMinVal, isRcMaxVal;
    QString calMinPwm("RC%1_MIN");
    QString calMaxPwm("RC%1_MAX");
    QString calTrim("RC%1_TRIM");
    m_rcMinVal.clear();
    m_rcMaxVal.clear();

    for(int i=0; i<UIUpdater::getInstance()->getRCChannelCounts(); i++){
        int oneBasedChannel = i+1;
        m_readDatabase.readFromDatabase(calMinPwm.arg(oneBasedChannel));
        int minVal = m_readDatabase.getParamValue();
        if((minVal >= 800) && (minVal <= 1300))
        {
            isRcMinVal = true;
        }
        else
        {
            isRcMinVal = false;
        }
        m_rcMinVal.push_back(isRcMinVal);
        m_readDatabase.readFromDatabase(calMaxPwm.arg(oneBasedChannel));
        int maxVal = m_readDatabase.getParamValue();
        if((maxVal >= 1700) && (maxVal <= 2200))
        {
            isRcMaxVal = true;
        }
        else
        {
            isRcMaxVal = false;
        }
        m_rcMinVal.push_back(isRcMaxVal);
        m_readDatabase.readFromDatabase(calTrim.arg(oneBasedChannel));
    }

    bool isAllMinValTrue=true;
    for(int cnt1=0; cnt1<m_rcMinVal.size() ; ++cnt1)
    {
        if(m_rcMinVal.at(cnt1) == false)
        {
            isAllMinValTrue=false;
            break;
        }
    }

    bool isAllMaxValTrue=true;
    for(int cnt2=0; cnt2<m_rcMaxVal.size() ; ++cnt2)
    {
        if(m_rcMaxVal.at(cnt2) == false)
        {
            isAllMaxValTrue = false;
            break;
        }
    }

    if((isAllMinValTrue == false && isAllMaxValTrue == false) || (UIUpdater::getInstance()->getRCChannelCounts() == 0)){
        return true;
    }
    return false;
}





// override RC channels
/*************************************************************************************************************
* @brief               Function overrides the RC channel value.
* @date                21/09/2021
* @author              Sujata Sirsat
* @param               uint16_t
* @return              none
**************************************************************************************************************/
void RCCalibrationController:: setRCPWMChannelValueFromSlider( uint16_t channels[18]){
    mavlink_message_t msg;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];

    mavlink_rc_channels_t m_rcUpdatedChannels;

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

    mavlink_msg_rc_channels_override_pack(MySerialPort::getInstance()->m_MSID,
                                          MySerialPort::getInstance()->getComponentID(),
                                          &msg,
                                          1,
                                          1,
                                          channels[0],
            channels[1],
            channels[2],
            channels[3],
            channels[4],
            channels[5],
            channels[6],
            channels[7],
            channels[8],
            channels[9],
            channels[10],
            channels[11],
            channels[12],
            channels[13],
            channels[14],
            channels[15],
            channels[16],
            channels[17]);

    len = mavlink_msg_to_send_buffer(buf, &msg);

    MySerialPort::getInstance()->write((char *)buf, len);
}

QString  RCCalibrationController ::getRCNullChannelVal(){
    return "NA";
}

int  RCCalibrationController :: getRCCalibratedMinValues (int i){
    if(i <= UIUpdater::getInstance()->getRCChannelCounts()){
        return m_rcChanCalibratedMinValues[i];
    }
    else{
        getRCNullChannelVal();
    }
    return 0;
}

int  RCCalibrationController :: getRCCalibratedMaxValues(int i){
    if(i <= UIUpdater::getInstance()->getRCChannelCounts()){
        return m_rcChanCalibratedMaxValues[i];
    }
    else{
        getRCNullChannelVal();
    }
    return 0;
}
void RCCalibrationController::setRCSafetyEnable(int rcSafetyEnable)
{
    m_rcSafetyEnable = rcSafetyEnable;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("PILOT_THR_BHV", m_rcSafetyEnable);
    m_readDatabase.updateValueInDatabase("PILOT_THR_BHV", m_rcSafetyEnable);
}
