#include "adaptermissionupload.h"

AdapterMissionUpload::AdapterMissionUpload()
{

}

int AdapterMissionUpload::getTargetComponent() const
{
    return m_targetComponent;
}

void AdapterMissionUpload::setTargetComponent(int targetComponent)
{
    m_targetComponent = targetComponent;
}

double AdapterMissionUpload::getParam7() const
{
    return param7;
}

void AdapterMissionUpload::setParam7(double altitude)
{
    param7 = altitude;
}

int AdapterMissionUpload::getSystemID() const
{
    return m_systemID;
}

void AdapterMissionUpload::setSystemID(int systemID)
{
    m_systemID = systemID;
}

int AdapterMissionUpload::getMissionType() const
{
    return missionType;
}

void AdapterMissionUpload::setMissionType(int value)
{
    missionType = value;
}

double AdapterMissionUpload::getParam4() const
{
    return param4;
}

void AdapterMissionUpload::setParam4(double value)
{
    param4 = value;
}

double AdapterMissionUpload::getParam3() const
{
    return param3;
}

void AdapterMissionUpload::setParam3(double value)
{
    param3 = value;
}

double AdapterMissionUpload::getParam2() const
{
    return param2;
}

void AdapterMissionUpload::setParam2(double value)
{
    param2 = value;
}

double AdapterMissionUpload::getParam1() const
{
    return param1;
}

void AdapterMissionUpload::setParam1(double value)
{
    param1 = value;
}

int AdapterMissionUpload::getAutocontinue() const
{
    return m_autocontinue;
}

void AdapterMissionUpload::setAutocontinue(int autocontinue)
{
    m_autocontinue = autocontinue;
}

int AdapterMissionUpload::getCurrent() const
{
    return m_current;
}

void AdapterMissionUpload::setCurrent(int current)
{
    m_current = current;
}

uint16_t AdapterMissionUpload::getCommand() const
{
    return m_command;
}

void AdapterMissionUpload::setCommand(uint16_t command)
{
    m_command = command;
}

int AdapterMissionUpload::getFrame() const
{
    return m_frame;
}

void AdapterMissionUpload::setFrame(int frame)
{
    m_frame = frame;
}

int AdapterMissionUpload::getVehicleId() const
{
    return m_vehicleId;
}

void AdapterMissionUpload::setVehicleId(int vehicleId)
{
    m_vehicleId = vehicleId;
}

int AdapterMissionUpload::getChannel() const
{
    return m_channel;
}

void AdapterMissionUpload::setChannel(int channel)
{
    m_channel = channel;
}

int AdapterMissionUpload::getComponentId() const
{
    return m_componentId;
}

void AdapterMissionUpload::setComponentId(int componentId)
{
    m_componentId = componentId;
}
double AdapterMissionUpload::getParam5() const {
    return param5;
}
void AdapterMissionUpload::setParam5(const double &latitude) {
    param5 = latitude;
}
double AdapterMissionUpload::getParam6() const {
    return param6;
}
void AdapterMissionUpload::setParam6(const double &longitude) {
    param6 = longitude;
}
