#include "weatherforcast.h"
#include "mainwindowglobalcontext.h"
#include "../common/SecurityConstants.h"

WeatherForcast::WeatherForcast(QObject *parent) : QObject(parent)
{
    WeatherDB::getInstance()->readCityList();
    _weatherRateLimiter.start();
    _cityRateLimiter.start();
}
WeatherForcast* WeatherForcast::m_Winstance;
WeatherForcast* WeatherForcast::getInstance()
{
    if (WeatherForcast::m_Winstance == nullptr)
    {
        WeatherForcast::m_Winstance = new WeatherForcast(nullptr);
    }
    return WeatherForcast::m_Winstance;
}
void WeatherForcast::getWeatherData(double lattitude, double longitude)
{
    static const qint64 kWeatherMinIntervalMs = 1500;
    if (_weatherRateLimiter.isValid() && _weatherRateLimiter.elapsed() < kWeatherMinIntervalMs) {
        qWarning() << "Weather API rate limited";
        return;
    }
    _weatherRateLimiter.restart();

    QUrl targateUlr;
    if(lattitude==0 && longitude==0){
        lattitude=WeatherDB::getInstance()->getLat();
        longitude=WeatherDB::getInstance()->getLongd();
        city = WeatherDB::getInstance()->getCityName();
        if(lattitude!=0 && longitude!=0){

            QString url = QString("https://api.openweathermap.org/data/2.5/weather?lat=%1&lon=%2&units=metric&appid=%3")
                              .arg(lattitude)
                              .arg(longitude)
                              .arg(OPENWEATHERMAP_API_KEY);
            targateUlr = url;
        }
    }
    else {
        city = WeatherDB::getInstance()->getCityName();
        QString url =QString("https://api.openweathermap.org/data/2.5/weather?lat=%1&lon=%2&units=metric&appid=%3")
                          .arg(lattitude)
                          .arg(longitude)
                          .arg(OPENWEATHERMAP_API_KEY);
        targateUlr = url;
    }
    getWeatherCityAPI(lattitude,longitude);
    if(lattitude!=0 && longitude!=0){
        QNetworkRequest request;
        request.setUrl(targateUlr);

        request.setHeader(QNetworkRequest::ContentTypeHeader,"application/json");

        QNetworkAccessManager *restclient; //in class
        restclient = new QNetworkAccessManager(); //constructor

        connect(restclient, SIGNAL(finished(QNetworkReply*)), this, SLOT(handleAPIResponse(QNetworkReply*)));
        restclient->get(request);
    }
    else{
        city = "Nasik";
        targateUlr = QString("https://api.openweathermap.org/data/2.5/weather?lat=19.98&lon=73.8&units=metric&appid=%1").arg(OPENWEATHERMAP_API_KEY);
        QNetworkRequest request;
        request.setUrl(targateUlr);

        request.setHeader(QNetworkRequest::ContentTypeHeader,"application/json");

        QNetworkAccessManager *restclient; //in class
        restclient = new QNetworkAccessManager(); //constructor

        connect(restclient, SIGNAL(finished(QNetworkReply*)), this, SLOT(handleAPIResponse(QNetworkReply*)));
        restclient->get(request);

    }
    if (lattitude != 0 && longitude != 0) {
        GCSLog::getInstance()->i("WeatherLog", "GPS is available: " + QString::number(lattitude) + " " + QString::number(longitude));
    } else {
        GCSLog::getInstance()->w("WeatherLog", "GPS is not available. Using default coordinates.");
    }

}

void WeatherForcast::handleAPIResponse(QNetworkReply *reply)
{
    // Read all bytes from the reply
    QByteArray bytes = reply->readAll();
    qDebug() << "Raw JSON response:" << QString::fromUtf8(bytes);

    // Parse JSON response
    QJsonParseError parseError;
    QJsonDocument jsonResponse = QJsonDocument::fromJson(bytes, &parseError);
    if (parseError.error != QJsonParseError::NoError) {
        qWarning() << "Weather JSON parse error:" << parseError.errorString();
        return;
    }
    if (jsonResponse.isNull() || !jsonResponse.isObject()) {
        qDebug() << "Failed to create JSON doc.";
        return;
    }

    QJsonObject jsonObjResponse = jsonResponse.object();

    // Extract current weather data from "main" and "wind"
    QJsonObject mainObject = jsonObjResponse["main"].toObject(); // Use mainObject to avoid confusion
    temp = mainObject["temp"].toDouble();
    humidity = mainObject["humidity"].toInt();

    QJsonObject wind = jsonObjResponse["wind"].toObject();
    windspeed = wind["speed"].toDouble();

    // Extract weather condition
    QJsonArray weatherArray = jsonObjResponse["weather"].toArray();
    if (!weatherArray.isEmpty()) {
        main = weatherArray[0].toObject().value("main").toString(); // Correctly assigns a QString
    }

    QJsonObject cloudsObject = jsonObjResponse["clouds"].toObject();
    clouds = cloudsObject["all"].toDouble(); // Extract the cloud coverage percentage

    if (jsonObjResponse.contains("hourly")) {
        QJsonArray hourly = jsonObjResponse["hourly"].toArray();
        qDebug() << "Hourly data size:" << hourly.size();

        for (int i = 0; i < 7 && i < hourly.size(); i++) {
            QJsonObject obj = hourly[i].toObject();
            double t = obj.value("temp").toDouble();
            int j = SettingsHandler::getInstance()->getTemperatureUnit();
            if (j == 1) { // Convert to Fahrenheit if needed
                t = (t * 9.0 / 5.0) + 32;
            }

            double dt = obj.value("dt").toDouble();
            QString d = QDateTime::fromSecsSinceEpoch(static_cast<qint64>(dt), Qt::LocalTime).toString("ha");

            QString m = obj["weather"].toArray()[0].toObject().value("main").toString();

            switch (i) {
            case 0: t1 = t; m1 = m; d1 = d; break;
            case 1: t2 = t; m2 = m; d2 = d; break;
            case 2: t3 = t; m3 = m; d3 = d; break;
            case 3: t4 = t; m4 = m; d4 = d; break;
            case 4: t5 = t; m5 = m; d5 = d; break;
            case 5: t6 = t; m6 = m; d6 = d; break;
            case 6: t7 = t; m7 = m; d7 = d; break;
            }
        }
    } else {
        qDebug() << "Hourly data not found in the response.";
    }

    emit weatherDataChanged();
    emit sendWeatherData();
}


void WeatherForcast::getWeatherCityAPI(double latitude, double longitude)
{
    static const qint64 kCityApiMinIntervalMs = 1500;
    if (_cityRateLimiter.isValid() && _cityRateLimiter.elapsed() < kCityApiMinIntervalMs) {
        qWarning() << "City weather API rate limited";
        return;
    }
    _cityRateLimiter.restart();

    QUrl targateUlr;
    if (latitude != 0 && longitude != 0) {
        targateUlr = QString("https://api.openweathermap.org/geo/1.0/reverse?lat=%1&lon=%2&units=metric&appid=%3")
                         .arg(latitude)
                         .arg(longitude)
                         .arg(OPENWEATHERMAP_API_KEY);

        QNetworkRequest request;
        request.setUrl(targateUlr);
        request.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");

        QNetworkAccessManager restclient;
        QEventLoop loop;

        // Connect the finished signal to the event loop's quit
        connect(&restclient, &QNetworkAccessManager::finished, &loop, &QEventLoop::quit);

        // Send the request
        QNetworkReply *reply = restclient.get(request);

        // Wait for the request to finish
        loop.exec();

        // Handle the response
        QByteArray bytes = reply->readAll();
        QString str = QString::fromUtf8(bytes.data(), bytes.size());
        QJsonParseError parseError;
        QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8(), &parseError);
        if (parseError.error != QJsonParseError::NoError) {
            qWarning() << "City JSON parse error:" << parseError.errorString();
            reply->deleteLater();
            return;
        }
        qDebug() << "Json response for city name: " << jsonResponse;

        if (jsonResponse.isArray() && !jsonResponse.array().isEmpty()) {
            QJsonObject jsonObject = jsonResponse.array().at(0).toObject();
            QString name = jsonObject.value("name").toString();
            city = name;
            qDebug() << "City name updated: " << city;
        } else {
            qWarning() << "Invalid JSON response for city name.";
        }

        reply->deleteLater();
    }
}

void WeatherForcast::handleWeatherCityAPIResponse(QNetworkReply *reply)
{
    QByteArray bytes = reply->readAll();
    QString str = QString::fromUtf8(bytes.data(), bytes.size());
    QJsonParseError parseError;
    QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8(), &parseError);
    if (parseError.error != QJsonParseError::NoError) {
        qWarning() << "Weather city JSON parse error:" << parseError.errorString();
        return;
    }
    qDebug() << "Json response for city name: " << jsonResponse;

    if (jsonResponse.isArray() && !jsonResponse.array().isEmpty()) {
        QJsonObject jsonObject = jsonResponse.array().at(0).toObject();
        QString name = jsonObject.value("name").toString();
        city = name;

        // Emit signal to notify that the city name is updated
        emit cityNameUpdated(city);

        qDebug() << "City name updated: " << city;
    } else {
        qWarning() << "Invalid JSON response for city name.";
    }
}


double WeatherForcast::getTemp()
{
    int i = SettingsHandler::getInstance()->getTemperatureUnit();
    if(i == 1){
        return ((temp * 9/5) + 32);
    }
    return temp;
}

double WeatherForcast::getWindSpeed()
{
    return windspeed;
}

int WeatherForcast::getHumidity()
{
    return humidity;
}

int WeatherForcast::getCloudliness()
{
    return clouds;
}

QString WeatherForcast::getMain()
{
    return main;
}

QString WeatherForcast::getCurrentCity()
{
    return city;
}
