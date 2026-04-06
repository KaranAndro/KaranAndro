/*
 *  kmlfilecontroller.cpp
 *
 *  Created on: 16-Jun-2020
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : KMLFileController class is responsible to store the parameters selected by user into KML file.
 *                This class will add the polygon and polyline into KML file. It is responsible to add mission
 *                and fence into KML file.
 *   Copyright: PDRL@2020
 */


#include "kmlfilecontroller.h"
#include <QDomDocument>
#include <QXmlSimpleReader>
#include <QXmlInputSource>
#include <QStringList>
#include <QDebug>
#include <QFile>
#include <QVariant>
#include <fstream>
#include <sstream>
#include <string>

const char* KMLFileController::missionLineStyleName = "MissionLineStyle";
const char* KMLFileController::surveyPolygonStyleName = "SurveyPolygonStyle";

/// @brief This is a constructor of KMLFileController class. KMLFileController class is inherited from
///        KMLDocument class. we have to give the KML document name as argument to this class.
KMLFileController::KMLFileController() : KMLDocument("AeroGCS KML")
{
    addStyles();
}

/// @brief This function is used to add the fence into KML file.
/// @param list of fence coordinates given by user.
/// @param name of kml fence file
void KMLFileController::addFenceInToKML(QList<GeofenceData> cordinateList, QString fenceKmlFile)
{
    if (cordinateList.count() == 0) {
        return;
    }
    int kmlId = 13;
    int pointId = kmlId;
    int placeMarkId = pointId;

    QDomDocument document;
    QFile file(fenceKmlFile);

    if (file.open(QFile::WriteOnly | QFile::Truncate))
    {
        // add coordinates list into file
        QList<QGeoCoordinate> qgeoCordinateList;
        for(int i = 0; i < cordinateList.count()-1;i++)
        {
            QGeoCoordinate cordinate;
            cordinate.setLatitude(cordinateList.at(i).getFenceLatitude().toDouble());
            cordinate.setLongitude(cordinateList.at(i).getFenceLongitude().toDouble());
            cordinate.setAltitude(cordinateList.at(i).getFenceAltitude().toDouble());
            qgeoCordinateList.append(cordinate);
        }

        // add header to document
        QDomProcessingInstruction header = createProcessingInstruction(QStringLiteral("xml"), QStringLiteral("version=\"1.0\" encoding=\"UTF-8\""));
        appendChild(header);

        QDomElement kmlElement = createElement(QStringLiteral("kml"));
        kmlElement.setAttribute(QStringLiteral("xmlns"), "http://www.opengis.net/kml/2.2");
        kmlElement.setAttribute(QStringLiteral("xmlns:gx"), "http://www.google.com/kml/ext/2.2");

        m_rootDocumentElement = createElement(QStringLiteral("Document"));
        addTextElement(m_rootDocumentElement, "name", "AeroGCS-ORANGE KML");

        m_rootDocumentElement.setAttribute(QStringLiteral("id"), QString::number(kmlId));

        QDomElement placemark = createElement("Placemark");

        QDomElement poly = createElement("Polygon");
        addTextElement(poly, "tessellate", "1");
        addTextElement(poly, "altitudeMode", "relativeToGround");

        QDomElement outerBoundaryIs = createElement("outerBoundaryIs");
        QDomElement LinearRing = createElement("LinearRing");
        QString coordString;

        for(int i = 0; i < qgeoCordinateList.count(); i++){
            coordString += QStringLiteral("%1\n").arg(kmlFenceCoordString(qgeoCordinateList[i]));
        }

        addTextElement(LinearRing, "coordinates", coordString);
        outerBoundaryIs.appendChild(LinearRing);
        poly.appendChild(outerBoundaryIs);
        placemark.appendChild(poly);
        m_rootDocumentElement.appendChild(placemark);
        kmlElement.appendChild(m_rootDocumentElement);

        QTextStream stream(&file);
        stream << header;
        stream << kmlElement;
        file.close();
    }
}

/// @brief This function is used to add the mission details into KML file.
/// @param list of cordinates given by user
/// @param name of kml file
void KMLFileController::addMissionsToKML(QList<MyListItem> cordinateList, QString kmlFile)
{
    if (cordinateList.count() == 0) {
        return;
    }
    QDomDocument document;
    QFile file(kmlFile);
    //QFile file(kmlFile+".kml");

    if (file.open(QFile::WriteOnly | QFile::Truncate))
    {
        QDomProcessingInstruction header = createProcessingInstruction(QStringLiteral("xml"), QStringLiteral("version=\"1.0\" encoding=\"UTF-8\""));
        appendChild(header);

        QDomElement kmlElement = createElement(QStringLiteral("kml"));
        kmlElement.setAttribute(QStringLiteral("xmlns"), "http://www.opengis.net/kml/2.2");

        m_rootDocumentElement = createElement(QStringLiteral("Document"));
        kmlElement.appendChild(m_rootDocumentElement);

        addTextElement(m_rootDocumentElement, "name", "AeroGCS KML");
        addTextElement(m_rootDocumentElement, "open", "1");

        QDomElement itemFolderElement = createElement("Folder");
        m_rootDocumentElement.appendChild(itemFolderElement);

        addTextElement(itemFolderElement, "name", "Items");

        QDomElement flightPathElement = createElement("Placemark");
        m_rootDocumentElement.appendChild(flightPathElement);

        addTextElement(flightPathElement, "styleUrl", QStringLiteral("#%1").arg(missionLineStyleName));
        addTextElement(flightPathElement, "name", "Flight Path");
        addTextElement(flightPathElement, "visibility", "1");

        QList<QGeoCoordinate> qgeoCordinateList;
        for(int i = 0; i < cordinateList.count();i++)
        {
            QGeoCoordinate cordinate;
            cordinate.setLatitude(cordinateList.at(i).getLatitude().toDouble());
            cordinate.setLongitude(cordinateList.at(i).getLongitude().toDouble());
            cordinate.setAltitude(cordinateList.at(i).getAltitude().toDouble());
            qgeoCordinateList.append(cordinate);
        }

        addLookAt(flightPathElement, qgeoCordinateList[0], cordinateList.at(0).getMissionSpeed(),cordinateList.at(0).getGimbalPitch(),
                cordinateList.at(0).getGimbalRoll(), cordinateList.at(0).getGimbalYaw());
        QDomElement wpPlacemarkElement = createElement("Placemark");
        addTextElement(wpPlacemarkElement, "name",     QStringLiteral("%1").arg(QString::number(0)));
        addTextElement(wpPlacemarkElement, "styleUrl", QStringLiteral("#%1").arg(balloonStyleName));

        QDomElement wpPointElement = createElement("Point");
        addTextElement(wpPointElement, "altitudeMode", "absolute");
        addTextElement(wpPointElement, "coordinates",  kmlCoordString(qgeoCordinateList[0],
                       cordinateList.at(0).getMissionSpeed(),
                       cordinateList.at(0).getGimbalPitch(),
                       cordinateList.at(0).getGimbalRoll(),
                       cordinateList.at(0).getGimbalYaw()));
        addTextElement(wpPointElement, "extrude",      "1");

        //wpPlacemarkElement.appendChild(descriptionElement);
        wpPlacemarkElement.appendChild(wpPointElement);
        itemFolderElement.appendChild(wpPlacemarkElement);

        QDomElement lineStringElement = createElement("LineString");
        flightPathElement.appendChild(lineStringElement);

        addTextElement(lineStringElement, "extruder", "1");
        addTextElement(lineStringElement, "tessellate", "1");
        addTextElement(lineStringElement, "altitudeMode", "absolute");

        QString coordString;
        //for (const QGeoCoordinate& coord : qgeoCordinateList) {
        for(int i = 0; i < qgeoCordinateList.count(); i++){
            coordString += QStringLiteral("%1\n").arg(kmlCoordString(qgeoCordinateList[i],
                                                                     cordinateList.at(i).getMissionSpeed(),
                                                                     cordinateList.at(i).getGimbalPitch(),
                                                                     cordinateList.at(i).getGimbalRoll(),
                                                                     cordinateList.at(i).getGimbalYaw()));
        }
        addTextElement(lineStringElement, "coordinates", coordString);

        QTextStream stream(&file);
        stream << header;
        stream << kmlElement;
        file.close();
    }
}

/// @brief This function in responsible to add the styles such as lineStyle, lineColor, lineWidth, PolygonStyle, polygonColor etc.
void KMLFileController::addStyles(void)
{
    QDomElement styleElement1 = createElement("Style");
    styleElement1.setAttribute("id", missionLineStyleName);
    QDomElement lineStyleElement = createElement("LineStyle");
    addTextElement(lineStyleElement, "color", kmlColorString("green"));
    addTextElement(lineStyleElement, "width", "4");
    styleElement1.appendChild(lineStyleElement);

    QString kmlSurveyColorString = kmlColorString("red", 0.5 /* opacity */);
    QDomElement styleElement2 = createElement("Style");
    styleElement2.setAttribute("id", surveyPolygonStyleName);
    QDomElement polygonStyleElement = createElement("PolyStyle");
    addTextElement(polygonStyleElement, "color", kmlSurveyColorString);
    QDomElement polygonLineStyleElement = createElement("LineStyle");
    addTextElement(polygonLineStyleElement, "color", kmlSurveyColorString);
    styleElement2.appendChild(polygonStyleElement);
    styleElement2.appendChild(polygonLineStyleElement);

    m_rootDocumentElement.appendChild(styleElement1);
    m_rootDocumentElement.appendChild(styleElement2);
}

/// @brief This function is responsible  to load the KML file. If the file is present at given path then it will return the document.
/// @param name of file which is to be load.
QDomDocument KMLFileController::loadFile(const QString& kmlFile)
{
    QFile file(kmlFile);

    if (!file.exists()) {
        return QDomDocument();
    }

    if (!file.open(QIODevice::ReadOnly)) {
        return QDomDocument();
    }

    // Basic file type validation: check if it starts with XML declaration or <kml
    QByteArray peek = file.peek(100);
    if (!peek.contains("<kml") && !peek.startsWith("<?xml")) {
        return QDomDocument();
    }

    QXmlSimpleReader reader;
    QXmlInputSource source(&file);
    reader.setFeature("http://xml.org/sax/features/external-general-entities", false);
    reader.setFeature("http://xml.org/sax/features/external-parameter-entities", false);
    QDomDocument doc;
    QString errorMessage;
    int errorLine;
    if (!doc.setContent(&source, &reader, &errorMessage, &errorLine)) {
        return QDomDocument();
    }
    return doc;
}

/// @brief This function is responsible to load the polyline or polygon from document. Firstly it checks for the specific tags in document.
///        if the tags are available then it will read the polyline or polygon from the document.
bool KMLFileController::loadPolylineFromFile(const QString& kmlFile, QList<QGeoCoordinate>& coordinates)
{
    coordinates.clear();

    QDomDocument domDocument = KMLFileController::loadFile(kmlFile);

    QDomNodeList rgNodes = domDocument.elementsByTagName("LineString");
    if (rgNodes.count() == 0) {
        //        return false;
        isPolyline = false;
    }
    else{
        isPolyline = true;
    }

    if(isPolyline == true)
    {
        QDomNode coordinatesNode = rgNodes.item(0).namedItem("coordinates");
        if (coordinatesNode.isNull()) {
            return false;
        }

        QString coordinatesString = coordinatesNode.toElement().text().simplified();
        QStringList rgCoordinateStrings = coordinatesString.split(" ");

        QList<QGeoCoordinate> rgCoords;
        for (int i=0; i<rgCoordinateStrings.count(); i++) {
            QString coordinateString = rgCoordinateStrings[i];

            QStringList rgValueStrings = coordinateString.split(",");

            QGeoCoordinate coord;
            coord.setLongitude(rgValueStrings[0].toDouble());
            coord.setLatitude(rgValueStrings[1].toDouble());
            coord.setAltitude(rgValueStrings[2].toDouble());
            rgCoords.append(coord);
        }

        coordinates = rgCoords;
        return  true;
    }

    QDomNodeList rgNodesPoly = domDocument.elementsByTagName("Polygon");
    if (rgNodesPoly.count() == 0) {
        return false;
    }
    else{
        isPolygon = true;
    }

    if(isPolygon == true)
    {
        QDomNode coordinatesNodePoly = rgNodesPoly.item(0).namedItem("outerBoundaryIs").namedItem("LinearRing").namedItem("coordinates");
        if (coordinatesNodePoly.isNull()) {
            return false;
        }

        QString coordinatesStringPoly = coordinatesNodePoly.toElement().text().simplified();
        QStringList rgCoordinateStringsPoly = coordinatesStringPoly.split(" ");

        QList<QGeoCoordinate> rgCoordsPoly;
        for (int i=0; i<rgCoordinateStringsPoly.count(); i++) {
            QString coordinateString = rgCoordinateStringsPoly[i];

            QStringList rgValueStrings = coordinateString.split(",");

            QGeoCoordinate coord;
            coord.setLongitude(rgValueStrings[0].toDouble());
            coord.setLatitude(rgValueStrings[1].toDouble());

            coord.setAltitude(rgValueStrings[2].toDouble());
            rgCoordsPoly.append(coord);
        }

        double sum = 0;
        for (int i=0; i<rgCoordsPoly.count(); i++) {
            QGeoCoordinate coord1 = rgCoordsPoly[i];
            QGeoCoordinate coord2 = (i == rgCoordsPoly.count() - 1) ? rgCoordsPoly[0] : rgCoordsPoly[i+1];

            sum += (coord2.longitude() - coord1.longitude()) * (coord2.latitude() + coord1.latitude());
        }
        bool reverse = sum < 0.0;
        if (reverse) {
            QList<QGeoCoordinate> rgReversed;

            for (int i=0; i<rgCoordsPoly.count(); i++) {
                rgReversed.prepend(rgCoordsPoly[i]);
            }
            rgCoordsPoly = rgReversed;
        }

        coordinates = rgCoordsPoly;
        return true;
    }
    return true;
}

bool KMLFileController::loadPolygonFromFile(const QString& kmlFile, QList<QGeoCoordinate>& vertices)
{
    vertices.clear();

    QDomDocument domDocument = KMLFileController::loadFile(kmlFile);

    QDomNodeList rgNodes = domDocument.elementsByTagName("Polygon");
    if (rgNodes.count() == 0) {
        isPolygon = false;
        return false;
    }

    QDomNode coordinatesNode = rgNodes.item(0).namedItem("outerBoundaryIs").namedItem("LinearRing").namedItem("coordinates");
    if (coordinatesNode.isNull()) {
        isPolygon = false;
        return false;
    }

    QString coordinatesString = coordinatesNode.toElement().text().simplified();
    QStringList rgCoordinateStrings = coordinatesString.split(" ");

    QList<QGeoCoordinate> rgCoords;
    for (int i=0; i<rgCoordinateStrings.count()-1; i++) {
        QString coordinateString = rgCoordinateStrings[i];

        QStringList rgValueStrings = coordinateString.split(",");

        QGeoCoordinate coord;
        coord.setLongitude(rgValueStrings[0].toDouble());
        coord.setLatitude(rgValueStrings[1].toDouble());

        rgCoords.append(coord);
    }

    double sum = 0;
    for (int i=0; i<rgCoords.count(); i++) {
        QGeoCoordinate coord1 = rgCoords[i];
        QGeoCoordinate coord2 = (i == rgCoords.count() - 1) ? rgCoords[0] : rgCoords[i+1];

        sum += (coord2.longitude() - coord1.longitude()) * (coord2.latitude() + coord1.latitude());
    }
    bool reverse = sum < 0.0;
    if (reverse) {
        QList<QGeoCoordinate> rgReversed;

        for (int i=0; i<rgCoords.count(); i++) {
            rgReversed.prepend(rgCoords[i]);
        }
        rgCoords = rgReversed;
    }

    vertices = rgCoords;
    isPolygon = true;

    return true;
}


bool KMLFileController::isPatternPolygon()
{
    return isPolygon;
}
