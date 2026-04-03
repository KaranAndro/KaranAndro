#include "missionstatistics.h"
#include "mainwindowglobalcontext.h"
#include "qgeocoordinate.h"


double MissionStatistics::getMissionHomeLatitude()
{
    return m_missionHomeLatitude;
}

double MissionStatistics::getMissionHomeLongitude()
{
    return m_missionHomeLongitude;
}

MissionStatistics::MissionStatistics(QObject *parent) : QObject(parent)
{
}

MissionStatistics* MissionStatistics:: m_instance;

MissionStatistics* MissionStatistics::getInstance()
{
    if (MissionStatistics::m_instance == nullptr)
    {
        MissionStatistics::m_instance = new MissionStatistics(nullptr);
    }

    return MissionStatistics::m_instance;
}

void MissionStatistics::saveMissionStatistics(QString m_FilePath)
{
    //Remove file if already exist
    if(QFile::exists(m_FilePath))
    {
        QFile::remove(m_FilePath);
    }
    m_missionStatisticJsonObject = QJsonObject();
    rootObject2 = QJsonObject();
    rootObject3 = QJsonArray();

    emit savePlanFlag();

    QJsonObject m_missionStatisticJsonObject;

    m_missionStatisticJsonObject.insert("missionDefaultAltitude",SettingsHandler::getInstance()->getAltitudeInMeters());

    double defaultMissionAltitude;
    double defaultMissionTakeOffAlt;
    double defaultMissionLandAlt;
    double defaultMissionWPRadius;
    double defaultFenceArea;
    QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
    if(altUnit == "fts"){
        defaultMissionAltitude = SettingsHandler::getInstance()->convertFeetsIntoMeters(SettingsHandler::getInstance()->getFlightAltitude());
        defaultMissionTakeOffAlt = SettingsHandler::getInstance()->convertFeetsIntoMeters(SettingsHandler::getInstance()->getTakeOffAltitude());
        defaultMissionLandAlt = SettingsHandler::getInstance()->convertFeetsIntoMeters(SettingsHandler::getInstance()->getLandAltitude());
        defaultMissionWPRadius = SettingsHandler::getInstance()->convertFeetsIntoMeters(VehicleTypeManager::getInstance()->getWPRadius());
        defaultFenceArea = SettingsHandler::getInstance()->convertFeetsIntoMeters(SettingsHandler::getInstance()->getFenceArea());
    }
    else{
        defaultMissionAltitude = SettingsHandler::getInstance()->getFlightAltitude();
        defaultMissionTakeOffAlt = SettingsHandler::getInstance()->getTakeOffAltitude();
        defaultMissionLandAlt = SettingsHandler::getInstance()->getLandAltitude();
        defaultMissionWPRadius = VehicleTypeManager::getInstance()->getWPRadius();
        defaultFenceArea = SettingsHandler::getInstance()->getFenceArea();
    }
    SettingsHandler::getInstance()->getFlightSpeed();

    m_missionStatisticJsonObject.insert("missionDefaultAltitude", defaultMissionAltitude);

    m_missionStatisticJsonObject.insert("missionDefaultSpeed", SettingsHandler::getInstance()->getSpeedInMPS());
    m_missionStatisticJsonObject.insert("missionHomeLatitude",SettingsHandler::getInstance()->getHomeLatitude());
    m_missionStatisticJsonObject.insert("missionHomeLongitude", SettingsHandler::getInstance()->getHomeLongitude());
    m_missionStatisticJsonObject.insert("missionHomeAltitude", SettingsHandler::getInstance()->getHomeAltitude());
    m_missionStatisticJsonObject.insert("verticalMission", VerticalPlanGeneration::getInstance()->getVerticalPlanFlag());
    m_missionStatisticJsonObject.insert("verticalRularScaleMaxValue", VerticalPlanGeneration::getInstance()->getMaximumScaleAltitudeInMeters());
    m_missionStatisticJsonObject.insert("missionType", SettingsHandler::getInstance()->getMissionPlanType());
    m_missionStatisticJsonObject.insert("vehicleType", VehicleTypeManager::getInstance()->getVehicleType());

    m_missionStatisticJsonObject.insert("flightTime",MainWindowGlobalContext::getInstance()->model.calcTotalWaypointFlightTimewithRTL());

    m_missionStatisticJsonObject.insert("takeOffAltitude", defaultMissionTakeOffAlt);
    m_missionStatisticJsonObject.insert("landAltitude", defaultMissionLandAlt);
    QGeoCoordinate takeOffCoord = SettingsHandler::getInstance()->getTakeOffCoord();
    m_missionStatisticJsonObject.insert("takeOffLatitue",takeOffCoord.latitude());
    m_missionStatisticJsonObject.insert("takeOffLongitude",takeOffCoord.longitude());

    QGeoCoordinate extraCoord = SettingsHandler::getInstance()->getTakeoffEntryCoord();
    m_missionStatisticJsonObject.insert("extraPointLatitue",extraCoord.latitude());
    m_missionStatisticJsonObject.insert("extraPointLongitude",extraCoord.longitude());

    QGeoCoordinate landCoord = SettingsHandler::getInstance()->getLandCoord();
    m_missionStatisticJsonObject.insert("landLatitue",landCoord.latitude());
    m_missionStatisticJsonObject.insert("landLongitude",landCoord.longitude());

    QGeoCoordinate landAltCoord = SettingsHandler::getInstance()->getLandAltCoord();
    m_missionStatisticJsonObject.insert("landAltLatitue",landAltCoord.latitude());
    m_missionStatisticJsonObject.insert("landAltLongitude",landAltCoord.longitude());
    m_missionStatisticJsonObject.insert("wpCount",VerticalPlanGeneration::getInstance()->getWpNumber());
    m_missionStatisticJsonObject.insert("wpRadius",defaultMissionWPRadius);
    m_missionStatisticJsonObject.insert("fenceArea",defaultFenceArea);

    if( SettingsHandler::getInstance()->getMissionPlanType() == 0){
        m_missionStatisticJsonObject.insert("totalPlanDistance", MainWindowGlobalContext::getInstance()->model.getTotalPlanDistance());
    }
    else if(SettingsHandler::getInstance()->getMissionPlanType() == 2){
        m_missionStatisticJsonObject.insert("totalPlanDistance", VerticalPlanGeneration::getInstance()->getMaximumScaleAltitudeInMeters());
    }

    rootObject3.append(m_missionStatisticJsonObject);
    rootObject2.insert("missionStatistics",rootObject3);

    QJsonDocument doc1(rootObject2);
    QFile missionWaypointsJsonHandler(m_FilePath);
    missionWaypointsJsonHandler.open(QFile::WriteOnly);

    QByteArray encryptedData = FileEncryptor::getInstance()->encryptFile(doc1.toJson());

    missionWaypointsJsonHandler.write(encryptedData);

    missionWaypointsJsonHandler.close();
}


bool MissionStatistics:: readMissionStatistics(QString m_PlanName)
{
    m_PlanName = SelectPlanBackend::getInstance()->getPlanName() + "/MissionStatistics.json";
    //qDebug()<<"m_PlanName from readMissionStatistics"<<m_PlanName;
    QByteArray val;
    QFile file(m_PlanName); //+ "/MissionStatistics.json"
    emit missionEdit();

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
            return false;

        }
        QJsonObject jsonObj= doc.object();
        m_MissionStatArrayNew = jsonObj;

        if(jsonObj.size()<1)
        {
        }
        QJsonArray temp;

        temp = jsonObj.value("missionStatistics").toArray();
        m_defaultMissionAltitude = temp.at(0).toObject().value("missionDefaultAltitude").toDouble();
        m_defaultMissionSpeed = temp.at(0).toObject().value("missionDefaultSpeed").toDouble();
        m_turnaroundAngle = temp.at(0).toObject().value("turnaroundAngle").toDouble();
        m_turnaroundDistance = temp.at(0).toObject().value("turnaroundDistance").toDouble();
        m_missionHomeLatitude = temp.at(0).toObject().value("missionHomeLatitude").toDouble();
        m_missionHomeLongitude = temp.at(0).toObject().value("missionHomeLongitude").toDouble();
        m_homeAltitude =  temp.at(0).toObject().value("missionHomeAltitude").toDouble();
        m_verticalPlanFlag = temp.at(0).toObject().value("verticalMission").toDouble();
        m_verticalPlanMaxAlt = temp.at(0).toObject().value("verticalRularScaleMaxValue").toDouble();
        m_missionType = temp.at(0).toObject().value("missionType").toInt();
        int wpCount = temp.at(0).toObject().value("wpCount").toInt();
        m_takeOffalt = temp.at(0).toObject().value("takeOffAltitude").toDouble();
        m_landalt = temp.at(0).toObject().value("landAltitude").toDouble();
        m_wpRadius = temp.at(0).toObject().value("wpRadius").toInt();
        m_fenceArea = temp.at(0).toObject().value("fenceArea").toDouble();

        double takeOffLat, takeOffLng;
        takeOffLat = temp.at(0).toObject().value("takeOffLatitue").toDouble();
        takeOffLng = temp.at(0).toObject().value("takeOffLongitude").toDouble();

        m_flightTime= temp.at(0).toObject().value("flightTime").toString();

        double landLat, landLng;
        landLat = temp.at(0).toObject().value("landLatitue").toDouble();
        landLng = temp.at(0).toObject().value("landLongitude").toDouble();

        double landAltLat, landAltLng;
        landAltLat = temp.at(0).toObject().value("landAltLatitue").toDouble();
        landAltLng = temp.at(0).toObject().value("landAltLongitude").toDouble();

        double extraptLat,  extraptLng;
        extraptLat = temp.at(0).toObject().value("extraPointLatitue").toDouble();
        extraptLng = temp.at(0).toObject().value("extraPointLongitude").toDouble();

        QGeoCoordinate takeOffCoord(takeOffLat, takeOffLng);
        QGeoCoordinate extraCoord(extraptLat, extraptLng);
        QGeoCoordinate landCoord(landLat, landLng);
        QGeoCoordinate landAltCoord(landAltLat, landAltLng);
        m_geofenceMargin = temp.at(0).toObject().value("geoFenceMargin").toDouble();

        if(m_vehicleType == "Plane" || m_vehicleType == "QuadPlane")
        {
            m_overshootTop = temp.at(0).toObject().value("OvershootTop").toDouble();
            m_overshootBottom = temp.at(0).toObject().value("OvershootBottom").toDouble();
            m_leadInTop = temp.at(0).toObject().value("LeadInTop").toDouble();
            m_leadInBottom = temp.at(0).toObject().value("LeadInBottom").toDouble();
        }

        QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
        if(altUnit == "fts"){
            double defaultMissionAltitude = SettingsHandler::getInstance()->convertMetersIntoFeets(altUnit,m_defaultMissionAltitude);
            m_defaultMissionAltitude = (double)defaultMissionAltitude;

            double defaultMissionTakeOffAlt = SettingsHandler::getInstance()->convertMetersIntoFeets(altUnit,m_takeOffalt);
            m_takeOffalt = (double)defaultMissionTakeOffAlt;

            double defaultMissionLandAlt = SettingsHandler::getInstance()->convertMetersIntoFeets(altUnit,m_landalt);
            m_landalt = (double)defaultMissionLandAlt;

            double defaultMissionWpRadius = SettingsHandler::getInstance()->convertMetersIntoFeets(altUnit,m_wpRadius);
            m_wpRadius = (double)defaultMissionWpRadius;

            double turnaroundDistances = SettingsHandler::getInstance()->convertMetersIntoFeets(altUnit,m_turnaroundDistance);
            m_turnaroundDistance = (double)turnaroundDistances;

            double verticalPlanMaxAlt = SettingsHandler::getInstance()->convertMetersIntoFeets(altUnit,m_verticalPlanMaxAlt);
            m_verticalPlanMaxAlt = (double)verticalPlanMaxAlt;

            double fenceArea = SettingsHandler::getInstance()->convertMetersIntoFeets(altUnit,m_fenceArea);
            m_fenceArea = (double)fenceArea;
        }

        m_surveyAltitude = m_defaultMissionAltitude;
        SettingsHandler::getInstance()->setMissionPlanType(m_missionType);
        SettingsHandler::getInstance()->setFlightAltitude(m_defaultMissionAltitude);
        SettingsHandler::getInstance()->setFlightSpeed(m_defaultMissionSpeed);
        SettingsHandler::getInstance()->setHomeLatLongAlt(m_missionHomeLatitude,m_missionHomeLongitude,m_homeAltitude);
        SettingsHandler::getInstance()->setCameraTriggAtDistance(m_survayCamTriggFlag);

        SettingsHandler::getInstance()->setPlaneFlightMinSpeed(m_planeMinSpeed);
        SettingsHandler::getInstance()->setPlaneFlightMaxSpeed(m_planeMaxSpeed);
        SettingsHandler::getInstance()->setVehicleTypeFromMissionStat(m_vehicleType);
        VehicleTypeManager::getInstance()->setVehicleType();
        VehicleTypeManager::getInstance()->setWPRadiusParam(m_wpRadius);
        SettingsHandler::getInstance()->setTakeOffAltitude(m_takeOffalt);
        SettingsHandler::getInstance()->setLandAltitude(m_landalt);
        SettingsHandler::getInstance()->setTakeOffCoord(takeOffCoord,extraCoord);
        SettingsHandler::getInstance()->setLandCoord(landCoord);
        SettingsHandler::getInstance()->setLandAltCoord(landAltCoord);
        VehicleTypeManager::getInstance()->setInitialIndex(1);
        SettingsHandler::getInstance()->setFenceArea(m_fenceArea);


        VerticalPlanGeneration::getInstance()->setVerticalPlanFlag(m_verticalPlanFlag);
        VerticalPlanGeneration::getInstance()->setMaximumScaleAltitude(m_verticalPlanMaxAlt);

        m_missionStatObj = temp.at(0).toObject();

        return true;
    }
    else{
        m_PlanName = SelectPlanBackend::getInstance()->getPlanName() + "/Mission.json";
        QByteArray val;
        QJsonArray jsonArray;
        QFile file(m_PlanName);
        if(file.exists())
        {
            QByteArray val;
            file.open(QIODevice::ReadOnly);
            val = file.readAll();
            file.close();

            QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(val);

            QJsonParseError jspe{};
            const QJsonDocument doc = QJsonDocument::fromJson(decryptedData, &jspe);
            if (!doc.isNull())
            {
                QJsonObject jsonObj = doc.object();
                m_MissionStatArrayNew = jsonObj;
                QJsonArray temp =  jsonObj.value("waypoints").toArray();

                for (int i=0; i < temp.size(); i++)
                {
                    if(i == 0)
                    {
                        m_missionHomeLatitude = temp.at(i).toObject().value("lat").toDouble();
                        m_missionHomeLongitude = temp.at(i).toObject().value("lon").toDouble();
                        m_defaultMissionSpeed = temp.at(i).toObject().value("speed").toDouble();
                        m_defaultMissionAltitude = m_homeAltitude = temp.at(i).toObject().value("alt").toDouble();
                        SettingsHandler::getInstance()->setMissionPlanType(0);
                        SettingsHandler::getInstance()->setFlightAltitude(m_defaultMissionAltitude);
                        SettingsHandler::getInstance()->setFlightSpeed(m_defaultMissionSpeed);
                        SettingsHandler::getInstance()->setHomeLatLongAlt(m_missionHomeLatitude,m_missionHomeLongitude,m_homeAltitude);
                    }
                    QJsonObject m_tempMissionStats;
                    m_missionStatisticJsonObject.insert("missionType", SettingsHandler::getInstance()->getMissionPlanType());
                    m_missionStatisticJsonObject.insert("missionDefaultAltitude",SettingsHandler::getInstance()->getAltitudeInMeters());
                    m_missionStatisticJsonObject.insert("missionDefaultSpeed", SettingsHandler::getInstance()->getSpeedInMPS());
                    m_missionStatisticJsonObject.insert("missionHomeLatitude",SettingsHandler::getInstance()->getHomeLatitude());
                    m_missionStatisticJsonObject.insert("missionHomeLongitude", SettingsHandler::getInstance()->getHomeLongitude());
                    m_missionStatisticJsonObject.insert("missionHomeAltitude", SettingsHandler::getInstance()->getHomeAltitude());
                    m_missionStatObj = m_missionStatisticJsonObject;
                    break;
                }

                return true;
            }
            else
            {
                qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
                return false;
            }
        }
    }
}

double MissionStatistics:: getMissionSpeed(){
    return m_missionSpeed;
}

double MissionStatistics::getTakeoffAlt(){
    return m_takeOffalt;
}
double MissionStatistics::getLandAlt(){
    return m_landalt;
}
int MissionStatistics:: getMissionType(){
    return m_missionType;
}
void MissionStatistics :: setEditPlanFlag(int editPlanFlag){
    m_editPlanFlag = editPlanFlag;
}

int MissionStatistics :: getEditPlanFlag(){
    return m_editPlanFlag;
}
