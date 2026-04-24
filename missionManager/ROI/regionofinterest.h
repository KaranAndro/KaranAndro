/*
 *  regionofinterest.h
 *
 *  Created on: 07-Jul-2021
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : RegionOfInterest class is responsible to handle the operations like adding and removing
 *                an extra waypoint of Region Of Interest. This class is used to store the coordinates of
 *                ROI waypoint.
 *  Copyright: PDRL@2021
 */

#ifndef REGIONOFINTEREST_H
#define REGIONOFINTEREST_H

#include <QObject>
#include <QQuickItem>
#include <QQmlProperty>

class RegionOfInterest : public QObject
{
    Q_OBJECT
public:
    explicit RegionOfInterest(QObject *parent = nullptr);
    static RegionOfInterest *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void setROILatitude(double roiLatitude);
    Q_INVOKABLE void setROILongitude(double roiLongitude);
    Q_INVOKABLE void setIsROIAdded(bool isAdded);

    Q_INVOKABLE double getROILongitude();
    Q_INVOKABLE double getROILatitude();
    Q_INVOKABLE bool isRoiAdded();

private:
    static RegionOfInterest *m_instance;
    double m_roiLatitude;
    double m_roiLongitude;
    bool m_isROIAdded;
};

#endif // REGIONOFINTEREST_H
