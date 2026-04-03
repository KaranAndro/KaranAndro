#include "ProjectModule/PlanModule/projectstructure.h"
#include "mainwindowglobalcontext.h"
#include "GCSStyleControl/GlobalStyle/styleglobalsconsts.h"

ProjectStructure::ProjectStructure(QObject *parent) : QObject(parent)
{
}

ProjectStructure* ProjectStructure::m_instance;

ProjectStructure* ProjectStructure::getInstance()
{
    if (ProjectStructure::m_instance == nullptr)
    {
        ProjectStructure::m_instance = new ProjectStructure(nullptr);
    }
    return ProjectStructure::m_instance;
}

void ProjectStructure::createWorkspaceDirectory()
{
#ifdef __android__
    QString aergcsWorkspace = MySerialPort::getInstance()->getAndroidFolderPath() + "/AeroGCSWorkspace";
    if(QDir(aergcsWorkspace).exists())
    {
       // qDebug() << "Directory exits at " << QDir(aergcsWorkspace).absolutePath();
        return;
    }
    else
    {
        QDir().mkdir(aergcsWorkspace);
        SelectPlanBackend::getInstance()->setPlanName("AeroGCSWorkspace/"+ LocalStrings::getInstance()->getLocalTextValue("manualPlan"));

        if((QDir(aergcsWorkspace).exists()))
        {
            //qDebug() << "root WorkSpace created at " << QDir(aergcsWorkspace).absolutePath();
        }
    }
#else
    if(QDir("AeroGCSWorkspace").exists())
    {
        //qDebug() << "Directory exits at " << QDir("AeroGCSWorkspace").absolutePath();
        return;
    }
    else
    {
        QDir().mkdir("AeroGCSWorkspace");
        SelectPlanBackend::getInstance()->setnewProjectFlag(0);

        if((QDir("AeroGCSWorkspace").exists()))
        {
           // qDebug() << "root WorkSpace created at " << QDir("AeroGCSWorkspace").absolutePath();
        }
    }
#endif
}

void ProjectStructure::createPlan(QString planName)
{
    if(QDir(planName).exists())
    {
    }
    else
    {
        qint64 qiTimestamp=QDateTime::currentMSecsSinceEpoch();
        QDateTime dt;
        dt.setTime_t(qiTimestamp/1000);
        m_PlanName = planName;
        QJsonObject rootObject;
        rootObject = QJsonObject();
        QJsonArray rootObject1;
        rootObject1 = QJsonArray();
        QDir().mkdir(m_PlanName);
        QDir().mkdir(m_PlanName + "/Assets");
        QDir().mkdir(m_PlanName + "/NPNT");

        QFile file1(m_PlanName + "/planConfiguration.json");
        QFile file2(m_PlanName + "/Mission.json");
        QString planName1 = planName.replace(m_tempDirectoryName+"/", "");

        file1.open(QFile::WriteOnly);
        file2.open(QFile::WriteOnly);

        QJsonObject m_PlanDetails;

        m_PlanDetails.insert("projectName", m_tempDirectoryName);
        m_PlanDetails.insert("planName", planName);
        m_PlanDetails.insert("dateTime",dt.toString("MMM dd, yyyy  h:mm ap"));
        QJsonArray m_PlanDetails1;
        m_PlanDetails1.append(m_PlanDetails);
        rootObject.insert("projectDetails",m_PlanDetails1);

        QJsonDocument doc1(rootObject);

        QByteArray encryptedData = FileEncryptor::getInstance()->encryptFile(doc1.toJson());

        file1.write(encryptedData);
        file1.close();
        file2.close();
    }
}

int ProjectStructure::createProjectDirectoryPlan(QString planName )
{
    m_tempDirectoryName = "";
#ifdef __android__
    m_tempDirectoryName = MySerialPort::getInstance()->getAndroidFolderPath() + "/AeroGCSWorkspace/" + projectName;
#else
    m_tempDirectoryName = "AeroGCSWorkspace";
#endif
    m_PlanName = planName;
    rootObject = QJsonObject();
    rootObject1 = QJsonArray();
    SelectPlanBackend::getInstance()->setPlan(planName);
    if(QDir("AeroGCSWorkspace/" + planName).exists())
    {
        return 0;
    }
    else
    {
        QDir().mkdir(m_tempDirectoryName);
        QJsonObject m_projectDetails;
        createPlan(m_tempDirectoryName +"/" +planName);
        SelectPlanBackend::getInstance()->setPlanName(m_tempDirectoryName +"/" +planName);
        qint64 qiTimestamp=QDateTime::currentMSecsSinceEpoch();
        QString fltId = QUuid::createUuid().toString();
        setFlightId(fltId);
        QDateTime dt;
        dt.setTime_t(qiTimestamp/1000);
        m_projectDetails.insert("softwareVerison", "1.1");
        m_projectDetails.insert("dateTime",dt.toString("MMM dd, yyyy  hh:mm:ss"));
        m_projectDetails.insert("projectModified",dt.toString("MMM dd, yyyy  hh:mm:ss"));

        rootObject.insert("projectDetails",m_projectDetails);
        QJsonDocument doc1(rootObject);
        return 1;
    }

    return 0;
}

int ProjectStructure::createPlan1(QString ProjectName, QString planName1)
{

#ifdef __android__
    QString planName = MySerialPort::getInstance()->getAndroidFolderPath() + "/AeroGCSWorkspace/" + ProjectName + "/" + planName1;
#else
    QString planName = /*"AeroGCSWorkspace/" +*/ProjectName + "/" + planName1;
#endif
    m_PlanName = planName;
    SelectPlanBackend::getInstance()->setPlan(planName1);
    if(QDir(m_PlanName).exists())
    {
        return 0;
    }
    else
    {
        qint64 qiTimestamp=QDateTime::currentMSecsSinceEpoch();
        QString fltId = QUuid::createUuid().toString();
        setFlightId(fltId);
        QDateTime dt;
        dt.setTime_t(qiTimestamp/1000);
        SelectPlanBackend::getInstance()->setPlanName(m_PlanName);
        QJsonObject rootObject;
        rootObject = QJsonObject();
        QJsonArray rootObject1;
        rootObject1 = QJsonArray();
        QDir().mkdir(planName);
        QDir().mkdir(planName + "/Assets");
        QDir().mkdir(planName + "/NPNT");
        QDir().mkdir(m_PlanName + "/Flight_Log");

        QFile file1(planName + "/planConfiguration.json");
        QFile file2(planName + "/Mission.json");

        file1.open(QIODevice::WriteOnly);
        file2.open(QIODevice::WriteOnly);

        QJsonObject m_PlanDetails;
        m_PlanDetails.insert("projectName", ProjectName);
        m_PlanDetails.insert("planName", planName);
        m_PlanDetails.insert("dateTime",dt.toString("MMM dd, yyyy  h:mm ap"));

        QJsonArray m_PlanDetails1;
        m_PlanDetails1.append(m_PlanDetails);
        rootObject.insert("projectDetails",m_PlanDetails1);
        QJsonDocument doc1(rootObject);

        QByteArray encryptedData = FileEncryptor::getInstance()->encryptFile(doc1.toJson());

        file1.write(encryptedData);
        file1.close();
        file2.close();
        return 1;
    }
}

void ProjectStructure::loadSearchedPlans(QString text)
{

    SelectPlanBackend::getInstance()->m_searchedDataList.clear();
    if(text != "")
    {
        for(int i = 0; i< SelectPlanBackend::getInstance()->m_totalPlanList.count(); i++){

            SelectPlanModel *projPlanModPtr = qobject_cast<SelectPlanModel*>(SelectPlanBackend::getInstance()->m_totalPlanList.at(i));
            QString searchedProjText = projPlanModPtr->name();
            if(searchedProjText.contains(text,Qt::CaseInsensitive)){
                SelectPlanBackend::getInstance()->addSearchedPlanIntoList(projPlanModPtr->name(), projPlanModPtr->updateTime(), projPlanModPtr->duration(),
                                                                          projPlanModPtr->vehicleType(),projPlanModPtr->filePath(),projPlanModPtr->planType(),projPlanModPtr->remarkStatus());
            }
        }
        for(int i = 0; i< SelectPlanBackend::getInstance()->m_searchedDataList.count(); i++){

            SelectPlanModel *projPlanModPtr = qobject_cast<SelectPlanModel*>(SelectPlanBackend::getInstance()->m_searchedDataList.at(i));
            QString searchedProjText = projPlanModPtr->name();
        }
        if(SelectPlanBackend::getInstance()->m_searchedDataList.count() <= 0)
        {
            SelectPlanBackend::getInstance()->clearPlanList();
        }
    }
    else{
    }
}

void ProjectStructure::removeEmptyDirectory(const QString &dirPath)
{
    QDir directory(dirPath);

    // Check if the directory exists and is empty
    if (directory.exists() && directory.isEmpty())
    {
        // Attempt to remove the empty directory
        if (directory.rmdir(dirPath))
        {
        }
        else
        {
        }
    }
    else
    {
    }
}

void ProjectStructure::loadAllPlans(){
    SelectPlanBackend::getInstance()->clearPlanList();

    QDirIterator directories("AeroGCSWorkspace", QDir::Dirs  | QDir::NoSymLinks | QDir::NoDotAndDotDot/*, QDirIterator::Subdirectories*/);

    while(directories.hasNext())
    {
        directories.next();
        QString tempStr = directories.filePath();
        tempStr.replace("AeroGCSWorkspace/","");
        SelectPlanBackend::getInstance()->addPlanIntoList(tempStr,FlightStatestics::getInstance()->getPlanCreationDateTime(directories.filePath()),(FlightStatestics::getInstance()->getFlightApproximateTime(directories.filePath())),FlightStatestics::getInstance()->getMissionVehicleType(directories.filePath()),directories.filePath(),
                                                          (FlightStatestics::getInstance()->getMisssionType(directories.filePath())),FlightStatestics::getInstance()->remarkStatusString(directories.filePath()));
    }
    if( SelectPlanBackend::getInstance()->m_totalPlanList.count() > 0){
        SelectPlanBackend::getInstance()->addNewPlan("tempStr",FlightStatestics::getInstance()->getPlanCreationDateTime(directories.filePath()),(FlightStatestics::getInstance()->getFlightApproximateTime(directories.filePath())) + " Minutes Approx",FlightStatestics::getInstance()->getMissionVehicleType(directories.filePath()),directories.filePath(),
                                                     (FlightStatestics::getInstance()->getMisssionType(directories.filePath())),FlightStatestics::getInstance()->remarkStatusString(directories.filePath()));
    }
}

void ProjectStructure::deletProject(int projectIndex)
{
    QString dirPath =  m_ProjectNames.at(projectIndex);
    if(QFile::exists(dirPath))
    {
        QDir dir(dirPath);
        dir.removeRecursively();
    }
}

void ProjectStructure::deletPlan(QString planName)
{
    if(QFile::exists(planName))
    {
        QDir dir(planName);
        dir.removeRecursively();
    }
}

QString ProjectStructure::getPlanPath()
{
    return  SelectPlanBackend::getInstance()->getPlanName() + "/Mission.json";
}

QString ProjectStructure::getGeofencePath()
{
    return  SelectPlanBackend::getInstance()->getPlanName() + "/Geofence.json";
}

QString ProjectStructure::getObsGeofencePath()
{
    return  SelectPlanBackend::getInstance()->getPlanName() + "/ObsGeofence.json";
}

QString ProjectStructure::getDGCSfencePath()
{
    return  SelectPlanBackend::getInstance()->getPlanName() + "/DGCAfence.json";
}

QString ProjectStructure::getPlanDirectoryPath()
{
    return  m_PlanName;
}

QString ProjectStructure::getMissionStatisticsPath()
{
    return  SelectPlanBackend::getInstance()->getPlanName() + "/MissionStatistics.json";
}


QString ProjectStructure::getProjectName()
{
    return m_projectName;
}
bool ProjectStructure::isFileExists(QString filePath)
{
    if(QFile::exists(filePath))
    {
        return true;
    }
    return false;
}

/// @brief This function is used to set the flight ID. This flight id is used in sorting of logs.
/// @param flight ID generated using timestamp
void ProjectStructure::setFlightId(QString flightId)
{
    m_flightId = flightId;
}

/// @brief This function will return the flight id.
QString ProjectStructure::getFlightId()
{
    return m_flightId;
}

/// @brief This function will return the flight id for existing plan.
/// @return return flight id for existing plan.
QString ProjectStructure::getFlightIdForExistingPlan()
{
    QString fltId = QUuid::createUuid().toString();
    return fltId;
}


QString ProjectStructure::getRallyPointPath()
{
    return  SelectPlanBackend::getInstance()->getPlanName() + "/RallyPointData.json";
}

bool ProjectStructure::isManualPlanCreate(){
    bool isManualProject = false;
    if(m_totalProjectNames.count()>0){
        for(int i=0; i<m_totalProjectNames.count(); i++){
            if(LocalStrings::getInstance()->getLocalTextValue("manualProj") == m_totalProjectNames.at(i)){
                isManualProject = true;
            }
        }
    }

    SelectPlanBackend::getInstance()->setnewProjectFlag(0);
    createProjectDirectoryPlan(LocalStrings::getInstance()->getLocalTextValue(LocalStrings::getInstance()->getLocalTextValue("manualPlan")));
    MainWindowGlobalContext::getInstance()->model.saveFile(getPlanPath(),0,0);
    SelectPlanBackend::getInstance()->setPlanName("AeroGCSWorkspace/"+ LocalStrings::getInstance()->getLocalTextValue("manualPlan"));
    createWorkspaceDirectory();

    return isManualProject;
}

void ProjectStructure::saveKMLFileIntoProject(QString planName,const QString& selectedPath)
{
    FileOpenWrapper fileOpenWrapper;
    QString kmlPlan = planName.replace("AeroGCSWorkspace/", "");
    fileOpenWrapper.readFileName(SelectPlanBackend::getInstance()->getPlanName()+ "/Mission.json");
    fileOpenWrapper.readJsonFile();
    QString planName1 =selectedPath+"/"+kmlPlan+".kml";
    QString kmlFilePath =  planName1;
    //qDebug()<<"kmlfile"<<kmlFilePath;
    m_kmlFileController.addMissionsToKML(fileOpenWrapper.m_OpenPath, kmlFilePath);
    setKMLFilePath(kmlFilePath);
    fileOpenWrapper.readGeofenceFileName(SelectPlanBackend::getInstance()->getPlanName()+ "/DGCAfence.json");
    fileOpenWrapper.readGeofenceJsonFile();
    QString fencePlanName =selectedPath+ "/"+kmlPlan + "-Fence" +".kml";
    m_kmlFileController.addFenceInToKML(fileOpenWrapper.m_openGeofencePath, fencePlanName);
    setKMLFenceFilePath(fencePlanName);
}


/// @brief This function is used to set the KML file path.
/// @param kml file path
void ProjectStructure::setKMLFilePath(QString kmlFilePath)
{
    m_kmlFilePath = kmlFilePath;
}

/// @brief This function will return the KML file path.
QString ProjectStructure::getKMLFilePath()
{
    return m_kmlFilePath;
}

void ProjectStructure::setKMLFenceFilePath(QString kmlFenceFilePath)
{
    m_kmlFenceFilePath = kmlFenceFilePath;
}

QString ProjectStructure:: getKMLFenceFilePath()
{
    return m_kmlFenceFilePath;
}


