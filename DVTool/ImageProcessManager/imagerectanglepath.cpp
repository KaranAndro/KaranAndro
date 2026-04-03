#include "imagerectanglepath.h"

ImagerectanglePath::ImagerectanglePath(QObject *parent) : QObject(parent)
{

}

QGeoPath ImagerectanglePath::geoPath() const
{
    return mGeoPath;
}

void ImagerectanglePath::setGeoPath(const QGeoPath &geoPath)
{
    mGeoPath = geoPath;
    emit geopathChanged();
}

void ImagerectanglePath::clearGeoPath()
{
    m_globalIndex = 0;
    mGeoPath.clearPath();
    //emit geopathChanged();
}

void ImagerectanglePath::addGeoCoordinates(QGeoCoordinate coord)
{
    mGeoPath.addCoordinate(coord);
    setGeoPath(mGeoPath);
    m_globalIndex++;
}
