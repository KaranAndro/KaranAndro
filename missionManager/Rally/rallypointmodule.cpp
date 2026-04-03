#include "rallypointmodule.h"
#include "mainwindowglobalcontext.h"

RallyPointModule::RallyPointModule(QObject *parent) : QAbstractListModel(parent)
{

}

/*************************************************************************************************************
* @brief               This function will add row data into listmodel.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               QGeoCoordinate coord, const QString &altitude, const QString &name
* @return              bool
**************************************************************************************************************/
bool RallyPointModule::addRallyPointAsset(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name)
{

    m_globalRPIndex++;
    auto it =
        std::find_if(rallyPointCoordinateList.begin(), rallyPointCoordinateList.end(),
                     [&](RallyPointData const& obj)
                     {
                         return obj.getRPLatitude() == name;
                     } );
    if(it != rallyPointCoordinateList.end()){
        //append
        int row = it - rallyPointCoordinateList.begin();
        QModelIndex ix = index(row);

        return  setData(ix, QVariant::fromValue(coord), RPLongitudeRole);
    }
    else{
        return createRPAsset(coord, altitude, speed, name);
    }
    emit rallyPointModelDataChanged();
}


/*************************************************************************************************************
* @brief               This function will create row data into listmodel.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               QGeoCoordinate coord, const QString &altitude, const QString &name
* @return              bool
**************************************************************************************************************/
bool RallyPointModule::createRPAsset(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name)
{
    Q_UNUSED(name);
    beginInsertRows(QModelIndex(), rowCount(), rowCount());
    RallyPointData it;
    it.setRPLatitude(QString::number(coord.latitude(),'f',15));
    it.setRPLongitude(QString::number(coord.longitude(),'f',15));
    it.setRPAltitude(altitude);
    it.setRPIndex(QString::number(m_globalRPIndex));
    it.setRPSpeed(speed);
    rallyPointCoordinateList << it;
    endInsertRows();
    return true;
}

/*************************************************************************************************************
* @brief               This function will update model data.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               QGeoCoordinate coord, const QString &altitude, int index, const QString &name
* @return              void
**************************************************************************************************************/
void RallyPointModule::refreshRallyPointModule(QGeoCoordinate coord, const QString &altitude, int index, const QString &name)
{
    Q_UNUSED(name);
    RallyPointData it;
    it.setRPLatitude(QString::number(coord.latitude(),'f',15));
    it.setRPLongitude(QString::number(coord.longitude(),'f',15));
    it.setRPAltitude(altitude);
    it.setRPIndex(QString::number(index));
    rallyPointCoordinateList.replace(index, it);
    emit rallyPointModelDataChanged();
}


/*************************************************************************************************************
* @brief               This function will set model data.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               const QModelIndex &parent
* @return              int
**************************************************************************************************************/
int RallyPointModule::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;
    return rallyPointCoordinateList.size();
}


/*************************************************************************************************************
* @brief               This function will set model data.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               const QModelIndex &index, const QVariant &value, int role
* @return              bool
**************************************************************************************************************/
bool RallyPointModule::setData(const QModelIndex &index, const QVariant &value, int role)
{
    if (!hasIndex(index.row(), index.column(), index.parent()) || !value.isValid())
        return false;

    RallyPointData &item = rallyPointCoordinateList[index.row()];
    if (role == RPLongitudeRole) item.m_RPLongitude= value.toString();
    else if (role == RPLatitudeRole) item.m_RPLatitude = value.toString();
    else if (role == RPAltitudeRole) item.m_RPAltitude= value.toString();
    else if(role == RPIndexRole) item.m_RPIndex = value.toString();
    else if(role == RPSpeedRole) item.m_RPSpeed = value.toString();

    else return false;
    emit dataChanged(index, index, { role } );
    return true ;
}


QVariant RallyPointModule::data(const QModelIndex &index, int role) const
{
    if (!hasIndex(index.row(), index.column(), index.parent()))
        return {};
    const RallyPointData &item = rallyPointCoordinateList.at(index.row());
    if (role == RPLongitudeRole)
        return item.m_RPLongitude;
    if (role == RPLatitudeRole)
        return item.m_RPLatitude;
    if (role == RPAltitudeRole)
        return item.m_RPAltitude;
    if (role == RPIndexRole)
        return item.m_RPIndex;
    if (role == RPSpeedRole)
        return item.m_RPSpeed;
    return {};
}


/*************************************************************************************************************
* @brief               This function will return rally point list data
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               void
* @return              QList<RallyPointData>
**************************************************************************************************************/
QList<RallyPointData> RallyPointModule:: getRallyPointListData()
{
    return rallyPointCoordinateList;
}

/*************************************************************************************************************
* @brief               This function will clear rally point model
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               void
* @return              void
**************************************************************************************************************/
void RallyPointModule ::clearRallyPoint(){
    m_globalRPIndex = 0;
    beginResetModel();
    rallyPointCoordinateList.clear();
    endResetModel();
}

/*************************************************************************************************************
* @brief               This function will remove rally point of given index from list.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               int
* @return              void
**************************************************************************************************************/
void RallyPointModule::removeRallyPointAtIndex(int index)
{
    beginRemoveRows(QModelIndex(), index, index);
    rallyPointCoordinateList.removeAt(index);
    m_globalRPIndex--;
    endRemoveRows();
}


/*************************************************************************************************************
* @brief               This function will return rally point list count
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               void
* @return              int
**************************************************************************************************************/
int RallyPointModule ::getRallyCount(){
    if(rallyPointCoordinateList.count() > 0){
        return rallyPointCoordinateList.count();
    }
    return 0;
}


/*************************************************************************************************************
* @brief               This function will save rally points into json file.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               QString m_filePath
* @return              void
**************************************************************************************************************/
void RallyPointModule :: saveRallyPoint(QString m_filePath)
{
    QJsonObject rootObject;
    QJsonObject rpCoordObj;
    QJsonArray rootArray;

    for(int i = 0; i < rallyPointCoordinateList.count();i++)
    {
        QJsonObject rpCoordObj;

        rpCoordObj.insert("rallyLat", rallyPointCoordinateList.at(i).getRPLatitude().toDouble());
        rpCoordObj.insert("rallyLon", rallyPointCoordinateList.at(i).getRPLongitude().toDouble());
        rpCoordObj.insert("rallyAlt", rallyPointCoordinateList.at(i).getRPAltitude().toDouble());
        rootArray.append(rpCoordObj);
    }
    rootObject.insert("rallyPoint",rootArray);
    QJsonDocument doc1(rootObject);
    if(QFile::exists(m_filePath))
    {
        QFile::remove(m_filePath);
    }
    QFile rallyPoint(m_filePath);
    rallyPoint.open(QFile::WriteOnly);

    QByteArray encryptedData = FileEncryptor::getInstance()->encryptFile(doc1.toJson());

    rallyPoint.write(encryptedData);
    rallyPoint.close();
}


/*************************************************************************************************************
* @brief               This function will read rally point json file and add into listmodel.
* @date                09/05/2020
* @author              Sujata Sirsat
* @param               QString m_filePath
* @return              void
**************************************************************************************************************/
bool RallyPointModule::readRallyPointJsonFile(QString m_filePath)
{
    QByteArray val;
    QFile file(m_filePath);
    if(file.exists()){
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
        QJsonObject jsonObj = doc.object();
        clearRallyPoint();
        rallyPointCoordinateList.clear();
        QJsonArray temp =  jsonObj.value("rallyPoint").toArray();

        for (int i=0;i<temp.size();i++)
        {
            GeofenceData polygon;
            double rallyPtLat = temp.at(i).toObject().value("rallyLat").toDouble();
            double rallyPtLon = temp.at(i).toObject().value("rallyLon").toDouble();
            double rallyPtAlt = temp.at(i).toObject().value("rallyAlt").toDouble();

            RallyPointData it;
            it.setRPLatitude(QString::number(rallyPtLat,'f',15));
            it.setRPLongitude(QString::number(rallyPtLon,'f',15));
            it.setRPAltitude(QString::number(rallyPtAlt,'f',6));

            QGeoCoordinate coord(rallyPtLat, rallyPtLon);
            addRallyPointAsset(coord,QString::number(rallyPtAlt),0,"RPCoord");
        }
    }

    return true;
}
