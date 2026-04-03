#include "ProjectModule/PlanModule/selectplanmodel.h"

SelectPlanModel::SelectPlanModel(QString name,QString updateTime,QString duration,QString vehicleType,QString filePath, QString planType,QString remarkStatus)
{
    setName(name);
    setVehicleType(vehicleType);
    setDuration(duration);
    setUpdateTime(updateTime);
    setFilePath(filePath);
    setPlanType(planType);
    setRemarkStatus(remarkStatus);
}
void SelectPlanModel::setName(QString name) {
    m_planName = name;
}
void SelectPlanModel::setAltitude(double altitude)
{
    m_altitude1 = altitude;
}
void SelectPlanModel::setDuration(QString duration)
{
    m_duration1 = duration;
}
void SelectPlanModel::setUpdateTime(QString updateTime)
{
    m_updattime = updateTime;
}
void SelectPlanModel::setFilePath(QString filePath)
{
    m_filePath1 = filePath;
}

void SelectPlanModel::setPlanType(QString planType)
{
    m_type = planType;
}

void SelectPlanModel::setVehicleType(QString vehicleType)
{
    m_vehicleType = vehicleType;
}

void SelectPlanModel::setRemarkStatus(QString remarkStatus)
{
    m_remark = remarkStatus;
}

QString SelectPlanModel::name() {
    return m_planName;
}
double SelectPlanModel::altitude() {
    return m_altitude1;
}
QString SelectPlanModel::updateTime() {
    return m_updattime;
}
QString SelectPlanModel::duration() {
    return m_duration1;
}

QString SelectPlanModel::filePath()
{
    return  m_filePath1;
}

QString SelectPlanModel::planType()
{

    return m_type;
}

QString SelectPlanModel::vehicleType(){
    return m_vehicleType;
}

QString SelectPlanModel::remarkStatus(){
    return m_remark;
}

