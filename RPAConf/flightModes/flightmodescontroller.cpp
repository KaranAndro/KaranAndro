#include "flightmodescontroller.h"
#include "mainwindowglobalcontext.h"

FlightModesController::FlightModesController(QObject *parent) : QObject(parent)
{

}

FlightModesController* FlightModesController::m_instance;

FlightModesController* FlightModesController::getInstance()
{
    if (FlightModesController::m_instance == nullptr)
    {
        FlightModesController::m_instance = new FlightModesController(nullptr);
    }

    return FlightModesController::m_instance;
}


void FlightModesController :: getAllUpdatedFlightModesFromDatabase(){

    valueFromDB valueDb;

    valueDb = m_readParameter.readFromDatabaseSt("FLTMODE1");
    m_flightMode1 = (int)valueDb.m_value;

    valueDb = m_readParameter.readFromDatabaseSt("FLTMODE2");
    m_flightMode2 = (int)valueDb.m_value;

    valueDb = m_readParameter.readFromDatabaseSt("FLTMODE3");
    m_flightMode3 = (int)valueDb.m_value;

    valueDb = m_readParameter.readFromDatabaseSt("FLTMODE4");
    m_flightMode4 = (int)valueDb.m_value;

    valueDb = m_readParameter.readFromDatabaseSt("FLTMODE5");
    m_flightMode5 = (int)valueDb.m_value;

    valueDb = m_readParameter.readFromDatabaseSt("FLTMODE6");
    m_flightMode6 = (int)valueDb.m_value;

    valueDb = m_readParameter.readFromDatabaseSt("FLTMODE_CH");
    m_flightModeChannel = (int)valueDb.m_value;

    valueDb = m_readParameter.readFromDatabaseSt("SIMPLE");
    m_simpleMode = (int)valueDb.m_value;
}


int FlightModesController :: getFlightMode1() const{
    if(m_flightMode1< 9){
        return m_flightMode1;
    }
    else if(m_flightMode1 == 9){
        return m_flightMode1 - 1;
    }
    else if(m_flightMode1 == 11){
        return 9;
    }
    else if(m_flightMode1 > 11){
        return m_flightMode1 - 3;
    }
    return m_flightMode1;
}

void FlightModesController :: setFlightMode1(const int &indexValue){
    int value = 0;
    value = indexValue;

    if(indexValue == 8){
        value = indexValue + 1;
    }
    else if(indexValue == 9){
        value = 11;
    }
    else if(indexValue > 9){
        value = indexValue + 3;
    }
    m_flightMode1 = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLTMODE1",m_flightMode1);
    m_readParameter.updateValueInDatabase("FLTMODE1", m_flightMode1);
}

int FlightModesController :: getFlightMode2() const{
   if(m_flightMode2 < 9){
        return m_flightMode2;
    }
    else if(m_flightMode2 == 9){
        return m_flightMode2 - 1;
    }
    else if(m_flightMode2 == 11){
        return 9;
    }
    else if(m_flightMode2 > 11){
        return m_flightMode2 - 3;
    }
   return m_flightMode2;
}

void FlightModesController :: setFlightMode2(const int &indexValue){
    int value = 0;
    value = indexValue;

    if(indexValue == 8){
        value = indexValue + 1;
    }
    else if(indexValue == 9){
        value = 11;
    }
    else if(indexValue > 9){
        value = indexValue + 3;
    }
    m_flightMode2 = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLTMODE2",m_flightMode2);
    m_readParameter.updateValueInDatabase("FLTMODE2", m_flightMode2);
}

int FlightModesController :: getFlightMode3() const{
    if(m_flightMode3 < 9){
        return m_flightMode3;
    }
    else if(m_flightMode3 == 9){
        return m_flightMode3 - 1;
    }
    else if(m_flightMode3 == 11){
        return 9;
    }
    else if(m_flightMode3 > 11){
        return m_flightMode3 - 3;
    }
    return m_flightMode3;
}

void FlightModesController :: setFlightMode3(const int &indexValue){
    int value = 0;
    value = indexValue;

    if(indexValue == 8){
        value = indexValue + 1;
    }
    else if(indexValue == 9){
        value = 11;
    }
    else if(indexValue > 9){
        value = indexValue + 3;
    }
    m_flightMode3 = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLTMODE3",m_flightMode3);
    m_readParameter.updateValueInDatabase("FLTMODE3", m_flightMode3);
}

int FlightModesController :: getFlightMode4() const{
    if(m_flightMode4 < 9){
        return m_flightMode4;
    }
    else if(m_flightMode4 == 9){
        return m_flightMode4 - 1;
    }
    else if(m_flightMode4 == 11){
        return 9;
    }
    else if(m_flightMode4 > 11){
        return m_flightMode4 - 3;
    }
     return m_flightMode4;
}

void FlightModesController :: setFlightMode4(const int &indexValue){
    int value = 0;
    value = indexValue;

    if(indexValue == 8){
        value = indexValue + 1;
    }
    else if(indexValue == 9){
        value = 11;
    }
    else if(indexValue > 9){
        value = indexValue + 3;
    }

    m_flightMode4 = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLTMODE4",m_flightMode4);
    m_readParameter.updateValueInDatabase("FLTMODE4", m_flightMode4);
}

int FlightModesController :: getFlightMode5() const{
    if(m_flightMode5 < 9){
        return m_flightMode5;
    }
    if(m_flightMode5 == 9){
        return m_flightMode5 - 1;
    }
    else if(m_flightMode5 == 11){
        return 9;
    }
    else if(m_flightMode5 > 11){
        return m_flightMode5 - 3;
    }
     return m_flightMode5;
}

void FlightModesController :: setFlightMode5(const int &indexValue){

    int value = 0;
    value = indexValue;

    if(indexValue == 8){
        value = indexValue + 1;
    }
    else if(indexValue == 9){
        value = 11;
    }
    else if(indexValue > 9){
        value = indexValue + 3;
    }

    m_flightMode5 = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLTMODE5",m_flightMode5);
    m_readParameter.updateValueInDatabase("FLTMODE5", m_flightMode5);
}

int FlightModesController :: getFlightMode6() const{
    if(m_flightMode6 < 9){
        return m_flightMode6;
    }
    else if(m_flightMode6 == 9){
        return m_flightMode6 - 1;
    }
    else if(m_flightMode6 == 11){
        return 9;
    }
    else if(m_flightMode6 > 11){
        return m_flightMode6 - 3;
    }
    return m_flightMode6;
}

void FlightModesController :: setFlightMode6(const int &indexValue){
    int value;
    value = indexValue;

    if(indexValue == 8){
        value = indexValue + 1;
    }
    else if(indexValue == 9){
        value = 11;
    }
    else if(indexValue > 9){
        value = indexValue + 3;
    }

    m_flightMode6 = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLTMODE6",m_flightMode6);
    m_readParameter.updateValueInDatabase("FLTMODE6", m_flightMode6);

}

int FlightModesController :: getFlightModeChannel() const{
    return m_flightModeChannel;
}

void FlightModesController :: setFlightModeChannel(const int &value){
    m_flightModeChannel = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("FLTMODE_CH",m_flightModeChannel);
    m_readParameter.updateValueInDatabase("FLTMODE_CH", m_flightModeChannel);

}


int FlightModesController :: getSimpleMode() const{
    if(m_simpleMode == 0){
      return 0;
    }
   else if(m_simpleMode == 63){
      return 1;
    }
  return -1;
}


void FlightModesController :: setSimpleMode(const int &value){
    m_simpleMode = value;
    MavlinkAdapter::getInstance()->sendMavlinkMessage("SIMPLE",m_simpleMode);
    m_readParameter.updateValueInDatabase("SIMPLE", m_simpleMode);

}

int FlightModesController :: getRcChannelPwmValue(){

    int rcChannelPWMValue = m_rcChannelsPWMValue;
    if( rcChannelPWMValue <= 1230){
        return 1;
    }
    else if( rcChannelPWMValue > 1230 && rcChannelPWMValue <= 1360){
        return 2;
    }
    else if( rcChannelPWMValue > 1360 && rcChannelPWMValue <= 1490){
        return 3;
    }
    else if( rcChannelPWMValue > 1490 && rcChannelPWMValue <= 1620){
        return 4;
    }
    else if( rcChannelPWMValue > 1620 && rcChannelPWMValue <= 1749){
        return 5;
    }
    else if(rcChannelPWMValue > 1749){
        return 6;
    }
    return -1;
}


void  FlightModesController:: setRcChannelPWMValue(uint16_t rcChan1, uint16_t rcChan2,uint16_t rcChan3 ,uint16_t rcChan4, uint16_t rcChan5,uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8)
{
    m_readParameter.readFromDatabase("FLTMODE_CH");
    int  flightModeChannel = m_readParameter.getParamValue();

    if(flightModeChannel == 1){
        m_rcChannelsPWMValue = rcChan1;
    }
    else if(flightModeChannel == 2){
        m_rcChannelsPWMValue = rcChan2;
    }
    if(flightModeChannel == 3){
        m_rcChannelsPWMValue = rcChan3;
    }
    if(flightModeChannel == 4){
        m_rcChannelsPWMValue = rcChan4;
    }
    if(flightModeChannel == 5){
        m_rcChannelsPWMValue = rcChan5;
    }
    if(flightModeChannel == 6){
        m_rcChannelsPWMValue = rcChan6;
    }
    if(flightModeChannel == 7){
        m_rcChannelsPWMValue = rcChan7;
    }
    if(flightModeChannel == 8){
        m_rcChannelsPWMValue = rcChan8;
    }
}

QStringList FlightModesController::getFlightModes()
{
    QStringList list;
    list << "Stabilize"
         << "Acro"
         << "AltHold"
         << "Auto"
         << "Guided"
         << "Loiter"
         << "RTL"
         << "Circle"
         << "Land"
         << "Drift"
         << "Sport"
         << "Flip"
         << "AutoTune"
         << "PosHold"
         << "Brake"
         << "Throw"
         << "Avoid_ADSB"
         << "Guided_NoGPS"
         << "Smart_RTL"
         << "FlowHold"
         << "Follow"
         << "Zigzag";

    return list;
}

void FlightModesController ::setFlightMode(const QString &value){
    int baseModeValue = UIUpdater::getInstance()->getBaseModeValue();

    int customeModeValue = UIUpdater::getInstance()->getCustomeModeList().indexOf(value);
    if(UIUpdater::getInstance()->getCustomeModeList().at(customeModeValue).length() == value.length())
    {
        uint16_t messageLength;
        uint8_t mavlinkBuffer[MAVLINK_MAX_PACKET_LEN];
        mavlink_message_t msg;

        mavlink_set_mode_t setModeMsg = { .custom_mode = (uint8_t)customeModeValue, .target_system = 1, .base_mode = (uint8_t)baseModeValue };
        mavlink_msg_set_mode_encode_chan(MySerialPort::getInstance()->m_MSID,
                                         MySerialPort::getInstance()->getComponentID(),
                                         MySerialPort::getInstance()->getMavLinkChannel(),
                                         &msg,
                                         &setModeMsg);
        messageLength = mavlink_msg_to_send_buffer(mavlinkBuffer, &msg);
        MySerialPort::getInstance()->write((char *)mavlinkBuffer, messageLength);
    }
    else
        qDebug()<<"Flight Mode Changed failed-----------------";

}

void FlightModesController :: setVtolInFwdFlight(bool vtolInFwdFlight){
    mavlink_message_t msg;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];

    mavlink_msg_command_long_pack_chan(MySerialPort::getInstance()->m_MSID,
                                       MySerialPort::getInstance()->getComponentID(),
                                       MySerialPort::getInstance()->getMavLinkChannel(),
                                       &msg,
                                       255,
                                       2,   // target component
                                       MAV_CMD_DO_VTOL_TRANSITION,    // command id
                                       true,                                                    // show errors
                                       vtolInFwdFlight ? MAV_VTOL_STATE_FW : MAV_VTOL_STATE_MC, // transition state
                                       0,
                                       0,
                                       0,
                                       0,
                                       0,
                                       0);

    len = mavlink_msg_to_send_buffer(buf, &msg);
    MySerialPort::getInstance()->write((char *)buf, len);
}
