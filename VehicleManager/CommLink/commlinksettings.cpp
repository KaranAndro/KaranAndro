/*
 *  commlinksettings.cpp
 *
 *  Created on: 27-Apr-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description: CommlinkSettings class shows the main features of the QSerialPort class, like configuration, I/O implementation and so forth.
 *               Also, the class QSerialPortInfo is invoked to display information about the serial ports available in the system.
 *               This class is mainly used to configure the serial port and read data from serial port.
 *   Copyright: PDRL@2019
 */


#include "commlinksettings.h"
#include <QDebug>
#include "mainwindowglobalcontext.h"
#include "Mavlink/PlatformIncludes.h"

/// assign value to the static CommLinkSettings object.
CommLinkSettings* CommLinkSettings::m_instance;

/// @brief constructor of CommLinkSettings object
CommLinkSettings::CommLinkSettings(QObject *parent) : QObject(parent)
{
}

/// @brief destructor of CommLinkSettings class
CommLinkSettings::~CommLinkSettings()
{
}

/// @brief It returns the singleton object of CommLinkSettings class. It any instance of CommLinkSettings object is not present
///        then it will create new instance of CommLinkSettings class else it will return the existing instance.
CommLinkSettings* CommLinkSettings::getInstance()
{
    if (CommLinkSettings::m_instance == nullptr)
    {
        CommLinkSettings::m_instance = new CommLinkSettings(nullptr);
    }
    return CommLinkSettings::m_instance;
}

/// @brief This function will return the current settings set by user.
CommLinkSettings::Settings CommLinkSettings::settings() const
{
    return m_currentSettings;
}

/// @brief This function will return SerialParam structure.
CommLinkSettings::SerialParam CommLinkSettings::serialParam() const
{
    return m_serialParam;
}

/// @brief This function will get list of available serial ports and store it into list and return the list.
/// @return return the list of aailable serial port.
QStringList CommLinkSettings::getSerialPort()
{
    QStringList lport;
    QList<QSerialPortInfo> ListPort;
    ListPort = QSerialPortInfo::availablePorts();   // read the available serial ports from QSerialPortInfo class.
    for (int i=0; i < ListPort.size();i++)
    {
        QString dataStr = ListPort.at(i).portName();    // get the port name
        if(!ListPort.at(i).description().isEmpty())
            dataStr += " ("+ListPort.at(i).description()+")";
        lport << dataStr;
    }
    serialParamData();      // update the SerialParam structure values
    return lport;
}

/// @brief This function is responsible to assign the user selected values to the Settings structure. This function get call from MySerialport QML file.
/// @param comPort : name of selected serial port
/// @param baudRate : BaudRate selected by user
/// @param dataBits : DataBit selected by user
/// @param parity : parity selected by user
/// @param flowControl : flowControl selected by user
void CommLinkSettings::connectSerialPort(QString comPort, qint32 baudRate , int dataBits,
                                         int parity, int flowControl)
{
    m_currentSettings.name = comPort;
    m_currentSettings.baudRate = baudRate;
    m_currentSettings.dataBits = static_cast<QSerialPort::DataBits>(dataBits);
    m_currentSettings.parity = static_cast<QSerialPort::Parity>(parity);
    m_currentSettings.flowControl = static_cast<QSerialPort::FlowControl>(flowControl);

    serialParamData();

}

/// @brief This function sets that DTR signal is set or not.
void CommLinkSettings::setDTRBitValue(int bitValue){
    m_dtrBitValue = bitValue;
}

/// @brief This function will return that DTR signal is set or not.
int CommLinkSettings:: getDTRBitValue(){
    return m_dtrBitValue;
}

/// @brief This function is responsible to store all the data of Available serial ports into SerialParam structure.
///        This data is used to get the detailed information about every available serial port.
void CommLinkSettings::serialParamData()
{
    const auto serialPortInfos = QSerialPortInfo::availablePorts();
    const QString blankString = "N/A";

    for (const QSerialPortInfo &serialPortInfo : serialPortInfos) {
        m_serialParam.serialPort = serialPortInfo.portName();
        m_serialParam.baudrate = serialPortInfo.standardBaudRates();
        m_serialParam.description = serialPortInfo.description();
        m_serialParam.manufacturer = serialPortInfo.manufacturer();
        m_serialParam.serialNumber = serialPortInfo.serialNumber();
        m_serialParam.systemLocation = serialPortInfo.systemLocation();

    }
}
