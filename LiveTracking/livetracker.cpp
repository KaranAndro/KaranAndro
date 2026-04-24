#include "LiveTracking/livetracker.h"
#include "mainwindowglobalcontext.h"


LiveTracker::LiveTracker(QObject *parent) : QObject(parent)
{
    m_teleDataTimer = new QTimer(this);
    m_keepAliveTimer = new QTimer(this);

    m_teleDataSaveTimer = new QTimer(this);

    connect(m_teleDataTimer, SIGNAL(timeout()),this, SLOT(teledataTimerSlot()),Qt::UniqueConnection);
    connect(m_keepAliveTimer, SIGNAL(timeout()),this, SLOT(keepaliveTimerSlot()),Qt::UniqueConnection);

    connect(m_teleDataSaveTimer, SIGNAL(timeout()),this, SLOT(teledataLogSaveTimerSlot()),Qt::UniqueConnection);
}

LiveTracker::~LiveTracker()
{
    flight_log_end();
}

QString LiveTracker::get_DroneID()
{
    QString m_droneID = MySerialPort::getInstance()->getDroneId();

    return m_droneID;
}

QString LiveTracker::get_currentTopic()
{
    return m_topic;
}
LiveTracker* LiveTracker::m_lTracker;
LiveTracker* LiveTracker::getInstance()
{
    if (LiveTracker::m_lTracker == nullptr)
    {
        LiveTracker::m_lTracker = new LiveTracker(nullptr);
    }
    return LiveTracker::m_lTracker;
}
void LiveTracker::getTopicLocation(QString data)
{ 

}
void  LiveTracker::tele_data()
{
    if(m_isSocketConnected == true)
    {
        UIUpdater *uiupdrt =  UIUpdater::getInstance();
        QUuid u=QUuid::createUuid();
        QString str=u.toString();
        str = str.mid(1);
        str.chop(1);
        QJsonObject rootObj;
        QJsonObject rootWsObj;
        QJsonObject obj;
        rootWsObj.insert("id",str);
        rootWsObj.insert("key","AS_TELE_DATA");
        rootWsObj.insert("timestamp",QString::number(time(NULL)));
        rootWsObj.insert("aeroStackID","b1a34f98-4b22-4051-9407-d4ef64f318d5");
        rootWsObj.insert("droneID",get_DroneID());
        if(m_flightID==""){
            rootWsObj.insert("flightID",ProjectStructure::getInstance()->getFlightId());
        }
        else {
            rootWsObj.insert("flightID",m_flightID);
        }

        QJsonObject data;

        data.insert("lat",QString::number(uiupdrt->getGPSLatitudeValue(),'f',15));
        data.insert("lon",QString::number(uiupdrt->getGPSLongitudeValue(),'f',15));
        data.insert("alt",QString::number(FlightStatestics::getInstance()->getFlightCurrentAltitudeInM()));

        data.insert("rol", QString::number(uiupdrt->getRollValue()));   // 1000.0, 'f', 2));
        data.insert("pit",QString::number(uiupdrt->getPitchValue())); // 1000.0, 'f', 2));
        data.insert("yaw", QString::number(uiupdrt->getYawValue())); // 1000.0, 'f', 2));
        data.insert("vel", QString::number(uiupdrt->getVFRGroundSpeedValue()));  // 1000.0, 'f', 4));
        data.insert("bat",QString::number(uiupdrt->getSystemBatteryVoltage()));

        data.insert("sat", QString::number(uiupdrt->getGPSSatelliteVisibleValue()));
        data.insert("mod", uiupdrt->getCustomeMode());
        data.insert("mod",QString::number(uiupdrt->getCustomModeValue()));
        data.insert("dir",QString::number(uiupdrt->getVFRHeadingValue()));
        obj.insert("data", data);

        //    rootObj.insert("topic", get_currentTopic());
        //    rootObj.insert("message", obj);
        //    QJsonDocument rootdoc(rootObj);
        //    QString jsString = QString::fromLatin1(rootdoc.toJson());


        QJsonDocument doc(obj);
        QString jsondata = doc.toJson(QJsonDocument::Indented);

        rootWsObj.insert("topic", get_currentTopic());
        rootWsObj.insert("message", obj);
        //        rootWsObj.insert("token", headerData);
        QJsonDocument rootWsdoc(rootWsObj);
        QString jsString;
        jsString = QString::fromLatin1(rootWsdoc.toJson());
        //EchoClient::getInstance()->sendDataOnSoc(jsString);  //web socket
    }
}

void LiveTracker::socketOpened()
{
    m_isSocketConnected = true;
    //qDebug() << "socketOpened()";
}

void LiveTracker::flight_start()
{

    QString projName = SelectPlanBackend::getInstance()->getProjectName();
    projName = projName.replace("AeroGCSWorkspace/","");
    QString planName = SelectPlanBackend::getInstance()->getPlanName();
    planName = planName.section("/",-1);


}

void LiveTracker::flight_end()
{
    if(m_flightLiveDataStartFlag)
    {
        //to add covered area and distance to flight end url
        QString  coveredDist = QString::number(SettingsHandler::getInstance()->getCoveredDistance());

        QString coveredArea; // to store area covered after flight completion



        m_checkStartTimeFlag = 0;
        if(m_endTime == "")
            m_endTime = QString::number(time(NULL));
        QString droneId = "DroneId:," + get_DroneID() + "\n" + "FlightId:," + m_fileNameUUID + "\n" +"StartTime:," + m_startTime + "\n" + "EndTime:," + m_endTime +"\n";
        qDebug()<<"ID:"<<droneId;
        if(m_checkDroneIdWriteFlag == 0)
        {
            m_csvTeleDataFile.open(QIODevice::Append);
            m_csvTeleDataFile.write(droneId.toLocal8Bit());
            m_csvTeleDataFile.close();
            m_csvFlightDataFile.open(QIODevice::Append);
            m_csvFlightDataFile.write(droneId.toLocal8Bit());
            m_csvFlightDataFile.close();
            m_checkDroneIdWriteFlag = 1;
            qDebug()<<"DroneIdflag:"<<m_checkDroneIdWriteFlag;
        }
        m_csvFlightDataFile.close();
        m_flightLiveDataStartFlag = false;
    }
    else
        return;
}

void LiveTracker::flight_log_start()
{
    flight_log_end();
    QUuid uuid=QUuid::createUuid();
    m_fileNameUUID = uuid.toString();
    m_fileNameUUID = m_fileNameUUID.mid(1);
    m_fileNameUUID.chop(1);
    m_checkDroneIdWriteFlag = 0;
    setLogs();
    m_flightStartFlag = true;

    connect(HandleMavlinkResponse::getInstance(), SIGNAL(preArmError(QString)), this, SLOT(addFlightLogToCSV(QString)),Qt::UniqueConnection);
    m_teleDataSaveTimer->start(1000);
}

void LiveTracker::flight_log_end()
{
    m_teleDataSaveTimer->stop();
    disconnect(HandleMavlinkResponse::getInstance(), SIGNAL(preArmError(QString)), this, SLOT(addFlightLogToCSV(QString)));
    if(m_flightStartFlag)
    {
       // qDebug()<<"Flight_Logs_end";

        m_checkStartTimeFlag = 0;
        if(m_endTime == "")
            m_endTime = QString::number(time(NULL));
        QString droneId = "DroneId:," + get_DroneID() + "\n" + "FlightId:," + m_fileNameUUID + "\n" +"StartTime:," + m_startTime + "\n" + "EndTime:," + m_endTime +"\n";// + "TeamId:,"+ m_teamID;
       // qDebug()<<"ID:"<<droneId;
        if(m_checkDroneIdWriteFlag == 0)
        {
            m_csvTeleDataFile.open(QIODevice::Append);
            m_csvTeleDataFile.write(droneId.toLocal8Bit());
            m_csvTeleDataFile.close();
            m_csvFlightDataFile.open(QIODevice::Append);
            m_csvFlightDataFile.write(droneId.toLocal8Bit());
            m_csvFlightDataFile.close();
            m_checkDroneIdWriteFlag = 1;
           // qDebug()<<"DroneIdflag:"<<m_checkDroneIdWriteFlag;
        }
        m_csvFlightDataFile.close();

        // Read data from the telemetry file
        m_csvTeleDataFile.open(QIODevice::ReadOnly);
        QByteArray teleData = m_csvTeleDataFile.readAll();
        m_csvTeleDataFile.close();

        // Read data from the flight data file
        m_csvFlightDataFile.open(QIODevice::ReadOnly);
        QByteArray flightData = m_csvFlightDataFile.readAll();
        m_csvFlightDataFile.close();

        QByteArray encryptedTeleData = FileEncryptor::getInstance()->encryptFile(teleData);
        QByteArray encryptedFlightData = FileEncryptor::getInstance()->encryptFile(flightData);

        // Remove original telemetry data and save encrypted data
        m_csvTeleDataFile.open(QIODevice::WriteOnly);
        m_csvTeleDataFile.write(encryptedTeleData);
        m_csvTeleDataFile.close();

        // Remove original flight data and save encrypted data
        m_csvFlightDataFile.open(QIODevice::WriteOnly);
        m_csvFlightDataFile.write(encryptedFlightData);
        m_csvFlightDataFile.close();

        m_flightStartFlag = false;
    }
    else
        return;
}

void LiveTracker::keep_alive()
{
    if(m_flightStartFlag){

        //  APIUrls *apiUrls = APIUrls::getInstance();
        QUuid u=QUuid::createUuid();
        QString str=u.toString();
        str = str.mid(1);
        str.chop(1);
        QJsonObject rootObj;
        QJsonObject obj;
        rootObj.insert("id",str);
        rootObj.insert("key","AS_KEEP_ALIVE");
        rootObj.insert("timestamp",QString::number(time(NULL)));
        rootObj.insert("aeroStackID","b1a34f98-4b22-4051-9407-d4ef64f318d5");
        rootObj.insert("droneID",get_DroneID());

        if(m_flightID==""){
            rootObj.insert("flightID",ProjectStructure::getInstance()->getFlightId());
        }
        else {
            rootObj.insert("flightID",m_flightID);
        }

        QJsonObject data;
        data.insert("busy",0);
        obj.insert("data", data);

        QJsonDocument doc(obj);
        m_keepAliveData = doc.toJson(QJsonDocument::Indented);

        rootObj.insert("topic", get_currentTopic());
        rootObj.insert("message", obj);
        //        rootObj.insert("token",headerData);

        QJsonDocument rootdoc(rootObj);
        QString jsString = QString::fromLatin1(rootdoc.toJson());
    }
}



void LiveTracker::get_flightStartRes(QNetworkReply *reply)
{
    QByteArray bytes = reply->readAll();
    QString strReply = QString::fromUtf8(bytes.data(), bytes.size());
    m_code = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
   // qDebug()<<"flight start api responce="<< strReply<<m_code;
    QJsonParseError parseError{};
    QJsonDocument jsonResponse = QJsonDocument::fromJson(strReply.toUtf8(), &parseError);
    if (jsonResponse.isNull() || !jsonResponse.isObject()) {
        qWarning() << "LiveTracker JSON parse error:" << parseError.errorString() << "@" << parseError.offset;
        reply->deleteLater();
        return;
    }
    QJsonObject jsonObjResponse = jsonResponse.object();
    QString resMessage = jsonObjResponse["message"].toString();
   // qDebug()<<"res:"<<resMessage;
    m_flightID = jsonObjResponse.value("flightId").toString();
    m_topic = jsonObjResponse.value("upStreamTopic").toString();
    QString downStreamTopic = jsonObjResponse.value("downStreamTopic").toString();
    QString streamKey = jsonObjResponse.value("streamKey").toString();
    QString streamUri = jsonObjResponse.value("streamUri").toString();
    CameraGimbleController::getInstance()->setDroneVideoStream(streamKey);
    CameraGimbleController::getInstance()->setCurrentFlightId(m_flightID);
    //qDebug()<< "Received flight ID : "<<m_flightID;
    //    setLogs();

    if((m_code == 202) || (m_code == 203)){
        qDebug()<<"m_code:"<<m_code;
        emit noSubscription(resMessage);
    }
    else if(m_code == 200)
    {
        if(streamKey != "" || m_topic != "")
        {
            m_flightLiveDataStartFlag = true;
        }
    }

    reply->deleteLater();
}
int LiveTracker::getResCode()
{
    return m_code;
}

QString LiveTracker::getFlighId()
{
    return m_flightID;
}
void LiveTracker::get_flightEndRes(QNetworkReply *reply)
{
    QByteArray bytes = reply->readAll();
    QString strReply = QString::fromUtf8(bytes.data(), bytes.size());
  //  qDebug()<<"flight end api responce="<< strReply;
    reply->deleteLater();
}
void LiveTracker::setJsonFileName(QString name)
{
    m_jsonFileName = name;
}

QString LiveTracker::getJsonFileName(){
    return m_jsonFileName;
}

/*************************************************************************************************************
* @brief               Create Flight_Id.json file and store teledata and flightlogs.
* @date                14/10/2021
* @author              Snehal Jadhav
* @param               none
* @return              none
**************************************************************************************************************/
void LiveTracker::setLogs(){
    QString Flight_Log = "Flight_Log";
    if(!(QDir(Flight_Log).exists())){
        QDir().mkdir(Flight_Log);
    }

    QString planNme = SelectPlanBackend::getInstance()->getPlan();
  //  qDebug()<<"called from setLogs:"<<planNme;
    if(planNme == ""){
        planNme = "NA";
    }
    qDebug()<<"setLogs........"<<SelectPlanBackend::getInstance()->getPlanName();
    QString csvTeleDataFileName = "Flight_Log/teledata_" + planNme + "_"+ m_fileNameUUID+ ".csv";
    QString csvFlightDataFileName = "Flight_Log/flightdata_" + planNme + "_"+ m_fileNameUUID+ ".csv";
    m_csvFlightDataFile.setFileName(csvFlightDataFileName);
    m_csvTeleDataFile.setFileName(csvTeleDataFileName);
    setCsvFileHeader();

}


QString LiveTracker::generateOutputFilePath() {
    QString baseDir = QDir::currentPath() + "/MissionRecording/";
    QDir dir;
    if (!dir.exists(baseDir)) {
        if (!dir.mkpath(baseDir)) {
            qDebug() << "Failed to create directory:" << baseDir;
            return QString();
        }
        qDebug() << "Directory created:" << baseDir;
    }
    QString planNme = SelectPlanBackend::getInstance()->getPlan();
    if(planNme == ""){
        planNme = "NA";
    }
    QString filePath = baseDir + "flightdata_" + planNme + "_"+ m_fileNameUUID+ ".mp4"; //+ "_" + FlightLogsAnalysis::getInstance()->getDate() + ".mp4";   //"/Recording_" + currentDateTime + ".mp4";//FlightLogsAnalysis::getInstance()->getDate() + "_" + startTime + ".mp4";
    qDebug() << "filePath created:" << filePath;
    return filePath;
}


QString LiveTracker::generateImageOutputFilePath() {
    QString baseDir = QDir::currentPath() + "/MissionScreenshots/";
    QDir dir;

    if (!dir.exists(baseDir)) {
        if (!dir.mkpath(baseDir)) {
            qDebug() << "Failed to create directory:" << baseDir;
            return QString();
        }
        qDebug() << "Directory created:" << baseDir;
    }

    QString planName = SelectPlanBackend::getInstance()->getPlan();
    if (planName.isEmpty()) {
        planName = "NA";
    }

    QString fileName = "flightdata_" + planName + "_" + m_fileNameUUID + ".png";
    QString filePath = baseDir + fileName;

    qDebug() << "Image file path created:" << filePath;
    return filePath;
}


QString LiveTracker::getOutputFilePath() {
    // Define the base filename path without directory creation
    QString planNme = SelectPlanBackend::getInstance()->getPlan();
    if(planNme == ""){
        planNme = "NA";
    }
    QString baseFileName = "flightdata_" ;
    // Output the filename path for debugging
    qDebug() << "filePath created:" << baseFileName;
    return baseFileName;
}


void LiveTracker::teledataTimerSlot()
{
    m_teleDataTimer->stop();
    tele_data();
    m_teleDataTimer->start(1000);
}
void LiveTracker::keepaliveTimerSlot()
{
    m_keepAliveTimer->stop();
    keep_alive();
    m_keepAliveTimer->start(2000);
}

void LiveTracker::teledataLogSaveTimerSlot()
{
    m_teleDataSaveTimer->stop();
    addTeledataToCSV();
    m_teleDataSaveTimer->start(1000);
}

void LiveTracker::setOfflineLogFlag(int offlineLogFlag){
    m_offlineLogFlag = offlineLogFlag;
    qDebug()<<"offlinelog"<<m_offlineLogFlag;
}

int LiveTracker::getOfflineLogFlag(){
    return m_offlineLogFlag;
}
void LiveTracker::setCsvFileHeader(){
    // set teledata csv file header
    m_csvTeleDataFile.open(QIODevice::ReadWrite);
    m_csvTeleDataFile.write("alt,bat,dir,lat,lon,mod,pit,rol,sat,vel,yaw,coveredDist,timestamp\n");
    if(m_checkStartTimeFlag == 0){
        m_startTime = QString::number(time(NULL));
    }
    m_checkStartTimeFlag = 1;
    m_csvTeleDataFile.close();
    // set flight data csv file header
    m_csvFlightDataFile.open(QIODevice::ReadWrite);
    m_csvFlightDataFile.write("timestamp,type,message,\n");
    m_csvFlightDataFile.close();
}

void LiveTracker::addTeledataToCSV()
{
    UIUpdater *uiupdrt =  UIUpdater::getInstance();
    QString alt,bat,dir,lat,lon,mod,pit,rol,sat,vel,yaw,timestamp,teleData,flightData,coveredDist;


    alt = QString::number(FlightStatestics::getInstance()->getFlightCurrentAltitudeInM());
    bat = QString::number(uiupdrt->getSystemBatteryVoltage());
    dir = QString::number(uiupdrt->getVFRHeadingValue());
    lat = QString::number(uiupdrt->getGPSLatitudeValue(),'f',15);
    lon = QString::number(uiupdrt->getGPSLongitudeValue(),'f',15);
    mod = QString::number( uiupdrt->getCustomModeValue());
    pit = QString::number(uiupdrt->getPitchValue());
    rol = QString::number(uiupdrt->getRollValue());
    sat = QString::number(uiupdrt->getGPSSatelliteVisibleValue());
    vel = QString::number(uiupdrt->getVFRGroundSpeedValue());
    yaw = QString::number(uiupdrt->getYawValue());
    coveredDist = QString::number(SettingsHandler::getInstance()->getCoveredDistance());

    timestamp = QString::number(time(NULL));

    m_endTime = timestamp;
    teleData = alt + "," + bat + "," + dir + "," + lat + "," + lon + "," + mod + "," + pit + "," + rol + "," + sat + "," + vel + "," + yaw  + "," + coveredDist + "," + timestamp +"\n";
    m_csvTeleDataFile.open(QIODevice::Append);
    m_csvTeleDataFile.write(teleData.toLocal8Bit());
    m_csvTeleDataFile.close();
}

void LiveTracker::addFlightLogToCSV(QString msg)
{
    QString timestamp,type,flightData;

    timestamp = QString::number(time(NULL));
    if(msg.contains("PreArm"))
        type = "WARN";
    else if(msg.contains("ERROR"))
        type = "ERROR";
    else
        type = "INFO";
    m_endTime = timestamp;
    flightData = timestamp +","+ type +","+ msg.replace(","," ")+"\n";
    m_csvFlightDataFile.open(QIODevice::Append);
    m_csvFlightDataFile.write(flightData .toLocal8Bit());
    m_csvFlightDataFile.close();
}
