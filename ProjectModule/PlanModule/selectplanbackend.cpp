#include "ProjectModule/PlanModule/selectplanbackend.h"
#include "mainwindowglobalcontext.h"

SelectPlanBackend::SelectPlanBackend(QObject *parent) : QObject(parent)
{

}
SelectPlanBackend* SelectPlanBackend::m_instance;

SelectPlanBackend* SelectPlanBackend::getInstance()
{
    if (SelectPlanBackend::m_instance == nullptr)
    {
        SelectPlanBackend::m_instance = new SelectPlanBackend(nullptr);
    }

    return SelectPlanBackend::m_instance;
}

QList<QObject *> SelectPlanBackend::dataList() {
    return m_dataList;
}
int SelectPlanBackend:: getPlanListCount(){
    qDebug()<<"m_dataList.count"<<m_dataList.count();
    return m_dataList.count();
}

bool SelectPlanBackend::CompareDateAndTimeLatestFirst(QObject * obj1  , QObject * obj2 ){

    SelectPlanModel *obj1Ptr1 = qobject_cast<SelectPlanModel*>(obj1);
    SelectPlanModel *obj1Ptr2 = qobject_cast<SelectPlanModel*>(obj2);

    QString projCreationDateTime(obj1Ptr1->updateTime()), projCreationDateTimePrev(obj1Ptr2->updateTime());
    QString formatedDate = projCreationDateTime;

    QDateTime dateTime = QDateTime::fromString(projCreationDateTime,"dddd, d MMMM yy hh:mm");

    QString dateWithTime = dateTime.toString("dddd, d MMMM yy hh:mm");

    QDateTime time = QDateTime::fromString(projCreationDateTime, "MMM dd, yyyy  h:m ap");
    QDateTime time2 = QDateTime::fromString(projCreationDateTimePrev, "MMM dd, yyyy  h:m ap");
    if(time2 > time){

        return 0;
    }
    else{
        return 1;
    }
}

bool SelectPlanBackend::CompareDateAndTimeLatestLast(QObject * obj1  , QObject * obj2 ){

    SelectPlanModel *obj1Ptr1 = qobject_cast<SelectPlanModel*>(obj1);
    SelectPlanModel *obj1Ptr2 = qobject_cast<SelectPlanModel*>(obj2);

    QString projCreationDateTime(obj1Ptr1->updateTime()), projCreationDateTimePrev(obj1Ptr2->updateTime());
    QDateTime time = QDateTime::fromString(projCreationDateTime, "MMM dd, yyyy  h:m ap");
    QDateTime time2 = QDateTime::fromString(projCreationDateTimePrev, "MMM dd, yyyy  h:m ap");
    if(time2 < time){
        return 0;
    }
    else{
        return 1;
    }
}


void SelectPlanBackend::addPlanIntoList(QString name,QString updateTime,QString duration,QString vehicleType,QString filePath, QString planType,QString remarkStatus) {
    m_totalPlanList.append(new SelectPlanModel(name,updateTime,duration,vehicleType,filePath,planType,remarkStatus));
}

void SelectPlanBackend::addNewPlan(QString name,QString updateTime,QString duration,QString vehicleType,QString filePath, QString planType, QString remarkStatus)
{
    Q_UNUSED(name);
    Q_UNUSED(updateTime);
    Q_UNUSED(duration);
    Q_UNUSED(vehicleType);
    Q_UNUSED(filePath);
    Q_UNUSED(planType);
    Q_UNUSED(remarkStatus);
    std::sort(m_totalPlanList.begin(),m_totalPlanList.end(),CompareDateAndTimeLatestFirst);

    if(MySerialPort::getInstance()->isSerialPortOpen()){
        if(m_totalPlanList.count()>0){
            for(int i = 0 ; i < m_totalPlanList.count();i++)
            {
                SelectPlanModel *projPlanModPtr = qobject_cast<SelectPlanModel*>(m_totalPlanList.at(i));
                if(VehicleTypeManager::getInstance()->getVehicleType() ==  projPlanModPtr->vehicleType()){

                    m_dataList.append(new SelectPlanModel(projPlanModPtr->name(), projPlanModPtr->updateTime(), projPlanModPtr->duration(),
                                                          projPlanModPtr->vehicleType(),projPlanModPtr->filePath(), projPlanModPtr->planType(),projPlanModPtr->remarkStatus()));

                }
            }
        }
    }
    else{
        if(m_totalPlanList.count()>0){
            for(int i = 0 ; i < m_totalPlanList.count();i++)
            {
                SelectPlanModel *projPlanModPtr = qobject_cast<SelectPlanModel*>(m_totalPlanList.at(i));
                m_dataList.append(new SelectPlanModel(projPlanModPtr->name(), projPlanModPtr->updateTime(), projPlanModPtr->duration(),
                                                      projPlanModPtr->vehicleType(),projPlanModPtr->filePath(), projPlanModPtr->planType(),projPlanModPtr->remarkStatus()));

            }
        }
    }
    emit dataListPropertyChanged();
}

void SelectPlanBackend:: addSearchedPlanIntoList(QString name,QString updateTime,QString duration,QString vehicleType,QString filePath, QString planType,QString remarkStatus)
{
    m_searchedDataList.append(new SelectPlanModel(name,updateTime,duration,vehicleType,filePath,planType,remarkStatus));
    m_dataList = m_searchedDataList;
    emit dataListPropertyChanged();
}

void SelectPlanBackend::setnewProjectFlag(int newProjectFlag)
{
    m_isNewProjectFlag = newProjectFlag;
}

int SelectPlanBackend::getNewProjectFlag()
{
    return m_isNewProjectFlag;
}

void SelectPlanBackend::clearPlanList()
{
    m_totalPlanList.clear();
    m_dataList.clear();
    emit dataListPropertyChanged();
}
void SelectPlanBackend::setPlanName(QString planName)
{
    m_planName = planName;
}
QString SelectPlanBackend::getPlanName()
{
    return  m_planName;
}

QString SelectPlanBackend:: getCurrentProjectPlanName(){

    QString currentProjPlanName = "";

    QString planName = m_planName;
#ifdef __android__
    currentProjPlanName = planName.replace(MySerialPort::getInstance()->getAndroidFolderPath() + "AeroGCSWorkspace/","");
#else
    currentProjPlanName = planName.replace("AeroGCSWorkspace/","");
#endif
    return currentProjPlanName;
}

void SelectPlanBackend::setPlan(QString planName)
{
    m_plan = planName;
}

QString SelectPlanBackend::getPlan()
{
    return m_plan;
}

void SelectPlanBackend::setPlanStatus(int planStatusFlag)
{
    m_planStatusFlag = planStatusFlag;
}
int SelectPlanBackend::getPlanStatus()
{
    return m_planStatusFlag;
}
QString SelectPlanBackend::getProjectName()
{
    return m_projectName;
}

void SelectPlanBackend::setProjectName(QString projectName)
{
#ifdef __android__
    m_projectName = projectName;
#else
    QStringList l = projectName.split(QRegExp("[/]"));
    if(l.count() >= 2)
        m_projectName =l.at(0) + "/" + l.at(1);
    else if(l.count()==1)
        m_projectName = l.at(0);
#endif
}
QString SelectPlanBackend::getClientName()
{
    QByteArray val;
#ifdef __android__
    QString fileName = MySerialPort::getInstance()->getAndroidFolderPath() + "/AeroGCSWorkspace/" + m_projectName +"/GeneralProjectSettings.json";
#else
    QString fileName = m_projectName +"/GeneralProjectSettings.json";
#endif
    QFile file(fileName);
    file.open(QIODevice::ReadOnly | QIODevice::Text);
    val = file.readAll();
    file.close();

    QJsonParseError jspe{};
    const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
    if (doc.isNull())
    {
        qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
    }
    QJsonObject jsonObject = doc.object();
    QJsonObject temp = jsonObject.value("projectDetails").toObject();

    return temp.value("clientName").toString();
    return nullptr;
}

void SelectPlanBackend::loadAllPlans(){
    SelectPlanBackend::getInstance()->clearPlanList();

    QDirIterator directories("AeroGCSWorkspace", QDir::Dirs  | QDir::NoSymLinks | QDir::NoDotAndDotDot/*, QDirIterator::Subdirectories*/);

    while(directories.hasNext())
    {
        directories.next();
        QString tempStr = directories.filePath();
        tempStr.replace("AeroGCSWorkspace/","");
        addPlanIntoList(tempStr,FlightStatestics::getInstance()->getPlanCreationDateTime(directories.filePath()),(FlightStatestics::getInstance()->getFlightApproximateTime(directories.filePath())),FlightStatestics::getInstance()->getMissionVehicleType(directories.filePath()),directories.filePath(),
                        (FlightStatestics::getInstance()->getMisssionType(directories.filePath())),FlightStatestics::getInstance()->remarkStatusString(directories.filePath()));



    }

    SelectPlanBackend::getInstance()->addNewPlan("tempStr",FlightStatestics::getInstance()->getPlanCreationDateTime(directories.filePath()),(FlightStatestics::getInstance()->getFlightApproximateTime(directories.filePath())),FlightStatestics::getInstance()->getMissionVehicleType(directories.filePath()),directories.filePath(),
                                                 (FlightStatestics::getInstance()->getMisssionType(directories.filePath())),FlightStatestics::getInstance()->remarkStatusString(directories.filePath()));

}
