#ifndef MYLISTMODEL_H
#define MYLISTMODEL_H
#include <QJsonArray>
#include <QJsonObject>
#include <QObject>
#include <QDebug>
#include <QAbstractListModel>
#include <QGeoCoordinate>
#include <QGeoPath>
#include "mylistitem.h"
#include "RPAConf/settingshandler.h"
#include "camera.h"

enum MyRoles {
    LatitudeRole = Qt::UserRole + 1,
    LongitudeRole,
    AltitudeRole,
    IndexRole,
    SpeedRole,
    GimbalPitch,
    GimbalYaw,
    GimbalRoll,
    CameraAction,
    ObjectDropAction,
    coordType
};


class MyListModel : public QAbstractListModel
{
    Q_OBJECT
    Q_ENUMS(MyRoles)

    CameraTriggerController camTrigg;

public:
    QGeoPath m_path;

    QHash<int,QByteArray> roleNames() const override {
        return { { LatitudeRole, "latitude" },
            { LongitudeRole, "longitude" },
            { AltitudeRole, "altitude" },
            { IndexRole, "indexData" },
            { SpeedRole, "flightSpeed" },
            { GimbalPitch,"gimbalPitch"},
            { GimbalYaw, "gimbalYaw"},
            { GimbalRoll, "gimbalRoll"},
            { CameraAction, "cameraAction"},
            { ObjectDropAction, "objectDropAction"},
            { coordType, "coordType"}
        };
    }


    explicit MyListModel(QObject *parent = nullptr);
    Q_INVOKABLE bool addAsset(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name,const QString &gimbalPitch,const QString &gimbalYaw,const QString &gimbalRoll,const QString &hoverTime,const QString &coordType ,const QString &cameraAction,const QString &objectDrop);
    Q_INVOKABLE bool addHomeAsset(QGeoCoordinate coord , const QString &altitude, const QString &speed, const QString &name,const QString &gimbalPitch,const QString &gimbalYaw,const QString &gimbalRoll,const QString &hoverTime ,const QString &coordType, const QString &cameraAction,const QString &objectDrop);

    bool createAsset(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name,const QString &gimbalPitch,const QString &gimbalYaw,const QString &gimbalRoll,const QString &hoverTime ,const QString &coordType,const QString &cameraAction,const QString &objectDrop);
    Q_INVOKABLE void refreshListModel(int index, QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name,const QString &gimbalPitch,const QString &gimbalYaw,const QString &gimbalRoll,const QString &hoverTime ,const QString &coordType,const QString &cameraAction,const QString &objectDrop);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    bool setData(const QModelIndex &index, const QVariant &value, int role) override;
    QVariant data(const QModelIndex & index, int role = Qt::DisplayRole) const override;

    Q_INVOKABLE void clearData();
    Q_INVOKABLE double printGeoCoordinates();
    Q_INVOKABLE double getTotalPlanDistance();

    QList<QGeoCoordinate> MyListItemtoQGeocordinateList(QList<MyListItem> cordinateList);
    Q_INVOKABLE int waypointUpload();
    Q_INVOKABLE double updatePlanUplaodProgressvalue(int);
    Q_INVOKABLE void waypointDownload();
    Q_INVOKABLE void addOpenAssest();
    Q_INVOKABLE void clearDataMarkers();
    Q_INVOKABLE void removeAssetAtIndex(int index);

    Q_INVOKABLE double getLatitudeFromList(int listIndex);
    Q_INVOKABLE double getLongitudeFromList(int listIndex);
    Q_INVOKABLE double getAltitudeFromList(int listIndex);
    Q_INVOKABLE float getSpeedFromList(int listIndex);
    Q_INVOKABLE float getDoConditionalDelayFromList(int listIndex);
    Q_INVOKABLE float getGimbalRollFromList(int listIndex);
    Q_INVOKABLE float getGimbalPitchFromList(int listIndex);
    Q_INVOKABLE float getGimbalYawFromList(int listIndex);
    Q_INVOKABLE int getCameraActionFromList(int listIndex);
    Q_INVOKABLE int getListCount();
    Q_INVOKABLE double getFirstWaypointLatitude();
    Q_INVOKABLE double getFirstWaypointLongitude();
    Q_INVOKABLE void applyAltitudeSpeedToAllWp(const  QString &newAltitude, const  QString &newSpeed);
    Q_INVOKABLE void setNewAltitudeToWaypoint(const  QString &newAltitude, int listIndex);
    Q_INVOKABLE void setNewSpeedToWaypoint(const  QString &newSpeed, int listIndex);
    Q_INVOKABLE void setNewGimbalPitchToWaypoint(const  QString &newPitch, int listIndex);
    Q_INVOKABLE void setNewDoConditionalDelay(const  QString &newDoDelay, int listIndex);
    Q_INVOKABLE void setNewGimbalYawToWaypoint(const  QString &newYaw, int listIndex);
    Q_INVOKABLE void setNewGimbalRollToWaypoint(const  QString &newRoll, int listIndex);
    Q_INVOKABLE void setNewCameraActionToWaypoint(const QString &newCameraAction, int listIndex);
    Q_INVOKABLE int checkMylistIsEmpty(QGeoCoordinate coord, const QString &altitude, const QString &speed, const QString &name,const QString &gimbalPitch,const QString &gimbalYaw,const QString &gimbalRoll,const QString &hoverTime ,const QString &coordType,const QString &cameraAction,const QString &objectDrop);
    Q_INVOKABLE void saveFile(QString m_FilePath, int cameraAction, int objectDrop);
    Q_INVOKABLE QString getFlightAltitudeFromFile();
    Q_INVOKABLE double getFlightSpeedFromFile();
    Q_INVOKABLE QString getJSONFile(QString jsonFile);
    QJsonObject rootObject;
    QJsonObject m_wayPointJsonObject;
    QJsonArray rootObject1;
    QJsonArray rootObject2;
    QJsonArray rootObject3;

    double m_totalPlanDistance;
    double m_totalPlanDistanceplusrtl;
    double m_totalPlanDistanceForTimeCal;

signals:
    void modelDataChanged();
    void waypointUploadSignal();

public:
    QList<MyListItem> myList;
    QList<MyListItem> surveyList;
    QList<MyListItem> m_downloadedPath;
    ReadDatabase m_readDatabase;
    int m_globalIndex = 0;
    int m_globalIndexNew = 0;
    int m_listUpdate = 0;
    QString m_flightAltitudeFromFile;
    QString m_fileName;
    QString m_waypointPlanTotalTime;
    double m_flightSpeedFromFile;
    double m_calcDistance = 0;
    double m_planUploadProgressValue = 0;

    double calcTakeoffLandTime();
    Q_INVOKABLE QString calcTotalWaypointFlightTime();
    Q_INVOKABLE double printGeoCoordinateswithRTLDist();
    Q_INVOKABLE QString calcTotalWaypointFlightTimewithRTL();
    Q_INVOKABLE QStringList getListIndicesStartingFromOne();
    Q_INVOKABLE int getObjectDropActionFromList(int listIndex);
    Q_INVOKABLE void setNewObjectDropToWaypoint(const QString &newObjectDrop, int listIndex);
};

#endif // MYLISTMODEL_H
