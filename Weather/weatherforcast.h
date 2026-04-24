#ifndef WEATHERFORCAST_H
#define WEATHERFORCAST_H

#include <QObject>
#include <QUrl>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QFile>
#include <QSqlDatabase>
#include <QSqlQueryModel>
#include <QSqlQuery>
#include <QSqlError>
#include <QQmlProperty>
#include <QQuickItem>
#include <QGeoPositionInfoSource>
#include <QElapsedTimer>
#include "RPAConf/settingshandler.h"
#include "FlightLogs/Logs/GCSLogs.h"

class WeatherForcast : public QObject
{
    Q_OBJECT

    Q_PROPERTY(double weatherTemp MEMBER temp NOTIFY weatherDataChanged)
    Q_PROPERTY(double weatherWindspeed MEMBER windspeed NOTIFY weatherDataChanged)
    Q_PROPERTY(int weatherHumidity MEMBER humidity NOTIFY weatherDataChanged)
public:
    explicit WeatherForcast(QObject *parent = nullptr);
    Q_INVOKABLE void getWeatherData(double latitude, double longitude);
    double temp, windspeed, lat=0, longd=0;
    double t1, t2, t3, t4, t5, t6, t7;
    QString m1, m2, m3, m4, m5, m6, m7;
    int humidity, clouds, i=0;
    QString d1, d2, d3, d4, d5, d6, d7, city;
    QString main, url;
    QStringList cities;

    // Getters for forecast data (7 days)
    Q_INVOKABLE double gett1(){return t1;}
    Q_INVOKABLE double gett2(){return t2;}
    Q_INVOKABLE double gett3(){return t3;}
    Q_INVOKABLE double gett4(){return t4;}
    Q_INVOKABLE double gett5(){return t5;}
    Q_INVOKABLE double gett6(){return t6;}
    Q_INVOKABLE double gett7(){return t7;}

    Q_INVOKABLE QString getm1(){return m1;}
    Q_INVOKABLE QString getm2(){return m2;}
    Q_INVOKABLE QString getm3(){return m3;}
    Q_INVOKABLE QString getm4(){return m4;}
    Q_INVOKABLE QString getm5(){return m5;}
    Q_INVOKABLE QString getm6(){return m6;}
    Q_INVOKABLE QString getm7(){return m7;}

    Q_INVOKABLE QString getd1(){return d1;}
    Q_INVOKABLE QString getd2(){return d2;}
    Q_INVOKABLE QString getd3(){return d3;}
    Q_INVOKABLE QString getd4(){return d4;}
    Q_INVOKABLE QString getd5(){return d5;}
    Q_INVOKABLE QString getd6(){return d6;}
    Q_INVOKABLE QString getd7(){return d7;}

    Q_INVOKABLE double getTemp();           // Get current temperature
    Q_INVOKABLE double getWindSpeed();      // Get current wind speed
    Q_INVOKABLE int getHumidity();          // Get current humidity
    Q_INVOKABLE int getCloudliness();       // Get cloudiness percentage
    Q_INVOKABLE QString getMain();          // Get main weather condition
    Q_INVOKABLE QString getCurrentCity();   // Get the city name

    static WeatherForcast *m_Winstance;
    static WeatherForcast *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine); Q_UNUSED(scriptEngine); return getInstance();}

    void getWeatherCityAPI(double latitude, double longitude);

signals:
    void sendWeatherData();
    void weatherDataChanged();
    void cityNameUpdated(const QString &cityName);

private:
    QNetworkAccessManager *manager;
    QNetworkRequest request;
    QElapsedTimer _weatherRateLimiter;
    QElapsedTimer _cityRateLimiter;

public slots:
    void handleAPIResponse(QNetworkReply *reply);
    void handleWeatherCityAPIResponse(QNetworkReply *reply);
};

#endif // WEATHERFORCAST_H
