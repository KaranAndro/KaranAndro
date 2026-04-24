#include "pathcontroller.h"
#include "mainwindowglobalcontext.h"
#include <QDebug>

PathController::PathController(QObject *parent) : QObject(parent)
{

}


void PathController::setGeoPath(const QGeoPath &geoPath)
{
    mGeoPath = geoPath;
    emit geopathChanged();
}


QGeoPath PathController::geoPath() const
{
    return mGeoPath;
}


void PathController::clearGeoPath()
{
    m_globalIndex = 0;
    mGeoPath.clearPath();
    m_pathCoordList.clear();
    emit geopathChanged();
}

void PathController::clearGeofenceGeoPath()
{
    m_globalIndexGeoFence = 0;
    m_geofencePath.clearPath();
    emit geofencePathChanged();
}

void PathController:: clearCompletedPath()
{
    m_completedPath.clearPath();
    emit completedPathChanged();
}

void PathController::addGeoCoordinates(QGeoCoordinate coord)
{
    mGeoPath.addCoordinate(coord);
    m_pathCoordList.append(coord);
    m_globalIndex++;
    if(SettingsHandler::getInstance()->getMissionPlanType() == 4){
        replaceGeoCoordinate(MainWindowGlobalContext::getInstance()->model.myList.count(),mGeoPath.coordinateAt(0));
    }

}

void PathController::removeGeoCoordinates(QGeoCoordinate coord)
{
    mGeoPath.removeCoordinate(coord);
    setGeoPath(mGeoPath);
}

void PathController::removeGeoCoordinateAtIndex(int index)
{
    mGeoPath.removeCoordinate(index);
    m_pathCoordList.removeAt(index);
    setGeoPath(mGeoPath);
}

void PathController::removeGeofenceCoordinateAtIndex(int index)
{
    m_geofencePath.removeCoordinate(index);
    m_globalIndexGeoFence--;
    setGeofencePath(m_geofencePath);
    //qDebug()<<"called from removeGeofenceCoordinateAtIndex"<<index;
    if(index == m_geofencePath.size()){

        m_geofencePath.addCoordinate( m_geofencePath.coordinateAt(0));
        setGeofencePath(m_geofencePath);
        m_globalIndexGeoFence++;
    }
}

void PathController :: replaceGeoCoordinate(int index, QGeoCoordinate coord){
    if(SettingsHandler::getInstance()->getMissionPlanType() == 4 && index == 0)
    {
        mGeoPath.replaceCoordinate(index, coord);
        mGeoPath.replaceCoordinate(MainWindowGlobalContext::getInstance()->model.myList.count(), coord);
        setGeoPath(mGeoPath);
    }
    else{
        mGeoPath.replaceCoordinate(index, coord);
        setGeoPath(mGeoPath);
    }
}

void PathController :: generateFenceForMission(double margin){

    QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
    if(altUnit == "fts"){
        margin = SettingsHandler::getInstance()->convertFeetsIntoMeters(margin);
    }

    double updatedCircularHeading = 0;
    double circularHeading = 0;
    QGeoCoordinate calcCoord;
    double latitude = UIUpdater::getInstance()->getGPSLatitudeValue();
    double longitude =  UIUpdater::getInstance()->getGPSLongitudeValue();
    QGeoCoordinate droneLocation(latitude,longitude);
    QGeoCoordinate homeCoord = MySerialPort::getInstance()->isSerialPortOpen() ? droneLocation : SettingsHandler::getInstance()->homeLatLong();
    double coordCnt = 6;
    circularHeading = (360/ coordCnt);

    MainWindowGlobalContext::getInstance()->geoFenceList.clearGeoFenceData();
    for(int i=0; i<coordCnt; i++){
        calcCoord = MissionHelper::getInstance()->calcDestinationGeocoordFromHeading(homeCoord,margin,updatedCircularHeading);
        updatedCircularHeading += circularHeading ;
        MainWindowGlobalContext::getInstance()->geoFenceList.addGeoFenceAsset(calcCoord, "10", "4", "coord");
        MainWindowGlobalContext::getInstance()->controller.addGeofenceCoordinates(calcCoord);
    }
}

void PathController :: replaceFenceCoordinate(int index, QGeoCoordinate fenceCoord){
    if(index == 0){
        m_geofencePath.replaceCoordinate(index, fenceCoord);
        setGeofencePath(m_geofencePath);
    }
    else{
        m_geofencePath.replaceCoordinate(index, fenceCoord);
        setGeofencePath(m_geofencePath);
    }
   // qDebug()<<"replaceFenceCoordinate "<<index<<m_geofencePath.size();
}

/*--------------------------------- Completed path ---------------------------------------------*/

void PathController :: addCompletedPathGeoCoordinates(QGeoCoordinate coord){
    m_completedPath.addCoordinate(coord);
    setCompletedPath(m_completedPath);
}
void PathController::setCompletedPath(const QGeoPath &geoPath)
{
    m_completedPath = geoPath;
    emit completedPathChanged();
}

QGeoPath PathController::completedPath() const
{
    return m_completedPath;
}


/*---------------------------- Geofence Path --------------------------------------*/

void PathController ::addGeofenceCoordinates(QGeoCoordinate geofenceCoord)
{
    if(m_globalIndexGeoFence == 0)
    {
        m_geofencePath.addCoordinate(geofenceCoord);
        setGeofencePath(m_geofencePath);
        m_globalIndexGeoFence++;
        m_geofencePath.addCoordinate(geofenceCoord);
        setGeofencePath(m_geofencePath);
        m_globalIndexGeoFence++;
    }
    else
    {
        m_geofencePath.insertCoordinate(m_globalIndexGeoFence-1,geofenceCoord);
        setGeofencePath(m_geofencePath);
        m_geofencePath.replaceCoordinate(m_globalIndexGeoFence, m_geofencePath.coordinateAt(0));
        setGeofencePath(m_geofencePath);
        m_globalIndexGeoFence++;
    }
   // qDebug()<<"called from addGeofenceCoordinates"<<m_geofencePath.size()<<m_globalIndexGeoFence;
}


void PathController :: addGeofenceCoordinatesAtIndex(QGeoCoordinate geofenceCoord,int index)
{
    m_geofencePath.insertCoordinate(index,geofenceCoord);
    setGeofencePath(m_geofencePath);
    m_globalIndexGeoFence++;

    m_geofencePath.replaceCoordinate(m_globalIndexGeoFence, m_geofencePath.coordinateAt(0));
    setGeofencePath(m_geofencePath);
}


void PathController::setGeofencePath(const QGeoPath &geoPath)
{
    m_geofencePath  = geoPath;
    emit geofencePathChanged();
}

QGeoPath PathController::geofencePath() const
{
    return m_geofencePath;
}

/*---------------------------- Home Coodinate ---------------------------------------*/
void PathController::addHomeGeoCoordinates( QGeoCoordinate homeCoordinate)
{

    if(m_globalIndex == 0){
        mGeoPath.insertCoordinate(m_globalIndex, homeCoordinate);
        setGeoPath(mGeoPath);
        m_globalIndex++;
    }
}


void PathController::addDownloadedPath()
{
    newlist.clear();

    newlist.append( MySerialPort::getInstance()->myList);

    for(int i=0;i<newlist.count();i++)
    {
        double x = newlist[i].getLatitude().toDouble();
        double y = newlist[i].getLongitude().toDouble();
        QGeoCoordinate coord(x,y);
        addGeoCoordinates(coord);
    }
}
void PathController::addOpenPath()
{
    newlist.clear();
    mGeoPath.clearPath();
    newlist.append(FileMissionOpen::getInstance()->m_OpenPath );
    if(newlist.count()>0){
        for(int i=0;i<newlist.count();i++)
        {
            double x = newlist[i].getLatitude().toDouble();
            double y = newlist[i].getLongitude().toDouble();
            QGeoCoordinate coord(x,y);
            addGeoCoordinates(coord);

        }
        MainWindowGlobalContext::getInstance()->model.addOpenAssest();
    }
}

void PathController::openGeofencePath()
{
    storedGeofenceList.clear();
    m_geofencePath.clearPath();
    storedGeofenceList.append(FileMissionOpen::getInstance()->m_openGeofencePath );

    for(int i=0;i<storedGeofenceList.count();i++)
    {
        double x = storedGeofenceList[i].getFenceLatitude().toDouble();
        double y = storedGeofenceList[i].getFenceLongitude().toDouble();
        QGeoCoordinate coord(x,y);
        addGeofenceCoordinates(coord);
    }
}

void PathController::openGeofencePathToEdit(){
    storedGeofenceList.clear();
    m_geofencePath.clearPath();
    m_geofencePath.clearPath();
    storedGeofenceList.append(FileMissionOpen::getInstance()->m_openGeofencePath);
    for(int i=0;i<storedGeofenceList.count()-1;i++)
    {
        double x = storedGeofenceList[i].getFenceLatitude().toDouble();
        double y = storedGeofenceList[i].getFenceLongitude().toDouble();
        QGeoCoordinate coord(x,y);
        addGeofenceCoordinates(coord);
    }
}

void PathController::saveAsFileJson(QString fileName)
{
    fileName.replace("file://","");

    m_wayPointJsonObject.insert("lat", 0);
    m_wayPointJsonObject.insert("lon", 0);


    rootObject1.append(m_wayPointJsonObject); // this rootObject1 is an JsonArray

    for(int i = 0; i < mGeoPath.size();i++)
    {
        QJsonObject m_wayPointJsonObject;

        m_wayPointJsonObject.insert("lat", mGeoPath.coordinateAt(i).latitude());
        m_wayPointJsonObject.insert("lon", mGeoPath.coordinateAt(i).longitude());

        rootObject1.append(m_wayPointJsonObject);

    }

    rootObject.insert("waypoints",rootObject1);
    QJsonDocument doc1(rootObject);

    QFile missionWaypointsJsonHandler(fileName);
    missionWaypointsJsonHandler.open(QFile::WriteOnly);
    missionWaypointsJsonHandler.write(doc1.toJson());
    missionWaypointsJsonHandler.close();
}

void PathController :: addCoordinatesAtIndex(QGeoCoordinate coord,int index){

    mGeoPath.insertCoordinate(index,coord);
    setGeoPath(mGeoPath);
}

void PathController::clearAllGeoPaths()
{
    clearGeoPath();
}

QVariantList PathController::generateAreaPath(const QGeoCoordinate& center, double radius, int areaType, int numPoints, const QVariantList& polygonPoints)
{
    QVariantList path;

    if (areaType == 0) { // Circle
        for (int i = 0; i < numPoints; ++i) {
            double angle = (static_cast<double>(i) / numPoints) * 2 * M_PI;
            double dx = radius * std::cos(angle);
            double dy = radius * std::sin(angle);

            double lat = center.latitude() + (dy / 111.32);
            double lon = center.longitude() + (dx / (111.32 * std::cos(center.latitude() * M_PI / 180.0)));

            QGeoCoordinate coordinate(lat, lon);
            path.append(QVariant::fromValue(coordinate));
        }

        // Close the circle by adding the first point at end
        if (!path.isEmpty()) {
            path.append(path.first());
        }
    }
    else if (areaType == 1) { // Polygon
        for (const QVariant& pointVar : polygonPoints) {
            QGeoCoordinate coord = pointVar.value<QGeoCoordinate>();
            path.append(QVariant::fromValue(coord));
        }

        // Close the polygon by adding first point at end
        if (!polygonPoints.isEmpty()) {
            path.append(QVariant::fromValue(polygonPoints.first().value<QGeoCoordinate>()));
        }
    }
    else {
        qDebug() << "Unsupported areaType:" << areaType;
    }

    return path;
}

double PathController::haversineDistance(const QGeoCoordinate& coord1, const QGeoCoordinate& coord2)
{
    const double R = 6371e3; // Radius in meters
    double lat1 = qDegreesToRadians(coord1.latitude());
    double lat2 = qDegreesToRadians(coord2.latitude());
    double deltaLat = qDegreesToRadians(coord2.latitude() - coord1.latitude());
    double deltaLon = qDegreesToRadians(coord2.longitude() - coord1.longitude());

    double a = std::sin(deltaLat / 2) * std::sin(deltaLat / 2) +
               std::cos(lat1) * std::cos(lat2) *
                   std::sin(deltaLon / 2) * std::sin(deltaLon / 2);
    double c = 2 * std::atan2(std::sqrt(a), std::sqrt(1 - a));
    double distance = (R * c) / 1000.0; // Convert to kilometers

    std::cout << "haversineDistance: " << (distance - 0.50) << std::endl;

    return distance;
}

bool PathController::isPathInNoFlyZone(const QVariantList& lines, const QVariantList& noFlyZones)
{
    for (const QVariant& lineVar : lines) {
        QGeoCoordinate lineCoord = lineVar.value<QGeoCoordinate>();

        for (const QVariant& zoneVar : noFlyZones) {
            QVariantMap zoneMap = zoneVar.toMap();
            QGeoCoordinate zoneCenter(zoneMap["latitude"].toDouble(), zoneMap["longitude"].toDouble());
            double radius = zoneMap["radius"].toDouble();

            double distance = haversineDistance(lineCoord, zoneCenter);

            if (distance <= radius) {
                return true;
            }
        }
    }
    return false;
}

QVariantList PathController::interpolatePoints(const QGeoCoordinate& point1, const QGeoCoordinate& point2, double distance)
{
    QVariantList interpolatedPoints;
    double totalDistance = haversineDistance(point1, point2);
    int numPoints = static_cast<int>(std::floor(totalDistance / distance));

    for (int i = 1; i <= numPoints; ++i) {
        double fraction = (i * distance) / totalDistance;
        double lat = point1.latitude() + (point2.latitude() - point1.latitude()) * fraction;
        double lon = point1.longitude() + (point2.longitude() - point1.longitude()) * fraction;

        QGeoCoordinate coordinate(lat, lon);
        interpolatedPoints.append(QVariant::fromValue(coordinate));
    }

    return interpolatedPoints;
}



