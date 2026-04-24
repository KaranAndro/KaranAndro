/*************************************************************************************************************
* cameragimbalsettings.cpp
* @date                21/09/2021
* @author              Sujata Sirsat
* @email               sujata.sirsat@pdrl.in
* @description         Control gimbal roll, pitch, yaw from AeroGCS.
*
*
*
* @copyrights PDRL 2021
**************************************************************************************************************/



#include "cameragimbalsettings.h"
#include "mainwindowglobalcontext.h"

CameraGimbalSettings* CameraGimbalSettings::m_instance;

CameraGimbalSettings* CameraGimbalSettings::getInstance()
{
    if (CameraGimbalSettings::m_instance == nullptr)
    {
        CameraGimbalSettings::m_instance = new CameraGimbalSettings(nullptr);
    }

    return CameraGimbalSettings::m_instance;
}

CameraGimbalSettings::CameraGimbalSettings(QObject *parent) : QObject(parent)
{

}



/*************************************************************************************************************
* @brief               Function sets the gimbal channel value from UI.
* @date                21/09/2021
* @author              Sujata Sirsat
* @param               int rollValue, int pitchValue, int yawValue
* @return              none
**************************************************************************************************************/
void CameraGimbalSettings:: setCameraGimbalRollPitchYawValue(int pitch, int yaw)
{
    if(UIUpdater::getInstance()->getRCChannelCounts()> 0){

        int yawChan = CameraGimbleController::getInstance()->getPanRcChannel()+4;
        yawChan  = yawChan -1;

        int pitchChan = CameraGimbleController::getInstance()->getTiltRcChannel()+4;
        pitchChan = pitchChan -1;

        for(int i=0; i<18; i++){ // get the rc channel PWM values
            m_rcUpdatedChannels[i] = UIUpdater::getInstance()->m_rcChannelsPWM[i];
        }

        // Update the RC PWM value arrey
        m_rcUpdatedChannels[yawChan] = yaw;
        m_rcUpdatedChannels[pitchChan] = pitch;

        RCCalibrationController::getInstance()->setRCPWMChannelValueFromSlider(m_rcUpdatedChannels);
    }
}

/*************************************************************************************************************
* @brief               Function returns the gimbal yaw PWM value.
* @date                21/09/2021
* @author              Sujata Sirsat
* @param               none
* @return              int
**************************************************************************************************************/
int CameraGimbalSettings :: getCameraGimbalYawPWM(){
    if(UIUpdater::getInstance()->getRCChannelCounts() > 0){
        int yawChan = CameraGimbleController::getInstance()->getPanRcChannel()+3;
        return m_rcUpdatedChannels[yawChan];
    }
    return 0;
}


/*************************************************************************************************************
* @brief               Function returns the gimbal pitch PWM value.
* @date                21/09/2021
* @author              Sujata Sirsat
* @param               none
* @return              int
**************************************************************************************************************/
int CameraGimbalSettings::getCameraGimbalPitchPWM(){
    if(UIUpdater::getInstance()->getRCChannelCounts() > 0){
        return m_rcUpdatedChannels[CameraGimbleController::getInstance()->getTiltRcChannel()+3];
    }
    return 0;
}



/*************************************************************************************************************
* @brief               Function returns the gimbal roll PWM value.
* @date                21/09/2021
* @author              Sujata Sirsat
* @param               none
* @return              int
**************************************************************************************************************/
int CameraGimbalSettings::getCameraGimbalRollPWM(){
    if(UIUpdater::getInstance()->getRCChannelCounts() > 0){
        return m_rcUpdatedChannels[CameraGimbleController::getInstance()->getRollRcChannel()+3];
    }
    return 0;
}
