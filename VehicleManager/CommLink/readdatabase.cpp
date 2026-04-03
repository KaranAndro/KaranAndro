/*
 * readdatabase.cpp
 *
 *  Created on: 23-Jul-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : ReadDatabase class is responsible to read values of all the parameters and use theme where needed.
 *  Copyright: PDRL@2019
 */


#include "readdatabase.h"
#include "VehicleManager/CommLink/myserialport.h"

ReadDatabase::ReadDatabase(QObject *parent) :
    QObject(parent)
{

}

/// @brief This function is used to update the value of parameter into hash map.
/// @param parameter id
/// @param parameter value
void ReadDatabase::updateValueInDatabase(QString param_ID , float param_value)
{
    QList<int> x = MySerialPort::getInstance()->paramIDMap.keys(param_ID);
    if(x.count()){
        int y = x.first();
//        MySerialPort::getInstance()-> paramValueMap.replace(y,QString::number(param_value));
        MySerialPort::getInstance()-> paramValueMap.insert(y,QString::number(param_value));
    }
    else
    {
        int paramIndex = MySerialPort::getInstance()->paramIDMap.count();
        MySerialPort::getInstance()->paramIDMap.insert(paramIndex,param_ID);
        MySerialPort::getInstance()->paramTypeMap.insert(paramIndex,QString::number((uint8_t)9));
        MySerialPort::getInstance()->paramValueMap.insert(paramIndex,QString::number(param_value));
    }
}

valueFromDB ReadDatabase::readFromDatabaseSt(QString param_ID)
{
    readFromDatabase(param_ID);
    return valueDbSt;
}

/// @brief This function is used to read the parameter values from the hashmap. It stores values into local variables.ssss
/// @param parameter id for which parameter to read.
void ReadDatabase::readFromDatabase(QString param_ID)
{
    QList<int> x = MySerialPort::getInstance()->paramIDMap.keys(param_ID);
    if(x.length())
    {
        int y = x.first();
        valueDbSt.m_ParamId = m_ParamId = MySerialPort::getInstance()-> paramIDMap.value(y);
        valueDbSt.m_count = m_count  = MySerialPort::getInstance()-> paramCountMAp.value(y).toInt();
        valueDbSt.m_type = m_type = MySerialPort::getInstance()->  paramTypeMap.value(y).toInt();
        valueDbSt.m_value = m_value = MySerialPort::getInstance()->  paramValueMap.value(y).toFloat();
    }
}

void ReadDatabase::readSerialPortFromDatabase(int index)
{
    m_ParamId = MySerialPort::getInstance()-> paramIDMap.value(index);
    m_count =   MySerialPort::getInstance()-> paramCountMAp.value(index).toInt();
    m_type =   MySerialPort::getInstance()->  paramTypeMap.value(index).toInt();
    m_value =  MySerialPort::getInstance()->  paramValueMap.value(index).toFloat();
}

/// @brief This function will return the parameter id.
QString ReadDatabase::getParamId()
{
    return m_ParamId;
}

/// @brief This function will return the parameter type
int ReadDatabase::getParamType()
{
    return  m_type;
}

/// @brief This function will return parameter count.
int ReadDatabase::getParamCount()
{
    return  m_count;
}

/// @brief This function will return parameter index.s
int ReadDatabase::getParamIndex()
{
    return m_index;
}

/// @brief This function will return parameter value.
float ReadDatabase::getParamValue()
{
    return m_value;
}

QList<valueFromDB> ReadDatabase::readAllParametersFromDatabase(){

    QList<valueFromDB> list;
    for(int i = 0;i<MySerialPort::getInstance()-> paramIDMap.count();i++)
    {
        valueDbSt.m_ParamId = m_ParamId = MySerialPort::getInstance()-> paramIDMap.value(i);
        valueDbSt.m_index = m_index = MySerialPort::getInstance()-> paramIDMap.key(m_ParamId);
        valueDbSt.m_count = m_count  = MySerialPort::getInstance()-> paramCountMAp.value(i).toInt();
        valueDbSt.m_type = m_type = MySerialPort::getInstance()->  paramTypeMap.value(i).toInt();
        valueDbSt.m_value = m_value = MySerialPort::getInstance()->  paramValueMap.value(i).toFloat();
        list.append(valueDbSt);
    }
    return list;
}
