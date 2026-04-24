/*
 *  kmlfilecontroller.h
 *
 *  Created on: 16-Jun-2020
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : KMLFileController class is responsible to store the parameters selected by user into KML file.
 *                This class will add the polygon and polyline into KML file. It is responsible to add mission
 *                and fence into KML file.
 *   Copyright: PDRL@2020
 */


#ifndef KMLFILECONTROLLER_H
#define KMLFILECONTROLLER_H

#include <QObject>
#include <QGeoCoordinate>
#include <KML/kmldocument.h>
#include "MissionManager/Mission/MissionMarker/mylistitem.h"
#include "MissionManager/GeoFence/geofencedata.h"

class KMLFileController : public KMLDocument
{
public:
    KMLFileController();
    static const char* surveyPolygonStyleName;
    void addMissionsToKML(QList<MyListItem> cordinateList, QString kmlFile);
    void addFenceInToKML(QList<GeofenceData> cordinateList, QString kmlFile);
    bool loadPolylineFromFile(const QString& kmlFile, QList<QGeoCoordinate>& coordinates);
    bool loadPolygonFromFile(const QString& kmlFile, QList<QGeoCoordinate>& vertices);
    bool isPatternPolygon();

private:
    static const char* missionLineStyleName;
    void addStyles();
    static QDomDocument loadFile(const QString& kmlFile);
    bool isPolyline = false;
    bool isPolygon = false;

};

#endif // KMLFILECONTROLLER_H
