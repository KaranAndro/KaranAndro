/*
 * parachuteSetup.h
 *
 *  Created on: 08-Jun-2021
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : ParachuteSetup class is responsible to handle all the operations related to Parachute ejection settings.
 *                This class is used to send the parachute ejection settings value to the firmware through MAVLink protocol.
 *                It will also read the values of parachute ejection settings from hashmap and display it on UI.
 *   Copyright: PDRL@2021
 */


#ifndef PARACHUTESETUP_H
#define PARACHUTESETUP_H

#include <QObject>
#include <QQuickItem>
#include <QQmlProperty>
#include <VehicleManager/CommLink/readdatabase.h>

class ParachuteSetup : public QObject
{
    Q_OBJECT
public:
    explicit ParachuteSetup(QObject *parent = nullptr);
    static ParachuteSetup *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void setParachuteEnable(int parachuteEnable);
    Q_INVOKABLE void setParachuteType(int parachuteType);
    Q_INVOKABLE void setParachuteServoPWMOn(int parachuteServoPWMOn);
    Q_INVOKABLE void setParachuteServoPWMOff(int parachuteServoPWMOff);
    Q_INVOKABLE void setParachuteMinimumAlitude(int parachuteMinAlt);
    Q_INVOKABLE void setParachuteReleaseDelay(int parachuteReleaseDelay);
    Q_INVOKABLE void setParachuteCriticalSinkRate(int parachuteCriticalSinkRate);
    Q_INVOKABLE void setCrashCheckValue(int crashCheckValue);
    Q_INVOKABLE void setServoFunctionForParachute();

    Q_INVOKABLE int getParachuteEnable();
    Q_INVOKABLE int getParachuteType();
    Q_INVOKABLE int getParachuteServoPWMOn();
    Q_INVOKABLE int getParachuteServoPWMOff();
    Q_INVOKABLE int getParachuteMinimumAltitude();
    Q_INVOKABLE int getParachuteReleaseDelay();
    Q_INVOKABLE int getParachuteCriticalSinkRate();
    Q_INVOKABLE int getCrashCheckValue();

private:
    static ParachuteSetup *m_instance;
    ReadDatabase m_readParameter;
    int m_parachuteEnable;
    int m_parachuteType;
    int m_parachuteServoPWMOn;
    int m_parachuteServoPWMOff;
    int m_parachuteMinimumAltitude;
    int m_parachuteReleaseDelay;
    int m_parachuteCriticalSinkRate;
    int m_crashCheckValue;
};

#endif // PARACHUTESETUP_H
