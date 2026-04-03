#ifndef WEATHERDB_H
#define WEATHERDB_H

#include <QObject>
#include <QSqlDatabase>
#include <QSqlQueryModel>
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>
#include <QQmlProperty>
#include <QQuickItem>

#include <qqmlengine.h>
#include <qqmlcontext.h>
#include <qqml.h>
#include <QtQuick/qquickitem.h>
#include <QtQuick/qquickview.h>
#include <QTemporaryFile>

class WeatherDB : public QObject
{
    Q_OBJECT
public:
    explicit WeatherDB(QObject *parent = nullptr);
    Q_INVOKABLE void readCityList();
        Q_INVOKABLE QStringList getCityList();
        void setLat(double l);
        void setLongd(double n);
        Q_INVOKABLE double getLat();
        Q_INVOKABLE double getLongd();
        Q_INVOKABLE void setData(int index);
        Q_INVOKABLE void loadSearchedCities(QString text);
        Q_INVOKABLE QString getCityName();
        void addSelectedCityInList(QString city);
        void UpdateSearchedCities();

        QStringList cities, m_searchedDataList, tempList;
        QString city;
//        QList<QString*> cities;
        QList<QObject*> m_dataList;
        double lat=0, longd=0;
        static WeatherDB *m_Weatherinstance;
        static WeatherDB *getInstance();
        static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

        int m_WeatherFlag = 0;


        Q_INVOKABLE int weatherFlag() const;
        Q_INVOKABLE void setWeatherFlag(int newWeatherFlag);

signals:
        void listDataChanged();

};

#endif // WEATHERDB_H
