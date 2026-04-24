/*
 *  kmlDocument.h
 *
 *  Created on: 16-Jun-2020
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : KMLDocument class is responsible to handle the operations related to KML file creation and reading KML file.
 *                This class contains all the tags related to KML file.
 *                KML is a file format used to display geographic data in an Earth browser such as Google Earth.
 *                You can create KML files to pinpoint locations, add image overlays, and expose rich data in new ways.
 *                KML is an international standard maintained by the Open Geospatial Consortium, Inc. (OGC).
 *   Copyright: PDRL@2020
 */


#ifndef KMLDOCUMENT_H
#define KMLDOCUMENT_H

#include <QDomDocument>
#include <QDomElement>
#include <QGeoCoordinate>

class KMLDocument : public QDomDocument
{
public:
    KMLDocument(const QString& name);

    void addTextElement(QDomElement& parentElement, const QString& name, const QString& value);

    QString kmlColorString(const QColor& color, double opacity = 1);
    QString kmlCoordString(const QGeoCoordinate& coord, QString speed, QString gimbalPitch, QString gimbalRoll, QString gimbalYaw);
    QString kmlFenceCoordString(const QGeoCoordinate& coord);

    //QString kmlCoordString(double latitude, double longitude, double altitude, QString speed, QString gimbalPitch, QString gimbalRoll, QString gimbalYaw);
    void addLookAt(QDomElement& parentElement, const QGeoCoordinate& coord, QString speed, QString gimbalPitch, QString gimbalRoll, QString gimbalYaw);

    static const char* balloonStyleName;

protected:
    QDomElement m_rootDocumentElement;


private:
    void addStandardStyles(void);
};

#endif // KMLDOCUMENT_H
