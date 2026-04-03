#ifndef NOFLYZONEDATABASE_H
#define NOFLYZONEDATABASE_H

#include <QObject>
#include <QSqlDatabase>
#include <QVariantList>

class NoflyZoneDatabase : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList noFlyZones READ getNoFlyZones NOTIFY noFlyZonesChanged)

public:
    explicit NoflyZoneDatabase(QObject *parent = nullptr);

    Q_INVOKABLE bool initDb();
    Q_INVOKABLE bool populateModel();
    Q_INVOKABLE QVariantList getNoFlyZones() const;
    Q_INVOKABLE bool deleteNoFlyZone(int index);
    bool addNoFlyZone(double latitude, double longitude, double radius,
                      int areaType, int zoneType, int altitudeMax,
                      const QList<QPair<double, double>>& polygonPoints = {});
    Q_INVOKABLE bool addNoFlyZone(double latitude, double longitude, double radius,
                                  int areaType, int zoneType, int altitudeMax,
                                  const QVariantList &polygonPointsVarList);

    Q_INVOKABLE bool updateNoFlyZone(int index, double newLatitude, double newLongitude, double newRadius,
                                     int newAreaType, int newZoneType, int newAltitudeMax,
                                     const QList<QPair<double, double>>& polygonPoints = {});

    Q_INVOKABLE QVariantList getZonesInsideCircleDirect(double homeLat, double homeLon);
    Q_INVOKABLE QVariantList getFilteredZones(double homeLat, double homeLon);

signals:
    void noFlyZonesChanged();

private:
    void createTable();

    QSqlDatabase dbconn;
    QVariantList noFlyZones;
    bool open;
};

double haversineDistance(double lat1, double lon1, double lat2, double lon2);


#endif // NOFLYZONEDATABASE_H
