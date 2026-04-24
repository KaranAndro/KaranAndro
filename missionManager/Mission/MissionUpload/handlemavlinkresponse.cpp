#include "handlemavlinkresponse.h"
#include "FlightLogs/NotificationModule/flightnotifications.h"
#include "ProjectModule/PlanModule/projectstructure.h"
#include "AudioModule/audiomodule.h"
#include "mainwindowglobalcontext.h"

HandleMavlinkResponse::HandleMavlinkResponse(QObject *parent) : QObject(parent),m_serialPort(MySerialPort::getInstance())
{
    connect(m_serialPort, &MySerialPort::mavlinkStatusText,
            this, &HandleMavlinkResponse::handleStatusTextMessageNew);
    connect(m_serialPort, &MySerialPort::mavlinkCommandResult,
            this, &HandleMavlinkResponse::handleMissionCommands);
}
HandleMavlinkResponse* HandleMavlinkResponse::m_instance;
HandleMavlinkResponse* HandleMavlinkResponse::getInstance()
{
    if (HandleMavlinkResponse::m_instance == nullptr)
    {
        HandleMavlinkResponse::m_instance = new HandleMavlinkResponse(nullptr);
    }
    return HandleMavlinkResponse::m_instance;
}
void HandleMavlinkResponse::handleStatusTextMessageNew(int severity, QString text)
{
    Q_UNUSED(severity);
    originalMessageText += text;
    m_ErrorMessage = text;
    errorMessages();

    emit preArmError(m_ErrorMessage);
    if(text == ("Arming motors") || text == "Disarming motors"){

    }
    else if(text == "finished motor test"){
        qDebug("motor test False");
       setMotorTestFlag(false);
    }
    else if(text.contains("Arm") || text.contains("arm") || text.contains("Mode change to") || text.contains("Breached")){
        AudioModule::getInstance()->speak(m_ErrorMessage, true);
        originalMessageText = "";
    }

    if(text.contains("Failsafe") || text.contains("failsafe")){
        AudioModule::getInstance()->speak(m_ErrorMessage, true);
    }

    if(text.contains("DigiCamCtrl")){
        emit camTriggeredSignal();
        originalMessageText = "";
    }
    else if( m_ErrorMessage.contains("WP")){
        emit optimizeSpraying();
        originalMessageText = "";
    }
    else if( m_ErrorMessage.contains( "SetCamTrigDst" )){
        originalMessageText = "";
    }
    else if((originalMessageText.indexOf("Firmware checksum verification failed")) != -1)
    {
        //qDebug()<<"originalMessageText.indexOf(Firmware checksum verification failed..."<<originalMessageText.indexOf("Firmware checksum verification failed");
        originalMessageText = "";
    }
    else if((originalMessageText.indexOf("checksum failed")) != -1)
    {
        checksumMessage = originalMessageText = text;
        originalMessageText = "";
        addNextMeassage = true;
    }
    else if(originalMessageText.indexOf("Firmware signature:") != -1)
    {
        emit firmwareUpgradeMsg(originalMessageText);
        originalMessageText = "";
    }
    else if (text == QStringLiteral("Flight plan received"))
    {
        emit flightPlanRecived();
        originalMessageText = "";
    }
    else
    {
        if(addNextMeassage == true)
        {
            addNextMeassage = false;
            if(checksumMessage.contains("checksum failed"))
            {
                checksumMessage += text;
                emit firmwareChecksum(checksumMessage);
                originalMessageText = "";
                checksumMessage = "";
            }
        }
    }

}

void HandleMavlinkResponse::clearErrorMessage()
{
    errorMessageList.clear();
    errorMessageListChanged();
}

void HandleMavlinkResponse::errorMessages()
{

    if(MySerialPort::getInstance()->isSerialPortOpen()){
        QString timestamp = QDateTime::currentDateTime().toString( "hh:mm:ss:zzz");
        if(m_ErrorMessage != lastMsg)
        {
            FlightNotifications :: getInstance()->addFlightLogs(MySerialPort::getInstance()->getDroneIdProperty(),"","Warnings", ProjectStructure::getInstance()->getFlightId(), m_ErrorMessage);
            errorMessageList.prepend(m_ErrorMessage+ "_" +timestamp);
            m_ErrorMessageTimestamp = m_ErrorMessage+ "_" +timestamp;
            errorMessageListChanged();
        }
    }
    lastMsg = m_ErrorMessage;
}

QString HandleMavlinkResponse::getErrorMessage()
{
    return  m_ErrorMessage;
}
void HandleMavlinkResponse::handleMissionCommands(int command,int result)
{
    m_command = command;
    m_result = result;
    if(command == 400)
    {
        m_armingCommand = command;
        m_armingResult = result;
        emit armingPropertyChanged();
    }
    if(command == 22)
    {
        m_takeOffCommand = command;
        m_takeOffResult = result;
        emit takeOffPropertyChanged();
    }
    if(command == 21)
    {
        m_landCommand = command;
        m_landResult = result;
        emit landPropertyChanged();
    }
    if(command == 193)
    {
        m_pauseResumeResult = result;
    }
    if(command  == 20){
        m_rtlResult = result;
        getRTLCommandResult();
    }
}

int HandleMavlinkResponse::getRTLCommandResult(){
    return m_rtlResult;
}

QString HandleMavlinkResponse::getTakeOffResult()
{
    if(m_takeOffResult == 0)
    {
        return  "TakeOff command Sucess";
    }
    return "Take off command failed";
}
QString HandleMavlinkResponse::getLandResult()
{
    if(m_landResult == 0)
    {
        return  "Landing succesful";
    }
    return "land Failed";
}
QString HandleMavlinkResponse::getArmingResult() {
    if(m_armingResult == 0)
    {
        return "Arm/Disarm succesful";
    }
    return "Arm/Disarm failed";
}
int HandleMavlinkResponse::getCommand()
{
    return m_command;
}

void HandleMavlinkResponse::setMotorTestFlag(bool motorFlag){
   m_motorTestFlag = motorFlag;
   qDebug()<<"Setm_motorTestFlag"<<m_motorTestFlag;
}
bool HandleMavlinkResponse::getMotorTestFlag(){
     qDebug()<<"Getm_motorTestFlag"<<m_motorTestFlag;
    return m_motorTestFlag;
}
