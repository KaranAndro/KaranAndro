#include "herelinksettings.h"
#include "flightflyplanning.h"
#include "flightmodescontroller.h"
#include "camera.h"

HerelinkSettings* HerelinkSettings::m_instance;

HerelinkSettings* HerelinkSettings::getInstance()
{
    if (HerelinkSettings::m_instance == nullptr)
    {
        HerelinkSettings::m_instance = new HerelinkSettings(nullptr);
    }
    return HerelinkSettings::m_instance;
}

const char* HerelinkSettings::_settingsGroup =                  "HereLinkSettings";
const char* HerelinkSettings::_calibratedSettingsKey =          "Calibrated2"; // Increment number to force recalibration
const char* HerelinkSettings::_buttonActionSettingsKey =        "ButtonActionName%1";
const char* HerelinkSettings::_throttleModeSettingsKey =        "ThrottleMode";
const char* HerelinkSettings::_exponentialSettingsKey =         "Exponential";
const char* HerelinkSettings::_accumulatorSettingsKey =         "Accumulator";
const char* HerelinkSettings::_deadbandSettingsKey =            "Deadband";
const char* HerelinkSettings::_circleCorrectionSettingsKey =    "Circle_Correction";
const char* HerelinkSettings::_frequencySettingsKey =           "Frequency";
const char* HerelinkSettings::_txModeSettingsKey =              nullptr;
const char* HerelinkSettings::_fixedWingTXModeSettingsKey =     "TXMode_FixedWing";
const char* HerelinkSettings::_multiRotorTXModeSettingsKey =    "TXMode_MultiRotor";
const char* HerelinkSettings::_roverTXModeSettingsKey =         "TXMode_Rover";
const char* HerelinkSettings::_vtolTXModeSettingsKey =          "TXMode_VTOL";
const char* HerelinkSettings::_submarineTXModeSettingsKey =     "TXMode_Submarine";

const char* HerelinkSettings::_buttonActionArm =                QT_TR_NOOP("Arm");
const char* HerelinkSettings::_buttonActionDisarm =             QT_TR_NOOP("Disarm");
const char* HerelinkSettings::_buttonActionVTOLFixedWing =      QT_TR_NOOP("VTOL: Fixed Wing");
const char* HerelinkSettings::_buttonActionVTOLMultiRotor =     QT_TR_NOOP("VTOL: Multi-Rotor");
const char* HerelinkSettings::_buttonActionZoomIn =             QT_TR_NOOP("Zoom In");
const char* HerelinkSettings::_buttonActionZoomOut =            QT_TR_NOOP("Zoom Out");
const char* HerelinkSettings::_buttonActionNextStream =         QT_TR_NOOP("Next Video Stream");
const char* HerelinkSettings::_buttonActionPreviousStream =     QT_TR_NOOP("Previous Video Stream");
const char* HerelinkSettings::_buttonActionNextCamera =         QT_TR_NOOP("Next Camera");
const char* HerelinkSettings::_buttonActionPreviousCamera =     QT_TR_NOOP("Previous Camera");
const char* HerelinkSettings::_buttonActionCameraTrigger =      QT_TR_NOOP("Trigger Camera");

const char* HerelinkSettings::_rgFunctionSettingsKey[HerelinkSettings::maxFunction] = {
    "RollAxis",
    "PitchAxis",
    "YawAxis",
    "ThrottleAxis"
};

int HerelinkSettings::_transmitterMode = 2;

HerelinkSettings::HerelinkSettings(QObject *parent) : QObject(parent)
{

}

HerelinkSettings::HerelinkSettings(const QString& name, int axisCount, int buttonCount, int hatCount)
    : _name(name)
    , _axisCount(axisCount)
    , _buttonCount(buttonCount)
    , _hatCount(hatCount)
    , _hatButtonCount(4*hatCount)
    , _totalButtonCount(_buttonCount+_hatButtonCount)
    , _calibrationMode(false)
    , _rgAxisValues(nullptr)
    , _rgCalibration(nullptr)
    , _rgButtonValues(nullptr)
    , _lastButtonBits(0)
    , _throttleMode(ThrottleModeDownZero)
    , _negativeThrust(false)
    , _exponential(0)
    , _accumulator(false)
    , _deadband(false)
    , _circleCorrection(true)
    , _frequency(25.0f)
{
    _rgAxisValues = new int[_axisCount];
    _rgCalibration = new Calibration_t[_axisCount];
    _rgButtonValues = new bool[_totalButtonCount];
    for (int i=0; i<_axisCount; i++) {
        _rgAxisValues[i] = 0;
    }
    for (int i=0; i<_totalButtonCount; i++) {
        _rgButtonValues[i] = false;
    }

    //_loadSettings();
}

HerelinkSettings::~HerelinkSettings()
{
    delete[] _rgAxisValues;
    delete[] _rgCalibration;
    delete[] _rgButtonValues;
}

void HerelinkSettings::setButtonAssignment(int zeroButtonMode, int oneButtonMode, int twoButtonMode, int threeButtonMode, int fourButtonMode, int fiveButtonMode)
{
    m_zeroButtonMode = zeroButtonMode;
    m_oneButtonMode = oneButtonMode;
    m_twoButtonMode = twoButtonMode;
    m_threeButtonMode = threeButtonMode;
    m_fourButtonMode = fourButtonMode;
    m_fiveButtonMode = fiveButtonMode;
}

int HerelinkSettings::getZeroButtonMode()
{
    return m_zeroButtonMode;
}

int HerelinkSettings::getOneButtonMode()
{
    return m_oneButtonMode;
}

int HerelinkSettings::getTwoButtonMode()
{
    return m_twoButtonMode;
}

int HerelinkSettings::getThreeButtonMode()
{
    return m_threeButtonMode;
}

int HerelinkSettings::getFourButtonMode()
{
    return m_fourButtonMode;
}

int HerelinkSettings::getFiveButtonMode()
{
    return m_fiveButtonMode;
}
void HerelinkSettings::setRCMode(int rcMode)
{
    m_rcMode = rcMode;
}

int HerelinkSettings::getRCMode()
{
    return m_rcMode;
}

void HerelinkSettings::loadHerelinkSettings()
{
    QSettings   settings;
    settings.beginGroup(_settingsGroup);
    settings.beginGroup(_name);

    m_zeroButtonVal = settings.value("zeroButtonVal", QString()).toString();
    m_oneButtonVal = settings.value("oneButtonVal", QString()).toString();
    m_twoButtonVal = settings.value("twoButtonVal", QString()).toString();
    m_threeButtonVal = settings.value("threeButtonVal", QString()).toString();
    m_fourButtonVal = settings.value("fourButtonVal", QString()).toString();
    m_fiveButtonVal = settings.value("fiveButtonVal", QString()).toString();

    //qDebug() << "m_zeroButtonVal :" << m_zeroButtonVal;
    settings.endGroup();
}

QString HerelinkSettings::getzeroButtonVal()
{
    return m_zeroButtonVal;
}

QString HerelinkSettings::getOneButtonVal(){
    return m_oneButtonVal;
}

QString HerelinkSettings::getTwoButtonVal(){
    return m_twoButtonVal;
}

QString HerelinkSettings::getThreeButtonVal(){
    return m_threeButtonVal;
}

QString HerelinkSettings::getFourButtonVal(){
    return m_fourButtonVal;
}

QString HerelinkSettings::getFiveButtonVal(){
    return m_fiveButtonVal;
}

void HerelinkSettings::_setDefaultCalibration(void) {
    for(int axis = 0; axis < _axisCount; axis++) {
        HerelinkSettings::Calibration_t calibration;
        _rgCalibration[axis] = calibration;
    }

    _rgCalibration[1].reversed = true;
    _rgCalibration[3].reversed = true;

    // Default TX Mode 2 axis assignments for gamecontrollers
    _rgFunctionAxis[rollFunction]       = 2;
    _rgFunctionAxis[pitchFunction]      = 3;
    _rgFunctionAxis[yawFunction]        = 0;
    _rgFunctionAxis[throttleFunction]   = 1;

    _exponential = 0;
    _accumulator = false;
    _deadband = false;
    _circleCorrection = false;
    _frequency = 25.0f;
    _throttleMode = ThrottleModeDownZero;
    _calibrated = true;
    _saveSettings();
}

void HerelinkSettings::_loadSettings(void)
{
    QSettings   settings;
    settings.beginGroup(_settingsGroup);
    settings.beginGroup(_name);

    bool badSettings = false;
    bool convertOk;

    _calibrated = settings.value(_calibratedSettingsKey, false).toBool();
    _exponential = settings.value(_exponentialSettingsKey, 0).toFloat();
    _accumulator = settings.value(_accumulatorSettingsKey, false).toBool();
    _deadband = settings.value(_deadbandSettingsKey, false).toBool();
    _circleCorrection = settings.value(_circleCorrectionSettingsKey, false).toBool();
    _frequency = settings.value(_frequencySettingsKey, 25.0f).toFloat();

    _throttleMode = (ThrottleMode_t)settings.value(_throttleModeSettingsKey, ThrottleModeDownZero).toInt(&convertOk);
    badSettings |= !convertOk;

    QString minTpl  ("Axis%1Min");
    QString maxTpl  ("Axis%1Max");
    QString trimTpl ("Axis%1Trim");
    QString revTpl  ("Axis%1Rev");
    QString deadbndTpl  ("Axis%1Deadbnd");

    for (int axis=0; axis<_axisCount; axis++) {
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
    }

    for (int function=0; function<maxFunction; function++) {
        int functionAxis;

        functionAxis = settings.value(_rgFunctionSettingsKey[function], -1).toInt(&convertOk);
        badSettings |= !convertOk || (functionAxis == -1);

        _rgFunctionAxis[function] = functionAxis;
    }

    // FunctionAxis mappings are always stored in TX mode 2
    // Remap to stored TX mode in settings
    _remapAxes(2, _transmitterMode, _rgFunctionAxis);

    for (int button=0; button<_totalButtonCount; button++) {
        _rgButtonActions << settings.value(QString(_buttonActionSettingsKey).arg(button), QString()).toString();
        //qDebug() << "_loadSettings button:action" << button << _rgButtonActions[button];
    }

    if (badSettings) {
        _calibrated = false;
        settings.setValue(_calibratedSettingsKey, false);
    }
    settings.endGroup();
}

void HerelinkSettings::_saveSettings(void)
{
    QSettings settings;
    settings.beginGroup(_settingsGroup);

    // Transmitter mode is static
    // Save the mode we are using
    if(_txModeSettingsKey)
        settings.setValue(_txModeSettingsKey, _transmitterMode);

    settings.beginGroup(_name);

    settings.setValue(_calibratedSettingsKey, _calibrated);
    settings.setValue(_exponentialSettingsKey, _exponential);
    settings.setValue(_accumulatorSettingsKey, _accumulator);
    settings.setValue(_deadbandSettingsKey, _deadband);
    settings.setValue(_circleCorrectionSettingsKey, _circleCorrection);
    settings.setValue(_frequencySettingsKey, _frequency);
    settings.setValue(_throttleModeSettingsKey, _throttleMode);

    QString minTpl  ("Axis%1Min");
    QString maxTpl  ("Axis%1Max");
    QString trimTpl ("Axis%1Trim");
    QString revTpl  ("Axis%1Rev");
    QString deadbndTpl  ("Axis%1Deadbnd");

//    for (int axis=0; axis<_axisCount; axis++) {
//        Calibration_t* calibration = &_rgCalibration[axis];
//        settings.setValue(trimTpl.arg(axis), calibration->center);
//        settings.setValue(minTpl.arg(axis), calibration->min);
//        settings.setValue(maxTpl.arg(axis), calibration->max);
//        settings.setValue(revTpl.arg(axis), calibration->reversed);
//        settings.setValue(deadbndTpl.arg(axis), calibration->deadband);
//    }

    // Always save function Axis mappings in TX Mode 2
    // Write mode 2 mappings without changing mapping currently in use
    int temp[maxFunction];
    _remapAxes(_transmitterMode, 2, temp);

//    for (int function=0; function<maxFunction; function++) {
//        settings.setValue(_rgFunctionSettingsKey[function], temp[function]);
//    }

//    for (int button=0; button<_totalButtonCount; button++) {
//        settings.setValue(QString(_buttonActionSettingsKey).arg(button), _rgButtonActions[button]);
//    }
    settings.endGroup();
}

// Relative mappings of axis functions between different TX modes
int HerelinkSettings::_mapFunctionMode(int mode, int function) {
    static const int mapping[][4] = {
        { 2, 1, 0, 3 },
        { 2, 3, 0, 1 },
        { 0, 1, 2, 3 },
        { 0, 3, 2, 1 }};
    return mapping[mode-1][function];
}

// Remap current axis functions from current TX mode to new TX mode
void HerelinkSettings::_remapAxes(int currentMode, int newMode, int (&newMapping)[maxFunction]) {
    int temp[maxFunction];
    for(int function = 0; function < maxFunction; function++) {
        temp[_mapFunctionMode(newMode, function)] = _rgFunctionAxis[_mapFunctionMode(currentMode, function)];
    }
    for(int function = 0; function < maxFunction; function++) {
        newMapping[function] = temp[function];
    }
}

void HerelinkSettings::setTXMode(int mode) {
    if(mode > 0 && mode <= 4) {
        _remapAxes(_transmitterMode, mode, _rgFunctionAxis);
        _transmitterMode = mode;
        _saveSettings();
    }
}

/// Adjust the raw axis value to the -1:1 range given calibration information
float HerelinkSettings::_adjustRange(int value, Calibration_t calibration, bool withDeadbands)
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
    qCDebug(JoystickLog) << "_adjustRange corrected:value:min:max:center:reversed:deadband:basis:normalized:length"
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

void HerelinkSettings::setCalibration(int axis, Calibration_t& calibration)
{
    _calibrated = true;
    _rgCalibration[axis] = calibration;
    _saveSettings();
    emit calibratedChanged(_calibrated);
}

HerelinkSettings::Calibration_t HerelinkSettings::getCalibration(int axis)
{
    return _rgCalibration[axis];
}

void HerelinkSettings::setFunctionAxis(AxisFunction_t function, int axis)
{
    _calibrated = true;
    _rgFunctionAxis[function] = axis;
    _saveSettings();
    emit calibratedChanged(_calibrated);
}

int HerelinkSettings::getFunctionAxis(AxisFunction_t function)
{
    return _rgFunctionAxis[function];
}

QStringList HerelinkSettings::actions(void)
{
    QStringList list;
    list << _buttonActionArm  << _buttonActionDisarm;
    list << FlightModesController::getInstance()->getFlightModes();
    list << _buttonActionVTOLFixedWing << _buttonActionVTOLMultiRotor;
    list << _buttonActionZoomIn << _buttonActionZoomOut;
    list << _buttonActionNextStream << _buttonActionPreviousStream;
    list << _buttonActionNextCamera << _buttonActionPreviousCamera;
    list << _buttonActionCameraTrigger;
//         << "VTOL: Fixed Wing" << "VTOL: Multi-Rotor" << "Continuous Zoom In" << "Continuous Zoom Out"
//         << "Step Zoom In" << "Step Zoom Out" << "Next Video Stream" << "Previous Video Stream" << "Next Camera"
//         << "Previous Camera" << "Trigger Camera" << "Start Recording Video" << "Stop Recording Video" << "Toggle Recording Video"
//         << "Gimbal Down" << "Gimbal Up" << "Gimbal Left" << "Gimbal Right" << "Gimbal Center";

    return list;
}

void HerelinkSettings::setButtonAction(int button, const QString& action)
{
    //qDebug() << "setButtonAction" << action;

    _rgButtonActions[button] = action;
    _saveSettings();
    emit buttonActionsChanged(buttonActions());
    _buttonAction(action);
    QSettings settings;
    settings.beginGroup(_settingsGroup);
    if(button == 0)
    {
        settings.setValue("zeroButtonVal", action);
    }
    else if(button == 1){
        settings.setValue("oneButtonVal", action);
    }
    else if(button == 2){
        settings.setValue("twoButtonVal", action);
    }
    else if(button == 3){
        settings.setValue("threeButtonVal", action);
    }
    else if(button == 4){
        settings.setValue("fourButtonVal", action);
    }
    else if(button == 5){
        settings.setValue("fiveButtonVal", action);
    }
    settings.endGroup();
}

QString HerelinkSettings::getButtonAction(int button)
{
    if (!_validButton(button)) {
        qWarning() << "Invalid button index" << button;
    }

    return _rgButtonActions[button];
}

QVariantList HerelinkSettings::buttonActions(void)
{
    QVariantList list;

    for (int button=0; button<_totalButtonCount; button++) {
        list += QVariant::fromValue(_rgButtonActions[button]);
    }

    //qDebug() << "total button count :" << _totalButtonCount;

    return list;
}

int HerelinkSettings::throttleMode(void)
{
    return _throttleMode;
}

void HerelinkSettings::setThrottleMode(int mode)
{
    if (mode < 0 || mode >= ThrottleModeMax) {
        qWarning() << "Invalid throttle mode" << mode;
        return;
    }

    _throttleMode = (ThrottleMode_t)mode;

    if (_throttleMode == ThrottleModeDownZero) {
        setAccumulator(false);
    }

    _saveSettings();
    emit throttleModeChanged(_throttleMode);
}

bool HerelinkSettings::negativeThrust(void)
{
    return _negativeThrust;
}

void HerelinkSettings::setNegativeThrust(bool allowNegative)
{
    if (_negativeThrust == allowNegative) {
        return;
    }
    _negativeThrust = allowNegative;

    _saveSettings();
    emit negativeThrustChanged(_negativeThrust);
}

float HerelinkSettings::exponential(void)
{
    return _exponential;
}

void HerelinkSettings::setExponential(float expo)
{
    _exponential = expo;

    _saveSettings();
    emit exponentialChanged(_exponential);
}

bool HerelinkSettings::accumulator(void)
{
    return _accumulator;
}

void HerelinkSettings::setAccumulator(bool accu)
{
    _accumulator = accu;

    _saveSettings();
    emit accumulatorChanged(_accumulator);
}

bool HerelinkSettings::deadband(void)
{
    return _deadband;
}

void HerelinkSettings::setDeadband(bool deadband)
{
    _deadband = deadband;

    _saveSettings();
}

bool HerelinkSettings::circleCorrection(void)
{
    return _circleCorrection;
}

void HerelinkSettings::setCircleCorrection(bool circleCorrection)
{
    _circleCorrection = circleCorrection;

    _saveSettings();
    emit circleCorrectionChanged(_circleCorrection);
}

float HerelinkSettings::frequency()
{
    return _frequency;
}

void HerelinkSettings::setFrequency(float val)
{
    //-- Arbitrary limits
    if(val < 0.25f)  val = 0.25f;
    if(val > 100.0f) val = 100.0f;
    _frequency = val;
    _saveSettings();
    emit frequencyChanged();
}

void HerelinkSettings::_buttonAction(const QString& action)
{
    //qDebug() << "in button action :" << action;
    if (action == _buttonActionArm) {
        Flightflyplanning::getInstance()->setFlightArmed();
    } else if (action == _buttonActionDisarm) {
        Flightflyplanning::getInstance()->setFlightDisarmed();
    } else if (action == _buttonActionVTOLFixedWing) {
        FlightModesController::getInstance()->setVtolInFwdFlight(true);
    } else if (action == _buttonActionVTOLMultiRotor) {
        FlightModesController::getInstance()->setVtolInFwdFlight(false);
    } else if (FlightModesController::getInstance()->getFlightModes().contains(action)) {
        FlightModesController::getInstance()->setFlightMode(action);
    } else if(action == _buttonActionZoomIn || action == _buttonActionZoomOut) {
        emit stepZoom(action == _buttonActionZoomIn ? 1 : -1);
    } else if(action == _buttonActionNextStream || action == _buttonActionPreviousStream) {
        emit stepStream(action == _buttonActionNextStream ? 1 : -1);
    } else if(action == _buttonActionNextCamera || action == _buttonActionPreviousCamera) {
        emit stepCamera(action == _buttonActionNextCamera ? 1 : -1);
    } else if(action == _buttonActionCameraTrigger){
        CameraTriggerController cameraTriggerController;
        cameraTriggerController.sendCameraTrigger();
    }else {
        //qDebug() << "_buttonAction unknown action:" << action;
    }
}

void HerelinkSettings::setCalibrationMode(bool calibrating)
{
    _calibrationMode = calibrating;

//    if (calibrating && !isRunning()) {
//        _pollingStartedForCalibration = true;
//        startPolling(_multiVehicleManager->activeVehicle());
//    }
//    else if (_pollingStartedForCalibration) {
//        stopPolling();
//    }
}

bool HerelinkSettings::_validAxis(int axis)
{
    return axis >= 0 && axis < _axisCount;
}

bool HerelinkSettings::_validButton(int button)
{
    return button >= 0 && button < _totalButtonCount;
}
