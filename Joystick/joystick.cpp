#include "joystick.h"

#include <QDebug>
#include <QSettings>
#include "RPAConf/flightModes/flightmodescontroller.h"
#include "missionManager/Mission/MissionUpload/flightflyplanning.h"
#include "camera.h"
#include "cameragimblecontroller.h"
#include "RPAConf/uiupdater.h"
#include "VehicleManager/vehicletypemanager.h"
#include <QVariantList>
#include "mainwindowglobalcontext.h"

#include <QSettings>

const char* Joystick::_settingsGroup =                  "Joysticks";
const char* Joystick::_calibratedSettingsKey =          "Calibrated4"; // Increment number to force recalibration
const char* Joystick::_buttonActionNameKey =            "ButtonActionName%1";
const char* Joystick::_buttonActionRepeatKey =          "ButtonActionRepeat%1";
const char* Joystick::_buttonActionReverseKey =         "ButtonActionReverse%1";
const char* Joystick::_buttonActionCenterKey =          "ButtonActionCenter%1";
const char* Joystick::_throttleModeSettingsKey =        "ThrottleMode";
const char* Joystick::_negativeThrustSettingsKey =      "NegativeThrust";
const char* Joystick::_exponentialSettingsKey =         "Exponential";
const char* Joystick::_accumulatorSettingsKey =         "Accumulator";
const char* Joystick::_deadbandSettingsKey =            "Deadband";
const char* Joystick::_circleCorrectionSettingsKey =    "Circle_Correction";
const char* Joystick::_joystickEnabledSettingsKey =    "Joystick_Enabled";
const char* Joystick::_axisFrequencySettingsKey =       "AxisFrequency";
const char* Joystick::_buttonFrequencySettingsKey =     "ButtonFrequency";
const char* Joystick::_txModeSettingsKey =              nullptr;
const char* Joystick::_fixedWingTXModeSettingsKey =     "TXMode_FixedWing";
const char* Joystick::_multiRotorTXModeSettingsKey =    "TXMode_MultiRotor";
const char* Joystick::_roverTXModeSettingsKey =         "TXMode_Rover";
const char* Joystick::_vtolTXModeSettingsKey =          "TXMode_VTOL";
const char* Joystick::_submarineTXModeSettingsKey =     "TXMode_Submarine";

const char* Joystick::_buttonActionNone =               QT_TR_NOOP("No Action");
const char* Joystick::_buttonActionArm =                QT_TR_NOOP("Arm");
const char* Joystick::_buttonActionDisarm =             QT_TR_NOOP("Disarm");
const char* Joystick::_buttonActionToggleArm =          QT_TR_NOOP("Toggle Arm");
const char* Joystick::_buttonActionVTOLFixedWing =      QT_TR_NOOP("VTOL: Fixed Wing");
const char* Joystick::_buttonActionVTOLMultiRotor =     QT_TR_NOOP("VTOL: Multi-Rotor");
const char* Joystick::_buttonActionTriggerCamera =      QT_TR_NOOP("Trigger Camera");
const char* Joystick::_buttonActionGimbalDown =         QT_TR_NOOP("Gimbal Down");
const char* Joystick::_buttonActionGimbalUp =           QT_TR_NOOP("Gimbal Up");
const char* Joystick::_buttonActionGimbalLeft =         QT_TR_NOOP("Gimbal Left");
const char* Joystick::_buttonActionGimbalRight =        QT_TR_NOOP("Gimbal Right");
const char* Joystick::_buttonActionGimbalCenter =       QT_TR_NOOP("Gimbal Center");
const char* Joystick::_buttonActionEmergencyStop =      QT_TR_NOOP("Emergency Stop");

const char* Joystick::_rgFunctionSettingsKey[Joystick::maxFunction] = {
    "RollAxis",
    "PitchAxis",
    "YawAxis",
    "ThrottleAxis",
    "GimbalPitchAxis",
    "GimbalYawAxis"
};

int Joystick::_transmitterMode = 2;

const float Joystick::_defaultAxisFrequencyHz   = 25.0f;
const float Joystick::_defaultButtonFrequencyHz = 5.0f;
const float Joystick::_minAxisFrequencyHz       = 0.25f;
const float Joystick::_maxAxisFrequencyHz       = 100.0f;
const float Joystick::_minButtonFrequencyHz     = 0.25f;
const float Joystick::_maxButtonFrequencyHz     = 50.0f;

AssignedButtonAction::AssignedButtonAction(QObject* parent, const QString name)
    : QObject(parent)
    , action(name)
{
}

AssignableButtonAction::AssignableButtonAction(QObject* parent, QString action_, bool canRepeat_)
    : QObject(parent)
    , _action(action_)
    , _repeat(canRepeat_)
{
}

Joystick::Joystick(const QString& name, int axisCount, int buttonCount, int hatCount)
    : _name(name)
    , _axisCount(axisCount)
    , _buttonCount(buttonCount)
    , _hatCount(hatCount)
    , _hatButtonCount(4 * hatCount)
    , _totalButtonCount(_buttonCount+_hatButtonCount)
{
    _rgAxisValues   = new int[static_cast<size_t>(_axisCount)];
    _rgCalibration  = new Calibration_t[static_cast<size_t>(_axisCount)];
    _rgButtonValues = new uint8_t[static_cast<size_t>(_totalButtonCount)];
    _rgHatValues    = new float[static_cast<size_t>(_hatCount * 2)]; //hatcount * numkey 4
    for (int i = 0; i < _axisCount; i++) {
        _rgAxisValues[i] = 0;
    }
    for (int i = 0; i < _totalButtonCount; i++) {
        _rgButtonValues[i] = BUTTON_UP;
        _buttonActionArray.append(nullptr);
    }
    for (int i = 0; i < _hatCount*2; i++)
        _rgHatValues[i] = 1500;
    _buildActionList();
    _updateTXModeSettingsKey();
    _loadSettings();
    _activeVehicleChanged();

    //    _customMavCommands = JoystickMavCommand::load("JoystickMavCommands.json");
    connect(VehicleTypeManager::getInstance(), &VehicleTypeManager::vehicleTypeChanged,this, &Joystick::updateVehicleType);

}

void Joystick::stop()
{
    _exitThread = true;
    wait();
}

Joystick::~Joystick()
{
    if (!_exitThread) {
        qWarning() << "Joystick thread still running!";
    }
    delete[] _rgAxisValues;
    delete[] _rgCalibration;
    delete[] _rgButtonValues;
    delete[] _rgHatValues;
    qDeleteAll(_assignableButtonActions);
    _assignableButtonActions.clear();
    for (int button = 0; button < _totalButtonCount; button++) {
        if(_buttonActionArray[button]) {
            _buttonActionArray[button]->deleteLater();
        }
    }
}

void Joystick:: updateVehicleType()
{
    if(isVehicleTypeSet){
        for(int i=0 ; i < vehicleTypeModeCnt ; i++){
            //            delete(_assignableButtonActions.at(i+1));
            _assignableButtonActions.removeAt(i+1);
        }
    }
    deviceModelist.clear();
    deviceModelist = UIUpdater::getInstance()->getCustomeModeList();
    for(int i = 0 ; i< deviceModelist.count(); i++) {
        _assignableButtonActions.insert(i+1,new AssignableButtonAction((QObject*)this, deviceModelist.at(i)));
    }
    isVehicleTypeSet = true;
    vehicleTypeModeCnt = deviceModelist.count();

    _availableActionTitles.clear();
    for(int i = 0; i < _assignableButtonActions.count(); i++) {
        AssignableButtonAction* p = qobject_cast<AssignableButtonAction*>(_assignableButtonActions[i]);
        _availableActionTitles << p->action();
    }
    emit assignableActionsChanged();
}

void Joystick::_setDefaultCalibration(void) {
    QSettings settings;
    settings.beginGroup(_settingsGroup);
    settings.beginGroup(_name);
    _calibrated = settings.value(_calibratedSettingsKey, false).toBool();

    // Only set default calibrations if we do not have a calibration for this gamecontroller
    if(_calibrated) return;

    for(int axis = 0; axis < _axisCount; axis++) {
        Joystick::Calibration_t calibration;
        _rgCalibration[axis] = calibration;
    }

    _rgCalibration[1].reversed = true;
    _rgCalibration[3].reversed = true;

    // Default TX Mode 2 axis assignments for gamecontrollers
    _rgFunctionAxis[rollFunction]       = 2;
    _rgFunctionAxis[pitchFunction]      = 3;
    _rgFunctionAxis[yawFunction]        = 0;
    _rgFunctionAxis[throttleFunction]   = 1;

    _rgFunctionAxis[gimbalPitchFunction]= 4;
    _rgFunctionAxis[gimbalYawFunction]  = 5;

    _exponential        = 0;
    _accumulator        = false;
    _deadband           = false;
    _axisFrequencyHz    = _defaultAxisFrequencyHz;
    _buttonFrequencyHz  = _defaultButtonFrequencyHz;
    _throttleMode       = ThrottleModeDownZero;
    _calibrated         = true;
    _circleCorrection   = false;

    _saveSettings();
}

void Joystick::_updateTXModeSettingsKey()
{
    if(VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("plane"))
    {
        _txModeSettingsKey = _fixedWingTXModeSettingsKey;
    }
    else if(VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("quadCopter"))
    {
        _txModeSettingsKey = _multiRotorTXModeSettingsKey;
    }
    else if(VehicleTypeManager::getInstance()->getVehicleType() == LocalStrings::getInstance()->getLocalTextValue("quadPlane") )
    {
        _txModeSettingsKey = _vtolTXModeSettingsKey;
    }
    else {
        _txModeSettingsKey = _multiRotorTXModeSettingsKey;
        //            _txModeSettingsKey = nullptr;
        //            qWarning() << "No valid joystick TXmode settings key for selected vehicle";
        //            return;
    }
}

void Joystick::_activeVehicleChanged()
{
    _updateTXModeSettingsKey();
    QSettings settings;
    settings.beginGroup(_settingsGroup);
    int mode = settings.value(_txModeSettingsKey, _defaultJoyMode).toInt();
    setTXMode(mode);
}

void Joystick::_loadSettings()
{
    QSettings settings;
    settings.beginGroup(_settingsGroup);

    if(_txModeSettingsKey)
        _transmitterMode = _defaultJoyMode;//settings.value(_txModeSettingsKey, _defaultJoyMode).toInt();

    settings.beginGroup(_name);

    bool badSettings = false;
    bool convertOk;
    _calibrated         = settings.value(_calibratedSettingsKey,        true).toBool();
    _exponential        = settings.value(_exponentialSettingsKey,       0).toFloat();
    _accumulator        = settings.value(_accumulatorSettingsKey,       false).toBool();
    _deadband           = settings.value(_deadbandSettingsKey,          false).toBool();
    _axisFrequencyHz    = settings.value(_axisFrequencySettingsKey,     _defaultAxisFrequencyHz).toFloat();
    _buttonFrequencyHz  = settings.value(_buttonFrequencySettingsKey,   _defaultButtonFrequencyHz).toFloat();
    _circleCorrection   = settings.value(_circleCorrectionSettingsKey,  false).toBool();
    _negativeThrust     = settings.value(_negativeThrustSettingsKey,    false).toBool();
    _joystickEnabled    = settings.value(_joystickEnabledSettingsKey,    false).toBool();

    _throttleMode   = static_cast<ThrottleMode_t>(settings.value(_throttleModeSettingsKey, ThrottleModeDownZero).toInt(&convertOk));
    badSettings |= !convertOk;

    qDebug() << "_loadSettings calibrated:txmode:throttlemode:exponential:deadband:badsettings" << _calibrated << _transmitterMode << _throttleMode << _exponential << _deadband << badSettings;

    QString minTpl      ("Axis%1Min");
    QString maxTpl      ("Axis%1Max");
    QString trimTpl     ("Axis%1Trim");
    QString revTpl      ("Axis%1Rev");
    QString deadbndTpl  ("Axis%1Deadbnd");

    for (int axis = 0; axis < _axisCount; axis++) {
        Calibration_t* calibration = &_rgCalibration[axis];

        calibration->center = settings.value(trimTpl.arg(axis), 0).toInt(&convertOk);
        badSettings |= !convertOk;

        calibration->min = settings.value(minTpl.arg(axis), -32768).toInt(&convertOk);
        badSettings |= !convertOk;

        calibration->max = settings.value(maxTpl.arg(axis), 32767).toInt(&convertOk);
        badSettings |= !convertOk;

        calibration->deadband = settings.value(deadbndTpl.arg(axis), 0).toInt(&convertOk);
        badSettings |= !convertOk;

        calibration->reversed = settings.value(revTpl.arg(axis), false).toBool();

        qDebug() << "_loadSettings axis:min:max:trim:reversed:deadband:badsettings" << axis << calibration->min << calibration->max << calibration->center << calibration->reversed << calibration->deadband << badSettings;
    }
    int workingAxis = 0;
    for (int function = 0; function < maxFunction; function++) {
        int functionAxis;
        functionAxis = settings.value(_rgFunctionSettingsKey[function], -1).toInt(&convertOk);
        badSettings |= !convertOk || (functionAxis >= _axisCount);
        if(functionAxis >= 0) {
            workingAxis++;
        }
        if(functionAxis < _axisCount) {
            _rgFunctionAxis[function] = functionAxis;
        }
        qDebug() << "_loadSettings function:axis:badsettings" << function << functionAxis << badSettings;
    }
    badSettings |= workingAxis < 4;

    // FunctionAxis mappings are always stored in TX mode 2
    // Remap to stored TX mode in settings
    _remapAxes(2, _transmitterMode, _rgFunctionAxis);

    for (int button = 0; button < _totalButtonCount; button++) {
        QString a = settings.value(QString(_buttonActionNameKey).arg(button), QString()).toString();
        if(!a.isEmpty() && a != _buttonActionNone) {
            if(_buttonActionArray[button]) {
                _buttonActionArray[button]->deleteLater();
            }
            AssignedButtonAction* ap = new AssignedButtonAction(this, a);
            ap->repeat = settings.value(QString(_buttonActionRepeatKey).arg(button), false).toBool();
            ap->reverse = settings.value(QString(_buttonActionReverseKey).arg(button), false).toBool();
            ap->center = settings.value(QString(_buttonActionCenterKey).arg(button), false).toBool();

            if(button < _buttonCount)
                ap->buttonType = AssignedButtonAction::pressButtonType;
            else
                ap->buttonType = AssignedButtonAction::hatButtonType;

            _buttonActionArray[button] = ap;
            _buttonActionArray[button]->buttonTime.start();
            qDebug() << "_loadSettings button:action" << button << _buttonActionArray[button]->action << _buttonActionArray[button]->repeat << _buttonActionArray[button]->reverse << _buttonActionArray[button]->center;
        }
    }

    if (badSettings) {
        _calibrated = false;
        settings.setValue(_calibratedSettingsKey, false);
    }
}

void Joystick::_saveButtonSettings()
{
    QSettings settings;
    settings.beginGroup(_settingsGroup);
    settings.beginGroup(_name);
    for (int button = 0; button < _totalButtonCount; button++) {
        if(_buttonActionArray[button]) {
            settings.setValue(QString(_buttonActionNameKey).arg(button),        _buttonActionArray[button]->action);
            settings.setValue(QString(_buttonActionRepeatKey).arg(button),      _buttonActionArray[button]->repeat);
            settings.setValue(QString(_buttonActionReverseKey).arg(button),      _buttonActionArray[button]->reverse);
            settings.setValue(QString(_buttonActionCenterKey).arg(button),      _buttonActionArray[button]->center);
            qDebug() << "_saveButtonSettings button:action" << button <<  _buttonActionArray[button]->action << _buttonActionArray[button]->repeat;
        }
    }
}

void Joystick::_saveSettings()
{
    QSettings settings;
    settings.beginGroup(_settingsGroup);

    // Transmitter mode is static
    // Save the mode we are using
    if(_txModeSettingsKey)
        settings.setValue(_txModeSettingsKey,       _transmitterMode);

    if(MainWindowGlobalContext::getInstance()->getHerelinkFlagStatus())
        _joystickEnabled = true;

    settings.beginGroup(_name);
    settings.setValue(_calibratedSettingsKey,       _calibrated);
    settings.setValue(_exponentialSettingsKey,      _exponential);
    settings.setValue(_accumulatorSettingsKey,      _accumulator);
    settings.setValue(_deadbandSettingsKey,         _deadband);
    settings.setValue(_axisFrequencySettingsKey,    _axisFrequencyHz);
    settings.setValue(_buttonFrequencySettingsKey,  _buttonFrequencyHz);
    settings.setValue(_throttleModeSettingsKey,     _throttleMode);
    settings.setValue(_negativeThrustSettingsKey,   _negativeThrust);
    settings.setValue(_circleCorrectionSettingsKey, _circleCorrection);
    settings.setValue(_joystickEnabledSettingsKey, _joystickEnabled);

    qDebug() << "_saveSettings calibrated:throttlemode:deadband:txmode" << _calibrated << _throttleMode << _deadband << _circleCorrection << _transmitterMode;

    QString minTpl      ("Axis%1Min");
    QString maxTpl      ("Axis%1Max");
    QString trimTpl     ("Axis%1Trim");
    QString revTpl      ("Axis%1Rev");
    QString deadbndTpl  ("Axis%1Deadbnd");

    for (int axis = 0; axis < _axisCount; axis++) {
        Calibration_t* calibration = &_rgCalibration[axis];
        settings.setValue(trimTpl.arg(axis), calibration->center);
        settings.setValue(minTpl.arg(axis), calibration->min);
        settings.setValue(maxTpl.arg(axis), calibration->max);
        settings.setValue(revTpl.arg(axis), calibration->reversed);
        settings.setValue(deadbndTpl.arg(axis), calibration->deadband);
        qDebug() << "_saveSettings name:axis:min:max:trim:reversed:deadband"
                 << _name
                 << axis
                 << calibration->min
                 << calibration->max
                 << calibration->center
                 << calibration->reversed
                 << calibration->deadband;
    }

    // Always save function Axis mappings in TX Mode 2
    // Write mode 2 mappings without changing mapping currently in use
    int temp[maxFunction];
    _remapAxes(_transmitterMode, 2, temp);
    for (int function = 0; function < maxFunction; function++) {
        settings.setValue(_rgFunctionSettingsKey[function], temp[function]);
        qDebug() << "_saveSettings name:function:axis" << _name << function << _rgFunctionSettingsKey[function];
    }
    _saveButtonSettings();
}

// Relative mappings of axis functions between different TX modes
int Joystick::_mapFunctionMode(int mode, int function) {
    static const int mapping[][6] = {
        { yawFunction, pitchFunction, rollFunction, throttleFunction, gimbalPitchFunction, gimbalYawFunction },
        { yawFunction, throttleFunction, rollFunction, pitchFunction, gimbalPitchFunction, gimbalYawFunction },
        { rollFunction, pitchFunction, yawFunction, throttleFunction, gimbalPitchFunction, gimbalYawFunction },
        { rollFunction, throttleFunction, yawFunction, pitchFunction, gimbalPitchFunction, gimbalYawFunction }};
    return mapping[mode-1][function];
}

// Remap current axis functions from current TX mode to new TX mode
void Joystick::_remapAxes(int currentMode, int newMode, int (&newMapping)[maxFunction]) {
    int temp[maxFunction];
    for(int function = 0; function < maxFunction; function++) {
        temp[_mapFunctionMode(newMode, function)] = _rgFunctionAxis[_mapFunctionMode(currentMode, function)];
    }
    for(int function = 0; function < maxFunction; function++) {
        newMapping[function] = temp[function];
    }
}

void Joystick::setTXMode(int mode) {
    if(mode > 0 && mode <= 4) {
        _remapAxes(_transmitterMode, mode, _rgFunctionAxis);
        _transmitterMode = mode;
        _saveSettings();
    } else {
        qDebug() << "Invalid mode:" << mode;
    }
}

/// Adjust the raw axis value to the -1:1 range given calibration information
float Joystick::_adjustRange(int value, Calibration_t calibration, bool withDeadbands)
{
    float valueNormalized;
    float axisLength;
    float axisBasis;

    if (value > calibration.center) {
        axisBasis = 1.0f;
        valueNormalized = value - calibration.center;
        axisLength =  calibration.max - calibration.center;
    } else {
        axisBasis = -1.0f;
        valueNormalized = calibration.center - value;
        axisLength =  calibration.center - calibration.min;
    }

    float axisPercent;

    if (withDeadbands) {
        if (valueNormalized>calibration.deadband) {
            axisPercent = (valueNormalized - calibration.deadband) / (axisLength - calibration.deadband);
        } else if (valueNormalized<-calibration.deadband) {
            axisPercent = (valueNormalized + calibration.deadband) / (axisLength - calibration.deadband);
        } else {
            axisPercent = 0.f;
        }
    }
    else {
        axisPercent = valueNormalized / axisLength;
    }

    float correctedValue = axisBasis * axisPercent;

    if (calibration.reversed) {
        correctedValue *= -1.0f;
    }

#if 0
    qDebug() << "_adjustRange corrected:value:min:max:center:reversed:deadband:basis:normalized:length"
             << correctedValue
             << value
             << calibration.min
             << calibration.max
             << calibration.center
             << calibration.reversed
             << calibration.deadband
             << axisBasis
             << valueNormalized
             << axisLength;
#endif

    return std::max(-1.0f, std::min(correctedValue, 1.0f));
}


void Joystick::run()
{
    //-- Joystick thread
    _open();
    //-- Reset timers
    _axisTime.start();
    for (int buttonIndex = 0; buttonIndex < _totalButtonCount; buttonIndex++) {
        if(_buttonActionArray[buttonIndex]) {
            _buttonActionArray[buttonIndex]->buttonTime.start();
        }
    }
    _exitThread = false;
    while (!_exitThread) {
        _update();
        _handleButtons();
        _handleAxis();
        msleep(qMin(static_cast<int>(1000.0f / _maxAxisFrequencyHz), static_cast<int>(1000.0f / _maxButtonFrequencyHz)) / 2);
    }
    _close();
}

void Joystick::_loadRawRCChanneslValue()
{
    memset(&rcCh,0,sizeof(rcCh));
    for(int buttonIndex = 0 ; buttonIndex < _totalButtonCount ; buttonIndex++ )
    {
        if(_buttonActionArray[buttonIndex])
        {
            QString buttonAction = _buttonActionArray[buttonIndex]->action;
            bool reversed = _buttonActionArray[buttonIndex]->reverse;
            bool center = _buttonActionArray[buttonIndex]->center;
            AssignedButtonAction::ButtonType_t buttonType = _buttonActionArray[buttonIndex]->buttonType;

            if(buttonAction.isEmpty() || buttonAction == _buttonActionNone)
                continue;
            else
            {
                for(int i = 1 ; i <=18 ; i++) {
                    QString rcChstr = "RC Channel " + QString::number(i);
                    if(buttonAction == rcChstr)
                    {
                        quint16 start = 1100; quint16 mid = 1500; quint16 end = 1900;

                        if(reversed)
                        {
                            start = 1900; end = 1100;
                        }
                        if(!center)
                        {
                            mid = start;
                        }

                        if( rcCh[i-1] != 0 && rcCh[i-1] != mid)
                            continue;
                        if(_rgButtonValues[buttonIndex] == BUTTON_DOWN || _rgButtonValues[buttonIndex] == BUTTON_REPEAT)
                        {
                            if(buttonType == AssignedButtonAction::pressButtonType)
                            {
                                rcCh[i-1] = end;
                            }
                            else if(buttonType == AssignedButtonAction::hatButtonType)
                            {
                                rcCh[i-1] = end;
                            }
                        }
                        else
                        {
                            if(buttonType == AssignedButtonAction::pressButtonType)
                            {
                                rcCh[i-1] = mid;
                            }
                            else if(buttonType == AssignedButtonAction::hatButtonType)
                            {
                                rcCh[i-1] = mid;
                            }
                        }
                    }
                }
            }
        }
    }
}

void Joystick::_handleButtons()
{
    int lastBbuttonValues[256];
    //-- Update button states
    for (int buttonIndex = 0; buttonIndex < _buttonCount; buttonIndex++) {
        bool newButtonValue = _getButton(buttonIndex);
        if(buttonIndex < 256)
            lastBbuttonValues[buttonIndex] = _rgButtonValues[buttonIndex];
        if (newButtonValue && _rgButtonValues[buttonIndex] == BUTTON_UP) {
            _rgButtonValues[buttonIndex] = BUTTON_DOWN;
            emit rawButtonPressedChanged(buttonIndex, newButtonValue);
        } else if (!newButtonValue && _rgButtonValues[buttonIndex] != BUTTON_UP) {
            _rgButtonValues[buttonIndex] = BUTTON_UP;
            emit rawButtonPressedChanged(buttonIndex, newButtonValue);
        }
    }
    //-- Update hat - append hat buttons to the end of the normal button list
    int numHatButtons = 4;
    for (int hatIndex = 0; hatIndex < _hatCount; hatIndex++) {
        for (int hatButtonIndex = 0; hatButtonIndex<numHatButtons; hatButtonIndex++) {
            // Create new index value that includes the normal button list
            int rgButtonValueIndex = hatIndex*numHatButtons + hatButtonIndex + _buttonCount;
            // Get hat value from joystick
            bool newButtonValue = _getHat(hatIndex, hatButtonIndex);
            if (newButtonValue && _rgButtonValues[rgButtonValueIndex] == BUTTON_UP) {
                _rgButtonValues[rgButtonValueIndex] = BUTTON_DOWN;
                emit rawButtonPressedChanged(rgButtonValueIndex, newButtonValue);
            } else if (!newButtonValue && _rgButtonValues[rgButtonValueIndex] != BUTTON_UP) {
                _rgButtonValues[rgButtonValueIndex] = BUTTON_UP;
                emit rawButtonPressedChanged(rgButtonValueIndex, newButtonValue);
            }
        }
    }
    _loadRawRCChanneslValue(); //use _rgButtonValues array
    //-- Process button press/release
    for (int buttonIndex = 0; buttonIndex < _totalButtonCount; buttonIndex++) {
        if(_rgButtonValues[buttonIndex] == BUTTON_DOWN || _rgButtonValues[buttonIndex] == BUTTON_REPEAT) {
            if(_buttonActionArray[buttonIndex]) {
                QString buttonAction = _buttonActionArray[buttonIndex]->action;
                if(buttonAction.isEmpty() || buttonAction == _buttonActionNone)
                    continue;
                if(!_buttonActionArray[buttonIndex]->repeat) {
                    //-- This button just went down
                    if(_rgButtonValues[buttonIndex] == BUTTON_DOWN) {
                        // Check for a multi-button action
                        QList<int> rgButtons = { buttonIndex };
                        bool executeButtonAction = true;
                        for (int multiIndex = 0; multiIndex < _totalButtonCount; multiIndex++) {
                            if (multiIndex != buttonIndex) {
                                if (_buttonActionArray[multiIndex] && _buttonActionArray[multiIndex]->action == buttonAction) {
                                    // We found a multi-button action
                                    if (_rgButtonValues[multiIndex] == BUTTON_DOWN || _rgButtonValues[multiIndex] == BUTTON_REPEAT) {
                                        // So far so good
                                        rgButtons.append(multiIndex);
                                        continue;
                                    } else {
                                        // We are missing a press we need
                                        executeButtonAction = false;
                                        break;
                                    }
                                }
                            }
                        }
                        if (executeButtonAction) {
                            qDebug() << "Action triggered" << rgButtons << buttonAction;
                            _executeButtonAction(buttonAction, true);
                        }
                    }
                } else {
                    //-- Process repeat buttons
                    int buttonDelay = static_cast<int>(1000.0f / _buttonFrequencyHz);
                    if(_buttonActionArray[buttonIndex]->buttonTime.elapsed() > buttonDelay) {
                        _buttonActionArray[buttonIndex]->buttonTime.start();
                        qDebug() << "Repeat button triggered" << buttonIndex << buttonAction;
                        _executeButtonAction(buttonAction, true);
                    }
                }
            }
            //-- Flag it as processed
            _rgButtonValues[buttonIndex] = BUTTON_REPEAT;
        } else if(_rgButtonValues[buttonIndex] == BUTTON_UP) {
            //-- Button up transition
            if(buttonIndex < 256) {
                if(lastBbuttonValues[buttonIndex] == BUTTON_DOWN || lastBbuttonValues[buttonIndex] == BUTTON_REPEAT) {
                    if(_buttonActionArray[buttonIndex]) {
                        QString buttonAction = _buttonActionArray[buttonIndex]->action;
                        if(buttonAction.isEmpty() || buttonAction == _buttonActionNone)
                            continue;
                        qDebug() << "Button up" << buttonIndex << buttonAction;
                        _executeButtonAction(buttonAction, false);
                    }
                }
            }
        }
    }
}

int Joystick::map(int x, int in_min, int in_max, int out_min, int out_max) {
    return (x - in_min) * (out_max - out_min) / (in_max - in_min) + out_min;
}

void Joystick::_handleAxis()
{
    //-- Get frequency
    int axisDelay = static_cast<int>(1000.0f / _axisFrequencyHz);
    //-- Check elapsed time since last run
    if(_axisTime.elapsed() > axisDelay) {
        _axisTime.start();
        //-- Update axis
        for (int axisIndex = 0; axisIndex < _axisCount; axisIndex++) {
            int newAxisValue = _getAxis(axisIndex);
            if(axisIndex == 4 || axisIndex == 5 )
            {
                if(rcCh[8] != 1500 && axisIndex != 4)
                    continue;
                if(_rgCalibration[axisIndex].reversed)
                {
                    newAxisValue ? rcCh[8]  = 1900 : rcCh[8]  = 1500;
                    newAxisValue *= -1;
                    _rgAxisValues[axisIndex] = newAxisValue;
                    emit rawAxisValueChanged(axisIndex, newAxisValue);
                }
                else
                {
                    newAxisValue ? rcCh[8]  = 1100 : rcCh[8]  = 1500;
                    _rgAxisValues[axisIndex] = newAxisValue;
                    emit rawAxisValueChanged(axisIndex, newAxisValue);
                }
                continue;
            }
            if(_rgCalibration[axisIndex].reversed)
            {
                rcCh[axisIndex]  = (quint16)map(newAxisValue,-32768,32768,2000,1000);
                newAxisValue *= -1;
                _rgAxisValues[axisIndex] = newAxisValue;
                emit rawAxisValueChanged(axisIndex, newAxisValue);
            }
            else
            {
                rcCh[axisIndex]  = (quint16)map(newAxisValue,-32768,32768,1000,2000);
                _rgAxisValues[axisIndex] = newAxisValue;
                emit rawAxisValueChanged(axisIndex, newAxisValue);
            }
            //            output = output_start + ((output_end - output_start) / (input_end - input_start)) * (input - input_start)
            // Calibration code requires signal to be emitted even if value hasn't changed
            //            _rgAxisValues[axisIndex] = newAxisValue;
            //            emit rawAxisValueChanged(axisIndex, newAxisValue);
        }
        if (joystickEnabled() && !_calibrationMode && _calibrated) {
            int     axis = _rgFunctionAxis[rollFunction];
            float   roll = _adjustRange(_rgAxisValues[axis],    _rgCalibration[axis], _deadband);

            axis = _rgFunctionAxis[pitchFunction];
            float   pitch = _adjustRange(_rgAxisValues[axis],   _rgCalibration[axis], _deadband);

            axis = _rgFunctionAxis[yawFunction];
            float   yaw = _adjustRange(_rgAxisValues[axis],     _rgCalibration[axis],_deadband);

            axis = _rgFunctionAxis[throttleFunction];
            float   throttle = _adjustRange(_rgAxisValues[axis],_rgCalibration[axis], _throttleMode==ThrottleModeDownZero?false:_deadband);

            float   gimbalPitch = 0.0f;
            float   gimbalYaw   = 0.0f;
            Q_UNUSED(gimbalPitch);
            Q_UNUSED(gimbalYaw);

            if(_axisCount > 4) {
                axis = _rgFunctionAxis[gimbalPitchFunction];
                gimbalPitch = _adjustRange(_rgAxisValues[axis], _rgCalibration[axis],_deadband);
            }

            if(_axisCount > 5) {
                axis = _rgFunctionAxis[gimbalYawFunction];
                gimbalYaw = _adjustRange(_rgAxisValues[axis],   _rgCalibration[axis],_deadband);
            }

            if (_accumulator) {
                static float throttle_accu = 0.f;
                throttle_accu += throttle * (40 / 1000.f); //for throttle to change from min to max it will take 1000ms (40ms is a loop time)
                throttle_accu = std::max(static_cast<float>(-1.f), std::min(throttle_accu, static_cast<float>(1.f)));
                throttle = throttle_accu;
            }

            if (_circleCorrection) {
                float roll_limited      = std::max(static_cast<float>(-M_PI_4), std::min(roll,      static_cast<float>(M_PI_4)));
                float pitch_limited     = std::max(static_cast<float>(-M_PI_4), std::min(pitch,     static_cast<float>(M_PI_4)));
                float yaw_limited       = std::max(static_cast<float>(-M_PI_4), std::min(yaw,       static_cast<float>(M_PI_4)));
                float throttle_limited  = std::max(static_cast<float>(-M_PI_4), std::min(throttle,  static_cast<float>(M_PI_4)));

                // Map from unit circle to linear range and limit
                roll =      std::max(-1.0f, std::min(tanf(asinf(roll_limited)),     1.0f));
                pitch =     std::max(-1.0f, std::min(tanf(asinf(pitch_limited)),    1.0f));
                yaw =       std::max(-1.0f, std::min(tanf(asinf(yaw_limited)),      1.0f));
                throttle =  std::max(-1.0f, std::min(tanf(asinf(throttle_limited)), 1.0f));
            }

            if ( _exponential < -0.01f) {
                // Exponential (0% to -50% range like most RC radios)
                // _exponential is set by a slider in joystickConfigAdvanced.qml
                // Calculate new RPY with exponential applied
                roll =  -_exponential*powf(roll, 3) + (1+_exponential)*roll;
                pitch = -_exponential*powf(pitch,3) + (1+_exponential)*pitch;
                yaw =   -_exponential*powf(yaw,  3) + (1+_exponential)*yaw;
            }

            // Adjust throttle to 0:1 range
            if (_throttleMode == ThrottleModeCenterZero && supportsThrottleModeCenterZero()) {
                if (/*!_activeVehicle->supportsNegativeThrust() ||*/ !_negativeThrust) {
                    throttle = std::max(0.0f, throttle);
                }
            } else {
                throttle = (throttle + 1.0f) / 2.0f;
            }
            //            qDebug() << "name:roll:pitch:yaw:throttle:gimbalPitch:gimbalYaw" << name() << roll << -pitch << yaw << throttle << gimbalPitch << gimbalYaw;
            // NOTE: The buttonPressedBits going to MANUAL_CONTROL are currently used by ArduSub (and it only handles 16 bits)
            // Set up button bitmap
            quint64 buttonPressedBits = 0;  // Buttons pressed for manualControl signal
            for (int buttonIndex = 0; buttonIndex < _totalButtonCount; buttonIndex++) {
                quint64 buttonBit = static_cast<quint64>(1LL << buttonIndex);
                if (_rgButtonValues[buttonIndex] != BUTTON_UP) {
                    // Mark the button as pressed as long as its pressed
                    buttonPressedBits |= buttonBit;
                }
            }
            emit axisValues(roll, pitch, yaw, throttle);
            emit sendRcChannelRaw(rcCh[2],rcCh[3],rcCh[1],rcCh[0],rcCh[4],rcCh[5],rcCh[6],rcCh[7],rcCh[8],rcCh[9],rcCh[10],rcCh[11],rcCh[12],rcCh[13],rcCh[14],rcCh[15],rcCh[16],rcCh[17]);
        }
    }
}

void Joystick::startPolling()
{
    //    if (MySerialPort::getInstance()->isSerialPortOpen())
    {
        // If a vehicle is connected, disconnect it
        disconnect(this, &Joystick::setArmed,Flightflyplanning::getInstance(), &Flightflyplanning::setFlightArmed);
        disconnect(this, &Joystick::setDisrmed,Flightflyplanning::getInstance(), &Flightflyplanning::setFlightDisarmed);
        disconnect(this, &Joystick::setFlightMode,FlightModesController::getInstance(), &FlightModesController::setFlightMode);
        disconnect(this, &Joystick::emergencyStop,Flightflyplanning::getInstance(), &Flightflyplanning::emergencyStop);
        disconnect(this, &Joystick::gimbalControlValue, CameraGimbleController::getInstance(), &CameraGimbleController::gimbalControlValue);
        disconnect(this, &Joystick::triggerCamera, CameraGimbleController::getInstance(), &CameraGimbleController::sendCameraTriggNowMsg);
        // Always set up the new vehicle
        // If joystick is not calibrated, disable it
        if ( !_calibrated ) {
            setJoystickEnabled(false);
        }
        // Update qml in case of joystick transition
        emit calibratedChanged(_calibrated);
        emit axisReversedChanged();
        // Build action list
        _buildActionList();
        // Only connect the new vehicle if it wants joystick data
        if (joystickEnabled()) {
            _pollingStartedForCalibration = false;
            connect(this, &Joystick::setArmed,Flightflyplanning::getInstance(), &Flightflyplanning::setFlightArmed,Qt::UniqueConnection);
            connect(this, &Joystick::setDisrmed,Flightflyplanning::getInstance(), &Flightflyplanning::setFlightDisarmed,Qt::UniqueConnection);
            connect(this, &Joystick::setFlightMode,FlightModesController::getInstance(), &FlightModesController::setFlightMode,Qt::UniqueConnection);
            connect(this, &Joystick::emergencyStop,Flightflyplanning::getInstance(), &Flightflyplanning::emergencyStop,Qt::UniqueConnection);
            connect(this, &Joystick::gimbalControlValue, CameraGimbleController::getInstance(), &CameraGimbleController::gimbalControlValue,Qt::UniqueConnection);
            connect(this, &Joystick::triggerCamera, CameraGimbleController::getInstance(), &CameraGimbleController::sendCameraTriggNowMsg,Qt::UniqueConnection);
        }
    }
    //    if (!isRunning()) {
    //        _exitThread = false;
    //        start();
    //    }
}

void Joystick::stopPolling(void)
{
    if (isRunning())
    {
        if (joystickEnabled()) {
            disconnect(this, &Joystick::setArmed,Flightflyplanning::getInstance(), &Flightflyplanning::setFlightArmed);
            disconnect(this, &Joystick::setDisrmed,Flightflyplanning::getInstance(), &Flightflyplanning::setFlightDisarmed);
            disconnect(this, &Joystick::setFlightMode,FlightModesController::getInstance(), &FlightModesController::setFlightMode);
            disconnect(this, &Joystick::emergencyStop,Flightflyplanning::getInstance(), &Flightflyplanning::emergencyStop);
            disconnect(this, &Joystick::gimbalControlValue, CameraGimbleController::getInstance(), &CameraGimbleController::gimbalControlValue);
            disconnect(this, &Joystick::triggerCamera, CameraGimbleController::getInstance(), &CameraGimbleController::sendCameraTriggNowMsg);
        }
        _exitThread = true;
    }
}

void Joystick::setCalibration(int axis, Calibration_t& calibration)
{
    if (!_validAxis(axis)) {
        return;
    }
    _calibrated = true;
    _rgCalibration[axis] = calibration;
    _saveSettings();
    emit calibratedChanged(_calibrated);
}

Joystick::Calibration_t Joystick::getCalibration(int axis)
{
    if (!_validAxis(axis)) {
        return Calibration_t();
    }
    return _rgCalibration[axis];
}

void Joystick::setFunctionAxis(AxisFunction_t function, int axis)
{
    if (!_validAxis(axis)) {
        return;
    }
    _calibrated = true;
    _rgFunctionAxis[function] = axis;
    _saveSettings();
    emit calibratedChanged(_calibrated);
}

int Joystick::getFunctionAxis(AxisFunction_t function)
{
    if (static_cast<int>(function) < 0 || function >= maxFunction) {
        qDebug() << "Invalid function" << function;
    }
    return _rgFunctionAxis[function];
}

void Joystick::setButtonRepeat(int button, bool repeat)
{
    if (!_validButton(button) || !_buttonActionArray[button]) {
        return;
    }
    _buttonActionArray[button]->repeat = repeat;
    _buttonActionArray[button]->buttonTime.start();
    //-- Save to settings
    QSettings settings;
    settings.beginGroup(_settingsGroup);
    settings.beginGroup(_name);
    settings.setValue(QString(_buttonActionRepeatKey).arg(button), _buttonActionArray[button]->repeat);
}

bool Joystick::getButtonRepeat(int button)
{
    if (!_validButton(button) || !_buttonActionArray[button]) {
        return false;
    }
    return _buttonActionArray[button]->repeat;
}

void Joystick::setButtonAction(int button, const QString& action)
{
    if (!_validButton(button)) {
        return;
    }
    qDebug() << "setButtonAction:" << button << action;
    QSettings settings;
    settings.beginGroup(_settingsGroup);
    settings.beginGroup(_name);
    if(action.isEmpty() || action == _buttonActionNone) {
        if(_buttonActionArray[button]) {
            _buttonActionArray[button]->deleteLater();
            _buttonActionArray[button] = nullptr;
            //-- Clear from settings
            settings.remove(QString(_buttonActionNameKey).arg(button));
            settings.remove(QString(_buttonActionRepeatKey).arg(button));
            settings.remove(QString(_buttonActionReverseKey).arg(button));
            settings.remove(QString(_buttonActionCenterKey).arg(button));
        }
    } else {
        if(!_buttonActionArray[button]) {
            _buttonActionArray[button] = new AssignedButtonAction(this, action);
            if(button < _buttonCount)
                _buttonActionArray[button]->buttonType = AssignedButtonAction::pressButtonType;
            else
                _buttonActionArray[button]->buttonType = AssignedButtonAction::hatButtonType;
        } else {
            _buttonActionArray[button]->action = action;
            //-- Make sure repeat is off if this action doesn't support repeats
            int idx = _findAssignableButtonAction(action);
            if(idx >= 0) {
                AssignableButtonAction* p = qobject_cast<AssignableButtonAction*>(_assignableButtonActions[idx]);
                if(!p->canRepeat()) {
                    _buttonActionArray[button]->repeat = false;
                }
            }
        }
        //-- Save to settings
        settings.setValue(QString(_buttonActionNameKey).arg(button),   _buttonActionArray[button]->action);
        settings.setValue(QString(_buttonActionRepeatKey).arg(button), _buttonActionArray[button]->repeat);
        settings.setValue(QString(_buttonActionReverseKey).arg(button),_buttonActionArray[button]->reverse);
        settings.setValue(QString(_buttonActionCenterKey).arg(button), _buttonActionArray[button]->center);
    }
    emit buttonActionsChanged();
}

QString Joystick::getButtonAction(int button)
{
    if (_validButton(button)) {
        if(_buttonActionArray[button]) {
            return _buttonActionArray[button]->action;
        }
    }
    return QString(_buttonActionNone);
}

void Joystick::setAxisReverse (int axisIndex,bool revesed)
{
    _rgCalibration[axisIndex].reversed = revesed;
    _saveSettings();
    emit axisReversedChanged();
}

QStringList Joystick::buttonActions()
{
    QStringList list;
    for (int button = 0; button < _totalButtonCount; button++) {
        list << getButtonAction(button);
    }
    return list;
}

int Joystick::throttleMode()
{
    return _throttleMode;
}

void Joystick::setThrottleMode(int mode)
{
    if (mode < 0 || mode >= ThrottleModeMax) {
        qDebug() << "Invalid throttle mode" << mode;
        return;
    }
    _throttleMode = static_cast<ThrottleMode_t>(mode);
    if (_throttleMode == ThrottleModeDownZero) {
        setAccumulator(false);
    }
    _saveSettings();
    emit throttleModeChanged(_throttleMode);
}

bool Joystick::negativeThrust() const
{
    return _negativeThrust;
}

void Joystick::setNegativeThrust(bool allowNegative)
{
    if (_negativeThrust == allowNegative) {
        return;
    }
    _negativeThrust = allowNegative;
    _saveSettings();
    emit negativeThrustChanged(_negativeThrust);
}

float Joystick::exponential() const
{
    return _exponential;
}

void Joystick::setExponential(float expo)
{
    _exponential = expo;
    _saveSettings();
    emit exponentialChanged(_exponential);
}

bool Joystick::accumulator() const
{
    return _accumulator;
}

void Joystick::setAccumulator(bool accu)
{
    _accumulator = accu;
    _saveSettings();
    emit accumulatorChanged(_accumulator);
}

bool Joystick::deadband() const
{
    return _deadband;
}

void Joystick::setDeadband(bool deadband)
{
    _deadband = deadband;
    _saveSettings();
}

bool Joystick::circleCorrection() const
{
    return _circleCorrection;
}

void Joystick::setCircleCorrection(bool circleCorrection)
{
    _circleCorrection = circleCorrection;
    _saveSettings();
    emit circleCorrectionChanged(_circleCorrection);
}


bool Joystick::joystickEnabled() const
{
    return _joystickEnabled;
}

void Joystick::setJoystickEnabled(bool joystickEnabled)
{
    _joystickEnabled = joystickEnabled;
    _saveSettings();
    emit enabledChanged(_joystickEnabled);
    if(joystickEnabled)
        RCCalibrationController::getInstance()->writeJoysticCalibratedPWMValues();
}


void Joystick::setAxisFrequency(float val)
{
    //-- Arbitrary limits
    val = qMax(_minAxisFrequencyHz, val);
    val = qMin(_maxAxisFrequencyHz, val);
    _axisFrequencyHz = val;
    _saveSettings();
    emit axisFrequencyHzChanged();
}

void Joystick::setButtonFrequency(float val)
{
    //-- Arbitrary limits
    val = qMax(_minButtonFrequencyHz, val);
    val = qMin(_maxButtonFrequencyHz, val);
    _buttonFrequencyHz = val;
    _saveSettings();
    emit buttonFrequencyHzChanged();
}

void Joystick::setCalibrationMode(bool calibrating)
{
    _calibrationMode = calibrating;
    if (calibrating && !isRunning()) {
        _pollingStartedForCalibration = true;
        startPolling();
    }
    else if (_pollingStartedForCalibration) {
        stopPolling();
    }
}


void Joystick::_executeButtonAction(const QString& action, bool buttonDown)
{
    if(!MySerialPort::getInstance()->isSerialPortOpen())
        return;
    if (!joystickEnabled() || action == _buttonActionNone) {
        return;
    }
    if (action == _buttonActionArm) {
        if (buttonDown) emit setArmed();
    } else if (action == _buttonActionDisarm) {
        if (buttonDown) emit setDisrmed();
    } else if (action == _buttonActionToggleArm) {
        if (buttonDown)
        {
            if(UIUpdater::getInstance()->getArmedStatus())
                emit setDisrmed();
            else
                emit setArmed();
        }
    } else if (action == _buttonActionVTOLFixedWing) {
        if (buttonDown) emit setVtolInFwdFlight(true);
    } else if (action == _buttonActionVTOLMultiRotor) {
        if (buttonDown) emit setVtolInFwdFlight(false);
    } else if (UIUpdater::getInstance()->getCustomeModeList().contains(action)) {
        if (buttonDown) emit setFlightMode(action);
        //    } else if(action == _buttonActionContinuousZoomIn || action == _buttonActionContinuousZoomOut) {
        //        if (buttonDown) {
        //            emit startContinuousZoom(action == _buttonActionContinuousZoomIn ? 1 : -1);
        //        } else {
        //            emit stopContinuousZoom();
        //        }
        //    } else if(action == _buttonActionStepZoomIn || action == _buttonActionStepZoomOut) {
        //        if (buttonDown) emit stepZoom(action == _buttonActionStepZoomIn ? 1 : -1);
        //    } else if(action == _buttonActionNextStream || action == _buttonActionPreviousStream) {
        //        if (buttonDown) emit stepStream(action == _buttonActionNextStream ? 1 : -1);
        //    } else if(action == _buttonActionNextCamera || action == _buttonActionPreviousCamera) {
        //        if (buttonDown) emit stepCamera(action == _buttonActionNextCamera ? 1 : -1);
    } else if(action == _buttonActionTriggerCamera) {
        if (buttonDown) emit triggerCamera();
        //    } else if(action == _buttonActionStartVideoRecord) {
        //        if (buttonDown) emit startVideoRecord();
        //    } else if(action == _buttonActionStopVideoRecord) {
        //        if (buttonDown) emit stopVideoRecord();
        //    } else if(action == _buttonActionToggleVideoRecord) {
        //        if (buttonDown) emit toggleVideoRecord();
    } else if(action == _buttonActionGimbalUp) {
        if (buttonDown) _pitchStep(1);
    } else if(action == _buttonActionGimbalDown) {
        if (buttonDown) _pitchStep(-1);
    } else if(action == _buttonActionGimbalLeft) {
        if (buttonDown) _yawStep(-1);
    } else if(action == _buttonActionGimbalRight) {
        if (buttonDown) _yawStep(1);
    } else if(action == _buttonActionGimbalCenter) {
        if (buttonDown) {
            _localPitch = 0.0;
            _localYaw   = 0.0;
            emit gimbalControlValue(0.0, 0.0);
        }
    } else if(action == _buttonActionEmergencyStop) {
        if(buttonDown) emit emergencyStop();
    } else {
        if (buttonDown)
        {

        }
    }
}

void Joystick::_pitchStep(int direction)
{
    _localPitch += static_cast<double>(direction);
    //-- Arbitrary range
    if(_localPitch < -90.0) _localPitch = -90.0;
    if(_localPitch >  35.0) _localPitch =  35.0;
    emit gimbalControlValue(_localPitch, _localYaw);
}

void Joystick::_yawStep(int direction)
{
    _localYaw += static_cast<double>(direction);
    if(_localYaw < -180.0) _localYaw = -180.0;
    if(_localYaw >  180.0) _localYaw =  180.0;
    emit gimbalControlValue(_localPitch, _localYaw);
}

bool Joystick::supportsThrottleModeCenterZero() const
{
    return _supportsThrottleModeCenterZero;
}

void Joystick::setSupportsThrottleModeCenterZero(bool newSupportsThrottleModeCenterZero)
{
    if (_supportsThrottleModeCenterZero == newSupportsThrottleModeCenterZero)
        return;
    _supportsThrottleModeCenterZero = newSupportsThrottleModeCenterZero;
    emit supportsThrottleModeCenterZeroChanged();
}

void Joystick::resetSupportsThrottleModeCenterZero()
{
    setSupportsThrottleModeCenterZero({}); // TODO: Adapt to use your actual default value
}

bool Joystick::_validAxis(int axis) const
{
    if(axis >= 0 && axis < _axisCount) {
        return true;
    }
    qDebug() << "Invalid axis index" << axis;
    return false;
}

bool Joystick::_validButton(int button) const
{
    if(button >= 0 && button < _totalButtonCount)
        return true;
    qDebug() << "Invalid button index" << button;
    return false;
}

int Joystick::_findAssignableButtonAction(const QString& action)
{
    for(int i = 0; i < _assignableButtonActions.count(); i++) {
        AssignableButtonAction* p = qobject_cast<AssignableButtonAction*>(_assignableButtonActions[i]);
        if(p->action() == action)
            return i;
    }
    return -1;
}

void Joystick::_buildActionList()
{
    if(_assignableButtonActions.count())
    {
        qDeleteAll(_assignableButtonActions);
        _assignableButtonActions.clear();
    }
    //        _assignableButtonActions.clearAndDeleteContents();
    _availableActionTitles.clear();
    //-- Available Actions
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionNone));

    deviceModelist = UIUpdater::getInstance()->getCustomeModeList();
    if(deviceModelist.count() > 0)
    {
        for(int i = 0 ; i< deviceModelist.count(); i++) {
            _assignableButtonActions.insert(i+1,new AssignableButtonAction((QObject*)this, deviceModelist.at(i)));
        }
        isVehicleTypeSet = true;
        vehicleTypeModeCnt = deviceModelist.count();
    }

    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionArm));
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionDisarm));
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionToggleArm));

    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionVTOLFixedWing));
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionVTOLMultiRotor));
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionTriggerCamera));
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionGimbalDown,    true));
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionGimbalUp,      true));
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionGimbalLeft,    true));
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionGimbalRight,   true));
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionGimbalCenter));
    _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, _buttonActionEmergencyStop));

    for(int i = 1 ; i <=18 ; i++) {
        QString rcChStr = "RC Channel " + QString::number(i);
        _assignableButtonActions.append(new AssignableButtonAction((QObject*)this, rcChStr));
    }
    for(int i = 0; i < _assignableButtonActions.count(); i++) {
        AssignableButtonAction* p = qobject_cast<AssignableButtonAction*>(_assignableButtonActions[i]);
        _availableActionTitles << p->action();
    }
    emit assignableActionsChanged();
}

bool Joystick::getReverseButtn(int buttnIndex)
{
    if(_buttonActionArray[buttnIndex] != nullptr)
        return _buttonActionArray[buttnIndex]->reverse;
    return false;
}

void Joystick::setReverseButtn(int buttnIndex,bool val)
{
    if(_buttonActionArray[buttnIndex] != nullptr)
    {
        _buttonActionArray[buttnIndex]->reverse = val;
        _saveButtonSettings();
    }
}

bool Joystick::getCentButtn(int buttnIndex)
{
    if(_buttonActionArray[buttnIndex] != nullptr)
        return _buttonActionArray[buttnIndex]->center;
    return false;
}

void Joystick::setCentButtn(int buttnIndex,bool val)
{
    if(_buttonActionArray[buttnIndex] != nullptr)
    {
        _buttonActionArray[buttnIndex]->center = val;
        _saveButtonSettings();
    }
}
