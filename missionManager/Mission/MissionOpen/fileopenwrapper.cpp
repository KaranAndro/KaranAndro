#include "fileopenwrapper.h"
#include "mainwindowglobalcontext.h"

FileOpenWrapper::FileOpenWrapper(QObject *parent) : QObject(parent)
{

}
void FileOpenWrapper::readFileName(QString fileName)
{
    fileName.replace("file://","");
    m_fileName = fileName;
}


void FileOpenWrapper::readGeofenceFileName(QString fileName)
{
    fileName.replace("file://","");
    m_geofenceFileName = fileName;
}

void FileOpenWrapper::readGeneralSettingsFile(QString fileName)
{
    QFile file(fileName);
    file.open(QIODevice::ReadOnly | QIODevice::Text);
    QByteArray val;
    val = file.readAll();
    file.close();
    QJsonParseError jspe{};
    const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
    if (doc.isNull())
    {
        qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        return;
    }
    QJsonObject jsonObject = doc.object();
    m_generalSettObj.empty();
    m_generalSettObj = jsonObject;
}

void FileOpenWrapper::readPlanConfigFile(QString fileName)
{
    QFile file(fileName);
    file.open(QIODevice::ReadOnly | QIODevice::Text);
    QByteArray val;
    val = file.readAll();
    file.close();
    QJsonParseError jspe{};
    const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
    if (doc.isNull())
    {
        qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        return;
    }
    QJsonObject jsonObj = doc.object();
    m_planConfigObj.empty();
    m_planConfigObj = jsonObj;
}

bool FileOpenWrapper::readJsonFile()
{
    QByteArray val;
    QFile file(m_fileName);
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
    QJsonObject jsonObj = doc.object();//doc.array();
    m_missionCoordObjFinal = jsonObj;
    m_OpenPath.clear();
    m_missionCoordObj.empty();
    QJsonArray jsonArray  =  jsonObj.value("waypoints").toArray();
    for (int i=0; i < jsonArray.size(); i++)
    {
        {
            m_missionCoordObj.append(jsonArray.at(i).toObject());
            QJsonObject temp =  jsonArray.at(i).toObject();
            MyListItem it;
            double latitude = temp.value("lat").toDouble();
            double longitude = temp.value("lon").toDouble();
            int cameraAction = temp.value("cameraAction").toInt();
            int objectDrop = temp.value("objectDropAction").toInt();
            double altitude = temp.value("alt").toDouble();
            double speed = temp .value("speed").toDouble();
            int gimbalAction = temp .value("gimbalStatus").toInt();
            int doDelayAction = temp .value("delayStatus").toDouble();
            int CoordType = temp .value("coordType").toInt();
            if(cameraAction == 1)
            {
                SettingsHandler::getInstance()->setCameraAction(1);
                it.setCameraAction(QString::number(cameraAction));
            }
            if(objectDrop == 1){
                SettingsHandler::getInstance()->setObjectDropAction(1);
                it.setObjectDropAction(QString::number(objectDrop));
            }
            if(gimbalAction == 1)
            {
                SettingsHandler::getInstance()->setGimbalAction(1);
                double pitch = temp .value("gimbalPitch").toDouble();
                double yaw = temp .value("gimbalYaw").toDouble();
                double roll = temp .value("gimbalRoll").toDouble();

                it.setGimbalPitch(QString::number(pitch,'f',6));
                it.setGimbalYaw(QString::number(yaw,'f',6));
                it.setGimbalRoll(QString::number(roll,'f',6));
            }
            if(doDelayAction == 1)
            {
                SettingsHandler::getInstance()->setDoDelayAction(1);
                double delaySeconds = temp .value("delaySeconds").toDouble();
                it.setDoDelay(QString::number(delaySeconds,'f',6));
            }
            it.setLatitude(QString::number(latitude,'f', 15));
            it.setLongitude(QString::number(longitude,'f',15));
            it.setAltitude(QString::number(altitude,'f',6), SettingsHandler::getInstance()->getDistanceUnit());
            it.setMissionSpeed(QString::number(speed,'f',6), SettingsHandler::getInstance()->getSpeedUnit());
            it.setCoordType(QString::number(CoordType));
            m_OpenPath << it;
        }
    }
    FileMissionOpen::getInstance()->m_OpenPath.clear();
    FileMissionOpen::getInstance()->m_OpenPath.append(m_OpenPath);
    return true;
}

bool FileOpenWrapper::readGeofenceJsonFile()
{
    QByteArray val;
    if(!QFileInfo(m_geofenceFileName).exists())
    {
        m_geofenceFileName.replace("DGCAfence.json","Geofence.json");
    }
    QFile file(m_geofenceFileName);
    file.open(QIODevice::ReadOnly);
    val = file.readAll();
    file.close();

    m_openGeofencePath.clear();
    m_geofenceCoordObj.empty();

    QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(val);

    QJsonParseError jspe{};
    const QJsonDocument doc = QJsonDocument::fromJson(decryptedData, &jspe);
    if (doc.isNull())
    {
        qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        return false;
    }
    QJsonObject jsonObject  = doc.object();
    m_GlobalGeofenceCord = jsonObject;
    QJsonArray jsonArray = jsonObject.value("geofence").toArray();


    for (int i=0; i < jsonArray.size(); i++)
    {
        m_geofenceCoordObj.append(jsonArray.at(i).toObject());

        QJsonObject temp =  jsonArray.at(i).toObject();
        GeofenceData polygon;
        double fenceLatitude = temp.value("lat").toDouble();
        double fenceLongitude = temp.value("lon").toDouble();
        double fenceAltitude = temp.value("alt").toDouble();

        polygon.setFenceLatitude(QString::number(fenceLatitude,'f',15));
        polygon.setFenceLongitude(QString::number(fenceLongitude,'f',15));
        polygon.setFenceAltitude(QString::number(fenceAltitude,'f',6));
        m_openGeofencePath << polygon;


        QGeoCoordinate coord(fenceLatitude, fenceLongitude);
    }
    FileMissionOpen::getInstance()->m_openGeofencePath.clear();
    FileMissionOpen::getInstance()->m_openGeofencePath.append(m_openGeofencePath);

    return true;
}
