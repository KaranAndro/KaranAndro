#ifndef FILEOPENWRAPPER_H
#define FILEOPENWRAPPER_H

#include <QJsonDocument>
#include <QJsonParseError>
#include <QJsonArray>
#include <QObject>
#include <QDesktopServices>
#include "filemissionopen.h"
#include "RPAConf/settingshandler.h"

class FileOpenWrapper : public QObject
{
    Q_OBJECT
public:
    explicit FileOpenWrapper(QObject *parent = nullptr);

    Q_INVOKABLE bool readJsonFile();
    Q_INVOKABLE bool readGeofenceJsonFile();
    Q_INVOKABLE void readFileName(QString);
    Q_INVOKABLE void readGeofenceFileName(QString );
   Q_INVOKABLE void readGeneralSettingsFile(QString );
    Q_INVOKABLE void readPlanConfigFile(QString );


    QString m_fileName;
    QString m_geofenceFileName;
    QString m_geofencePolygonFileName;
    QString m_obsGeofenceFileName;
    QString m_permissionArtifactListName;

    QJsonArray m_missionCoordObj;
    QJsonArray m_geofenceCoordObj;
    QJsonArray m_geofencePolygonCoordObj;
    QJsonArray m_obsGeofenceCoordObj;
    QJsonObject m_generalSettObj;
    QJsonObject m_planConfigObj;
    QJsonObject m_GlobalGeofenceCord;
    QJsonObject m_GlobalGeofencePolygonCord;
    QJsonObject m_missionCoordObjFinal;
    QJsonObject m_ObstacleObject;

    QList<MyListItem> m_OpenPath;
    QList<GeofenceData> m_openGeofencePath;
    QList<GeofenceData> m_openGeofencePolygonPath;
     QList<GeofenceData> m_obsOpenGeofencePath;
    QList<QString> m_permissionArtifactList;
    QList<QGeoCoordinate>m_tempObstCoord;

signals:

public slots:
};

#endif // FILEOPENWRAPPER_H
