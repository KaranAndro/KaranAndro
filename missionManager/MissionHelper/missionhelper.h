#ifndef MISSIONHELPER_H
#define MISSIONHELPER_H


#include <QObject>
#include <QtDebug>
#include <QQmlProperty>
#include <QQuickItem>
#include <QtMath>
#include <QGeoCoordinate>
#include <QList>
#include "math.h"
#include "MissionManager/GeoFence/geofencedata.h"
#include "DVTool/utm.h"
#include "string.h"
#include "VehicleManager/CommLink/readdatabase.h"
#include <opencv2/opencv.hpp>
#include <QClipboard>
#include <QQmlContext>
#include <QGuiApplication>
#include <QQmlApplicationEngine>


#define EARTH_RADIUS 6371.0 // km

class MissionHelper : public QObject
{
    Q_OBJECT

    static MissionHelper *m_instance;

public:
    explicit MissionHelper(QObject *parent = nullptr);
    double x;
    double y;
    double m_sensorHeight = 0;
    double m_surveyAltitude = 0;
    double m_sensorWidth = 0;
    double m_sensorFocalLength = 0;
    QString m_cameraName;


    Q_INVOKABLE double calcHeadingBetweenTwoGeocoordinates(QGeoCoordinate, QGeoCoordinate);

    Q_INVOKABLE double calcDistanceBetweenTwoWaypoint(QGeoCoordinate, QGeoCoordinate);

    Q_INVOKABLE QGeoCoordinate calcDestinationGeocoordFromHeading(QGeoCoordinate sourceCoord, double distanceToTravel, double bearingAngle);

    Q_INVOKABLE QGeoCoordinate calcMidpointGeocoordinate(QGeoCoordinate source, QGeoCoordinate destination);

    static MissionHelper *getInstance();

    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}



    Q_INVOKABLE double getImageMapPointToUTMX();
    Q_INVOKABLE double getImageMapPointToUTMY();
    Q_INVOKABLE void  getImageBB();
    Q_INVOKABLE void getImageBB(float frameClkX, float frameClkY, float frameMaxX, float frameMaxY);
    Q_INVOKABLE void calcOverlapFootprint();
    Q_INVOKABLE void setTextToClipboard(const QString &text) {
        QClipboard *clipboard = QGuiApplication::clipboard();
        clipboard->setText(text);
    }

signals:
    void footprintDataChangedMarker();
    void footprintDataChanged();

};

#endif // MISSIONHELPER_H
