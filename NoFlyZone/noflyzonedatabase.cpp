#include "NoflyZoneDatabase.h"
#include <QStandardPaths>
#include <QSqlQuery>
#include <QSqlError>
#include <QFile>
#include <QDebug>
#include <QSqlRecord>
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#include <cmath>
#include "mainwindowglobalcontext.h"
#include <openssl/rand.h>

constexpr double EARTH_RADIUS_KM = 6371.0;// Earth radius in kilometers

// Haversine function
// Calculates the Haversine distance between two GPS coordinates (lat/lon)
double haversineDistance(double lat1, double lon1, double lat2, double lon2)
{
    double dLat = qDegreesToRadians(lat2 - lat1);
    double dLon = qDegreesToRadians(lon2 - lon1);

    lat1 = qDegreesToRadians(lat1);
    lat2 = qDegreesToRadians(lat2);

    double a = std::sin(dLat / 2) * std::sin(dLat / 2) +
               std::sin(dLon / 2) * std::sin(dLon / 2) * std::cos(lat1) * std::cos(lat2);
    double c = 2 * std::atan2(std::sqrt(a), std::sqrt(1 - a));

    return EARTH_RADIUS_KM * c;
}

// Constructor
NoflyZoneDatabase::NoflyZoneDatabase(QObject *parent) : QObject(parent), open(false)
{
}

// Initializes and opens the encrypted SQLite database
bool NoflyZoneDatabase::initDb()
{
    FileEncryptor *fileEncObj = FileEncryptor::getInstance();
    QString dir = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);

#ifdef __android__
    QString DB_FILE_PATH = MySerialPort::getInstance()->getAndroidFolderPath() + "/notificationLogsDB.db";
#else
    QString DB_FILE_PATH = "noflyzoneDB.db";
#endif
    qDebug() << "DB File Path is:" << DB_FILE_PATH;
    dbconn = QSqlDatabase::addDatabase("SQLITECIPHER");
    dbconn.setConnectOptions("-DTHREADSAFE=2");
    dbconn.setDatabaseName(DB_FILE_PATH);
    dbconn.setUserName("admin");

    dbconn.setPassword(fileEncObj->databaseDecryKey);
    dbconn.setConnectOptions("QSQLITE_USE_CIPHER=sqlcipher; SQLCIPHER_LEGACY=1; SQLCIPHER_LEGACY_PAGE_SIZE=4096");

    if (!QFile::exists(DB_FILE_PATH)) {
        open = dbconn.open();
        createTable();
    } else {
        open = dbconn.open();
    }

    qDebug() << "open: " << open;
    qDebug() << "isOpen(): " << dbconn.isOpen() << dbconn.isOpenError();
    qDebug() << "lastError: " << dbconn.lastError();

    return dbconn.isOpen();
}

// Creates the noflyzones table if it doesn't already exist
void NoflyZoneDatabase::createTable()
{
    if (!dbconn.isOpen())
    {
        if (!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;
    query.exec("CREATE TABLE IF NOT EXISTS noflyzones ("
               "id INTEGER PRIMARY KEY AUTOINCREMENT, "
               "latitude REAL, "
               "longitude REAL, "
               "radius REAL, "
               "area_type INTEGER DEFAULT 0, "
               "zone_type INTEGER DEFAULT 0, "
               "altitude_max INTEGER DEFAULT 0, "
               "polygon_points TEXT)");
}

// Loads all no-fly zones from the database into memory (noFlyZones)
bool NoflyZoneDatabase::populateModel()
{
    if (!dbconn.isOpen())
    {
        if (!initDb())
        {
            qDebug() << "Database not open and initialization failed: " << dbconn.lastError().text();
            return false;
        }
    }

    QSqlQuery query("SELECT id, latitude, longitude, radius, area_type, zone_type, altitude_max, polygon_points FROM noflyzones");
    if (!query.exec())
    {
        qDebug() << "Failed to execute query: " << query.lastError().text();
        return false;
    }

    noFlyZones.clear();
    while (query.next())
    {
        QVariantMap zone;
        zone["id"] = query.value(0).toInt();
        zone["latitude"] = query.value(1).toDouble();
        zone["longitude"] = query.value(2).toDouble();
        zone["radius"] = query.value(3).toDouble();
        zone["area_type"] = query.value(4).toInt();
        zone["zone_type"] = query.value(5).toInt();
        zone["altitude_max"] = query.value(6).toInt();
        zone["polygon_points"] = query.value(7).toString();
        noFlyZones.append(zone);
    }

    emit noFlyZonesChanged();
    return true;
}

// Returns the loaded no-fly zones list
QVariantList NoflyZoneDatabase::getNoFlyZones() const
{
    return noFlyZones;
}

// Adds a new no-fly zone with given data (including polygon)
bool NoflyZoneDatabase::addNoFlyZone(double latitude, double longitude, double radius,
                                     int areaType, int zoneType, int altitudeMax,
                                     const QList<QPair<double, double>>& polygonPoints)
{
    if (!dbconn.isOpen())
    {
        if (!initDb())
        {
            qDebug() << "Database not open and initialization failed: " << dbconn.lastError().text();
            return false;
        }
    }

    QString polygonPointsStr;
    if (areaType == 1)
    {
        QJsonArray pointArray;
        for (const auto& point : polygonPoints) {
            QJsonObject obj;
            obj["lat"] = point.first;
            obj["lon"] = point.second;
            pointArray.append(obj);
        }
        QJsonDocument doc(pointArray);
        polygonPointsStr = doc.toJson(QJsonDocument::Compact);
    }

    QSqlQuery query;
    query.prepare("INSERT INTO noflyzones (latitude, longitude, radius, area_type, zone_type, altitude_max, polygon_points) "
                  "VALUES (?, ?, ?, ?, ?, ?, ?)");
    query.addBindValue(latitude);
    query.addBindValue(longitude);
    query.addBindValue(radius);
    query.addBindValue(areaType);
    query.addBindValue(zoneType);
    query.addBindValue(altitudeMax);
    query.addBindValue(polygonPointsStr);

    if (!query.exec())
    {
        qDebug() << "Failed to insert no-fly zone: " << query.lastError().text();
        return false;
    }

    QVariantMap zone;
    zone["id"] = query.lastInsertId().toInt();
    zone["latitude"] = latitude;
    zone["longitude"] = longitude;
    zone["radius"] = radius;
    zone["area_type"] = areaType;
    zone["zone_type"] = zoneType;
    zone["altitude_max"] = altitudeMax;
    zone["polygon_points"] = polygonPointsStr;
    noFlyZones.append(zone);

    emit noFlyZonesChanged();
    return true;
}


// Overloaded version to accept QML-friendly QVariantList of QGeoCoordinates
bool NoflyZoneDatabase::addNoFlyZone(double latitude, double longitude, double radius,
                                     int areaType, int zoneType, int altitudeMax,
                                     const QVariantList &polygonPointsVarList)
{
    QList<QPair<double, double>> polygonPoints;

    for (const QVariant &var : polygonPointsVarList) {
        QGeoCoordinate coord = var.value<QGeoCoordinate>();
        if (coord.isValid()) {
            polygonPoints.append(qMakePair(coord.latitude(), coord.longitude()));
        }
    }

    return addNoFlyZone(latitude, longitude, radius, areaType, zoneType, altitudeMax, polygonPoints);
}

// Deletes a no-fly zone entry from DB and in-memory model
bool NoflyZoneDatabase::deleteNoFlyZone(int index)
{
    if (index < 0 || index >= noFlyZones.size())
    {
        qDebug() << "Invalid index.";
        return false;
    }

    QVariantMap zone = noFlyZones[index].toMap();
    int id = zone["id"].toInt();

    if (!dbconn.isOpen())
    {
        if (!initDb())
        {
            qDebug() << "Database not open and initialization failed: " << dbconn.lastError().text();
            return false;
        }
    }

    QSqlQuery query;
    query.prepare("DELETE FROM noflyzones WHERE id = ?");
    query.addBindValue(id);

    if (!query.exec())
    {
        qDebug() << "Failed to delete no-fly zone: " << query.lastError().text();
        return false;
    }

    noFlyZones.removeAt(index);

    emit noFlyZonesChanged();
    return true;
}

// Updates an existing no-fly zone
bool NoflyZoneDatabase::updateNoFlyZone(int index, double newLatitude, double newLongitude, double newRadius,
                                        int newAreaType, int newZoneType, int newAltitudeMax,
                                        const QList<QPair<double, double>>& polygonPoints)
{
    if (index < 0 || index >= noFlyZones.size())
    {
        qDebug() << "Invalid index.";
        return false;
    }

    QVariantMap zone = noFlyZones[index].toMap();
    int id = zone["id"].toInt();

    if (!dbconn.isOpen())
    {
        if (!initDb())
        {
            qDebug() << "Database not open and initialization failed: " << dbconn.lastError().text();
            return false;
        }
    }

    QString polygonPointsStr;
    if (newAreaType == 1)
    {
        QJsonArray pointArray;
        for (const auto& point : polygonPoints) {
            QJsonObject obj;
            obj["lat"] = point.first;
            obj["lon"] = point.second;
            pointArray.append(obj);
        }
        QJsonDocument doc(pointArray);
        polygonPointsStr = doc.toJson(QJsonDocument::Compact);
    }

    QSqlQuery query;
    query.prepare("UPDATE noflyzones SET latitude = ?, longitude = ?, radius = ?, "
                  "area_type = ?, zone_type = ?, altitude_max = ?, polygon_points = ? WHERE id = ?");
    query.addBindValue(newLatitude);
    query.addBindValue(newLongitude);
    query.addBindValue(newRadius);
    query.addBindValue(newAreaType);
    query.addBindValue(newZoneType);
    query.addBindValue(newAltitudeMax);
    query.addBindValue(polygonPointsStr);
    query.addBindValue(id);

    if (!query.exec())
    {
        qDebug() << "Failed to update no-fly zone: " << query.lastError().text();
        return false;
    }

    zone["latitude"] = newLatitude;
    zone["longitude"] = newLongitude;
    zone["radius"] = newRadius;
    zone["area_type"] = newAreaType;
    zone["zone_type"] = newZoneType;
    zone["altitude_max"] = newAltitudeMax;
    zone["polygon_points"] = polygonPointsStr;
    noFlyZones[index] = zone;

    emit noFlyZonesChanged();
    return true;
}

// Filters zones within 50km radius of home location and sends them via serial
QVariantList NoflyZoneDatabase::getZonesInsideCircleDirect(double homeLat, double homeLon)
{
    const double homeRadiusKm = 50.0;
    QVariantList insideZones;

    if (!dbconn.isOpen())
    {
        if (!initDb())
        {
            qDebug() << "Database not open and initialization failed:" << dbconn.lastError().text();
            return insideZones;
        }
    }

    QSqlQuery query("SELECT id, latitude, longitude, radius, area_type, zone_type, altitude_max, polygon_points FROM noflyzones");
    if (!query.exec())
    {
        qDebug() << "Query failed:" << query.lastError().text();
        return insideZones;
    }

    while (query.next())
    {
        int id = query.value(0).toInt();
        double lat = query.value(1).toDouble();
        double lon = query.value(2).toDouble();
        double rawRadius = query.value(3).toDouble();
        int areaType = query.value(4).toInt();
        int zoneType = query.value(5).toInt();
        int altitudeMax = query.value(6).toInt();
        QString polygonPointsStr = query.value(7).toString();

        QList<QPair<double, double>> polygonPoints;
        bool isInside = false;

        if (areaType == 1 && !polygonPointsStr.isEmpty())
        {
            QJsonParseError parseError{};
            QJsonDocument doc = QJsonDocument::fromJson(polygonPointsStr.toUtf8(), &parseError);
            if (doc.isNull()) {
                qWarning() << "NoFlyZone polygon JSON parse error:" << parseError.errorString() << "@" << parseError.offset;
            } else if (doc.isArray())
            {
                QJsonArray arr = doc.array();
                for (const QJsonValue &v : arr)
                {
                    QJsonObject obj = v.toObject();
                    double pLat = obj["lat"].toDouble();
                    double pLon = obj["lon"].toDouble();
                    polygonPoints.append(qMakePair(pLat, pLon));

                    double pointDistance = haversineDistance(homeLat, homeLon, pLat, pLon);
                    if (pointDistance <= homeRadiusKm)
                        isInside = true;
                }
            }
        }
        else if (areaType == 0)
        {
            polygonPoints.append(qMakePair(lat, lon));
            double distance = haversineDistance(homeLat, homeLon, lat, lon);
            if (distance <= (homeRadiusKm + rawRadius))
                isInside = true;
        }

        if (isInside)
        {
            QVariantMap zone;
            zone["id"] = id;
            zone["latitude"] = lat;
            zone["longitude"] = lon;
            zone["radius"] = rawRadius;
            zone["area_type"] = areaType;
            zone["zone_type"] = zoneType;
            zone["altitude_max"] = altitudeMax;
            zone["polygon_points"] = polygonPointsStr;
            insideZones.append(zone);

            if (areaType == 1)
            {
                quint64 time_usec = static_cast<quint64>(QDateTime::currentMSecsSinceEpoch()) * 1000;

                MySerialPort::getInstance()->sendNoFlyZonePolygon(
                    time_usec,
                    static_cast<uint8_t>(id),
                    static_cast<uint8_t>(zoneType),
                    polygonPoints,
                    static_cast<uint16_t>(altitudeMax)
                    );

                qDebug() << "Sent polygon zone with" << polygonPoints.size() << "points for zone id:" << id;
            }
            else if (areaType == 0)
            {
                MySerialPort::getInstance()->sendNoFlyZoneCircle(
                    static_cast<quint64>(QDateTime::currentMSecsSinceEpoch()) * 1000,
                    static_cast<float>(id),
                    areaType,
                    zoneType,
                    polygonPoints,
                    rawRadius * 1000,
                    altitudeMax
                    );

                qDebug() << "Sent circular zone id:" << id;
            }
        }
    }

    qDebug() << "Total zones inside 50 km and sent:" << insideZones.size();
    return insideZones;
}

// Wrapper for filtering zones
QVariantList NoflyZoneDatabase::getFilteredZones(double homeLat, double homeLon)
{
    return getZonesInsideCircleDirect(homeLat, homeLon);
}

