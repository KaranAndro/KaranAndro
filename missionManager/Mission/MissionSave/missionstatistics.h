#ifndef MISSIONSTATISTICS_H
#define MISSIONSTATISTICS_H

#include <QObject>
#include <QDebug>
#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include <QJsonArray>
#include <QJsonObject>
#include <QObject>
#include <QDebug>
#include <QGeoCoordinate>
#include <QGeoPath>
#include "MissionManager/Mission/MissionUpload/flightflyplanning.h"

class MissionStatistics : public QObject
{
    Q_OBJECT
    static MissionStatistics *m_instance;

    QJsonObject m_missionStatisticJsonObject;
    QJsonObject rootObject2;
    QJsonArray rootObject3;

    QJsonArray jsonRead;

    int m_editPlanFlag = 0;
    int m_verticalPlanFlag = 0;
    int m_survayCoordCount = 0;
    double m_survayCamTriggDist = 0;
    int m_survayCamTriggFlag = 0;
    double m_verticalPlanMaxAlt = 0;
    double m_roiLatitude = 0;
    double m_roiLongitude = 0;
    int m_crossGridEnable = 0;
    double m_imageFootprintHeight = 0;
    double m_imageFootprintWidth = 0;

    double m_planeMinSpeed = 0;
    double m_planeMaxSpeed = 0;
    double m_takeOffAlt = 0;
    double m_landAlt = 0;
    QString m_vehicleType = "";
    int m_wpRadius = 0;
    bool m_sprayingType = false;
    bool m_headingLockStatus = false;
    int m_sprayLockHeading = 0;
    QString m_startPoint,m_cameraName;
    double m_geofenceMargin;
    double m_fenceArea;

    double m_cameraSensorHeight, m_cameraSensorWidth, m_cameraType, m_cameraFocalLength,
    m_imageFrontOverlap, m_imageSideOverlap, m_imageCount,  m_missionSpeed, m_surveyAltitude,
    m_surveyArea, m_turnaroundDistance, m_turnaroundAngle, m_defaultMissionAltitude,
    m_defaultMissionSpeed, m_pumpRate,m_pumpSpeed, m_missionHomeLatitude, m_missionHomeLongitude, m_homeAltitude,m_flightGSD,m_imageWidth,m_imageHeight ;
    int m_missionType;
    Flightflyplanning flightFly;

    QString m_flightTime ;

    double m_circleRadius, m_circleHomeLat, m_circleHomeLng, m_circleFirstCoordAngle,
    m_cirResizeCoordLat,m_cirResizeCoordLng;
    bool m_circleDirection;
    int m_circleCoordCount = 0;
    int  m_circularMissionEditflag = 0;
    bool m_roiEnable = false;

    double m_overshootTop,m_overshootBottom,m_leadInTop,m_leadInBottom,m_takeOffalt,m_landalt;

public:

    QJsonObject m_missionStatObj;
    QJsonObject m_MissionStatArrayNew;
    explicit MissionStatistics(QObject *parent = nullptr);

    static MissionStatistics *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void saveMissionStatistics(QString m_FilePath);
    Q_INVOKABLE bool readMissionStatistics(QString);
    Q_INVOKABLE double getMissionSpeed();
    Q_INVOKABLE int getMissionType();
    Q_INVOKABLE void setEditPlanFlag( int );
    Q_INVOKABLE int getEditPlanFlag();
    Q_INVOKABLE double getMissionHomeLatitude();
    Q_INVOKABLE double getMissionHomeLongitude();
    Q_INVOKABLE double getTakeoffAlt();
    Q_INVOKABLE double getLandAlt();
signals:
    void missionEdit();
    void savePlanFlag();
};

#endif // MISSIONSTATISTICS_H
