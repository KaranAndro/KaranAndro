#ifndef LIVETRACKERMARKER_H
#define LIVETRACKERMARKER_H

#include <QObject>
#include <QDebug>
#include <QAbstractListModel>
#include <QGeoCoordinate>
#include "LiveTracking/livetrackerhelper.h"

enum MyTrackerRoles {
    LatitudetrackRole = Qt::UserRole + 1,
    LongitudetrackRole,
    AltitudetrackRole,
    IndextrackRole
};

class LiveTrackerMarker : public QAbstractListModel
{
    Q_OBJECT
    Q_ENUMS(MyTrackerRoles)
public:
    explicit LiveTrackerMarker(QObject *parent = nullptr);
    QList<LiveTrackerHelper> myList;

    int m_globalIndex = 0;

    QHash<int,QByteArray> roleNames() const override {
        return { { LatitudetrackRole, "latitude" },
            { LongitudetrackRole, "longitude" },
            { AltitudetrackRole, "altitude" },
            { IndextrackRole, "indexData" }

        };
    }

    Q_INVOKABLE int getListCount();
    Q_INVOKABLE bool addAsset(QGeoCoordinate coord, const QString &altitude, const QString &name);

    bool createAsset(QGeoCoordinate coord, const QString &altitude, const QString &name);
    Q_INVOKABLE double getLatitudeFromList(int listIndex);
    Q_INVOKABLE double getLongitudeFromList(int listIndex);
    Q_INVOKABLE double getAltitudeFromList(int listIndex);
    Q_INVOKABLE void clearDataMarkers();
    //Q_INVOKABLE void refreshListModel(int index, QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name,const QString &gimbalPitch,const QString &gimbalYaw,const QString &gimbalRoll,const QString &hoverTime ,const QString &cameraAction);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    bool setData(const QModelIndex &index, const QVariant &value, int role) override;
    QVariant data(const QModelIndex & index, int role = Qt::DisplayRole) const override;


signals:

};

#endif // LIVETRACKERMARKER_H
