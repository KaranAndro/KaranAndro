#ifndef FILEMISSIONOPEN_H
#define FILEMISSIONOPEN_H

#include <QObject>
#include "MissionManager/Mission/MissionMarker/mylistmodel.h"
#include "MissionManager/Mission/MissionMarker/mylistitem.h"
#include "MissionManager/GeoFence/geofencedata.h"

class FileMissionOpen : public QObject
{
    Q_OBJECT
public:
    static FileMissionOpen* m_fileOpen;
    static FileMissionOpen* getInstance();
    QList<MyListItem> m_OpenPath;
     QList<GeofenceData> m_openGeofencePath;
     QList<GeofenceData> m_openGeofencePolygonPath;
     QList<GeofenceData> m_obsOpenGeofencePath;

signals:

public slots:
};

#endif // FILEMISSIONOPEN_H
