#ifndef PATHCONTROLLER_H
#define PATHCONTROLLER_H

#include <QGeoPath>
#include <QGeoCoordinate>
#include <QVector>
#include <QVariantList>
#include <cmath>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTimer>
#include <MissionManager/Mission/MissionMarker/mylistmodel.h>
#include <MissionManager/Mission/MissionMarker/mylistitem.h>
#include <VehicleManager/CommLink/myserialport.h>
#include "MissionManager/GeoFence/geofencedata.h"
#include "MissionManager/Mission/MissionOpen/fileopenwrapper.h"

typedef struct MapCircle{
    QGeoCoordinate centre;
    double radius;
}MapCircle;

class PathController: public QObject{
    Q_OBJECT
    Q_PROPERTY(QGeoPath geopath READ geoPath WRITE setGeoPath NOTIFY geopathChanged)
    Q_PROPERTY(QGeoPath completedGeoPath READ completedPath WRITE setCompletedPath NOTIFY completedPathChanged)
    Q_PROPERTY(QGeoPath geofencePathLine READ geofencePath WRITE setGeofencePath NOTIFY geofencePathChanged)

public:
    explicit PathController(QObject *parent = nullptr);

    QList<QGeoCoordinate> m_pathCoordList;

    QGeoPath geoPath() const;
    QGeoPath completedPath() const;
    QGeoPath geofencePath() const;

    Q_INVOKABLE void setGeoPath(const QGeoPath &geoPath);
    Q_INVOKABLE void setCompletedPath(const QGeoPath &geoPath);
    Q_INVOKABLE void setGeofencePath(const QGeoPath &geoPath);

    Q_INVOKABLE void clearGeoPath();
    Q_INVOKABLE void clearGeofenceGeoPath();
    Q_INVOKABLE void clearCompletedPath();

    Q_INVOKABLE void addGeoCoordinates(QGeoCoordinate coord);
    Q_INVOKABLE void addHomeGeoCoordinates(QGeoCoordinate homeCoordinate);
    Q_INVOKABLE void addGeofenceCoordinates(QGeoCoordinate geofenceCoord);
    Q_INVOKABLE void addGeofenceCoordinatesAtIndex(QGeoCoordinate geofenceCoord,int Index);

    Q_INVOKABLE void addCoordinatesAtIndex(QGeoCoordinate geofenceCoord,int Index);

    Q_INVOKABLE void removeGeoCoordinates(QGeoCoordinate coord);
    Q_INVOKABLE void removeGeoCoordinateAtIndex(int index);
    Q_INVOKABLE void removeGeofenceCoordinateAtIndex(int index);
    Q_INVOKABLE void addCompletedPathGeoCoordinates(QGeoCoordinate coord);


    Q_INVOKABLE void addDownloadedPath();
    Q_INVOKABLE void addOpenPath();

    Q_INVOKABLE void openGeofencePath();
    Q_INVOKABLE void openGeofencePathToEdit();
    Q_INVOKABLE void saveAsFileJson(QString fileName);
    Q_INVOKABLE void replaceGeoCoordinate(int index, QGeoCoordinate coord);
    Q_INVOKABLE void replaceFenceCoordinate(int index, QGeoCoordinate fenceCoord);

    QJsonObject rootObject;
    QJsonObject m_wayPointJsonObject;
    QJsonArray rootObject1;
    QList<MyListItem> newlist;

    Q_INVOKABLE void clearAllGeoPaths();
    Q_INVOKABLE void generateFenceForMission(double margin);

    //No fly avoid planning functions
    Q_INVOKABLE QVariantList generateAreaPath(const QGeoCoordinate& center, double radius, int areaType, int numPoints, const QVariantList& polygonPoints);
    Q_INVOKABLE double haversineDistance(const QGeoCoordinate &coord1, const QGeoCoordinate &coord2);
    Q_INVOKABLE bool isPathInNoFlyZone(const QVariantList &lines, const QVariantList &noFlyZones);
    Q_INVOKABLE QVariantList interpolatePoints(const QGeoCoordinate &point1, const QGeoCoordinate &point2, double distance);
signals:
    void geopathChanged();
    void completedPathChanged();
    void geofencePathChanged();

private:
    QGeoPath mGeoPath;
    QGeoPath m_completedPath;
    QGeoPath m_geofencePath;

    QList<GeofenceData> storedGeofenceList;
    QList<QGeoCoordinate> coordList;

    int m_globalIndex = 0;
    int m_globalIndexGeoFence = 0;
    int indexCount = 0;
    int m_obstacleIndex = 0;
    int m_obstacleCircleIndex = 0;

    FileOpenWrapper m_fileOpenWrapper;

};

#endif // PATHCONTROLLER_H
