#ifndef RCCALIBRATIONCONTROLLER_H
#define RCCALIBRATIONCONTROLLER_H

#include <QObject>
#include <QQuickItem>
#include "VehicleManager/CommLink/readdatabase.h"

class RCCalibrationController : public QObject
{
    Q_OBJECT
    ReadDatabase m_readDatabase;
    int m_rcCalFlag = 0;
    int m_maxChanCount = 18;

    int m_rcChannels[18];
    uint16_t m_currentRC_Chan[18];
    uint16_t m_rcChanCalibratedMaxValues[18];
    uint16_t m_rcChanCalibratedMinValues[18];
    uint16_t m_rcChanCalibratedTrimValues[18];
    uint16_t m_rcChannelsRawPWM[18];
    uint16_t m_rcChannelsSavePWM[18];
    uint16_t m_rcChanCalibratedValues[16];
    const static int m_rcMaxChan = 18;     ///< Maximum number of support rc channels by this implementation
    int m_rcMinValueSave[m_rcMaxChan];
    int m_rcMaxValueSave[m_rcMaxChan];
    int m_rcSafetyEnable;
    int m_rcThrottleChan = 0;
    int m_rcRollChan = 0;
    int m_rcPitchChan = 0;
    int m_rcYawChan = 0;
    int m_rcChan1PWMValue = 0;
    int m_rcChan2PWMValue = 0;
    int m_rcChan3PWMValue = 0;
    int m_rcChan4PWMValue = 0;
    int m_rcChan5PWMValue = 0;
    int m_rcChan6PWMValue = 0;
    int m_rcChan7PWMValue = 0;
    int m_rcChan8PWMValue = 0;
    int m_rcChan9PWMValue = 0;
    int m_rcChan10PWMValue = 0;
    int m_rcChan11PWMValue = 0;
    int m_rcChan12PWMValue = 0;
    int m_rcChan13PWMValue = 0;
    int m_rcChan14PWMValue = 0;
    int m_rcChan15PWMValue = 0;
    int m_rcChan16PWMValue = 0;

    int m_rcCalPWMValidMinValue = 1300;     // Largest valid minimum PWM Min range value
    int m_rcCalPWMValidMaxValue = 1700;     // Smallest valid maximum PWM Max range value
    uint16_t m_rcCalPWMDefaultMinValue = 999;   // Default value for Min if not set
    uint16_t m_rcCalPWMDefaultMaxValue = 2000;   // Default value for Max if not set

    int m_rcCalRoughCenterDelta = 50;     // Delta around center point which is considered to be roughly centered
    int m_rcCalMoveDelta = 300;         // Amount of delta past center which is considered stick movement
    int m_rcCalSettleDelta = 20;     // Amount of delta which is considered no stick movement
    int m_rcCalMinDelta = 100;    // Amount of delta allowed around min value to consider channel at min

    QList<bool> m_rcMinVal;
    QList<bool> m_rcMaxVal;

public:
    explicit RCCalibrationController(QObject *parent = nullptr);

    static RCCalibrationController *m_instance;

    static RCCalibrationController *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void getRCRollPitchYawUpdatedChannels();

    Q_INVOKABLE void  setRCPWMChanDataToUpdater(uint16_t  rcChannels[18]);

    Q_INVOKABLE void  setRCAttitudeChannels(int throttle, int roll, int pitch, int yaw);

    Q_INVOKABLE uint16_t * getRCPWMChanDataToUpdater();

    Q_INVOKABLE void setAllChannelsPWMValue(uint16_t  rcChannels[18]);

    Q_INVOKABLE void setInternalRCCalibratedPWMValues();

    Q_INVOKABLE void validateRCCalibratedPWMValues();

    Q_INVOKABLE void setRCCalibratedPWMTrimValues();

    Q_INVOKABLE void writeRCCalibratedPWMValues();

    Q_INVOKABLE void rcChannelsPWMChanged();

    Q_INVOKABLE void saveRCCalCurrentValues();

    Q_INVOKABLE int getChannel1PwmValue();

    Q_INVOKABLE int getChannel2PwmValue();

    Q_INVOKABLE int getChannel3PwmValue();

    Q_INVOKABLE int getChannel4PwmValue();

    Q_INVOKABLE int getChannel5PwmValue();

    Q_INVOKABLE int getChannel6PwmValue();

    Q_INVOKABLE int getChannel7PwmValue();

    Q_INVOKABLE int getChannel8PwmValue();

    Q_INVOKABLE int getRCRollChannel();

    Q_INVOKABLE int getRCPitchChannel();

    Q_INVOKABLE int getRCYawChannel();

    Q_INVOKABLE int getRCThrottleChannels();

    Q_INVOKABLE bool rcSetupNeeded();

    Q_INVOKABLE void clearRcSetupNeeded();

    Q_INVOKABLE void setRCPWMChannelValueFromSlider( uint16_t channels[18]);
    Q_INVOKABLE void setRCSafetyEnable(int rcSafetyEnable);

    void setRCManualControl( int16_t channels[18]);

    Q_INVOKABLE int getRCCalibratedMinValues(int);

    Q_INVOKABLE int getRCCalibratedMaxValues(int);

    Q_INVOKABLE int getRCChannelValueAtIndex(int);

     Q_INVOKABLE QString getRCNullChannelVal();

    void writeJoysticCalibratedPWMValues();

signals:

    void rcPWMMaxValueChanged();
    void rcPWMMinValueChanged();
    void throttleChannelRCValueChanged();
    void rollChannelRCValueChanged();
    void pitchChannelRCValueChanged();
    void yawChannelRCValueChanged();

};

#endif // RCCALIBRATIONCONTROLLER_H
