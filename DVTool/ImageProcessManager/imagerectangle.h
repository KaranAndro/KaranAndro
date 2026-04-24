#ifndef IMAGERECTANGLE_H
#define IMAGERECTANGLE_H

#include <QObject>
#include<QDebug>
#include <QProcess>
#include<QFile>
#include<QDir>
#include<QJsonDocument>
#include<QJsonObject>
#include<QJsonArray>
#include<QUrl>
#include <QQmlApplicationEngine>
#include <QAbstractListModel>
#include <QGeoCoordinate>
#include "imagerectanglehelper.h"


enum RectangleRole {
    Lat1 = Qt::UserRole + 1,
    Longi1,
    Lat2,
    Longi2,
    Lat3,
    Longi3,
    Lat4,
    Longi4,
    ImgLat,
    ImgLongi,
    ImgYaw,
    ImgPath,
    ObjName,
    IndexRect,
};

class ImageRectangle : public QAbstractListModel
{
    Q_OBJECT
    Q_ENUMS(RectangleRole)
public:

    QList<ImageRectangleHelper> myList;
    int m_globalIndex = 0;
    double lattitude, longitude;

    QHash<int,QByteArray> roleNames() const override {
        return { { Lat1, "getFirstLat" },
            { Longi1, "getFirstLong" },
            { Lat2, "getSecLat" },
            {Longi2, "getSecLong"},
            { Lat3, "getThirdLat" },
            {Longi3, "getThirdLong"},
            { Lat4, "getFourthLat" },
            {Longi4, "getFourthLong"},
            {ImgLat, "getImgLat"},
            {ImgLongi, "getImgLong"},
            {ImgYaw, "getImgYaw"},
            {ImgPath, "getImgPath"},
            {ObjName, "getObjectName"},
            { IndexRect, "indexData" }

        };
    }
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    bool setData(const QModelIndex &index, const QVariant &value, int role) override;
    QVariant data(const QModelIndex & index, int role = Qt::DisplayRole) const override;

    explicit ImageRectangle(QObject *parent = nullptr);
    Q_INVOKABLE int getListCount();

    Q_INVOKABLE bool addAsset(QGeoCoordinate coord1, QGeoCoordinate cord2, QGeoCoordinate cord3,
                              QGeoCoordinate cord4, QGeoCoordinate imageCord,double imgYaw,
                              QString imgPath,   const QString &name);
    bool createAsset(QGeoCoordinate coord1, QGeoCoordinate cord2, QGeoCoordinate cord3,
                     QGeoCoordinate cord4,QGeoCoordinate imageCord,double imgYaw,
                     QString imgPath,  const QString &name);

    Q_INVOKABLE void clearDataMarkers();
    Q_INVOKABLE double getLat1FromList(int listIndex);
    Q_INVOKABLE double getLongi1fromList(int listIndex);
    Q_INVOKABLE double getLat2FromList(int listIndex);
    Q_INVOKABLE double getLongi2fromList(int listIndex);
    Q_INVOKABLE double getLat3FromList(int listIndex);
    Q_INVOKABLE double getLongi3fromList(int listIndex);
    Q_INVOKABLE double getLat4FromList(int listIndex);
    Q_INVOKABLE double getLongi4fromList(int listIndex);

};

#endif // IMAGERECTANGLE_H
