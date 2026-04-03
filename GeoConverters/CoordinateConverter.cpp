
#include "CoordinateConverter.h"
#include <QtMath>
#include <QVariantMap>
#include <cmath>
#include <QDebug>

static inline double deg2rad(double d) { return d * M_PI / 180.0; }
static inline double rad2deg(double r) { return r * 180.0 / M_PI; }
CoordinateConverter::CoordinateConverter(QObject *parent)
    : QObject{parent}
{

}
CoordinateConverter* CoordinateConverter::m_instance;

CoordinateConverter* CoordinateConverter::getInstance()
{
    if (CoordinateConverter::m_instance == nullptr)
    {
        CoordinateConverter::m_instance = new CoordinateConverter(nullptr);
    }

    return CoordinateConverter::m_instance;
}

// Geodetic -> ECEF
static void geodeticToECEF(double latRad, double lonRad, double h,
                           double a, double f,
                           double &X, double &Y, double &Z)
{
    const double e2 = f * (2.0 - f);
    double sinLat = qSin(latRad);
    double cosLat = qCos(latRad);
    double N = a / qSqrt(1.0 - e2 * sinLat * sinLat);
    X = (N + h) * cosLat * qCos(lonRad);
    Y = (N + h) * cosLat * qSin(lonRad);
    Z = (N * (1 - e2) + h) * sinLat;
}

// ECEF -> Geodetic
static void ecefToGeodetic(double X, double Y, double Z,
                           double a, double f,
                           double &latRad, double &lonRad, double &h)
{
    const double e2 = f * (2.0 - f);
    lonRad = qAtan2(Y, X);
    double p = qSqrt(X*X + Y*Y);
    double lat = qAtan2(Z, p * (1.0 - e2));
    double lastLat = 0.0;
    const int maxIter = 100;
    int iter = 0;
    while (qAbs(lat - lastLat) > 1e-14 && iter++ < maxIter) {
        lastLat = lat;
        double sinLat = qSin(lat);
        double N = a / qSqrt(1.0 - e2 * sinLat * sinLat);
        h = p / qCos(lat) - N;
        lat = qAtan2(Z, p * (1.0 - e2 * (N / (N + h))));
    }
    latRad = lat;
    {
        double sinLat = qSin(latRad);
        double N = a / qSqrt(1.0 - e2 * sinLat * sinLat);
        h = p / qCos(latRad) - N;
    }
}

QVariantMap CoordinateConverter::wgs84ToEPSG24381(double latDeg, double lonDeg)
{
    QVariantMap result;

    // WGS84 ellipsoid
    const double a_wgs = 6378137.0;
    const double invf_wgs = 298.257223563;
    const double f_wgs = 1.0 / invf_wgs;

    // Kalianpur / Everest 1975 definition
    const double a_ev = 6377299.151;                // from EPSG definitions for Everest 1830 (1975 Def.)
    const double invf_ev = 300.8017255;
    const double f_ev = 1.0 / invf_ev;

    // Helmert translation (WGS84 -> Kalianpur1975)
    const double dx = -295.0;
    const double dy = -736.0;
    const double dz = -257.0;

    // Projection parameters for EPSG:24381 (Zone IIIa) — note: must verify
    const double phi0    = deg2rad(19.0);           // latitude of natural origin
    const double lambda0 = deg2rad(80.0);           // central meridian
    const double k0      = 0.99878641;              // scale factor
    const double falseE  = 2743195.5;               // false easting (m)
    const double falseN  = 914398.5;                // false northing (m)

    // Input geodetic (WGS84)
    double latRad = deg2rad(latDeg);
    double lonRad = deg2rad(lonDeg);
    double h_wgs = 0.0;

    // Step 1: WGS84 geodetic -> ECEF
    double Xw, Yw, Zw;
    geodeticToECEF(latRad, lonRad, h_wgs, a_wgs, f_wgs, Xw, Yw, Zw);

    // Step 2: Helmert translation to Kalianpur datum
    double Xk = Xw + dx;
    double Yk = Yw + dy;
    double Zk = Zw + dz;

    // Step 3: ECEF -> Geodetic on Kalianpur datum ellipsoid
    double lat_k, lon_k, h_k;
    ecefToGeodetic(Xk, Yk, Zk, a_ev, f_ev, lat_k, lon_k, h_k);

    // Step 4: Forward projection — Lambert Conformal Conic (1SP)
    const double e2 = f_ev * (2.0 - f_ev);
    const double e = qSqrt(e2);

    auto t_of = [&](double phi) {
        double sinPhi = qSin(phi);
        double numerator = qTan(M_PI_4 - phi/2.0);
        double denom   = qPow((1.0 - e*sinPhi)/(1.0 + e*sinPhi), e/2.0);
        return numerator / denom;
    };

    auto m_of = [&](double phi) {
        double sinPhi = qSin(phi);
        return qCos(phi) / qSqrt(1.0 - e2 * sinPhi * sinPhi);
    };

    double m0 = m_of(phi0);
    double t0 = t_of(phi0);
    double t  = t_of(lat_k);
    double n_const = qSin(phi0);

    if (qFuzzyCompare(n_const + 1.0, 1.0)) {
     //   qWarning() << "Invalid n_const (sin(phi0) near zero)!";
    }

    double F = m0 / (n_const * qPow(t0, n_const));
    double r0 = a_ev * F * qPow(t0, n_const) * k0;
    double r  = a_ev * F * qPow(t, n_const) * k0;
    double theta = n_const * (lon_k - lambda0);

    double easting  = falseE  + r * qSin(theta);
    double northing = falseN + r0 - r * qCos(theta);

    result["zone"]                  = 24381;
    result["easting"]               = easting;
    result["northing"]              = northing;
    result["lat_on_kalianpur"]      = latDeg;//rad2deg(lat_k);
    result["lon_on_kalianpur"]      = lonDeg;//rad2deg(lon_k);
    result["height_on_kalianpur"]   = h_k;

//    qDebug().nospace() << "Converted (lat,lon)=("
//                       << latDeg << "," << lonDeg
//                       << ") → Easting:" << QString::number(easting,'f',2)
//                       << " Northing:" << QString::number(northing,'f',2);

    return result;
}
QString CoordinateConverter::latLonToMGRS(double lat, double lon)
{
    int zone = int((lon + 180) / 6) + 1;
    const QString bands = "CDEFGHJKLMNPQRSTUVWX";
    QChar zoneLetter = 'Z';
    if (lat >= -80 && lat <= 84)
        zoneLetter = bands[int((lat + 80) / 8)];

    int easting = int(fmod((lon + 180.0) * 10000.0, 100000));
    int northing = int(fmod((lat + 90.0) * 10000.0, 100000));

    return QString("%1%2 %3 %4")
            .arg(zone, 2, 10, QLatin1Char('0'))
            .arg(zoneLetter)
            .arg(easting, 5, 10, QLatin1Char('0'))
            .arg(northing, 5, 10, QLatin1Char('0'));
}

QVariantMap CoordinateConverter::epsg24381ToWGS84(double easting, double northing)
{
    QVariantMap result;

    // EPSG:24381 parameters (Kalianpur 1975 / India Zone IIIa)
    const double a_ev = 6377299.151;
    const double invf_ev = 300.8017255;
    const double f_ev = 1.0 / invf_ev;
    const double e2_ev = f_ev * (2.0 - f_ev);
    const double e_ev = qSqrt(e2_ev);

    const double phi0    = deg2rad(19.0);     // latitude of natural origin
    const double lambda0 = deg2rad(80.0);     // central meridian
    const double k0      = 0.99878641;
    const double falseE  = 2743195.5;
    const double falseN  = 914398.5;

    // Helmert translation parameters (Kalianpur1975 -> WGS84)
    const double dx = +295.0;
    const double dy = +736.0;
    const double dz = +257.0;

    // Compute constants for Lambert Conformal Conic
    auto t_of = [&](double phi) {
        double sinPhi = qSin(phi);
        double numerator = qTan(M_PI_4 - phi / 2.0);
        double denom = qPow((1.0 - e_ev * sinPhi) / (1.0 + e_ev * sinPhi), e_ev / 2.0);
        return numerator / denom;
    };

    auto m_of = [&](double phi) {
        double sinPhi = qSin(phi);
        return qCos(phi) / qSqrt(1.0 - e2_ev * sinPhi * sinPhi);
    };

    double m0 = m_of(phi0);
    double t0 = t_of(phi0);
    double n_const = qSin(phi0);
    double F = m0 / (n_const * qPow(t0, n_const));

    // Step 1: Remove false easting/northing
    double x = easting - falseE;
    double y = northing - falseN;

    // Step 2: Compute r and theta
    double r0 = a_ev * F * qPow(t0, n_const) * k0;
    double r_ = qSqrt(x * x + (r0 - y) * (r0 - y));
    double theta = qAtan(x / (r0 - y));

    // Step 3: Compute t back from r_
    double t = qPow(r_ / (a_ev * F * k0), 1.0 / n_const);

    // Step 4: Inverse projection — compute latitude (iteratively)
    double phi = M_PI_2 - 2.0 * qAtan(t);
    for (int i = 0; i < 10; ++i) {
        double esin = e_ev * qSin(phi);
        phi = M_PI_2 - 2.0 * qAtan(t * qPow((1.0 - esin) / (1.0 + esin), e_ev / 2.0));
    }
    double lon = lambda0 + theta / n_const;

    // Step 5: Convert to ECEF (Kalianpur)
    double sinLat = qSin(phi);
    double cosLat = qCos(phi);
    double N = a_ev / qSqrt(1.0 - e2_ev * sinLat * sinLat);
    double h = 0.0;

    double Xk = (N + h) * cosLat * qCos(lon);
    double Yk = (N + h) * cosLat * qSin(lon);
    double Zk = (N * (1.0 - e2_ev) + h) * sinLat;

    // Step 6: Apply inverse Helmert (Kalianpur -> WGS84)
    double Xw = Xk + dx;
    double Yw = Yk + dy;
    double Zw = Zk + dz;

    // Step 7: Convert ECEF -> Geodetic (WGS84)
    const double a_wgs = 6378137.0;
    const double invf_wgs = 298.257223563;
    const double f_wgs = 1.0 / invf_wgs;

    double lat_w, lon_w, h_w;
    ecefToGeodetic(Xw, Yw, Zw, a_wgs, f_wgs, lat_w, lon_w, h_w);

    // Step 8: Output result
    result["latitude"]  = rad2deg(lat_w);
    result["longitude"] = rad2deg(lon_w);
    result["height"]    = h_w;
    qDebug()<<"resultresult"<<rad2deg(lat_w)<<" "<<rad2deg(lon_w);
    return result;
}
