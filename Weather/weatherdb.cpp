#include "weatherdb.h"

WeatherDB::WeatherDB(QObject *parent) : QObject(parent)
{

}
WeatherDB* WeatherDB::m_Weatherinstance;
WeatherDB* WeatherDB::getInstance()
{
    if (WeatherDB::m_Weatherinstance == nullptr)
    {
        WeatherDB::m_Weatherinstance = new WeatherDB(nullptr);
    }
    return WeatherDB::m_Weatherinstance;
}

int WeatherDB::weatherFlag() const
{
    return m_WeatherFlag;
}

void WeatherDB::setWeatherFlag(int newWeatherFlag)
{
    m_WeatherFlag = newWeatherFlag;
}

void WeatherDB::readCityList()
{
    cities.clear();
    QFile file(":/LocalFiles/data.sqlite");
    if (file.open(QIODevice::ReadOnly)) {

    }
    QSqlDatabase db = QSqlDatabase::addDatabase("QSQLITE", "connection");
    db.setDatabaseName(file.fileName());
    if(db.open()){
        const auto tables = db.tables();

            if (tables.contains("cities"))
            {
                qDebug()<<"table exists";
                QSqlQuery query(db);
                query.prepare("SELECT cityName FROM cities;");
                    if (!query.exec()) {
                        qDebug("Error occurred querying.");
                        QString error = db.lastError().text();
                        qDebug()<<"error="<<error;
                    }
                    else {
                        while (query.next()) {
                            cities.append(query.value(0).toString());
                        }
                        tempList = cities;
                        db.close();
                    }
            }
            else {
                qDebug()<<"Table doesn't exist"<< db.lastError().text();
            }
    }
    else {
        qDebug()<<"Error opening database";
    }
    QSqlDatabase::removeDatabase("connection");

}

QStringList WeatherDB::getCityList()
{
    return cities;
}

void WeatherDB::setLat(double l)
{
    lat = l;
}

void WeatherDB::setLongd(double n)
{
    longd = n;
}

double WeatherDB::getLat()
{
    return lat;
}

double WeatherDB::getLongd()
{
    return longd;
}

void WeatherDB::setData(int index)
{
        QFile file(":/LocalFiles/data.sqlite");
        if (file.open(QIODevice::ReadOnly)) {
        }
    qDebug()<<"index="<<index;
    QSqlDatabase db = QSqlDatabase::addDatabase("QSQLITE");
    db.setDatabaseName(file.fileName());
    if(cities.count() > 0)
        city = cities[index];
    qDebug()<< "city="<< city;
    double l=0,n=0;
    if(db.open()){
        qDebug()<<"Opened successfully";
        const auto tables = db.tables();
            if (tables.contains("cities"))
            {
                qDebug()<<"table exists";
                QSqlQuery query(db);
                query.prepare("SELECT latitude, longitude FROM cities WHERE cityName=?");
                query.bindValue(0, city);

                qDebug()<<"weather DB city="<<index<<city;
                    if (!query.exec()) {
                        qDebug("Error occurred querying.");
                        QString error = db.lastError().text();
                        qDebug()<<"error="<<error;
                    }
                    else {
                        while (query.next()) {
                            l = query.value(0).toDouble();
                            n = query.value(1).toDouble();

                        }
                        db.close();
                    }
            }
            else {
                qDebug()<<"Table doesn't exist";
            }
    }
    else {
        qDebug()<<"Error opening database";
    }
    setLat(l);
    setLongd(n);
}
void WeatherDB::loadSearchedCities(QString text)
{
    m_searchedDataList.clear();
    if(text != "")
    {
        QFile file(":/LocalFiles/data.sqlite");
        if (file.open(QIODevice::ReadOnly)) {
        }
        QSqlDatabase db = QSqlDatabase::addDatabase("QSQLITE");
        db.setDatabaseName(file.fileName());
        if(db.open()){
            qDebug()<<"Opened successfully";
            const auto tables = db.tables();

                if (tables.contains("cities"))
                {
                    qDebug()<<"table exists";
                    QSqlQuery query(db);
                    query.prepare("SELECT cityName FROM cities WHERE cityName LIKE ? COLLATE NOCASE;");
                    query.addBindValue(text+"%");
                        if (!query.exec()) {
                            qDebug("Error occurred querying.");
                            QString error = db.lastError().text();
                            qDebug()<<"error="<<error;
                        }
                        else {
                            while (query.next()) {
                                qDebug("city = %s.", qPrintable(query.value(0).toString()));
                                m_searchedDataList.append(query.value(0).toString());
                            }
                            UpdateSearchedCities();
                            db.close();
                        }
                }
                else {
                    qDebug()<<"Table doesn't exist";
                }
        }
        else {
            qDebug()<<"Error opening database";
        }

    }
    else{
        cities = tempList;
        emit listDataChanged();
    }

}

QString WeatherDB::getCityName()
{
    return city;
}

void WeatherDB::addSelectedCityInList(QString city)
{
    m_searchedDataList.append(city);
}

void WeatherDB::UpdateSearchedCities()
{
    cities = m_searchedDataList;
    emit listDataChanged();
}
