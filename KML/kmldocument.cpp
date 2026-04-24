/*
 *  kmlDocument.cpp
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


#include "kmldocument.h"
#include "QColor"
#include "QFile"

const char* KMLDocument::balloonStyleName = "BalloonStyle";

/// @brief constructor of KMLDocument class.
KMLDocument::KMLDocument(const QString& name)
{
    Q_UNUSED(name);
    addStandardStyles();
}

/// @brief This function is used to store the coordinated into file. It also store the altitude, speed and other camera actions into file.
/// @param parameters passed by user
/// @return string to store into KML file
QString KMLDocument::kmlCoordString(const QGeoCoordinate& coord, QString speed, QString gimbalPitch, QString gimbalRoll, QString gimbalYaw)
{
    double altitude = qIsNaN(coord.altitude() ) ? 0 : coord.altitude();
    return QStringLiteral("%1,%2,%3,%4,%5,%6,%7").arg(QString::number(coord.longitude(), 'f', 7)).arg(QString::number(coord.latitude(), 'f', 7)).arg(QString::number(altitude, 'f', 2)).arg(speed).arg(gimbalRoll).arg(gimbalPitch).arg(gimbalYaw);
}

/// @brief This function is used to store fence coordinates into file.
/// @param parameters passed by user
/// @return string to store into KML file
QString KMLDocument:: kmlFenceCoordString(const QGeoCoordinate& coord){
     double altitude = qIsNaN(coord.altitude() ) ? 0 : coord.altitude();
     return QStringLiteral("%1,%2,%3").arg(QString::number(coord.longitude(), 'f', 7)).arg(QString::number(coord.latitude(), 'f', 7)).arg(QString::number(altitude, 'f', 2));
}

/// @brief This function is used to set the color and opacity to the coordinates and polyline
QString KMLDocument::kmlColorString (const QColor& color, double opacity)
{
    return QStringLiteral("%1%2%3%4").arg(static_cast<int>(255.0 * opacity), 2, 16, QChar('0')).arg(color.blue(), 2, 16, QChar('0')).arg(color.green(), 2, 16, QChar('0')).arg(color.red(), 2, 16, QChar('0'));
}

/// @brief This function is used to set the tags as per style into the KML file.
void KMLDocument::addStandardStyles(void)
{
    QDomElement styleElementForBalloon = createElement("Style");
    styleElementForBalloon.setAttribute("id", balloonStyleName);
    QDomElement balloonStyleElement = createElement("BalloonStyle");
    addTextElement(balloonStyleElement, "text", "$[description]");
    styleElementForBalloon.appendChild(balloonStyleElement);
    m_rootDocumentElement.appendChild(styleElementForBalloon);
}

/// @brief Below functions are used to store the tags into KML file. It add element as per tags.
void KMLDocument::addTextElement(QDomElement& parentElement, const QString &name, const QString &value)
{
    QDomElement textElement = createElement(name);
    textElement.appendChild(createTextNode(value));
    parentElement.appendChild(textElement);
}

/// @brief This function is used to add LookAt tag into KML file which has the geocoordinates, altitude, speed, gimbal values etc.
void KMLDocument::addLookAt(QDomElement& parentElement, const QGeoCoordinate& coord, QString speed, QString gimbalPitch, QString gimbalRoll, QString gimbalYaw)
{
    QDomElement lookAtElement = createElement("LookAt");
    addTextElement(lookAtElement, "latitude",  QString::number(coord.latitude(), 'f', 7));
    addTextElement(lookAtElement, "longitude", QString::number(coord.longitude(), 'f', 7));
    addTextElement(lookAtElement, "altitude",  QString::number(coord.altitude(), 'f', 2));
    addTextElement(lookAtElement, "speed",     speed);
    addTextElement(lookAtElement, "Roll",      gimbalRoll);
    addTextElement(lookAtElement, "Pitch",     gimbalPitch);
    addTextElement(lookAtElement, "Yaw",       gimbalYaw);
    parentElement.appendChild(lookAtElement);
}


