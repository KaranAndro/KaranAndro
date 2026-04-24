#ifndef JOYSTICK_H
#define JOYSTICK_H
#include <QDebug>
#include <QObject>
#include <QThread>
#include <QVariantList>
#include <QElapsedTimer>
#include <atomic>
#include "RPAConf/Calibration/Rc/rccalibrationcontroller.h"

/// Action assigned to button
class AssignedButtonAction : public QObject {
    Q_OBJECT
public:

    typedef enum {
        pressButtonType,
        hatButtonType
    } ButtonType_t;

    AssignedButtonAction(QObject* parent, const QString name);
    QString action;
    QElapsedTimer buttonTime;
    bool reverse =0;
    bool center =0;
    bool    repeat = false;
    ButtonType_t buttonType;
};

/// Assignable Button Action
class AssignableButtonAction : public QObject {
    Q_OBJECT
public:
    AssignableButtonAction(QObject* parent, QString action_, bool canRepeat_ = false);
    Q_PROPERTY(QString  action      READ action     CONSTANT)
    Q_PROPERTY(bool     canRepeat   READ canRepeat  CONSTANT)
    QString action      () { return _action; }
    bool    canRepeat   () const{ return _repeat; }
private:
    QString _action;
    bool    _repeat = false;
};

/// Joystick Controller
class Joystick : public QThread
{
    Q_OBJECT
public:
    Joystick(const QString& name, int axisCount, int buttonCount, int hatCount);

    bool isVehicleTypeSet = false;
    int vehicleTypeModeCnt =0;
    virtual ~Joystick();

    typedef struct Calibration_t {
        int     min;
        int     max;
        int     center;
        int     deadband;
        bool    reversed = 0;
        Calibration_t()
            : min(-32767)
            , max(32767)
            , center(0)
            , deadband(0)
            , reversed(false) {}
    } Calibration_t;

    typedef enum {
        rollFunction,
        pitchFunction,
        yawFunction,
        throttleFunction,
        gimbalPitchFunction,
        gimbalYawFunction,
        maxFunction
    } AxisFunction_t;

    typedef enum {
        ThrottleModeCenterZero,
        ThrottleModeDownZero,
        ThrottleModeMax
    } ThrottleMode_t;

    Q_PROPERTY(QString  name                    READ name                   CONSTANT)
    Q_PROPERTY(bool     calibrated              MEMBER _calibrated          NOTIFY calibratedChanged)
    Q_PROPERTY(int      totalButtonCount        READ totalButtonCount       CONSTANT)
    Q_PROPERTY(int      axisCount               READ axisCount              CONSTANT)
    Q_PROPERTY(bool     requiresCalibration     READ requiresCalibration    CONSTANT)

    //-- Actions assigned to buttons
    Q_PROPERTY(QStringList buttonActions        READ buttonActions          NOTIFY buttonActionsChanged)

    //-- Actions that can be assigned to buttons
    Q_PROPERTY(QList<bool> axisReverse        READ getAxisReverse  NOTIFY axisReversedChanged)
    Q_PROPERTY(QList<QObject*> assignableActions    READ assignableActions          NOTIFY      assignableActionsChanged)
    Q_PROPERTY(QStringList assignableActionTitles       READ assignableActionTitles     NOTIFY      assignableActionsChanged)
    Q_PROPERTY(QString  disabledActionName              READ disabledActionName         CONSTANT)

    Q_PROPERTY(int      throttleMode            READ throttleMode           WRITE setThrottleMode       NOTIFY throttleModeChanged)
    Q_PROPERTY(float    axisFrequencyHz         READ axisFrequencyHz        WRITE setAxisFrequency      NOTIFY axisFrequencyHzChanged)
    Q_PROPERTY(float    minAxisFrequencyHz      MEMBER _minAxisFrequencyHz                              CONSTANT)
    Q_PROPERTY(float    maxAxisFrequencyHz      MEMBER _minAxisFrequencyHz                              CONSTANT)
    Q_PROPERTY(float    buttonFrequencyHz       READ buttonFrequencyHz      WRITE setButtonFrequency    NOTIFY buttonFrequencyHzChanged)
    Q_PROPERTY(float    minButtonFrequencyHz    MEMBER _minButtonFrequencyHz                            CONSTANT)
    Q_PROPERTY(float    maxButtonFrequencyHz    MEMBER _maxButtonFrequencyHz                            CONSTANT)
    Q_PROPERTY(bool     negativeThrust          READ negativeThrust         WRITE setNegativeThrust     NOTIFY negativeThrustChanged)
    Q_PROPERTY(float    exponential             READ exponential            WRITE setExponential        NOTIFY exponentialChanged)
    Q_PROPERTY(bool     accumulator             READ accumulator            WRITE setAccumulator        NOTIFY accumulatorChanged)
    Q_PROPERTY(bool     circleCorrection        READ circleCorrection       WRITE setCircleCorrection   NOTIFY circleCorrectionChanged)
    Q_PROPERTY(bool     joystickEnabled        READ joystickEnabled       WRITE setJoystickEnabled   NOTIFY enabledChanged)

    //    Q_PROPERTY(int     reverseButton        READ getReverseButtn   NOTIFY revButtnChanged )
    //    Q_PROPERTY(bool    centerButton         READ getCentButtn      NOTIFY centButtnChanged)


    Q_PROPERTY(bool supportsThrottleModeCenterZero READ supportsThrottleModeCenterZero WRITE setSupportsThrottleModeCenterZero RESET resetSupportsThrottleModeCenterZero NOTIFY supportsThrottleModeCenterZeroChanged)

    Q_INVOKABLE void    setButtonRepeat     (int button, bool repeat);
    Q_INVOKABLE bool    getButtonRepeat     (int button);
    Q_INVOKABLE void    setButtonAction     (int button, const QString& action);
    Q_INVOKABLE QString getButtonAction     (int button);
    Q_INVOKABLE void    setAxisReverse      (int axisIndex,bool revesed);
//    Q_INVOKABLE void    setReverseEnabled   (bool reverseEnabled, int index);
//    Q_INVOKABLE void    setCenterEnabled    (bool centerEnabled, int index);
    // Property accessors

    QString     name                () { return _name; }
    int         totalButtonCount    () const{ return _totalButtonCount; }
    int         axisCount           () const{ return _axisCount; }
    QStringList buttonActions       ();

    QList<QObject*> assignableActions   () {
        QList<QObject*> listAnyClass;
        for( int i = 0; i < _assignableButtonActions.length(); ++i )
        {
            QObject* pAnyClass = qobject_cast<QObject*>(_assignableButtonActions.at(i));
            if(pAnyClass)
            {
                listAnyClass.append(pAnyClass);
            }
        }
        return listAnyClass;
    }
    QStringList assignableActionTitles      () { return _availableActionTitles; }
    QString     disabledActionName          () { return _buttonActionNone; }

    QList<bool> getAxisReverse()
    {
        QList<bool> lst;
        for(int i=0; i < _axisCount; i++)
        {
            lst.append(_rgCalibration[i].reversed);
        }
        return lst;
    }

    /// Start the polling thread which will in turn emit joystick signals
    void startPolling();
    void stopPolling(void);

    void setCalibration(int axis, Calibration_t& calibration);
    Calibration_t getCalibration(int axis);

    void setFunctionAxis(AxisFunction_t function, int axis);
    int getFunctionAxis(AxisFunction_t function);

    void stop();

/*
    // Joystick index used by sdl library
    // Settable because sdl library remaps indices after certain events
    virtual int index(void) = 0;
    virtual void setIndex(int index) = 0;
*/
    bool requiresCalibration(void) { return _calibrated; }

    int   throttleMode      ();
    void  setThrottleMode   (int mode);

    bool  negativeThrust    () const;
    void  setNegativeThrust (bool allowNegative);

    float exponential       () const;
    void  setExponential    (float expo);

    bool  accumulator       () const;
    void  setAccumulator    (bool accu);

    bool  deadband          () const;
    void  setDeadband       (bool accu);

    bool  circleCorrection  () const;    
    void  setCircleCorrection(bool circleCorrection);

    bool  joystickEnabled() const;
    void setJoystickEnabled(bool joystickEnabled);

    Q_INVOKABLE bool getReverseButtn(int buttnIndex);
    Q_INVOKABLE void setReverseButtn(int buttnIndex, bool val);

    Q_INVOKABLE bool getCentButtn(int buttnIndex);
    Q_INVOKABLE void setCentButtn(int buttnIndex, bool val);

    bool  centerEnabled() const;
//    void setCenterEnabled(bool centerEnabled);

    void  setTXMode         (int mode);
    int   getTXMode         () { return _transmitterMode; }

    /// Set the current calibration mode
    void  setCalibrationMode (bool calibrating);

    /// Get joystick message rate (in Hz)
    float axisFrequencyHz     () const{ return _axisFrequencyHz; }
    /// Set joystick message rate (in Hz)
    void  setAxisFrequency  (float val);

    /// Get joystick button repeat rate (in Hz)
    float buttonFrequencyHz   () const{ return _buttonFrequencyHz; }
    /// Set joystick button repeat rate (in Hz)
    void  setButtonFrequency(float val);

    bool supportsThrottleModeCenterZero() const;
    void setSupportsThrottleModeCenterZero(bool newSupportsThrottleModeCenterZero);
    void resetSupportsThrottleModeCenterZero();    
    void    _loadSettings           ();

    void updateVehicleType();
signals:
    // The raw signals are only meant for use by calibration
    void rawAxisValueChanged        (int index, int value);
    void rawButtonPressedChanged    (int index, int pressed);
    void calibratedChanged          (bool calibrated);
    void buttonActionsChanged       ();
    void assignableActionsChanged   ();
    void axisReversedChanged        ();
    void throttleModeChanged        (int mode);
    void negativeThrustChanged      (bool allowNegative);
    void exponentialChanged         (float exponential);
    void accumulatorChanged         (bool accumulator);
    void enabledChanged             (bool enabled);
    void circleCorrectionChanged    (bool circleCorrection);
    void axisValues                 (float roll, float pitch, float yaw, float throttle);
    void publishJoystickVal(float roll, float pitch, float yaw, float thrust, quint16 buttons);
    void sendRcChannelRaw(quint16 ch1,quint16 ch2,quint16 ch3,quint16 ch4,quint16 ch5,quint16 ch6,quint16 ch7,quint16 ch8,quint16 ch9,quint16 ch10,quint16 ch11,quint16 ch12,quint16 ch13,quint16 ch14,quint16 ch15,quint16 ch16,quint16 ch17,quint16 ch18);

    void axisFrequencyHzChanged     ();
    void buttonFrequencyHzChanged   ();
    void startContinuousZoom        (int direction);
    void stopContinuousZoom         ();
    void stepZoom                   (int direction);
    void stepCamera                 (int direction);
    void stepStream                 (int direction);
    void triggerCamera              ();
    void startVideoRecord           ();
    void stopVideoRecord            ();
    void toggleVideoRecord          ();
    void gimbalPitchStep            (int direction);
    void gimbalYawStep              (int direction);
    void centerGimbal               ();
    void gimbalControlValue         (double pitch, double yaw);
    void setArmed                   ();
    void setDisrmed                 ();
    void setVtolInFwdFlight         (bool set);
    void setFlightMode              (const QString& flightMode);
    void emergencyStop              ();

    void supportsThrottleModeCenterZeroChanged();

    void revButtnChanged();
    void centButtnChanged();

protected:
    void    _setDefaultCalibration  ();
    void    _saveSettings           ();
    void    _saveButtonSettings     ();    
    float   _adjustRange            (int value, Calibration_t calibration, bool withDeadbands);
    void    _executeButtonAction    (const QString& action, bool buttonDown);
    int     _findAssignableButtonAction(const QString& action);
    bool    _validAxis              (int axis) const;
    bool    _validButton            (int button) const;
    int    map(int x, int in_min, int in_max, int out_min, int out_max);
    void    _handleAxis             ();
    void    _loadRawRCChanneslValue();
    void    _handleButtons          ();
    void    _buildActionList        ();

    void    _pitchStep              (int direction);
    void    _yawStep                (int direction);
    double  _localYaw       = 0.0;
    double  _localPitch     = 0.0;
    int _defaultJoyMode = 2;
    bool _supportsThrottleModeCenterZero = false;

private:
    virtual bool _open      ()          = 0;
    virtual void _close     ()          = 0;
    virtual bool _update    ()          = 0;

    virtual bool _getButton (int i)      = 0;
    virtual int  _getAxis   (int i)      = 0;
    virtual bool _getHat    (int hat,int i) = 0;

    void _updateTXModeSettingsKey();
    int _mapFunctionMode(int mode, int function);
    void _remapAxes(int currentMode, int newMode, int (&newMapping)[maxFunction]);

    // Override from QThread
    virtual void run();

protected:

    enum {
        BUTTON_UP,
        BUTTON_DOWN,
        BUTTON_REPEAT
    };

    static const float  _defaultAxisFrequencyHz;
    static const float  _defaultButtonFrequencyHz;

    uint8_t* _rgButtonValues         = nullptr;

    float* _rgHatValues          = nullptr;

    bool _exitThread = false;    ///< true: signal thread to exit
    bool    _calibrationMode        = false;
    int*    _rgAxisValues           = nullptr;
    Calibration_t* _rgCalibration   = nullptr;      
    ThrottleMode_t _throttleMode    = ThrottleModeDownZero;
    bool    _negativeThrust         = false;
    float   _exponential            = 0;
    bool    _accumulator            = false;
    bool    _deadband               = false;
    bool    _circleCorrection       = true;
    bool    _joystickEnabled        = true;
    bool    _reverseEnabled        = false;
    bool    _centerEnabled        = false;
    float   _axisFrequencyHz        = _defaultAxisFrequencyHz;
    float   _buttonFrequencyHz      = _defaultButtonFrequencyHz;
    int     channelIndex            = 0;


    bool    _pollingStartedForCalibration = false;

    QString _name;
    bool    _calibrated = true;
    int     _axisCount;
    int     _buttonCount;
    int     _hatCount;
    int     _hatButtonCount;
    int     _totalButtonCount;

    static int          _transmitterMode;
    int                 _rgFunctionAxis[maxFunction] = {};
    QElapsedTimer       _axisTime;

    quint16 rcCh[18] = {0};

    QList<AssignableButtonAction*>  _assignableButtonActions;
    QList<AssignedButtonAction*>    _buttonActionArray;
    QStringList                     _availableActionTitles;
    QStringList deviceModelist;

//    QList<JoystickMavCommand> _customMavCommands;

    static const float  _minAxisFrequencyHz;
    static const float  _maxAxisFrequencyHz;
    static const float  _minButtonFrequencyHz;
    static const float  _maxButtonFrequencyHz;

private:
    static const char*  _rgFunctionSettingsKey[maxFunction];

    static const char* _settingsGroup;
    static const char* _calibratedSettingsKey;
    static const char* _buttonActionNameKey;
    static const char* _reverseActionButton;
    static const char* _centerActionButton;
    static const char* _buttonActionRepeatKey;
    static const char* _buttonActionReverseKey;
    static const char* _buttonActionCenterKey;    
    static const char* _throttleModeSettingsKey;
    static const char* _negativeThrustSettingsKey;
    static const char* _exponentialSettingsKey;
    static const char* _accumulatorSettingsKey;
    static const char* _deadbandSettingsKey;
    static const char* _circleCorrectionSettingsKey;
    static const char* _joystickEnabledSettingsKey;
    static const char* _reverseEnabledSettingsKey;
    static const char* _centerEnabledSettingsKey;
    static const char* _axisFrequencySettingsKey;
    static const char* _buttonFrequencySettingsKey;
    static const char* _txModeSettingsKey;
    static const char* _fixedWingTXModeSettingsKey;
    static const char* _multiRotorTXModeSettingsKey;
    static const char* _roverTXModeSettingsKey;
    static const char* _vtolTXModeSettingsKey;
    static const char* _submarineTXModeSettingsKey;

    static const char* _buttonActionNone;
    static const char* _buttonActionArm;
    static const char* _buttonActionDisarm;
    static const char* _buttonActionToggleArm;
    static const char* _buttonActionVTOLFixedWing;
    static const char* _buttonActionVTOLMultiRotor;
    static const char* _buttonActionTriggerCamera;
    static const char* _buttonActionGimbalDown;
    static const char* _buttonActionGimbalUp;
    static const char* _buttonActionGimbalLeft;
    static const char* _buttonActionGimbalRight;
    static const char* _buttonActionGimbalCenter;
    static const char* _buttonActionEmergencyStop;    

private slots:
    void _activeVehicleChanged();
};

#endif
