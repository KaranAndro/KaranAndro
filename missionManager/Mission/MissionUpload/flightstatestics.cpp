#include "flightstatestics.h"
#include "mainwindowglobalcontext.h"
#include "RPAConf/uiupdater.h"


#include <QDir>
#include <qdir.h>

FlightStatestics::FlightStatestics(QObject *parent) : QObject(parent)
{
}
FlightStatestics* FlightStatestics::m_instance;
FlightStatestics* FlightStatestics::getInstance()
{
    if (FlightStatestics::m_instance == nullptr)
    {
        FlightStatestics::m_instance = new FlightStatestics(nullptr);
    }
    return FlightStatestics::m_instance;
}
void FlightStatestics::updateCompletedPlanStatus(QString planName)
{
    QByteArray val;
    QString fileName = planName +"/planConfiguration.json";
    QFile file(fileName);
    file.open(QIODevice::ReadOnly);
    val = file.readAll();
    file.close();
    QJsonObject rootObjectnew;
    QJsonArray rootObjectnew1;

    QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(val);

    QJsonParseError jspe{};
    const QJsonDocument doc = QJsonDocument::fromJson(decryptedData, &jspe);
    if (doc.isNull())
    {
        qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
    }
    QJsonObject jsonObj = doc.object();
    QJsonArray jsonArray = jsonObj.value("projectDetails").toArray();


    for (int i=0; i < jsonArray.size(); i++)
    {
        if(i!=1 && jsonArray.size()>=1)
        {
            QJsonObject temp =  jsonArray.at(i).toObject();
            QJsonObject m_PlanDetails;
            m_PlanDetails.insert("projectName",temp.value("projectName").toString());
            m_PlanDetails.insert("planName", temp.value("planName").toString());
            m_PlanDetails.insert("dateTime",temp.value("dateTime").toString());
            m_PlanDetails.insert("clientName", temp.value("clientName").toString());
            m_PlanDetails.insert("planCompletedStatus",1);


            rootObjectnew1.append(m_PlanDetails);

        }
    }

    QFile file1(planName +"/planConfiguration.json");
    file1.open(QFile::WriteOnly);

    rootObjectnew.insert("projectDetails",rootObjectnew1);
    QJsonDocument doc1(rootObjectnew);

     QByteArray encryptedData = FileEncryptor::getInstance()->encryptFile(doc1.toJson());

    file1.write(encryptedData);
    file1.close();
}

QString FlightStatestics::getPlanCreationDateTime(QString planName)
{
    QByteArray val;
    QString fileName = planName +"/planConfiguration.json";
    QFile file(fileName);
    file.open(QIODevice::ReadOnly);
    val = file.readAll();
    file.close();

    QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(val);

    QJsonParseError jspe{};
    const QJsonDocument doc = QJsonDocument::fromJson(decryptedData, &jspe);
    if (doc.isNull())
    {
        qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
    }
    QJsonObject jsonObject = doc.object();
    QJsonArray jsonArray = jsonObject.value("projectDetails").toArray();

    for (int i=0; i < jsonArray.size(); i++)
    {
        m_planConfigObj = jsonArray.at(i).toObject();
        if(i!=1 && jsonArray.size()>=1)
        {
            QJsonObject temp =  jsonArray.at(i).toObject();
            return temp.value("dateTime").toString();
        }
    }
    return nullptr;
}


QString FlightStatestics::getMissionVehicleType(QString planName)
{
    QByteArray val;
    QJsonArray jsonArray;
    QFile file(planName+ "/MissionStatistics.json");
    QString vehicleType = LocalStrings::getInstance()->getLocalTextValue("quadCopter");
    if(file.exists())
    {
        file.open(QIODevice::ReadOnly);
        val = file.readAll();
        file.close();
        QJsonParseError jspe{};

        QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(val);

        const QJsonDocument doc = QJsonDocument::fromJson(decryptedData, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;

        }
        QJsonObject jsonObj = doc.object();
        QJsonArray jsonArray = jsonObj.value("missionStatistics").toArray();

        if(jsonArray.size()<1)
        {
        }
        QJsonObject temp;

        temp = jsonArray.at(0).toObject();
        vehicleType = temp.value("vehicleType").toString();
    }

    if(vehicleType == ""){
        vehicleType = LocalStrings::getInstance()->getLocalTextValue("quadCopter");
    }

    return vehicleType;
}



int FlightStatestics::isPlanCompleted(QString planName)
{
    QByteArray val;
    QString fileName = planName +"/planConfiguration.json";
    QFile file(fileName);
    file.open(QIODevice::ReadOnly);
    val = file.readAll();
    file.close();

    QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(val);

    QJsonParseError jspe{};
    const QJsonDocument doc = QJsonDocument::fromJson(decryptedData, &jspe);
    if (doc.isNull())
    {
        qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
    }
    QJsonObject jsonObject = doc.object();
    QJsonArray jsonArray = jsonObject.value("projectDetails").toArray();
    for (int i=0; i < jsonArray.size(); i++)
    {
        if(i!=1 && jsonArray.size()>=1)
        {
            QJsonObject temp =  jsonArray.at(i).toObject();
            return temp.value("planCompletedStatus").toInt();
        }
    }
    return 0;
}

int FlightStatestics::isAllProjectFilePresent(QString planName)
{
    QFileInfo f_info;
    f_info.setFile(planName +"/Mission.json");
    if( !f_info.exists() || !(f_info.size() > 0))
        return 0;
    return 1;

    f_info.setFile(planName +"/planConfiguration.json");
    if( !f_info.exists() || !(f_info.size() > 0))
        return 0;
    return 1;

    f_info.setFile(planName +"/Assets/planMap.png");
    if( !f_info.exists() || !(f_info.size() > 0))
        return 0;
    return 1;
}

double FlightStatestics::calculateDistanceBetweenTwoGeoLocation(double sourceLatitude,double sourceLongitude,double destinationLatitude,double destinationLongitude)
{
    float latitudeStart, latitudeEnd, longitudeStart, longitudeEnd, calcLatitude, calcLongitude;
    latitudeStart =  qDegreesToRadians(sourceLatitude);
    latitudeEnd = qDegreesToRadians(destinationLatitude);
    longitudeStart = qDegreesToRadians(sourceLongitude);
    longitudeEnd = qDegreesToRadians(destinationLongitude);
    calcLatitude = latitudeEnd - latitudeStart;
    calcLongitude = longitudeEnd - longitudeStart;
    /* Get distance in kilometers */
    float a = (float) (sin(calcLatitude * 0.5f) * sin(calcLatitude * 0.5f)
                       + cos(latitudeStart) * cos(latitudeEnd) * sin(calcLongitude * 0.5f)
                             * sin(calcLongitude * 0.5f));
    float points = (2.0f * atan2(sqrt(a), sqrt(1 - a)));
    return((float) (_GP_EARTH_RADIUS_ * points)); //Distance in KMS
}

double FlightStatestics::calculateTotalFlightTime(QString fileName)
{
    QByteArray val;
    m_ToatlFlightCalculatedTime = 0;// it's in seconds
    QFile file(fileName);
    file.open(QIODevice::ReadOnly);
    val = file.readAll();
    FileEncryptor *decryptor = FileEncryptor::getInstance();
    QByteArray decryptedData = decryptor->decryptFile(val);
    file.close();
    QJsonParseError jspe{};
    const QJsonDocument doc = QJsonDocument::fromJson(decryptedData, &jspe);
    if (doc.isNull())
    {
        qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        return 0;
    }
    QJsonObject jsonObj = doc.object();//doc.array();
    double latitude = 0;
    double longitude = 0;
    double altitude = 0 ;
    double speed = 0;
    double distanceInKM = 0;
    double finalDistanceMeters = 0;
    QJsonArray jsonArray = jsonObj.value("waypoints").toArray();

    for (int i=0; i < jsonArray.size(); i++)
    {
        QJsonObject temp =  jsonArray.at(i).toObject();
        if(i == 0)
        {
            latitude = temp.value("lat").toDouble();
            longitude = temp.value("lon").toDouble();
            speed = temp.value("speed").toDouble();
        }
        distanceInKM = this->calculateDistanceBetweenTwoGeoLocation(latitude,longitude,temp.value("lat").toDouble(),temp.value("lon").toDouble());
        double distanceIntoMeters = (distanceInKM * 1000) ;

        //            qDebug() << "Distabnce into meters" << distanceIntoMeters;
        double tempAltitude = temp.value("altitude").toDouble(); // previous altitude - current altitude
        speed = temp.value("speed").toDouble();

        double actualAltitude = abs(altitude - tempAltitude);
        finalDistanceMeters = distanceIntoMeters + actualAltitude;

        if((finalDistanceMeters>0) && (speed>0))
            m_ToatlFlightCalculatedTime += (finalDistanceMeters / speed);

        latitude = temp.value("lat").toDouble();
        longitude = temp.value("lon").toDouble();
        altitude = temp.value("alt").toDouble();
        if(altitude > 1)
        {
            m_Altitude = altitude;
        }
        if(speed > 1)
        {
            m_speed = speed;
        }
        m_ToatlFlightCalculatedDistance = finalDistanceMeters; //  final distance into meters
    }
    return m_ToatlFlightCalculatedTime; // time in seconds
}

QString FlightStatestics::getFlightApproximateTime(QString planName)
{

    QString m_planName;
    m_planName = planName + "/MissionStatistics.json";
    QByteArray val;
    QFile file(m_planName);

    if(file.exists())
    {
        file.open(QIODevice::ReadOnly);
        val = file.readAll();
        file.close();

        FileEncryptor *decryptor = FileEncryptor::getInstance();
        QByteArray decryptedData = decryptor->decryptFile(val);

        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(decryptedData, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;

        }
        QJsonObject jsonObj= doc.object();
        m_MissionStatArrayNew = jsonObj;

        if(jsonObj.size()<1)
        {
        }
        QJsonArray temp;

        temp = jsonObj.value("missionStatistics").toArray();

        QString time= temp.at(0).toObject().value("flightTime").toString();

        return time;

    }

}

QString FlightStatestics::getLatestPlanIcon(QString projectName)
{
    QDirIterator directories(projectName, QDir::Dirs | QDir::NoSymLinks | QDir::NoDotAndDotDot/*, QDirIterator::Subdirectories*/);
    QDateTime date;
    QDateTime tempDate;
    QString tempPlanName = "";
    QString dateFormat = "yyyy-MM-dd hh:mm";
    if(directories.hasNext())
    {
        directories.next();
        tempDate = QDateTime::fromString(this->getPlanCreationDateTime(directories.filePath()),dateFormat) ;
        tempPlanName = directories.filePath();
    }
    while(directories.hasNext())
    {
        directories.next();
        QString fmt = "yyyy-MM-dd hh:mm";
        date = QDateTime::fromString(this->getPlanCreationDateTime(directories.filePath()),fmt) ;

        if(tempDate < date)
        {
            tempDate = date;
            tempPlanName = directories.filePath();
        }
    }

    return  tempPlanName;
}

// get covered distance from flightstart time and flight speed
double  FlightStatestics::getFlightCoveredDistance(int flightTime)
{

    if(flightTime == 1){
        m_flightCoveredDistance = 0;
        m_previousLocationLatitude = UIUpdater::getInstance()->getGPSLatitudeValue();
        m_PrevioueLocationLongitude =  UIUpdater::getInstance()->getGPSLongitudeValue();
        m_currentLocationLatitude = UIUpdater::getInstance()->getGPSLatitudeValue();
        m_currentLocationLongitude =  UIUpdater::getInstance()->getGPSLongitudeValue();
    }

    m_currentLocationLatitude = UIUpdater::getInstance()->getGPSLatitudeValue();
    m_currentLocationLongitude = UIUpdater::getInstance()->getGPSLongitudeValue();

    double  calcDistance = calculateDistanceBetweenTwoGeoLocation(m_previousLocationLatitude,m_PrevioueLocationLongitude, m_currentLocationLatitude,m_currentLocationLongitude);

    m_flightCoveredDistance += (calcDistance * 1000);

    m_previousLocationLatitude = m_currentLocationLatitude;
    m_PrevioueLocationLongitude = m_currentLocationLongitude;

    int altUnit = SettingsHandler::getInstance()->getDistanceUnit();
    if(altUnit == 0){
        return  m_flightCoveredDistance; // distance in meters
    }
    else if(altUnit == 1){
        double flightCoveredDistanceInfeets =   SettingsHandler::getInstance()->convertMetersIntoFeets("fts", m_flightCoveredDistance );
        return  flightCoveredDistanceInfeets;   // distance in feet
    }
    return 0;
}

QString FlightStatestics::remarkStatusString(QString planName){

    QFile resumeMissionJfile(planName+ "/ResumeMission.json");

    if(QFileInfo(resumeMissionJfile).exists()){
        return "Yes";
    }
    else{
        return "No";
    }

}

QString FlightStatestics::getMisssionType(QString planName)
{
    QByteArray val;
    QJsonArray jsonArray;
    QFile file(planName+ "/MissionStatistics.json"); //+ "/MissionStatistics.json"
    int m_missionType = 0;
    if(file.exists())
    {
        file.open(QIODevice::ReadOnly);
        val = file.readAll();
        file.close();

        QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(val);

        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(decryptedData, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;

        }
        QJsonObject jsonObject = doc.object();
        QJsonArray jsonArray = jsonObject.value("missionStatistics").toArray();

        if(jsonArray.size()<1)
        {
        }
        QJsonObject temp;

        temp = jsonArray.at(0).toObject();
        if(temp  .value("verticalMission").toInt() == 1){
            m_missionType = 6;
        }
        else {
            m_missionType = temp  .value("missionType").toInt();
        }
    }
    qDebug()<<"m="<<m_missionType;
    QString planType = "";
    if(m_missionType==0){
        planType="Waypoint";
    }

    return planType;
}

qint64  FlightStatestics::getTimeStampSec(qint64 flightTime)
{

    if(flightTime > 0)
        return (QDateTime::currentMSecsSinceEpoch() - flightTime)/1000;
    return (QDateTime::currentMSecsSinceEpoch()/1000);
}

QString  FlightStatestics::getFlightCoveredTime(double flightTime)
{
    QString time = QDateTime::fromTime_t(flightTime).toUTC().toString("hh:mm:ss");
    return  time;
}

double FlightStatestics::getFlightCurrentAltitude()
{
    m_currAlt = 0;
    double currentGPSAlt = UIUpdater::getInstance()->getRelativeAltitudeValue();
    int altUnit = SettingsHandler::getInstance()->getDistanceUnit();

    if(altUnit == 0)
    {
        m_currAlt = currentGPSAlt * 0.001 ; // currentGPSAlt is in mm
        emit currMissionAltitudeChanged();
        return m_currAlt;    // missionAltitudeis in meter
    }
    else if(altUnit == 1)
    {
        m_currAlt = currentGPSAlt * 0.00328084;
        emit currMissionAltitudeChanged();
        return m_currAlt;    // missionAltitudeis in feet
    }
    emit currMissionAltitudeChanged();
    return m_currAlt;
}

double FlightStatestics::getFlightCurrentAltitudeInM()
{
    double missionAltitude = 0;
    double currentGPSAlt = UIUpdater::getInstance()->getRelativeAltitudeValue();
    missionAltitude = currentGPSAlt * 0.001 ; // currentGPSAlt is in mm
    return missionAltitude;    // missionAltitudeis in meter
}
