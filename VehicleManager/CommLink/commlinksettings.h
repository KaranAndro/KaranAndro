/*
 *  commlinksettings.h
 *
 *  Created on: 27-Apr-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description: CommlinkSettings class shows the main features of the QSerialPort class, like configuration, I/O implementation and so forth.
 *               Also, the class QSerialPortInfo is invoked to display information about the serial ports available in the system.
 *               This class is mainly used to configure the serial port and read data from serial port.
 *   Copyright: PDRL@2019
 */


#ifndef COMMLINKSETTINGS_H
#define COMMLINKSETTINGS_H

#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include "Mavlink/PlatformIncludes.h"

class CommLinkSettings : public QObject
{
    Q_OBJECT

public:
    // constructor
    explicit CommLinkSettings(QObject *parent = nullptr);

    // destructor
    ~CommLinkSettings();

    /// Settings structure to store the configuration values entered by user.
    struct Settings {
        QString name;                           /// name of serial port selected by user
        qint32 baudRate;                        /// baudrate selected by user
        QSerialPort::DataBits dataBits;         /// data bit selected by user
        QSerialPort::Parity parity;             /// parity selected by user
        QSerialPort::StopBits stopBits;         /// stop bit selected by user
        QSerialPort::FlowControl flowControl;   /// flow control selected by user
    };

    /// SerialParam structure to store the values read from QserialPortInfo class
    struct SerialParam {
        QString serialPort;                     /// name of selected serial port
        QList<qint32> baudrate;                 /// list of baudrates for selected serial port
        QString serialNumber;                   /// serial number received for selected serial port
        QString description;                    /// description of selected serial port
        QString manufacturer;                   /// manufacturer name of selected serial port
        QString systemLocation;                 /// system location of selected serial port
    };

    /// @brief This function returns the singleton object of CommLinkSettings class.
    static CommLinkSettings *getInstance();

    /// @brief This function is used to access the static object CommLinkSettings class in QML file.
    /// @return It returns the instance of CommLinkSettings class which is used it QML file.
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    /// @brief returns the current settings
    Settings settings() const;

    /// @brief returns the current properties of selected serial port
    SerialParam serialParam() const;

    /// @brief get the data of all currently connected serial ports and assign it to SerialParam structure.
    void serialParamData();

    /// @brief This function reads names the currently connected serial ports and store into list. User will select the serial port from that list.
    Q_INVOKABLE QStringList getSerialPort();

    /// @brief This function is used to set the user selected alues for serial port configurations.
    Q_INVOKABLE void connectSerialPort(QString, qint32, int, int, int);

    /// @brief This function is used to set DTR bit value.
    Q_INVOKABLE void setDTRBitValue(int bitValue);

    /// @brief This function is used to get the value of DTR bit
    Q_INVOKABLE int getDTRBitValue();

private:
    int m_dtrBitValue = 0;
    Settings m_currentSettings;
    SerialParam m_serialParam;
    static CommLinkSettings *m_instance;    /// static object of CommLinkSettings class.
};

#endif // COMMLINKSETTINGS_H
