#ifndef GEOFENCEPOLYGON_H
#define GEOFENCEPOLYGON_H

#include <QJsonArray>
#include <QJsonObject>
#include <QObject>
#include <QDebug>
#include <QAbstractListModel>
#include <QGeoCoordinate>
#include <QGeoPath>
#include "RPAConf/settingshandler.h"
#include "geofencedata.h"

enum FenceRoles {
    FenceLatitudeRole = Qt::UserRole + 1,
    FenceLongitudeRole,
    FenceAltitudeRole,
    FenceIndexRole,
    FenceSpeedRole
};

class GeoFencePolygon :   public QAbstractListModel
{
    Q_OBJECT
    Q_ENUMS(FenceRoles)
public:

    QJsonObject rootObject;
    QJsonObject obsRootObject;
    QJsonObject m_geofenceJsonObject;
    QJsonObject m_obsGeofenceJsonObject;
    QJsonArray rootObject1;
    QJsonArray obsRootObject1;
    QList<GeofenceData> geoFenceCoordinateList;
    QList<GeofenceData> geoFenceCoordPolygonList;
    QList<GeofenceData> obsGeoFenceCoordPolygonList;
    QList<GeofenceData> m_downloadedGeofencePath;
    QList<GeofenceData> obsGeofencePath;
    int m_globalFenceIndex = 0;
    int m_globalIndexNew = 0;
    QString m_fileName;
    QGeoPath m_path;

    QHash<int,QByteArray> roleNames() const override {
        return {
            { FenceLatitudeRole, "fenceLatitude" },
            { FenceLongitudeRole, "fenceLongitude" },
            { FenceAltitudeRole, "fenceAltitude" },
            { FenceIndexRole, "fenceIndex" },
            { FenceSpeedRole, "fenceSpeed" }

        };
    }
    explicit GeoFencePolygon(QObject *parent = nullptr);

    Q_INVOKABLE void addSurveyMidCoordPolygonAssetAtIndex(QGeoCoordinate coord, int index);
    Q_INVOKABLE bool addGeoFenceAsset(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name);
    Q_INVOKABLE bool addGeoFenceHomeAsset(QGeoCoordinate coord , const QString &altitude, const QString &speed, const QString &name);
    bool createGeoFenceAsset(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name);
    Q_INVOKABLE void refreshFenceListModel(int index, QGeoCoordinate coord , const QString &altitude, const QString &speed, const QString &name);
    Q_INVOKABLE int checkFencelistIsEmpty(QGeoCoordinate coord,const QString &altitude, const QString &speed);

    Q_INVOKABLE void saveGeofenceData(QString m_FilePath);

    Q_INVOKABLE void saveDGCAFence(QString m_FilePath);

    Q_INVOKABLE void addGeofenceIntoAssest();
    Q_INVOKABLE bool pointInsidePolygon(int);

    Q_INVOKABLE bool checkRallyPointIsInsidePolygon();

    Q_INVOKABLE bool checkLatLongInsideFence(double lat,double lng);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    bool setData(const QModelIndex &index, const QVariant &value, int role) override;
    QVariant data(const QModelIndex & index, int role = Qt::DisplayRole) const override;

    Q_INVOKABLE void clearGeoFenceData();
    Q_INVOKABLE bool removeGeofenceAssetAtIndex(int index);

    Q_INVOKABLE QList<GeofenceData> getGeoFenceListData();
    Q_INVOKABLE double getFenceLatitudeFromList(int listIndex);
    Q_INVOKABLE double getFenceLongitudeFromList(int listIndex);
    Q_INVOKABLE double getFenceAltitudeFromList(int listIndex);
    Q_INVOKABLE float getFenceSpeedFromList(int listIndex);
    Q_INVOKABLE int getGeoFenceListCount();
    Q_INVOKABLE int geofenceUpload();

    Q_INVOKABLE QList<QGeoCoordinate> MyListItemtoQGeocordinateList(QList<GeofenceData> cordinateList);

    Q_INVOKABLE QStringList getListGeoFenceStartingFromOne();
signals:
    void showGeofenceErrorMessage();
    void fenceModelDataChanged();

};

#endif // GEOFENCEPOLYGON_H
