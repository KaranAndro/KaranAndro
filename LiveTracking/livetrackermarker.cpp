#include "LiveTracking/livetrackermarker.h"

LiveTrackerMarker::LiveTrackerMarker(QObject *parent) : QAbstractListModel(parent)
{

}
int LiveTrackerMarker::getListCount()
{
    return myList.count();
}

bool LiveTrackerMarker::addAsset(QGeoCoordinate coord, const QString &altitude, const QString &name)
{
    m_globalIndex++;

    auto it =
            std::find_if(myList.begin(), myList.end(),
                         [&](LiveTrackerHelper const& obj)
    {
            return obj.latitude() == name;
} );
    if(it != myList.end()){
        int row =
                it - myList.begin();
        QModelIndex ix = index(row);

        return  setData(ix, QVariant::fromValue(coord), LongitudetrackRole)  ;
    }
    else{
        return createAsset(coord, altitude, name);
    }
}

bool LiveTrackerMarker::createAsset(QGeoCoordinate coord, const QString &altitude, const QString &name)
{
    Q_UNUSED(name);
    beginInsertRows(QModelIndex(), rowCount(), rowCount());
    LiveTrackerHelper it;
    it.setLatitude(QString::number(coord.latitude(),'f',15));
    it.setLongitude(QString::number(coord.longitude(),'f',15));
    it.setMissionAltitude(altitude);
    it.setIndex(QString::number(m_globalIndex));
    myList << it;
    endInsertRows();
    return true;
}
double LiveTrackerMarker ::getLatitudeFromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].latitude().toDouble();
    }
    return 0;
}

double LiveTrackerMarker::getLongitudeFromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].longitude().toDouble();
    }
    return 0;
}

double LiveTrackerMarker::getAltitudeFromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].missionAltitude().toDouble();
    }
    return 0;
}

void LiveTrackerMarker::clearDataMarkers()
{
    m_globalIndex = 0;
    beginResetModel();
    myList.clear();
    endResetModel();

}
int LiveTrackerMarker::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;
    return myList.size();
}


bool LiveTrackerMarker::setData(const QModelIndex &index, const QVariant &value, int role)
{
    if (!hasIndex(index.row(), index.column(), index.parent()) || !value.isValid())
        return false;

    LiveTrackerHelper &item = myList[index.row()];
    if (role == LongitudetrackRole) item.m_longitude = value.toString();
    else if (role == LatitudetrackRole) item.m_latitude = value.toString();
    else if (role == AltitudetrackRole) item.m_missionAltitude = value.toString();
    else if(role == IndextrackRole) item.m_index = value.toString();

    else return false;
    return true ;
}


QVariant LiveTrackerMarker::data(const QModelIndex &index, int role) const
{
    if (!hasIndex(index.row(), index.column(), index.parent()))
        return {};
    const LiveTrackerHelper &item = myList.at(index.row());
    if (role == LongitudetrackRole)
        return item.m_longitude;
    if (role == LatitudetrackRole)
        return item.m_latitude;
    if (role == AltitudetrackRole)
        return item.m_missionAltitude;
    if (role == IndextrackRole)
        return item.m_index;
    return {};
}
