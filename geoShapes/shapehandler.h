#ifndef SHAPEHANDLER_H
#define SHAPEHANDLER_H

#include <QDebug>
#include <QFile>
#include <QJsonDocument>
#include <QVariantMap>
#include <QQmlContext>
#include <QtLocation/private/qgeojson_p.h>
#include <QGeoCircle>
#include <QGeoPath>
#include <QGeoPolygon>
#include <QtLocation/private/qdeclarativegeomapitemview_p.h>
#include <QtLocation/private/qdeclarativegeomapquickitem_p.h>
#include <QtLocation/private/qdeclarativecirclemapitem_p.h>
#include <QtLocation/private/qdeclarativepolylinemapitem_p.h>
#include <QtLocation/private/qdeclarativepolygonmapitem_p.h>
#include <QtLocation/private/qdeclarativerectanglemapitem_p.h>
#include <QJsonObject>
#include <QJsonArray>
#include <QFileInfo>
#include <QtCore/qobjectdefs.h>
#include <QPoint>
#include <QFileInfo>
#include <QFile>
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#include "shapelib/shapefil.h"
#include "shapelib/support.h"
#include "shapelib/nsdef.h"
#include <iostream>

class extractor
{
public:
    extractor();

    static bool hasProperties(QQuickItem *item)
    {
        QVariant props = item->property("props");
        return !props.isNull();
    }

    static bool isFeatureCollection(QQuickItem *item)
    {
        QVariant geoJsonType = item->property("geojsonType");
        return geoJsonType.toString() == QStringLiteral("FeatureCollection");
    }

    static bool isGeoJsonEntry(QQuickItem *item)
    {
        QVariant geoJsonType = item->property("geojsonType");
        return !geoJsonType.toString().isEmpty();
    }

    static QVariantMap toVariant(QDeclarativePolygonMapItem *mapPolygon)
    {
        QVariantMap ls;
        ls["type"] = "Polygon";
        ls["data"] = QVariant::fromValue(mapPolygon->geoShape());
        if (hasProperties(mapPolygon))
            ls["properties"] = mapPolygon->property("props").toMap();
        return ls;
    }
    static QVariantMap toVariant(QDeclarativePolylineMapItem *mapPolyline)
    {
        QVariantMap ls;
        ls["type"] = "LineString";
        ls["data"] = QVariant::fromValue(mapPolyline->geoShape());
        if (hasProperties(mapPolyline))
            ls["properties"] = mapPolyline->property("props").toMap();
        return ls;
    }
    //! [Extractor Example Circle]
    static QVariantMap toVariant(QDeclarativeCircleMapItem *mapCircle)
    {
        QVariantMap pt;
        pt["type"] = "Point";
        pt["data"] = QVariant::fromValue(mapCircle->geoShape());
        QVariantMap propMap = mapCircle->property("props").toMap();
        propMap["radius"] = mapCircle->radius();
        pt["properties"] = propMap;
        return pt;
    }
    //! [Extractor Example Circle]
    static QVariantMap toVariant(QDeclarativeRectangleMapItem *mapRectangle)
    {
        QVariantMap pt;
        pt["type"] = "Polygon";
        QGeoRectangle rectanlge = mapRectangle->geoShape();
        QGeoPolygon poly;
        poly.addCoordinate(rectanlge.topLeft());
        poly.addCoordinate(rectanlge.topRight());
        poly.addCoordinate(rectanlge.bottomRight());
        poly.addCoordinate(rectanlge.bottomLeft());
        pt["data"] = QVariant::fromValue(poly);
        if (hasProperties(mapRectangle))
            pt["properties"] = mapRectangle->property("props").toMap();
        return pt;
    }

    static QVariantMap toVariant(QDeclarativeGeoMapItemView *mapItemView)
    {
        // bool featureCollecton = isFeatureCollection(mapItemView);

        // If not a feature collection, this must be a geometry collection,
        // or a multilinestring/multipoint/multipolygon.
        // To disambiguate, one could check for heterogeneity.
        // For simplicity, in this example, we expect the property "geojsonType" to be injected in the mapItemView
        // by the delegate, and to be correct.

        QString nodeType = mapItemView->property("geojsonType").toString();
        QVariantMap root;
        if (!nodeType.isEmpty())  // Empty nodeType can happen only for the root MIV
            root["type"] = nodeType;
        if (hasProperties(mapItemView)) // Features are converted to regular types w properties.
            root["properties"] = mapItemView->property("props").toMap();

        QVariantList features;
        const QList<QQuickItem *> &quickChildren = mapItemView->childItems();
        for (auto kid : quickChildren) {
            QVariant entry;
            if (QDeclarativeGeoMapItemView *miv = qobject_cast<QDeclarativeGeoMapItemView *>(kid)) {
                // Handle nested miv
                entry = toVariant(miv);
            } else if (QDeclarativePolylineMapItem *polyline = qobject_cast<QDeclarativePolylineMapItem *>(kid)) {
                entry = toVariant(polyline);
            } else if (QDeclarativePolygonMapItem *polygon = qobject_cast<QDeclarativePolygonMapItem *>(kid)) {
                entry = toVariant(polygon);
            } else if (QDeclarativeCircleMapItem *circle = qobject_cast<QDeclarativeCircleMapItem *>(kid)) {
                entry = toVariant(circle); // If GeoJSON Point type is visualized in other ways, handle those types here instead.
            } else if (QDeclarativeRectangleMapItem *rectangle = qobject_cast<QDeclarativeRectangleMapItem *>(kid)) {
                entry = toVariant(rectangle); // For the self-drawn rectangles. Will be exported as Polygons
            }
            features.append(entry);
        }
        if (nodeType.isEmpty()) {
            if (features.isEmpty())
                return root;
            else if (features.size() == 1)
                return features.first().toMap();
            else
                root["type"] = "FeatureCollection";
        }
        root["data"] = features;
        return root;
    }
};

enum class cl::Dataset::ShapeType
{
    Unknown = 0,
    Point,
    Polyline,
    Polygon
};


class ShapeHandler
{
public:
    ShapeHandler();
};

//! [GeoJsoner]
class GeoJsoner: public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariant model MEMBER m_importedGeoJson NOTIFY modelChanged)
    //! [GeoJsoner]


    SHPInfo* _shpHandle;
    SHPTree* _shpTree;
    //    ShapeType _type;
    std::string _name;
    //    Rect<double> _bounds;
    int _refCount;

public:
    explicit GeoJsoner(QObject *parent = nullptr) : QObject(parent)
    {

    }

public slots:
    //! [clear]
    Q_INVOKABLE void clear()
    {
        m_importedGeoJson = QVariantList();
        emit modelChanged();
    }
    //! [clear]
    //!
    //!

    Q_INVOKABLE bool shapeParser(QUrl url)
    {

        QString urlString = url.toLocalFile();
        if(urlString.contains("json"))
        {
            return load(url);
        }
        else{
            std::string stdString = urlString.toStdString();
            _shpHandle = SHPOpen(stdString.c_str(), "rb+");

            const char* shapefilePath = stdString.c_str();
            SHPHandle shapefile = SHPOpen(shapefilePath, "rb");

            if (!shapefile) {
                std::cerr << "Failed to open shapefile: " << shapefilePath << std::endl;
                return false;
            }

            //     writeGeoJSON(geoJsonPath, SHPGetInfo(shapefile, nullptr, nullptr, nullptr, nullptr), shapefile);

            // Specify the output GeoJSON file path
            const char* geoJsonPath = "file.geojson";
            QString outputJsonPath = "output.json";

            const char* outputPath = geoJsonPath;

            int numEntities, shapeType;
            double minBound[4], maxBound[4];
            SHPGetInfo(shapefile, &numEntities, &shapeType, minBound, maxBound);

//            std::cout << "Number of shapes: " << numEntities << std::endl;
//            std::cout << "Shape type: " << shapeType << std::endl;

            // Create a JSON object
            QJsonObject jsonObject;
            jsonObject["type"] = "FeatureCollection";

            // Create a JSON array for "features"
            QJsonArray featuresArray;
            for (int i = 0; i < numEntities; ++i) {
                SHPObject* shape = SHPReadObject(shapefile, i);

                // Create a feature object
                QJsonObject featureObject;
                QString _type;
                switch (_shpHandle->nShapeType)
                {
                case SHPT_POINT:
                case SHPT_POINTZ:
                case SHPT_POINTM:
                    _type = "Point";
                    break;

                case SHPT_ARC:
                case SHPT_ARCZ:
                case SHPT_ARCM:
                    _type = "Polyline";
                    break;

                case SHPT_POLYGON:
                case SHPT_POLYGONZ:
                case SHPT_POLYGONM:
                    _type = "Polygon";
                    break;

                default:
                    _type = "Unknown";
                    break;
                }

                // Add properties to the feature object
                QJsonObject propertiesObject;
                propertiesObject["id"] = "1c266b65-c770-4ade-a3e4-f0f13ddb578c";
                propertiesObject["className"] = "asd";
                propertiesObject["type"] = _type;
                featureObject["properties"] = propertiesObject;

                // Add geometry to the feature object
                QJsonObject geometryObject;
                geometryObject["type"] = _type;
                //            SHPObject* shape = SHPReadObject(shapefile, 0);

                // Create a coordinates array
                QJsonArray coordinatesArray;

                for (int part = 0; part < shape->nParts; ++part) {
                    QJsonArray partArray;

                    for (int j = shape->panPartStart[part]; j < shape->nVertices && (part + 1 == shape->nParts || j < shape->panPartStart[part + 1]); ++j) {
                        QJsonArray point;
                        point.append(shape->padfX[j]);
                        point.append(shape->padfY[j]);
                        partArray.append(point);
                    }

                    coordinatesArray.append(partArray);
                }

                geometryObject["coordinates"] = coordinatesArray;
                featureObject["geometry"] = geometryObject;

                // Add the feature object to the features array
                featuresArray.append(featureObject);
            }

            // Add the features array to the main object
            jsonObject["features"] = featuresArray;

            // Convert the JSON object to a JSON document
            QJsonDocument jsonDocument(jsonObject);

            // Save the JSON document to a file
            QFile file("output.json");
            if (file.open(QIODevice::WriteOnly | QIODevice::Text))
            {
                QTextStream stream(&file);
                stream << jsonDocument.toJson();
                file.close();
                QString buildFolderPath = "file:///" + QCoreApplication::applicationDirPath() + "/" + outputJsonPath;
                QUrl url(buildFolderPath);
                load(buildFolderPath);
            }
            else
            {
            }
            return true;
            //        _shpTree = SHPCreateTree(_shpHandle, 2, 10, nullptr, nullptr);
            //        SHPTreeTrimExtraNodes(_shpTree);

            //        QFileInfo fileInfo(QString::fromStdString(path));
            //        _name = fileInfo.baseName().toStdString();

            //        _bounds = Rect<double>(_shpHandle->adBoundsMin, _shpHandle->adBoundsMax);
        }
    }

    //! [add item]
    Q_INVOKABLE void addItem(QQuickItem *item)
    {
        QVariant entry;
        if (QDeclarativePolylineMapItem *polyline = qobject_cast<QDeclarativePolylineMapItem *>(item)) {
            entry = extractor::toVariant(polyline);
        } else if (QDeclarativePolygonMapItem *polygon = qobject_cast<QDeclarativePolygonMapItem *>(item)) {
            entry = extractor::toVariant(polygon);
        } else if (QDeclarativeCircleMapItem *circle = qobject_cast<QDeclarativeCircleMapItem *>(item)) {
            entry = extractor::toVariant(circle);
        } else if (QDeclarativeRectangleMapItem *rectangle = qobject_cast<QDeclarativeRectangleMapItem *>(item)) {
            entry = extractor::toVariant(rectangle);
        } else {
            return;
        }
        QVariantList geoJson = m_importedGeoJson.toList();
        if (!geoJson.isEmpty()){
            QVariantList geoData = (geoJson[0].toMap()["type"] == "FeatureCollection") ? geoJson[0].toMap()["data"].toList() : geoJson;
            geoData.append(entry);
            geoJson[0] = QVariantMap{{"type", "FeatureCollection"}, {"data", geoData}};
        }
        else {
            geoJson.append(entry);
        }
        m_importedGeoJson = geoJson;
        emit modelChanged();
    }
    //! [add item]

    Q_INVOKABLE bool load(QUrl url)
    {
        // Reading GeoJSON file
        QFile loadFile(url.toLocalFile());
        if (!loadFile.open(QIODevice::ReadOnly)) {
            qWarning() << "Error while opening the file: " << url;
            qWarning() << loadFile.error() <<  loadFile.errorString();
            return false;
        }

        // Load the GeoJSON file using Qt's API
        QJsonParseError err;
        QJsonDocument loadDoc(QJsonDocument::fromJson(loadFile.readAll(), &err));
        if (err.error) {
            qWarning() << "Parsing while importing the JSON document:\n" << err.errorString();
            return false;
        }
        // Import geographic data to a QVariantList
        //! [Conversion QVariantList]
        QVariantList modelList = QGeoJson::importGeoJson(loadDoc);
        m_importedGeoJson =  modelList;
        if(modelList.empty())
            return false;
        emit modelChanged();
        //! [Conversion QVariantList]
        return true;
    }

    // Used by the MapItemView Extractor to identify a Feature
    //! [Conversion QVariantList From Items]
    Q_INVOKABLE QVariantList toVariant(QDeclarativeGeoMapItemView *mapItemView)
    {
        QVariantList res;
        QDeclarativeGeoMapItemView *root = mapItemView;
        QVariantMap miv = extractor::toVariant(root);
        if (!miv.isEmpty())
            res.append(miv);
        return res;
    }
    //! [Conversion QVariantList From Items]

    //! [Write QVariantList to Json]
    Q_INVOKABLE void dumpGeoJSON(QVariantList geoJson, QUrl url)
    {
        QJsonDocument json = QGeoJson::exportGeoJson(geoJson);
        QFile jsonFile(url.toLocalFile());
        jsonFile.open(QIODevice::WriteOnly);
        jsonFile.write(json.toJson());
        jsonFile.close();
    }
    //! [Write QVariantList to Json]

    Q_INVOKABLE void writeDebug(QVariantList geoJson, QUrl url)
    {
        QString prettyPrint = QGeoJson::toString(geoJson);
        QFile debugFile(url.toLocalFile());
        debugFile.open(QIODevice::WriteOnly);
        debugFile.write(prettyPrint.toUtf8());
        debugFile.close();
    }

    Q_INVOKABLE void print(QDeclarativeGeoMapItemView *view)
    {
        QVariantList list;
        list.append(extractor::toVariant(view));
        QString prettyPrint =
                QGeoJson::toString(list);
        qDebug().noquote() << prettyPrint;
    }

signals:
    void modelChanged();
public:
    QVariant m_importedGeoJson;
};


#endif // SHAPEHANDLER_H
