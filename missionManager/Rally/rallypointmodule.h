#ifndef RALLYPOINTMODULE_H
#define RALLYPOINTMODULE_H

#include <QObject>
#include <QDebug>
#include <QAbstractListModel>
#include <QGeoCoordinate>
#include <QGeoPath>
#include "rallypointdata.h"

enum RallyPointRoles {
    RPLatitudeRole = Qt::UserRole + 1,
    RPLongitudeRole,
    RPAltitudeRole,
    RPIndexRole,
    RPSpeedRole
};

class RallyPointModule : public QAbstractListModel
{
    Q_OBJECT
    Q_ENUMS(RallyPointRoles)
public:

    QList<RallyPointData> rallyPointCoordinateList;
    int m_globalRPIndex = 0;

    QHash<int,QByteArray> roleNames() const override {
        return {
            { RPLatitudeRole, "rallyLatitude" },
            { RPLongitudeRole, "rallyLongitude" },
            { RPAltitudeRole, "rallyAltitude" },
            { RPIndexRole, "rallyIndex" },
            { RPSpeedRole, "rallySpeed" }

        };
    }

    explicit RallyPointModule(QObject *parent = nullptr);
    Q_INVOKABLE bool addRallyPointAsset(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name);
    bool createRPAsset(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name);
    Q_INVOKABLE QList<RallyPointData> getRallyPointListData();
    Q_INVOKABLE void clearRallyPoint();
    Q_INVOKABLE void removeRallyPointAtIndex(int index);
    Q_INVOKABLE void refreshRallyPointModule(QGeoCoordinate coord,
                                             const QString &altitude,
                                             int index,
                                             const QString &name);

    Q_INVOKABLE int getRallyCount();

    Q_INVOKABLE void saveRallyPoint(QString m_filePath);
    Q_INVOKABLE bool readRallyPointJsonFile(QString m_filePath);


    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    bool setData(const QModelIndex &index, const QVariant &value, int role) override;
    QVariant data(const QModelIndex & index, int role = Qt::DisplayRole) const override;

signals:
    void rallyPointModelDataChanged();

};

#endif // RALLYPOINTMODULE_H
