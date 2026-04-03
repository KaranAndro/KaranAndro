#include "imagerectangle.h"
#include "mainwindowglobalcontext.h"

ImageRectangle::ImageRectangle(QObject *parent) : QAbstractListModel(parent)
{

}


int ImageRectangle::getListCount()
{
    return myList.count();
}

bool ImageRectangle::addAsset(QGeoCoordinate coord1, QGeoCoordinate cord2, QGeoCoordinate cord3,
                              QGeoCoordinate cord4,QGeoCoordinate imageCord, double imgYaw,
                              QString imgPath, const QString &name)
{

    m_globalIndex++;
    return createAsset(coord1,cord2, cord3, cord4,imageCord,imgYaw,imgPath,name);
}

void ImageRectangle::clearDataMarkers()
{
    m_globalIndex = 0;
    beginResetModel();
    myList.clear();
    endResetModel();
}

double ImageRectangle::getLat1FromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].lat1.toDouble();
    }
    return 0;
}

double ImageRectangle::getLongi1fromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].longi1.toDouble();
    }
    return 0;
}

double ImageRectangle::getLat2FromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].lat2.toDouble();
    }
    return 0;
}

double ImageRectangle::getLongi2fromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].longi2.toDouble();
    }
    return 0;
}

double ImageRectangle::getLat3FromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].lat3.toDouble();
    }
    return 0;
}

double ImageRectangle::getLongi3fromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].longi3.toDouble();
    }
    return 0;
}

double ImageRectangle::getLat4FromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].lat4.toDouble();
    }
    return 0;
}

double ImageRectangle::getLongi4fromList(int listIndex)
{
    if(myList.count()>0 && listIndex >= 0){
        return myList[listIndex].longi4.toDouble();
    }
    return 0;
}
bool ImageRectangle::createAsset(QGeoCoordinate coord1, QGeoCoordinate cord2, QGeoCoordinate cord3,
                                 QGeoCoordinate cord4,QGeoCoordinate imageCord,double imgYaw,
                                 QString imgPath,  const QString &name)
{
    beginInsertRows(QModelIndex(), rowCount(), rowCount());
    ImageRectangleHelper it;
    it.setLat1(QString::number(coord1.latitude(),'f',6));
    it.setLongi1(QString::number(coord1.longitude(),'f',6));

    it.setLat2(QString::number(cord2.latitude(), 'f', 6));
    it.setLongi2(QString::number(cord2.longitude(),'f',6));

    it.setLat3(QString::number(cord3.latitude(), 'f', 6));
    it.setLongi3(QString::number(cord3.longitude(),'f',6));

    it.setLat4(QString::number(cord4.latitude(), 'f', 6));
    it.setLongi4(QString::number(cord4.longitude(),'f',6));

    it.setImgLat(QString::number(imageCord.latitude(),'f',6));
    it.setImgLong(QString::number(imageCord.longitude(),'f',6));

    it.setImgYaw(QString::number(imgYaw,'f',6));

    it.setImagePath(imgPath);

    it.setObjName(name);

    it.setIndex(QString::number(m_globalIndex));
    myList << it;
    endInsertRows();
    return true;

}
int ImageRectangle::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;
    return myList.size();
}


bool ImageRectangle::setData(const QModelIndex &index, const QVariant &value, int role)
{
    if (!hasIndex(index.row(), index.column(), index.parent()) || !value.isValid())
        return false;

    ImageRectangleHelper &item = myList[index.row()];
    if (role == Lat1) item.lat1 = value.toString();
    else if (role == Longi1) item.longi1 = value.toString();
    else if (role == Lat2) item.lat2 = value.toString();
    else if (role == Longi2) item.longi2 = value.toString();
    else if (role == Lat3) item.lat3 = value.toString();
    else if (role == Longi3) item.longi3 = value.toString();
    else if (role == Lat4) item.lat4 = value.toString();
    else if (role == Longi4) item.longi4 = value.toString();
    else if (role == ImgLat) item.imgLat = value.toString();
    else if (role == ImgLongi) item.imgLong = value.toString();
    else if (role == ImgYaw) item.imgYaw = value.toString();
    else if (role == ImgPath) item.imagePath = value.toString();
    else if (role == ObjName) item.objName = value.toString();
    else if(role == IndexRect) item.index = value.toString();
    else return false;
  //  emit dataChanged(index, index, { role } );
    return true ;
}


QVariant ImageRectangle::data(const QModelIndex &index, int role) const
{
    if (!hasIndex(index.row(), index.column(), index.parent()))
        return {};
    const ImageRectangleHelper &item = myList.at(index.row());
    if (role == Longi1)
        return item.longi1;
    if (role == Lat1)
        return item.lat1;
    if (role == Longi2)
        return item.longi2;
    if (role == Lat2)
        return item.lat2;
    if (role == Longi3)
        return item.longi3;
    if (role == Lat3)
        return item.lat3;
    if (role == Longi4)
        return item.longi4;
    if (role == Lat4)
        return item.lat4;
    if (role == ImgLat)
        return item.imgLat;
    if (role == ImgLongi)
        return item.imgLong;
    if (role == ImgYaw)
        return item.imgYaw;
    if (role == ImgPath)
        return item.imagePath;
    if (role == ObjName)
        return item.objName;
    if (role == IndexRect)
        return item.index;
    return {};
}

