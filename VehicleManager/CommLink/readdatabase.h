/*
 * readdatabase.h
 *
 *  Created on: 23-Jul-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : ReadDatabase class is responsible to read values of all the parameters and use theme where needed.
 *  Copyright: PDRL@2019
 */


#ifndef READDATABASE_H
#define READDATABASE_H

#include <QObject>
#include <QString>
#include <QSqlDatabase>
#include <QMessageBox>
#include <QDebug>
#include <QSqlQuery>
#include <QSqlError>
#include <QMutex>
typedef struct valueFromDB{
    QString m_ParamId;
    int m_count =0;
    int m_index =0;
    float m_value =0 ;
    int m_type =0;
    int m_missionAltitude;
}valueFromDB;

class ReadDatabase: public QObject
{
    Q_OBJECT
public:


    valueFromDB valueDbSt;
    explicit ReadDatabase(QObject *parent = nullptr);

    Q_INVOKABLE void updateValueInDatabase(QString param_ID , float param_value);
    Q_INVOKABLE valueFromDB readFromDatabaseSt(QString param_ID);
    Q_INVOKABLE void readFromDatabase(QString param_ID);
    Q_INVOKABLE QString getParamId();
    Q_INVOKABLE int getParamCount();
    Q_INVOKABLE float getParamValue();
    Q_INVOKABLE int getParamIndex();
    Q_INVOKABLE int getParamType();
    Q_INVOKABLE void readSerialPortFromDatabase(int index);
    Q_INVOKABLE QList<valueFromDB> readAllParametersFromDatabase();
    QList<valueFromDB> m_paramList;

public:
     QString m_ParamId="";
     int m_count =0;
     int m_index =0;
     float m_value =0 ;
     int m_type =0;
     int m_missionAltitude;
};

#endif // READDATABASE_H

