#ifndef FLIGHTLOGS_H
#define FLIGHTLOGS_H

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
#include<QDir>

class FlightLogs : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QStringList logsList READ logsList NOTIFY logsListPropertyChanged)

public:

    FlightLogs();
    explicit FlightLogs(QObject *parent = nullptr);
    static FlightLogs *m_instance;
    static FlightLogs *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    QString m_folderPath;
    QStringList m_logsList;
    int m_fileIndex;
    int file_count;
    QString m_startTime;
    QString m_endTime;
    bool m_flightLogsFlag = false;
    bool m_isFlightLogsGetByPlan = false;


    Q_INVOKABLE QStringList logsList();
    Q_INVOKABLE QString getLogsList();
    Q_INVOKABLE void setFileIndex(int);
    Q_INVOKABLE QString getFolderPath();
    Q_INVOKABLE QString getDateTime(QString);
    Q_INVOKABLE QString getTime(QString);
    Q_INVOKABLE QString getFileCount();
    Q_INVOKABLE bool getFlightLogsByPlanName();
    Q_INVOKABLE void setFlightLogsByPlanName(bool );
    Q_INVOKABLE void deleteFilesByPlanName(QString planNameToDelete);

signals:
    void logsListPropertyChanged();

};

#endif // FLIGHTLOGS_H
