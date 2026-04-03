/*
 *  compasssensorparameters.h
 *
 *  Created on: 17-Feb-2020
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : CompassSensorParameters class is responsible to handle all the settings related to compass sensor.
 *                It is used to send the parameter values to device like compass declination angle and compass fitness index.
 *   Copyright: PDRL@2020
 */


#ifndef COMPASSSENSORPARAMETERS_H
#define COMPASSSENSORPARAMETERS_H

#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include "VehicleManager/CommLink/readdatabase.h"

class CompassSensorParameters : public QObject
{
    Q_OBJECT
    static CompassSensorParameters *m_instance;
    double m_compassDec = 0;
    int m_compassFitness = 0;
    ReadDatabase m_readParameter;
public:
    explicit CompassSensorParameters(QObject *parent = nullptr);
    static CompassSensorParameters *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void getUpdatedCompassSensorParameters();
    Q_INVOKABLE void setCompassDeclinationAngle(double );
    Q_INVOKABLE double getCompassDeclinationAngle();
    Q_INVOKABLE void setCompassFitnessIndex(int );
    Q_INVOKABLE int getCompassFitnessIndex();
signals:

};

#endif // COMPASSSENSORPARAMETERS_H
