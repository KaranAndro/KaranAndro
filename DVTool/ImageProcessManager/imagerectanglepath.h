#ifndef IMAGERECTANGLEPATH_H
#define IMAGERECTANGLEPATH_H

#include <QObject>
#include <QGeoPath>
#include <QGeoCoordinate>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTimer>

class ImagerectanglePath : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QGeoPath geopath READ geoPath WRITE setGeoPath NOTIFY geopathChanged)
public:
    explicit ImagerectanglePath(QObject *parent = nullptr);
    QGeoPath geoPath() const;
    Q_INVOKABLE void setGeoPath(const QGeoPath &geoPath);
    Q_INVOKABLE void clearGeoPath();
    Q_INVOKABLE void addGeoCoordinates(QGeoCoordinate coord);
private:
    QGeoPath mGeoPath;
    int m_globalIndex = 0;

signals:
    void geopathChanged();

};

#endif // IMAGERECTANGLEPATH_H
