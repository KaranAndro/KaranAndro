#ifndef FLIGHTLOGSANALYSIS_H
#define FLIGHTLOGSANALYSIS_H

#include <QObject>
#include<QQuickItem>
#include <QtCharts/QLineSeries>
#include <QApplication>
#include<QJsonParseError>
#include<QtDebug>
#include<QDebug>
#include <QtWidgets/QApplication>
#include <QtWidgets/QMainWindow>
#include <QtCharts/QChartView>
#include<QtCharts/QValueAxis>
#include <QQmlProperty>
#include<QJSEngine>
#include <QPointF>

class FlightLogsAnalysis : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QStringList dataList READ dataList NOTIFY dataListPropertyChanged)
    Q_PROPERTY(QStringList logsList READ logsList NOTIFY logsListPropertyChanged)

public:


    int count;
    QString dt;
    qreal alt_minY,alt_maxY;
    qreal speed_minY,speed_maxY;
    qreal battery_minY,battery_maxY;
    qreal roll_minY,roll_maxY;
    qreal dist_maxY;

    QList<qreal> altListData;
    QList<qreal> speedListData;
    QList<qreal> batteryListData;
    QList<qreal> rollListData;
    QList<qreal> pitchListData;
    QList<qreal> yawListData;
    QList<qreal> distanceListData;
    QStringList m_dataList, m_logsList;


    explicit FlightLogsAnalysis(QObject *parent = nullptr);

    static FlightLogsAnalysis *m_instance;

    static FlightLogsAnalysis *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE int getCount();
    Q_INVOKABLE void emitAltSignal();
    Q_INVOKABLE void parseFile();
    Q_INVOKABLE qreal getRollMaxY();
    Q_INVOKABLE qreal getRollMinY();
    Q_INVOKABLE qreal getDistMaxY();
    Q_INVOKABLE qreal getAltMinY();
    Q_INVOKABLE qreal getAltMaxY();
    Q_INVOKABLE qreal getSpeedMinY();
    Q_INVOKABLE qreal getSpeedMaxY();
    Q_INVOKABLE qreal getBatteryMinY();
    Q_INVOKABLE qreal getBatteryMaxY();
    Q_INVOKABLE qreal getAltChartData(int);
    Q_INVOKABLE qreal getSpeedChartData(int);
    Q_INVOKABLE qreal getBatteryChartData(int);
    Q_INVOKABLE qreal getRollChartData(int);
    Q_INVOKABLE qreal getPitchChartData(int);
    Q_INVOKABLE qreal getYawChartData(int);
    Q_INVOKABLE qreal getDistanceChartData(int);
    Q_INVOKABLE QString getAvgAltitude();
    Q_INVOKABLE QString getAvgSpeed();
    Q_INVOKABLE QString getDate();
    Q_INVOKABLE QString getDuration();
    Q_INVOKABLE QStringList dataList();
    Q_INVOKABLE QStringList logsList();
    Q_INVOKABLE QString getTime(QString);

signals :
    void altDataUpdate();
    void dataListPropertyChanged();
    void logsListPropertyChanged();
};

#endif // FLIGHTLOGSANALYSIS_H
