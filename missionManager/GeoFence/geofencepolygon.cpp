#include "mainwindowglobalcontext.h"

GeoFencePolygon::GeoFencePolygon(QObject *parent) : QAbstractListModel(parent)
{

}

bool GeoFencePolygon::addGeoFenceAsset(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name)
{
    m_globalFenceIndex++;
    auto it =
        std::find_if(geoFenceCoordinateList.begin(), geoFenceCoordinateList.end(),
                     [&](GeofenceData const& obj)
                     {
                         return obj.getFenceLatitude() == name;
                     } );
    if(it != geoFenceCoordinateList.end()){
        int row = it - geoFenceCoordinateList.begin();
        QModelIndex ix = index(row);

        return  setData(ix, QVariant::fromValue(coord), FenceLongitudeRole);
    }
    else{
        return createGeoFenceAsset(coord, altitude, speed, name);
    }
    emit fenceModelDataChanged();
}

bool GeoFencePolygon::addGeoFenceHomeAsset(QGeoCoordinate coord , const QString &altitude, const QString &speed, const QString &name)
{

    if(m_globalFenceIndex == 0){
        auto it =
            std::find_if(geoFenceCoordinateList.begin(), geoFenceCoordinateList.end(),
                         [&](GeofenceData const& obj)
                         {
                             return obj.getFenceLongitude() == name;
                         } );
        if(it != geoFenceCoordinateList.end()){
            int row = it - geoFenceCoordinateList.begin();
            QModelIndex ix = index(row);
            return  setData(ix, QVariant::fromValue(coord), FenceLongitudeRole);
        }
        else{
            return createGeoFenceAsset(coord, altitude,speed, name );
        }
        m_globalFenceIndex++;
    }
    return false;
}

void GeoFencePolygon:: addSurveyMidCoordPolygonAssetAtIndex(QGeoCoordinate coord, int index){
    m_globalFenceIndex++;
    beginInsertRows(QModelIndex(), index, index);
    GeofenceData it;
    it.setFenceLatitude(QString::number(coord.latitude(),'f',15));
    it.setFenceLongitude(QString::number(coord.longitude(),'f',15));
    it.setFenceIndex(QString::number(index));
    geoFenceCoordinateList.insert(index,it);
    endInsertRows();
    getGeoFenceListCount();
}

bool GeoFencePolygon::createGeoFenceAsset(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name)
{
    Q_UNUSED(&name);
    beginInsertRows(QModelIndex(), rowCount(), rowCount());
    GeofenceData it;
    it.setFenceLatitude(QString::number(coord.latitude(),'f',15));
    it.setFenceLongitude(QString::number(coord.longitude(),'f',15));
    it.setFenceAltitude(altitude);
    it.setFenceIndex(QString::number(m_globalFenceIndex));
    it.setFenceSpeed(speed);
    geoFenceCoordinateList << it;
    endInsertRows();
    return true;
}

bool GeoFencePolygon::removeGeofenceAssetAtIndex(int index)
{
    beginRemoveRows(QModelIndex(), index, index);
    geoFenceCoordinateList.removeAt(index);
    endRemoveRows();
    return true;
}

void GeoFencePolygon::refreshFenceListModel(int index ,QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name){
    Q_UNUSED(name);
    GeofenceData it;
    it.setFenceLatitude(QString::number(coord.latitude(),'f',15));
    it.setFenceLongitude(QString::number(coord.longitude(),'f',15));
    it.setFenceAltitude(altitude);
    it.setFenceIndex(QString::number(m_globalFenceIndex));
    it.setFenceSpeed(speed);
    if(index>=0)
        geoFenceCoordinateList.replace(index, it);
    emit fenceModelDataChanged();
}

int GeoFencePolygon::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;
    return geoFenceCoordinateList.size();
}


bool GeoFencePolygon::setData(const QModelIndex &index, const QVariant &value, int role)
{
    if (!hasIndex(index.row(), index.column(), index.parent()) || !value.isValid())
        return false;

    GeofenceData &item = geoFenceCoordinateList[index.row()];
    if (role == FenceLongitudeRole) item.m_fenceLongitude= value.toString();
    else if (role == FenceLatitudeRole) item.m_fenceLatitude = value.toString();
    else if (role == FenceAltitudeRole) item.m_fenceAltitude= value.toString();
    else if(role == FenceIndexRole) item.m_fenceIndex = value.toString();
    else if(role == FenceSpeedRole) item.m_fenceSpeed = value.toString();

    else return false;
    emit dataChanged(index, index, { role } );
    return true ;
}


QVariant GeoFencePolygon::data(const QModelIndex &index, int role) const
{
    if (!hasIndex(index.row(), index.column(), index.parent()))
        return {};
    const GeofenceData &item = geoFenceCoordinateList.at(index.row());
    if (role == FenceLongitudeRole)
        return item.m_fenceLongitude;
    if (role == FenceLatitudeRole)
        return item.m_fenceLatitude;
    if (role == FenceAltitudeRole)
        return item.m_fenceAltitude;
    if (role == FenceIndexRole)
        return item.m_fenceIndex;
    if (role == FenceSpeedRole)
        return item.m_fenceSpeed;
    return {};
}


QList<GeofenceData> GeoFencePolygon:: getGeoFenceListData()
{
    return geoFenceCoordinateList;
}

int GeoFencePolygon::checkFencelistIsEmpty(QGeoCoordinate coord,const QString &altitude, const QString &speed)
{
    if(geoFenceCoordinateList.count() == 0){
        addGeoFenceHomeAsset(coord , altitude, speed,  "coord");
    }
    return 0;
}

double GeoFencePolygon ::getFenceLatitudeFromList(int listIndex)
{
    if(geoFenceCoordinateList.count() > 0 && listIndex >= 0)
    {
        return geoFenceCoordinateList[listIndex].getFenceLatitude().toDouble();
    }
    return 0;
}
double GeoFencePolygon::getFenceLongitudeFromList(int listIndex)
{
    if(geoFenceCoordinateList.count() > 0 && listIndex >= 0)
    {
        return geoFenceCoordinateList[listIndex].getFenceLongitude().toDouble();
    }
    return 0;
}

double GeoFencePolygon::getFenceAltitudeFromList(int listIndex)
{
    if(geoFenceCoordinateList.count() > 0 && listIndex >= 0)
    {
        return geoFenceCoordinateList[listIndex].getFenceAltitude().toDouble();
    }
    return 0;
}

float GeoFencePolygon::getFenceSpeedFromList(int listIndex)
{
    if(geoFenceCoordinateList.count() > 0 && listIndex >= 0)
    {
        return geoFenceCoordinateList[listIndex].getFenceSpeed().toFloat();
    }
    return 0;
}

int GeoFencePolygon:: getGeoFenceListCount()
{
    return geoFenceCoordinateList.count();
}

QStringList GeoFencePolygon::getListGeoFenceStartingFromOne() {
    QStringList indices;
    for (int i = 0; i < getGeoFenceListCount(); i++) {
        indices.append(QString::number(i + 1)); // Start from 1 instead of 0
    }
    return indices;
}

void GeoFencePolygon::clearGeoFenceData()
{
    m_globalFenceIndex = 0;
    beginResetModel();
    geoFenceCoordinateList.clear();
    endResetModel();
    MavlinkAdapter::getInstance()->clearGeofenceAll();
}

int GeoFencePolygon::geofenceUpload()
{
    geoFenceCoordPolygonList.clear();
    geoFenceCoordPolygonList = geoFenceCoordinateList;
    if(geoFenceCoordinateList.count()>1)
    {
        GeofenceData it;
        it.setFenceLatitude(geoFenceCoordPolygonList[0].getFenceLatitude());
        it.setFenceLongitude(geoFenceCoordPolygonList[0].getFenceLongitude());
        it.setFenceAltitude(geoFenceCoordPolygonList[0].getFenceAltitude());
        it.setFenceIndex(QString::number(geoFenceCoordPolygonList.count()));
        it.setFenceSpeed(geoFenceCoordPolygonList[0].getFenceSpeed());
        geoFenceCoordPolygonList << it;
        MavlinkAdapter::getInstance()->writeGeoFence(MyListItemtoQGeocordinateList(geoFenceCoordPolygonList),MainWindowGlobalContext::getInstance()->model.getFirstWaypointLatitude(),MainWindowGlobalContext::getInstance()->model.getFirstWaypointLongitude());
    }
    return 1;
    emit showGeofenceErrorMessage();
    return 0;
}

QList<QGeoCoordinate> GeoFencePolygon::MyListItemtoQGeocordinateList(QList<GeofenceData> cordinateList)
{
    QList<QGeoCoordinate> qgeoCordinateList;
    qgeoCordinateList.clear();
    for(int i = 0; i < cordinateList.count();i++)
    {
        QGeoCoordinate cordinate;
        cordinate.setLatitude(cordinateList.at(i).getFenceLatitude().toDouble());
        cordinate.setLongitude(cordinateList.at(i).getFenceLongitude().toDouble());
        cordinate.setAltitude(cordinateList.at(i).getFenceAltitude().toDouble());
        qgeoCordinateList.append(cordinate);
    }
    return qgeoCordinateList;
}

void GeoFencePolygon:: saveDGCAFence(QString m_FilePath)
{
    geoFenceCoordPolygonList.clear();
    GeofenceData it;
    geoFenceCoordPolygonList = geoFenceCoordinateList;
    it.setFenceLatitude(geoFenceCoordPolygonList[0].getFenceLatitude());
    it.setFenceLongitude(geoFenceCoordPolygonList[0].getFenceLongitude());
    it.setFenceAltitude(geoFenceCoordPolygonList[0].getFenceAltitude());
    it.setFenceIndex(QString::number(geoFenceCoordPolygonList.count()));
    it.setFenceSpeed(geoFenceCoordPolygonList[0].getFenceSpeed());
    geoFenceCoordPolygonList << it;
    m_geofenceJsonObject = QJsonObject();
    rootObject = QJsonObject();
    rootObject1 = QJsonArray();
    for(int i = 0; i < geoFenceCoordPolygonList.count();i++)
    {
        QJsonObject m_geofenceJsonObject;
        m_geofenceJsonObject.insert("lat", geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble());
        m_geofenceJsonObject.insert("lon", geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble());
        m_geofenceJsonObject.insert("alt", geoFenceCoordPolygonList.at(i).getFenceAltitude().toDouble());
        rootObject1.append(m_geofenceJsonObject);
    }
    rootObject.insert("geofence",rootObject1);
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

void GeoFencePolygon::saveGeofenceData(QString m_FilePath)
{
    geoFenceCoordPolygonList.clear();
    GeofenceData it;
    geoFenceCoordPolygonList = geoFenceCoordinateList;
    it.setFenceLatitude(geoFenceCoordPolygonList[0].getFenceLatitude());
    it.setFenceLongitude(geoFenceCoordPolygonList[0].getFenceLongitude());
    it.setFenceAltitude(geoFenceCoordPolygonList[0].getFenceAltitude());
    it.setFenceIndex(QString::number(geoFenceCoordPolygonList.count()));
    it.setFenceSpeed(geoFenceCoordPolygonList[0].getFenceSpeed());
    geoFenceCoordPolygonList << it;

    m_geofenceJsonObject = QJsonObject();
    rootObject = QJsonObject();
    rootObject1 = QJsonArray();

    for(int i = 0; i < geoFenceCoordPolygonList.count();i++)
    {
        QJsonObject m_geofenceJsonObject;
        m_geofenceJsonObject.insert("lat", geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble());
        m_geofenceJsonObject.insert("lon", geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble());
        m_geofenceJsonObject.insert("alt", geoFenceCoordPolygonList.at(i).getFenceAltitude().toDouble());
        rootObject1.append(m_geofenceJsonObject);
    }
    rootObject.insert("geofence",rootObject1);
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


void GeoFencePolygon::addGeofenceIntoAssest()
{
    m_downloadedGeofencePath.clear();
    m_downloadedGeofencePath.append(FileMissionOpen::getInstance()->m_openGeofencePath);
    if(m_downloadedGeofencePath.count()>0){
        for(int i=0;i<m_downloadedGeofencePath.count()-1;i++)
        {
            double x = m_downloadedGeofencePath[i].getFenceLatitude().toDouble();
            double y = m_downloadedGeofencePath[i].getFenceLongitude().toDouble();
            QString altitude = m_downloadedGeofencePath[i].getFenceAltitude();
            double s = SettingsHandler::getInstance()->getFlightSpeed();
            QString speed = QString::number(s); //To add Speed for waypoints
            QGeoCoordinate coord(x,y);
            addGeoFenceAsset(coord, altitude, speed,"geofenceCoord");
        }
    }
}

bool GeoFencePolygon :: pointInsidePolygon(int missionCount) {

    Q_UNUSED(missionCount);
    geoFenceCoordPolygonList.clear();
    geoFenceCoordPolygonList = geoFenceCoordinateList;
    int fenceListCount = geoFenceCoordPolygonList.count();
    int missionListCount=0;

    missionListCount =  MainWindowGlobalContext::getInstance()->model.getListCount();
    int fencePolyCorners = fenceListCount;
    double  constant[fenceListCount];
    double  multiple[fenceListCount];
    int   i, j=fencePolyCorners-1 ;
    bool isAllCordinateInsidePolygon = true;

    /*--------------------- Precalculations valiues----------------------*/

    for(i=0; i<fencePolyCorners; i++) {
        if( geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() ==  geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()) {
            constant[i] =  geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble();
            multiple[i]=0; }
        else {
            constant[i] = geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble()-( geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble() * geoFenceCoordPolygonList.at(j).getFenceLatitude().toDouble()) /
                                                                                             (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble())
                          +(geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()* geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble())
                                /(geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble());
            multiple[i] = (geoFenceCoordPolygonList.at(j).getFenceLatitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble()) /
                          (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()); }
        j=i;
    }

    /*----------------------- Check if waypoiny is inside polygon ----------------------*/
    QString vehicleType = SettingsHandler::getInstance()->getVehicleTypeSetFromUI();
    if( vehicleType== "Plane" || vehicleType== "QuadPlane")
    {
        QList<QGeoCoordinate> vtolSequenceCoords = SettingsHandler::getInstance()->vtolSequenceCoords();
        for(int a=0; a<vtolSequenceCoords.count(); a++)
        {
            double x, y;
            x = vtolSequenceCoords.at(a).latitude();
            y = vtolSequenceCoords.at(a).longitude();

            j=fencePolyCorners-1 ;
            bool  oddNodes=false;
            for (i=0; i<fencePolyCorners; i++)
            {
                if ( ((geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()<y) && (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble()>=y))
                    ||  ( (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble()<y) && (geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()>=y) ))
                {
                    oddNodes^=(y*multiple[i]+constant[i]<x);
                }
                j=i;
            }
            if(oddNodes == false)
            {
                isAllCordinateInsidePolygon = false;
                break;
            }
        }
    }
    for(int a=0; a<missionListCount; a++)
    {
        double x, y;

        x = MainWindowGlobalContext::getInstance()->model.myList.at(a).getLatitude().toDouble();
        y = MainWindowGlobalContext::getInstance()->model.myList.at(a).getLongitude().toDouble();

        j=fencePolyCorners-1 ;
        bool  oddNodes=false;
        for (i=0; i<fencePolyCorners; i++)
        {
            if ( ((geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()<y) && (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble()>=y))
                ||  ( (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble()<y) && (geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()>=y) ))
            {
                oddNodes^=(y*multiple[i]+constant[i]<x);
            }
            j=i;
        }
        if(oddNodes == false)
        {
            isAllCordinateInsidePolygon = false;
            break;
        }
    }
    return isAllCordinateInsidePolygon;
}


bool GeoFencePolygon :: checkRallyPointIsInsidePolygon() {
    if(MainWindowGlobalContext::getInstance()->rallyPointList.getRallyCount() > 0 && geoFenceCoordinateList.count() > 0)
    {
        geoFenceCoordPolygonList.clear();
        geoFenceCoordPolygonList = geoFenceCoordinateList;
        QString x = geoFenceCoordinateList[0].getFenceLatitude();
        QString y = geoFenceCoordinateList[0].getFenceLongitude();
        int fenceListCount = geoFenceCoordPolygonList.count();
        int missionListCount =  MainWindowGlobalContext::getInstance()->rallyPointList.getRallyCount();
        int fencePolyCorners = fenceListCount;
        double  constant[fenceListCount];
        double  multiple[fenceListCount];
        int   i, j=fencePolyCorners-1 ;
        bool isAllCordinateInsidePolygon = true;
        /*--------------------- Precalculations valiues----------------------*/

        for(i=0; i<fencePolyCorners; i++) {
            if( geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() ==  geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()) {
                constant[i] =  geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble();
                multiple[i]=0; }
            else {
                constant[i] = geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble()-( geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble() * geoFenceCoordPolygonList.at(j).getFenceLatitude().toDouble()) /
                                                                                                 (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble())
                              +(geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()* geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble())
                                    /(geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble());
                multiple[i] = (geoFenceCoordPolygonList.at(j).getFenceLatitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble()) /
                              (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()); }
            j=i;
        }

        /*----------------------- Check if waypoiny is inside polygon ----------------------*/

        for(int a=0; a<missionListCount; a++)
        {
            double x = MainWindowGlobalContext::getInstance()->rallyPointList.rallyPointCoordinateList.at(a).getRPLatitude().toDouble();
            double y = MainWindowGlobalContext::getInstance()->rallyPointList.rallyPointCoordinateList.at(a).getRPLongitude().toDouble();
            j=fencePolyCorners-1 ;
            bool  oddNodes=false;
            i = 0;
            for (i=0; i<fencePolyCorners; i++)
            {
                if ( ((geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()<y) && (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble()>=y))
                    ||  ( (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble()<y) && (geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()>=y) ))
                {
                    oddNodes^=(y*multiple[i]+constant[i]<x);
                }
                j=i;
            }
            if(oddNodes == false)
            {
                isAllCordinateInsidePolygon = false;
                break;
            }
        }
        return isAllCordinateInsidePolygon;
    }
    return true;
}


bool GeoFencePolygon :: checkLatLongInsideFence(double x,double y)
{
    geoFenceCoordPolygonList.clear();
    geoFenceCoordPolygonList = geoFenceCoordinateList;
    int fenceListCount = geoFenceCoordPolygonList.count();
    int fencePolyCorners = fenceListCount;
    double  constant[fenceListCount];
    double  multiple[fenceListCount];
    int   j=fencePolyCorners-1 ;
    bool isAllCordinateInsidePolygon = true;
    /*--------------------- Precalculations valiues----------------------*/

    for(int i=0; i<fencePolyCorners; i++) {
        if( geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() ==  geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()) {
            constant[i] =  geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble();
            multiple[i]=0; }
        else {
            constant[i] = geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble()-( geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble() * geoFenceCoordPolygonList.at(j).getFenceLatitude().toDouble()) /
                                                                                             (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble())
                          +(geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()* geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble())
                                /(geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble());
            multiple[i] = (geoFenceCoordPolygonList.at(j).getFenceLatitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLatitude().toDouble()) /
                          (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble() - geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()); }
        j=i;
    }

    /*----------------------- Check if waypoiny is inside polygon ----------------------*/
    j=fencePolyCorners-1 ;
    bool  oddNodes=false;
    for (int i=0; i<fencePolyCorners; i++)
    {
        if ( ((geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()<y) && (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble()>=y))
            ||  ( (geoFenceCoordPolygonList.at(j).getFenceLongitude().toDouble()<y) && (geoFenceCoordPolygonList.at(i).getFenceLongitude().toDouble()>=y) ))
        {
            oddNodes^=(y*multiple[i]+constant[i]<x);
        }
        j=i;
    }

    if(oddNodes == false)
    {
        isAllCordinateInsidePolygon = false;
    }
    return isAllCordinateInsidePolygon;
}
