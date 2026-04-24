#include "mylistmodel.h"
#include "mainwindowglobalcontext.h"


MyListModel::MyListModel(QObject *parent) : QAbstractListModel(parent)
{

}

bool MyListModel:: addAsset(QGeoCoordinate coord,
                           const QString &altitude,
                           const QString &speed,
                           const QString &name,
                           const QString &gimbalPitch,
                           const QString &gimbalYaw,
                           const QString &gimbalRoll,
                           const QString &hoverTime,
                           const QString &coordType,
                           const QString &cameraAction,
                           const QString &objectDrop)
{
    getListCount();
    m_globalIndex++;

    auto it =
        std::find_if(myList.begin(), myList.end(),
                     [&](MyListItem const& obj)
                     {
                         return obj.getLatitude() == name;
                     } );
    if(it != myList.end()){
        //append
        int row = it - myList.begin();
        QModelIndex ix = index(row);

        return  setData(ix, QVariant::fromValue(coord), LongitudeRole)  ;
    }
    else{
        return createAsset(coord, altitude, speed, name,gimbalPitch,gimbalYaw,gimbalRoll,hoverTime, coordType,cameraAction,objectDrop);
    }
}


bool MyListModel::addHomeAsset(QGeoCoordinate coord,
                               const QString &altitude,
                               const QString &speed,
                               const QString &name,
                               const QString &gimbalPitch,
                               const QString &gimbalYaw,
                               const QString &gimbalRoll,
                               const QString &hoverTime,
                               const QString &coordType,
                               const QString &cameraAction,
                               const QString &objectDrop)
{
    if(m_globalIndex == 0){
        auto it =
            std::find_if(myList.begin(), myList.end(),
                         [&](MyListItem const& obj)
                         {
                             return obj.getLatitude() == name;
                         } );
        if(it != myList.end()){
            //append
            int row = it - myList.begin();
            QModelIndex ix = index(row);
            return  setData(ix, QVariant::fromValue(coord), LongitudeRole);
        }
        else{
            return createAsset(coord, altitude,speed, name ,gimbalPitch,gimbalYaw,gimbalRoll,hoverTime,coordType,cameraAction,objectDrop);
        }
        m_globalIndex++;
    }
    return false;
}

bool MyListModel::createAsset(QGeoCoordinate coord,
                              const QString &altitude,
                              const QString &speed,
                              const QString &name,
                              const QString &gimbalPitch,
                              const QString &gimbalYaw,
                              const QString &gimbalRoll,
                              const QString &hoverTime,
                              const QString &coordType,
                              const QString &cameraAction,
                              const QString &objectDrop)
{
    Q_UNUSED(name);
    beginInsertRows(QModelIndex(), rowCount(), rowCount());
    MyListItem it;
    it.setLatitude(QString::number(coord.latitude(),'f',15));
    it.setLongitude(QString::number(coord.longitude(),'f',15));
    it.setAltitude(altitude, SettingsHandler::getInstance()->getDistanceUnit());
    it.setIndex(QString::number(m_globalIndex));
    it.setMissionSpeed(speed, SettingsHandler::getInstance()->getSpeedUnit());
    it.setGimbalPitch(gimbalPitch);
    it.setGimbalYaw(gimbalYaw);
    it.setGimbalRoll(gimbalRoll);
    it.setDoDelay(hoverTime);
    it.setCoordType(coordType);
    it.setCameraAction(cameraAction);
    it.setObjectDropAction(objectDrop);
    myList << it;
    endInsertRows();
    return true;
}

void MyListModel::refreshListModel(int index,
                                   QGeoCoordinate coord,
                                   const QString &altitude,
                                   const QString &speed,
                                   const QString &name,
                                   const QString &gimbalPitch,
                                   const QString &gimbalYaw,
                                   const QString &gimbalRoll,
                                   const QString &hoverTime,
                                   const QString &coordType,
                                   const QString &cameraAction,
                                   const QString &objectDrop)
{
    Q_UNUSED(name);
    MyListItem it;
    it.setLatitude(QString::number(coord.latitude(),'f',15));
    it.setLongitude(QString::number(coord.longitude(),'f',15));
    it.setAltitude(altitude, SettingsHandler::getInstance()->getDistanceUnit());
    it.setIndex(QString::number(index ));
    it.setMissionSpeed(speed, SettingsHandler::getInstance()->getSpeedUnit());
    it.setGimbalPitch(gimbalPitch);
    it.setGimbalYaw(gimbalYaw);
    it.setGimbalRoll(gimbalRoll);
    it.setDoDelay(hoverTime);
    it.setCoordType(coordType);
    it.setCameraAction(cameraAction);
    it.setObjectDropAction(objectDrop);
    myList.replace(index,it);
    emit modelDataChanged();
}

void MyListModel::removeAssetAtIndex(int index)
{
    beginRemoveRows(QModelIndex(), index, index);
    myList.removeAt(index);
    m_globalIndex--;
    endRemoveRows();
    emit modelDataChanged();
}

int MyListModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;
    return myList.size();
}


bool MyListModel::setData(const QModelIndex &index, const QVariant &value, int role)
{
    if (!hasIndex(index.row(), index.column(), index.parent()) || !value.isValid())
        return false;

    MyListItem &item = myList[index.row()];
    if (role == LongitudeRole) item.m_longitude = value.toString();
    else if (role == LatitudeRole) item.m_latitude = value.toString();
    else if (role == AltitudeRole) item.m_missionAltitude = value.toString();
    else if(role == IndexRole) item.m_index = value.toString();
    else if(role == SpeedRole) item.m_missionSpeed = value.toString();
    else if(role == GimbalPitch) item.m_gimbalPitch = value.toString();
    else if(role == GimbalYaw) item.m_gimbalYaw = value.toString();
    else if(role == GimbalRoll) item.m_gimbalRoll = value.toString();
    else if(role == coordType) item.m_coordType = value.toString();
    else if(role == CameraAction) item.m_cameraAction = value.toString();
    else if(role == ObjectDropAction) item.m_objectDrop = value.toString();

    else return false;
    return true ;
}


QVariant MyListModel::data(const QModelIndex &index, int role) const
{
    if (!hasIndex(index.row(), index.column(), index.parent()))
        return {};
    const MyListItem &item = myList.at(index.row());
    if (role == LongitudeRole)
        return item.m_longitude;
    if (role == LatitudeRole)
        return item.m_latitude;
    if (role == AltitudeRole)
        return item.m_missionAltitude;
    if (role == IndexRole)
        return item.m_index;
    if (role == SpeedRole)
        return item.m_missionSpeed;
    if (role == GimbalPitch)
        return item.m_gimbalPitch;
    if (role == GimbalYaw)
        return item.m_gimbalYaw;
    if (role == GimbalRoll)
        return item.m_gimbalRoll;
    if (role == coordType)
        return item.m_coordType;
    if (role == CameraAction)
        return item.m_cameraAction;
    if (role == ObjectDropAction)
        return item.m_objectDrop;
    return {};
}

/*---------------------------- Apply New altitude and speed to all mission wp ----------------------------*/
void MyListModel:: applyAltitudeSpeedToAllWp(const  QString &newAltitude, const  QString &newSpeed)
{
    if(myList.count()>0){
        for(int i=0; i<myList.count();i++){
            myList[i].setAltitude(newAltitude, SettingsHandler::getInstance()->getDistanceUnit());
            myList[i].setMissionSpeed(newSpeed, SettingsHandler::getInstance()->getSpeedUnit());
        }
    }
}

/*--------------------------- Add different altitude to specific index -------------------------------*/
void MyListModel::setNewAltitudeToWaypoint(const  QString &newAltitude, int listIndex){
    myList[listIndex].setAltitude(newAltitude, SettingsHandler::getInstance()->getDistanceUnit());
}


void MyListModel::setNewSpeedToWaypoint(const  QString &newSpeed, int listIndex){
    myList[listIndex].setMissionSpeed(newSpeed, SettingsHandler::getInstance()->getSpeedUnit());
}

int MyListModel::checkMylistIsEmpty(QGeoCoordinate coord,
                                    const QString &altitude,
                                    const QString &speed,
                                    const QString &name,
                                    const QString &gimbalPitch,
                                    const QString &gimbalYaw,
                                    const QString &gimbalRoll,
                                    const QString &hoverTime,
                                    const QString &coordType,
                                    const QString &cameraAction,
                                    const QString &objectDrop)
{
    Q_UNUSED(name);
    if(myList.count() == 0){
        addHomeAsset(coord , altitude, speed,  "coord",gimbalPitch,gimbalYaw,gimbalRoll,hoverTime,coordType,cameraAction,objectDrop);
        MainWindowGlobalContext::getInstance()->controller.addHomeGeoCoordinates(coord);
    }
    return myList.count();
}

/*--------------------------- Add different gimbal pitch to specific index -------------------------------*/

void MyListModel::setNewGimbalPitchToWaypoint(const  QString &newPitch, int listIndex){
    myList[listIndex].setGimbalPitch(newPitch);
}

void MyListModel::setNewGimbalYawToWaypoint(const  QString &newYaw, int listIndex){
    myList[listIndex].setGimbalYaw(newYaw);
}
void MyListModel::setNewGimbalRollToWaypoint(const  QString &newRoll, int listIndex){
    myList[listIndex].setGimbalRoll(newRoll);
}

void MyListModel::setNewDoConditionalDelay(const  QString &newDoDelay, int listIndex)
{
    myList[listIndex].setDoDelay(newDoDelay);
}

void MyListModel::setNewCameraActionToWaypoint(const QString &newCameraAction,int listIndex){
    if(myList.count()>0 && listIndex < myList.count() && myList.count()>listIndex){
        myList[listIndex].setCameraAction(newCameraAction);
    }
}

void MyListModel::setNewObjectDropToWaypoint(const QString &newObjectDrop,int listIndex){
    if(myList.count()>0 && listIndex < myList.count() && myList.count()>listIndex){
        myList[listIndex].setObjectDropAction(newObjectDrop);
    }
}

int MyListModel::getCameraActionFromList(int listIndex){
    if(myList.count()>0 && listIndex < myList.count() && myList.count()>listIndex){
        return myList[listIndex].getCameraAction().toInt();
    }
    return 0;
}


int MyListModel::getObjectDropActionFromList(int listIndex){
    if(myList.count()>0 && listIndex < myList.count() && myList.count()>listIndex){
        return myList[listIndex].getObjectDropAction().toInt();
    }
    return 0;
}


double MyListModel ::getLatitudeFromList(int listIndex)
{
    if(myList.count()>0 && listIndex < myList.count() && myList.count()>listIndex){
        if(listIndex != -1)
            return myList[listIndex].getLatitude().toDouble();
    }
    return 0;
}

double MyListModel::getLongitudeFromList(int listIndex)
{
    if(myList.count()>0 && listIndex < myList.count() && myList.count()>listIndex){
        return myList[listIndex].getLongitude().toDouble();
    }
    return 0;
}

double MyListModel::getAltitudeFromList(int listIndex)
{
    if(myList.count()>0 && listIndex < myList.count() && myList.count()>listIndex){
        return myList[listIndex].getAltitude().toDouble();
    }
    return 0;
}

float MyListModel::getSpeedFromList(int listIndex){
    if(myList.count()>0 && listIndex >= 0 && myList.count()>listIndex){
        return myList[listIndex].getMissionSpeed().toFloat();
    }
    return 0;
}

float MyListModel::getDoConditionalDelayFromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0 && myList.count()>listIndex){
        return myList[listIndex].getDoDelay().toFloat();
    }
    return 0;
}

float MyListModel::getGimbalRollFromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0 && myList.count()>listIndex){
        return myList[listIndex].getGimbalRoll().toFloat();
    }
    return 0;
}

float MyListModel::getGimbalPitchFromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0 && myList.count()>listIndex){
        return myList[listIndex].getGimbalPitch().toFloat();
    }
    return 0;
}

float MyListModel::getGimbalYawFromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0 && myList.count()>listIndex){
        return myList[listIndex].getGimbalYaw().toFloat();
    }
    return 0;
}

int MyListModel:: getListCount()
{
    return myList.count();
}


QStringList MyListModel::getListIndicesStartingFromOne() {
    QStringList indices;
    for (int i = 0; i < getListCount(); i++) {
        indices.append(QString::number(i + 1)); // Start from 1 instead of 0
    }
    return indices;
}
/*------------------- Clear model data--------------------*/
void MyListModel::clearData()
{
    m_globalIndex = 0;
    beginResetModel();
    myList.clear();
    endResetModel();
    MavlinkAdapter::getInstance()->clearMissionAll();

}

double MyListModel::getTotalPlanDistance(){

    int altUnit = SettingsHandler::getInstance()->getDistanceUnit();
    if(altUnit == 0)
    {
        return  m_totalPlanDistance;
    }
    if(altUnit == 1)
    {
        return (SettingsHandler::getInstance()->convertFeetsIntoMeters(m_totalPlanDistance));
    }
    return 0;
}


double MyListModel::printGeoCoordinates()
{
    double landAltToLandPointDist = 0;
    double firstDistCoordValue = 0;
    double lastCoordValue = 0;
    double updateTakeoffToTakeoffEntry = 0;
    int listCount = getListCount();
    QList<QGeoCoordinate> l = MyListItemtoQGeocordinateList(myList);

    if (l.isEmpty()) {
        // If the list is empty, return 0 as the total plan distance.
        m_totalPlanDistance = 0;
        return m_totalPlanDistance;
    }

    if(VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("quadPlane") ||  VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("plane"))
    {
        QGeoCoordinate landCordinate = SettingsHandler::getInstance()->getLandCoord();
        QGeoCoordinate  landALTCordinate = SettingsHandler::getInstance()->getLandAltCoord();
        landAltToLandPointDist = ((MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(landCordinate,landALTCordinate)));
        landAltToLandPointDist = std::isnan(landAltToLandPointDist) ? 0.0 : landAltToLandPointDist;
        QGeoCoordinate takeoffCordinate = SettingsHandler::getInstance()->getTakeOffCoord();
        QGeoCoordinate takeoffEntryptCordinate = SettingsHandler::getInstance()->getTakeoffEntryCoord();
        updateTakeoffToTakeoffEntry =  (MissionHelper :: getInstance()->calcDistanceBetweenTwoWaypoint(takeoffCordinate,takeoffEntryptCordinate));
        double lat1 = getLatitudeFromList(0);
        double lon1 = getLongitudeFromList(0);
        QGeoCoordinate firstPointCoor(lat1 ,lon1);
        firstDistCoordValue =(MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(takeoffEntryptCordinate,firstPointCoor));
        double lat = getLatitudeFromList(listCount-1);
        double lon = getLongitudeFromList(listCount-1);
        QGeoCoordinate lastPointCoor(lat ,lon);
        QGeoCoordinate landaltCordinate = SettingsHandler::getInstance()->getLandAltCoord();
        lastCoordValue =(MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(landaltCordinate,lastPointCoor));
        m_totalPlanDistance = (landAltToLandPointDist+updateTakeoffToTakeoffEntry+firstDistCoordValue+lastCoordValue);
        if(l.count()>1){
            for(int i=1;i<l.count(); i++){
                m_totalPlanDistance += MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(l.at(i), l.at(i-1));
            }
        }
    }
    else{

        double latitude = UIUpdater::getInstance()->getGPSLatitudeValue();
        double longitude =  UIUpdater::getInstance()->getGPSLongitudeValue();
        QGeoCoordinate droneLocation(latitude,longitude);
        QGeoCoordinate homeCoord = MySerialPort::getInstance()->isSerialPortOpen() ? droneLocation : SettingsHandler::getInstance()->homeLatLong();
        double wptofirstDist = MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(homeCoord,l.first());
        m_totalPlanDistance = wptofirstDist;
        if(l.count()>1){
            for(int i=1;i<l.count(); i++){
                m_totalPlanDistance += MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(l.at(i), l.at(i-1));
            }
        }
    }

    return m_totalPlanDistance;
}

double MyListModel::printGeoCoordinateswithRTLDist()
{
    double landAltToLandPointDist = 0;
    double firstDistCoordValue = 0;
    double lastCoordValue = 0;
    double updateTakeoffToTakeoffEntry = 0;
    int listCount = getListCount();
    QList<QGeoCoordinate> l = MyListItemtoQGeocordinateList(myList);
    if(VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("quadPlane") ||  VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("plane"))
    {
       QGeoCoordinate landCordinate = SettingsHandler::getInstance()->getLandCoord();
       QGeoCoordinate  landALTCordinate = SettingsHandler::getInstance()->getLandAltCoord();
       landAltToLandPointDist = ((MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(landCordinate,landALTCordinate)));
       landAltToLandPointDist = std::isnan(landAltToLandPointDist) ? 0.0 : landAltToLandPointDist;
       QGeoCoordinate takeoffCordinate = SettingsHandler::getInstance()->getTakeOffCoord();
       QGeoCoordinate takeoffEntryptCordinate = SettingsHandler::getInstance()->getTakeoffEntryCoord();
       updateTakeoffToTakeoffEntry =  (MissionHelper :: getInstance()->calcDistanceBetweenTwoWaypoint(takeoffCordinate,takeoffEntryptCordinate));
       double lat1 = getLatitudeFromList(0);
       double lon1 = getLongitudeFromList(0);
       QGeoCoordinate firstPointCoor(lat1 ,lon1);
       firstDistCoordValue =(MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(takeoffEntryptCordinate,firstPointCoor));
       double lat = getLatitudeFromList(listCount-1);
       double lon = getLongitudeFromList(listCount-1);
       QGeoCoordinate lastPointCoor(lat ,lon);
       QGeoCoordinate landaltCordinate = SettingsHandler::getInstance()->getLandAltCoord();
       lastCoordValue =(MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(landaltCordinate,lastPointCoor));
       m_totalPlanDistanceplusrtl = (landAltToLandPointDist+updateTakeoffToTakeoffEntry+firstDistCoordValue+lastCoordValue);
       if(l.count()>1){
           for(int i=1;i<l.count(); i++){
               m_totalPlanDistanceplusrtl += MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(l.at(i), l.at(i-1));
           }
       }
    }
    else{
       double latitude = UIUpdater::getInstance()->getGPSLatitudeValue();
       double longitude =  UIUpdater::getInstance()->getGPSLongitudeValue();
       QGeoCoordinate droneLocation(latitude,longitude);
       QGeoCoordinate homeCoord = MySerialPort::getInstance()->isSerialPortOpen() ? droneLocation : SettingsHandler::getInstance()->homeLatLong();
       double wptofirstDist = MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(homeCoord,l.at(0));
       double wptohomeDist = MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(homeCoord,l.last());
       m_totalPlanDistanceplusrtl = wptofirstDist + wptohomeDist;
       if(l.count()>1){
           for(int i=1;i<l.count(); i++){
               m_totalPlanDistanceplusrtl += MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(l.at(i), l.at(i-1));
           }
       }
    }
    return m_totalPlanDistanceplusrtl;
}
void MyListModel::clearDataMarkers()
{
    m_globalIndex = 0;
    beginResetModel();
    myList.clear();
    endResetModel();
}

QList<QGeoCoordinate> MyListModel::MyListItemtoQGeocordinateList(QList<MyListItem> cordinateList)
{
    QList<QGeoCoordinate> qgeoCordinateList;
    for(int i = 0; i < cordinateList.count();i++)
    {
        QGeoCoordinate cordinate;
        cordinate.setLatitude(cordinateList.at(i).getLatitude().toDouble());
        cordinate.setLongitude(cordinateList.at(i).getLongitude().toDouble());
        cordinate.setAltitude(cordinateList.at(i).getAltitude().toDouble());
        qgeoCordinateList.append(cordinate);
    }
    return qgeoCordinateList;
}

double MyListModel::updatePlanUplaodProgressvalue(int sequenceNumber){
    m_planUploadProgressValue = ((double) sequenceNumber / (double) MavlinkAdapter::getInstance()->MissionList.count());
    return m_planUploadProgressValue;
}

int MyListModel::waypointUpload()
{
    camTrigg.resetCameraTriggDist();
    if(myList.count()>0)
    {
        emit waypointUploadSignal();
        MavlinkAdapter::getInstance()->writeMissionCount(myList);
        return 1;
    }
    return 0;
}


void MyListModel::waypointDownload()
{
    MySerialPort::getInstance()->missionCountRequested = true;
    MavlinkAdapter::getInstance()->requestMissionCount();
}

void MyListModel::addOpenAssest()
{
    m_downloadedPath.clear();
    myList.clear();
    MySerialPort::getInstance()->myList.clear();
    m_downloadedPath.append(FileMissionOpen::getInstance()->m_OpenPath);
    int listCount = m_downloadedPath.count();
    if(SettingsHandler::getInstance()->getMissionPlanType() == 4){
        listCount = listCount-1;
    }
    for(int i=0;i<listCount;i++)
    {
        double x = m_downloadedPath[i].getLatitude().toDouble();
        double y = m_downloadedPath[i].getLongitude().toDouble();
        QString speed = m_downloadedPath[i].getMissionSpeed();
        QString altitude = m_downloadedPath[i].getAltitude();
        QString gimbalPitch = m_downloadedPath[i].getGimbalPitch();
        QString gimbalYaw = m_downloadedPath[i].getGimbalYaw();
        QString gimbalRoll = m_downloadedPath[i].getGimbalRoll();
        QString hoverTime = m_downloadedPath[i].getDoDelay();
        QString coordType = m_downloadedPath[i].getCoordType();
        QString cameraAction = m_downloadedPath[i].getCameraAction();
        QString objDropAction = m_downloadedPath[i].getObjectDropAction();
        QGeoCoordinate coord(x,y);
        m_flightAltitudeFromFile = m_downloadedPath[0].getAltitude();
        m_flightSpeedFromFile = m_downloadedPath[0].getMissionSpeed().toDouble();
        QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
        if(altUnit == "fts"){
            altitude = QString::number(SettingsHandler::getInstance()->convertMetersIntoFeets("fts",altitude.toDouble()));
        }
        int speedUnit =  SettingsHandler::getInstance()->getSpeedUnit();
        if(speedUnit == 0)
        {
            speed = speed;
        }
        if(speedUnit == 1)
        {
            speed = QString::number(SettingsHandler::getInstance()->convertMPSIntoFPS(speed.toDouble()));
        }
        if(speedUnit == 2)
        {
            speed = QString::number(SettingsHandler::getInstance()->convertMPSIntoMPH(speed.toDouble()));
        }
        if(speedUnit == 3)
        {
            speed = QString::number(SettingsHandler::getInstance()->convertMPSIntoKMPH(speed.toDouble()));
        }
        if(speedUnit == 4)
        {
            speed = QString::number(SettingsHandler::getInstance()->convertMPSIntoKnots(speed.toDouble()));
        }
        addAsset(coord,altitude,speed,"downlodpath",gimbalPitch,gimbalYaw,gimbalRoll,hoverTime,coordType,cameraAction,objDropAction);
    }
}

double MyListModel::getFirstWaypointLatitude()
{
    if(m_downloadedPath.size()> 0)
    {
        return m_downloadedPath[0].getLatitude().toDouble();
    }
    return  0;
}
double MyListModel::getFirstWaypointLongitude()
{
    if(m_downloadedPath.size()> 0)
    {
        return m_downloadedPath[0].getLongitude().toDouble();
    }
    return 0;
}

void MyListModel::saveFile(QString m_FilePath,int cameraAction,int objectDrop)
{
    m_wayPointJsonObject = QJsonObject();
    rootObject = QJsonObject();
    rootObject1 = QJsonArray();
    for(int i = 0; i < myList.size();i++)
    {
        QJsonObject m_wayPointJsonObject;
        m_wayPointJsonObject.insert("lat", myList.at(i).getLatitude().toDouble());
        m_wayPointJsonObject.insert("lon", myList.at(i).getLongitude().toDouble());
        m_wayPointJsonObject.insert("alt",myList.at(i).getFileAltitude().toDouble());
        m_wayPointJsonObject.insert("speed", myList.at(i).getFileSpeed().toDouble());
        if(SettingsHandler::getInstance()->getGimbalAction())
        {
            m_wayPointJsonObject.insert("gimbalStatus", 1);
            m_wayPointJsonObject.insert("gimbalPitch", myList.at(i).getGimbalPitch().toDouble());
            m_wayPointJsonObject.insert("gimbalYaw", myList.at(i).getGimbalYaw().toDouble());
            m_wayPointJsonObject.insert("gimbalRoll", myList.at(i).getGimbalRoll().toDouble());
        }
        else
        {
            m_wayPointJsonObject.insert("gimbalStatus", 0);
            m_wayPointJsonObject.insert("gimbalPitch", 0);
            m_wayPointJsonObject.insert("gimbalYaw", 0);
            m_wayPointJsonObject.insert("gimbalRoll", 0);
        }
        if(SettingsHandler::getInstance()->getDoDelayAction())
        {
            m_wayPointJsonObject.insert("delayStatus", 1);
            m_wayPointJsonObject.insert("delaySeconds", myList.at(i).getDoDelay().toDouble());
        }
        else
        {
            m_wayPointJsonObject.insert("delayStatus", 0);
            m_wayPointJsonObject.insert("delaySeconds", 0);
        }

        m_wayPointJsonObject.insert("cameraAction", myList.at(i).getCameraAction().toDouble());
        if(myList.at(i).getCameraAction().toDouble() == 0.0){
            m_wayPointJsonObject.insert("camera", 0);
        }
        else{
            m_wayPointJsonObject.insert("camera", cameraAction);
        }

        m_wayPointJsonObject.insert("objectDropAction",myList.at(i).getObjectDropAction().toDouble());
        if(myList.at(i).getObjectDropAction().toDouble() == 0.0){
            m_wayPointJsonObject.insert("objectDrop",0);
        }
        else{
            m_wayPointJsonObject.insert("objectDrop",objectDrop);
        }
        rootObject1.append(m_wayPointJsonObject);
    }
    if(SettingsHandler::getInstance()->getMissionPlanType() == 4){
        m_wayPointJsonObject.insert("lat", myList.at(0).getLatitude().toDouble());
        m_wayPointJsonObject.insert("lon", myList.at(0).getLongitude().toDouble());
        m_wayPointJsonObject.insert("alt",myList.at(0).getFileAltitude().toDouble());
        m_wayPointJsonObject.insert("speed", myList.at(0).getFileSpeed().toDouble());
        rootObject1.append(m_wayPointJsonObject);
    }
    rootObject.insert("waypoints",rootObject1);
    QJsonDocument doc1(rootObject);

    if(QFile::exists(m_FilePath))
    {
        QFile::remove(m_FilePath);
    }

    QFile missionWaypointsJsonHandler(m_FilePath);
    missionWaypointsJsonHandler.open(QFile::WriteOnly);
    QByteArray encryptedData = FileEncryptor::getInstance()->encryptFile(doc1.toJson());

    missionWaypointsJsonHandler.write(encryptedData);

    missionWaypointsJsonHandler.close();
}

QString MyListModel::getFlightAltitudeFromFile(){
    return m_flightAltitudeFromFile;
}

double MyListModel:: getFlightSpeedFromFile(){
    return m_flightSpeedFromFile;
}

QString MyListModel::getJSONFile(QString jsonFile)
{
    QString fileName = jsonFile.replace("file:///","");
    return fileName;
}

double MyListModel :: calcTakeoffLandTime(){

    if(myList.count() == 0)
        return 0;
    double returnAltitude = 0;
    if(MySerialPort::getInstance()->isSerialPortOpen() == true)
    {
        valueFromDB valueDb;
        valueDb = m_readDatabase.readFromDatabaseSt("RTL_ALT");
        returnAltitude = valueDb.m_value/100;
    }
    double waypointSpeed = SettingsHandler::getInstance()->getSpeedInMPS();
    double waypointAltitude = SettingsHandler::getInstance()->getFlightAltitude();

    return (((waypointAltitude*2 + returnAltitude)+((returnAltitude - waypointAltitude)*2))/waypointSpeed) + ((0.5 * 90)/(4.5*waypointSpeed));
}

QString MyListModel :: calcTotalWaypointFlightTime(){
    if(VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("quadPlane") ||  VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("plane")){
        valueFromDB valueDb;
        valueDb = m_readDatabase.readFromDatabaseSt("ARSPD_FBW_MAX");
        SettingsHandler::getInstance()->updateUnits();
        double rawwaypointPlanTotalTime = (m_totalPlanDistance/valueDb.m_value) + ((myList.count()*0.5 * 90)/(4.5 * valueDb.m_value));
        rawwaypointPlanTotalTime += calcTakeoffLandTime() + 8;
        uint waypointPlanTotalTime = (uint)rawwaypointPlanTotalTime;
        m_waypointPlanTotalTime =  QDateTime::fromTime_t(waypointPlanTotalTime).toUTC().toString("hh:mm:ss");
    }
    else{
        SettingsHandler::getInstance()->updateUnits();
        double waypointSpeed = SettingsHandler::getInstance()->getSpeedInMPS(); // speed in meter per seconds
        double rawwaypointPlanTotalTime = (m_totalPlanDistance/waypointSpeed) + ((myList.count()*0.5 * 90)/(4.5*waypointSpeed));
        rawwaypointPlanTotalTime += calcTakeoffLandTime() + 8;
        uint waypointPlanTotalTime = (uint)rawwaypointPlanTotalTime;
        m_waypointPlanTotalTime =  QDateTime::fromTime_t(waypointPlanTotalTime).toUTC().toString("hh:mm:ss");
    }
    return m_waypointPlanTotalTime;
}

QString MyListModel :: calcTotalWaypointFlightTimewithRTL(){
    if(VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("quadPlane") ||  VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("plane")){
        valueFromDB valueDb;
        valueDb = m_readDatabase.readFromDatabaseSt("ARSPD_FBW_MAX");
        SettingsHandler::getInstance()->updateUnits();
        double rawwaypointPlanTotalTime = (m_totalPlanDistanceplusrtl/valueDb.m_value) + ((myList.count()*0.5 * 90)/(4.5 * valueDb.m_value));
        rawwaypointPlanTotalTime += calcTakeoffLandTime() + 8;
        uint waypointPlanTotalTime = (uint)rawwaypointPlanTotalTime;
        m_waypointPlanTotalTime =  QDateTime::fromTime_t(waypointPlanTotalTime).toUTC().toString("hh:mm:ss");
    }
    else{
        SettingsHandler::getInstance()->updateUnits();
        double waypointSpeed = SettingsHandler::getInstance()->getSpeedInMPS();
        double  rawwaypointPlanTotalTime = (m_totalPlanDistanceplusrtl/waypointSpeed) + ((myList.count()*0.5 * 90)/(4.5*waypointSpeed));
        rawwaypointPlanTotalTime += calcTakeoffLandTime() + 8;
        uint waypointPlanTotalTime = (uint)rawwaypointPlanTotalTime;
        m_waypointPlanTotalTime =  QDateTime::fromTime_t(waypointPlanTotalTime).toUTC().toString("hh:mm:ss");
    }
    return m_waypointPlanTotalTime;
}
