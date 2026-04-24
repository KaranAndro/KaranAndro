#ifndef VERTICALPLANGENERATION_H
#define VERTICALPLANGENERATION_H

#include <QObject>
#include <QQuickItem>
#include <QGeoCoordinate>


class VerticalPlanGeneration : public QObject
{
    Q_OBJECT
    double m_maxScaleAlt = 0;
    int m_verticalPlanFlag = 0;
    int m_noOfWp = 0;
     static VerticalPlanGeneration *m_instance;
public:
     explicit VerticalPlanGeneration(QObject *parent = nullptr);
     static VerticalPlanGeneration *getInstance();
     static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void generateVericalPlan(QGeoCoordinate, double, int, QString);

    Q_INVOKABLE double getMaximumScaleAltitude();
     Q_INVOKABLE int getWpNumber();
     Q_INVOKABLE void setWpNumber(int);

     Q_INVOKABLE double getMaximumScaleAltitudeInMeters();

     Q_INVOKABLE void setMaximumScaleAltitude(double maxScaleAlt);
     Q_INVOKABLE void setVerticalPlanFlag(int);
     Q_INVOKABLE int getVerticalPlanFlag();

     Q_INVOKABLE void generateFenceForVrticalMission(double margin);
signals:

};

#endif // VERTICALPLANGENERATION_H
