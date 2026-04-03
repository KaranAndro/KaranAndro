#include "flightnotificationlist.h"
FlightNotificationList::FlightNotificationList(QObject *parent) : QAbstractListModel(parent)
{
}
FlightNotificationList* FlightNotificationList::m_instance;
FlightNotificationList* FlightNotificationList::getInstance()
{
    if (FlightNotificationList::m_instance == nullptr)
    {
        FlightNotificationList::m_instance = new FlightNotificationList(nullptr);
    }
    return FlightNotificationList::m_instance;
}
bool FlightNotificationList::setData(const QModelIndex &index, const QVariant &value, int role)
{
    if (!hasIndex(index.row(), index.column(), index.parent()) || !value.isValid())
        return false;
    NotificationListData &item = m_flightNotificationsList[index.row()];
    if(role == LogDroneId) item.m_flightLogDroneId = value.toString();
    else if(role == LogDroneName)item.m_flightLogDroneName = value.toString();
    else if (role == LogTypeRole) item.m_flightLogType = value.toString();
    else if (role == LogFlightId) item.m_flightId = value.toString();
    else if (role == LogTextRole) item.m_flightLogText = value.toString();
    else if (role == DateTimeRole) item.m_flightDateAndTime = value.toString();
    else
        emit dataChanged(index, index, { role } );
    return true ;
}

QVariant FlightNotificationList::data(const QModelIndex &index, int role) const
{
    if (!hasIndex(index.row(), index.column(), index.parent()))
        return {};
    const NotificationListData &item = m_flightNotificationsList.at(index.row());
    if (role == LogDroneId)
        return item.m_flightLogDroneId;
    if(role == LogDroneName)
        return item.m_flightLogDroneName;
    if (role == LogTypeRole)
        return item.m_flightLogType;
    if (role == LogFlightId)
        return item.m_flightId;
    if (role == LogTextRole)
        return item.m_flightLogText;
    if (role == DateTimeRole)
        return item.m_flightDateAndTime;
    return {};
}

int FlightNotificationList::rowCount(const QModelIndex &parent) const  {
    if (parent.isValid())
        return 0;
    return m_flightNotificationsList.size();
}

bool FlightNotificationList:: addAsset(QString droneId, QString droneName, QString flightLogType, QString flightId, QString flightLogText,QString flightDateTime,const QString &name)
{
    auto it =
            std::find_if(m_flightNotificationsList.begin(), m_flightNotificationsList.end(),
                         [&](NotificationListData const& obj)
    {
            return obj.getFlightLogText() == name;
} );
    if(it != m_flightNotificationsList.end()){
        int row = it - m_flightNotificationsList.begin();
        QModelIndex ix = index(row);
        return  setData(ix, QVariant::fromValue(flightLogType), LogTypeRole);
    }
    else{
        return createAsset(droneId, droneName, flightLogType,flightId,flightLogText,flightDateTime,name);
    }
}
bool FlightNotificationList::createAsset(QString droneId, QString droneName, QString flightLogType,QString flightId,QString flightLogText,QString flightDateTime, const QString &name)
{
    Q_UNUSED(name);
    beginInsertRows(QModelIndex(), 0, 0);
    NotificationListData flightData;
    flightData.setFlightLogDroneId(droneId);
    flightData.setFlightLogDroneName(droneName);
    flightData.setFlightLogType(flightLogType);
    flightData.setFlightId(flightId);
    flightData.setFlightLogText(flightLogText);
    flightData.setFlightDateTime(flightDateTime);
    m_flightNotificationsList<<flightData;
    m_flightNotificationsList.insert(0,flightData);
    endInsertRows();
    return true;
}

/*------------------------------ To clear list model data --------------------------------------*/
void FlightNotificationList::clearListData(){
    beginResetModel();
    m_flightNotificationsList.clear();
    endResetModel();
}
