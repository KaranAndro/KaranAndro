#ifndef ADAPTERMISSIONUPLOAD_H
#define ADAPTERMISSIONUPLOAD_H

#include <QWidget>
#include <ardupilotmega/mavlink.h>
#include <Mavlink/mavlink_helpers.h>
#include <common/mavlink.h>
#include <ardupilotmega/mavlink.h>

class AdapterMissionUpload
{
public:
    AdapterMissionUpload();
    int m_systemID;
    int m_componentId;
    int m_targetComponent;
    int m_channel;
    int m_vehicleId;
    int m_frame;
    uint16_t m_command;
    int m_current;
    int m_autocontinue;
    double param1;
    double param2;
    double param3;
    double param4;
    double param5;
    double param6;
    double param7;
    int missionType;

    int getComponentId() const;
    void setComponentId(int componentId);
    int getChannel() const;
    void setChannel(int channel);
    int getVehicleId() const;
    void setVehicleId(int vehicleId);
    int getFrame() const;
    void setFrame(int frame);
    uint16_t getCommand() const;
    void setCommand(uint16_t command);
    int getCurrent() const;
    void setCurrent(int current);
    int getAutocontinue() const;
    void setAutocontinue(int autocontinue);

    double getParam1() const;
    void setParam1(double value);
    double getParam2() const;
    void setParam2(double value);
    double getParam3() const;
    void setParam3(double value);
    double getParam4() const;
    void setParam4(double value);
    void setParam5(const  double &latitude);
    double getParam5() const;
    void setParam6(const  double &longitude);
    double getParam6() const;
    double getParam7() const;
    void setParam7(double altitude);

    int getMissionType() const;
    void setMissionType(int value);
    int getSystemID() const;
    void setSystemID(int systemID);
    int getTargetComponent() const;
    void setTargetComponent(int targetComponent);
};

#endif // ADAPTERMISSIONUPLOAD_H
