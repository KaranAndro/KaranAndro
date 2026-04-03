/*
 * sensorcomponentController.cpp
 *
 *  Created on: 24-Aug-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : SensorComponentController class is responsible to handle all the operations related to the sensors.
 *                It handles the calibration of Compass sensor, Accelerometer sensor, Pressure sensor and Level horizon sensor.
 *   Copyright: PDRL@2019
 */

#include "sensorscomponentcontroller.h"
#include <QVariant>
#include "VehicleManager/CommLink/myserialport.h"

QString SensorsComponentController::m_compassCalFitnessParam = "COMPASS_CAL_FIT";

SensorsComponentController::SensorsComponentController(QObject *parent)
    : QObject(parent)
    , m_statusLog(nullptr)
    , m_sensorsComponent(nullptr)
    , m_progressBar(nullptr)
    , m_nextButton(nullptr)
    , m_cancelButton(nullptr)
    , m_showOrientationCalArea(false)
    , m_calTypeInProgress(CalTypeNone)
    , m_orientationCalDownSideDone(false)
    , m_orientationCalUpsideDownSideDone(false)
    , m_orientationCalLeftSideDone(false)
    , m_orientationCalRightSideDone(false)
    , m_orientationCalNoseDownSideDone(false)
    , m_orientationCalTailDownSideDone(false)
    , m_orientationCalDownSideVisible(false)
    , m_orientationCalUpsideDownSideVisible(false)
    , m_orientationCalLeftSideVisible(false)
    , m_orientationCalRightSideVisible(false)
    , m_orientationCalNoseDownSideVisible(false)
    , m_orientationCalTailDownSideVisible(false)
    , m_orientationCalDownSideInProgress(false)
    , m_orientationCalUpsideDownSideInProgress(false)
    , m_orientationCalLeftSideInProgress(false)
    , m_orientationCalRightSideInProgress(false)
    , m_orientationCalNoseDownSideInProgress(false)
    , m_orientationCalTailDownSideInProgress(false)
    , m_orientationCalDownSideRotate(false)
    , m_orientationCalUpsideDownSideRotate(false)
    , m_orientationCalLeftSideRotate(false)
    , m_orientationCalRightSideRotate(false)
    , m_orientationCalNoseDownSideRotate(false)
    , m_orientationCalTailDownSideRotate(false)
    , m_waitingForCancel(false)
    , m_restoreCompassCalFitness(false)
    , m_serialPort(MySerialPort::getInstance())
{
    m_cancelButton = new QQuickItem();
    m_statusLog = new QQuickItem();
    m_nextButton = new QQuickItem();
    m_sensorsComponent = new SensorsComponent();

    // connect the required signals
//    connect(m_serialPort, &MySerialPort::mavlinkStatusText,
//            this, &SensorsComponentController::handleStatusTextMessage,Qt::UniqueConnection);

//    connect(m_serialPort, &MySerialPort::mavlinkCommandResult,
//            this, &SensorsComponentController::mavlinkCommandResult,Qt::UniqueConnection);

//    connect(m_serialPort, &MySerialPort::mavlinkCommandResult,
//            this, &SensorsComponentController::handleLevelHorizonMessage,Qt::UniqueConnection);
}

void SensorsComponentController::connectSignals()
{
    connect(m_serialPort, &MySerialPort::mavlinkStatusText,
            this, &SensorsComponentController::handleStatusTextMessage,Qt::UniqueConnection);

    connect(m_serialPort, &MySerialPort::mavlinkCommandResult,
            this, &SensorsComponentController::mavlinkCommandResult,Qt::UniqueConnection);

    connect(m_serialPort, &MySerialPort::mavlinkCommandResult,
            this, &SensorsComponentController::handleLevelHorizonMessage,Qt::UniqueConnection);
}

void SensorsComponentController::disconnectSignals()
{
        disconnect(m_serialPort, &MySerialPort::mavlinkStatusText,
                this, &SensorsComponentController::handleStatusTextMessage);

        disconnect(m_serialPort, &MySerialPort::mavlinkCommandResult,
                this, &SensorsComponentController::mavlinkCommandResult);

        disconnect(m_serialPort, &MySerialPort::mavlinkCommandResult,
                this, &SensorsComponentController::handleLevelHorizonMessage);
}

/// @brief This function has responsibility to display calibration status logs on the UI. It display status for all the sensors.
/// @param text to display on UI.
void SensorsComponentController::appendStatusLog(const QString& text)
{
    //m_statusLog->setProperty("text", text);
    if(m_calTypeInProgress == CalTypeAccel || m_calTypeInProgress == CalTypeOnboardCompass || m_calTypeInProgress == CalTypeOffboardCompass
            || m_calTypeInProgress == CalTypePressure || m_calTypeInProgress == CalTypeLevelHorizon){
        m_sensorLogBuffer += text+"\n\n";
        m_statusLog->setProperty("text", m_sensorLogBuffer +"\n\n");
        if (m_calTypeInProgress == CalTypeAccel) {
            emit accelTextAppendSignal();
        }
    }
}

/// @brief Below functions is used to handle the calibration activities i.e enabling buttons as per requirements
///         when calibration is started.
void SensorsComponentController::startLogCalibration(void)
{
    hideAllCalAreas();
    emit setAllCalButtonsEnabled(false);
    if (m_calTypeInProgress == CalTypeAccel) {
        //m_nextButton->setEnabled(true);
    }
    m_cancelButton->setEnabled(m_calTypeInProgress == CalTypeOnboardCompass);
}

void SensorsComponentController::startVisualCalibration(void)
{
    emit setAllCalButtonsEnabled(false);
    m_cancelButton->setEnabled(true);
    //m_nextButton->setEnabled(false);
    resetInternalState();
    //m_progressBar->setProperty("value", 0);
}

/// @brief This function is used to reset the calibration state. It emits the signals related to calibratio is done and reset the state.
void SensorsComponentController::resetInternalState(void)
{
    m_orientationCalDownSideDone = true;
    m_orientationCalUpsideDownSideDone = true;
    m_orientationCalLeftSideDone = true;
    m_orientationCalRightSideDone = true;
    m_orientationCalTailDownSideDone = true;
    m_orientationCalNoseDownSideDone = true;
    m_orientationCalDownSideInProgress = false;
    m_orientationCalUpsideDownSideInProgress = false;
    m_orientationCalLeftSideInProgress = false;
    m_orientationCalRightSideInProgress = false;
    m_orientationCalNoseDownSideInProgress = false;
    m_orientationCalTailDownSideInProgress = false;
    m_orientationCalDownSideRotate = false;
    m_orientationCalUpsideDownSideRotate = false;
    m_orientationCalLeftSideRotate = false;
    m_orientationCalRightSideRotate = false;
    m_orientationCalNoseDownSideRotate = false;
    m_orientationCalTailDownSideRotate = false;

    emit orientationCalSidesRotateChanged();
    emit orientationCalSidesDoneChanged();
    emit orientationCalSidesInProgressChanged();
}

/// @brief This function is used to stop the calibration of all the sensors. It can be stopped when either
///        calibration is completed or cancelled by user. It works for all the sensors.
///        It also display the logs related to cancel calibration on UI.
void SensorsComponentController::stopCalibration(SensorsComponentController::StopCalibrationCode code)
{
    emit setAllCalButtonsEnabled(true);
    if (code == StopCalibrationSuccess) {
        resetInternalState();
        MavlinkAdapter::getInstance()->sendMavlinkMessage("COMPASS_LEARN", 0);
    }

    m_waitingForCancel = false;
    emit waitingForCancelChanged();

    // handle the calibration cancel functionality.
    switch (code) {
    case StopCalibrationSuccess:
        emit resetStatusTextArea();
        emit calibrationComplete(m_calTypeInProgress);
        if (m_calTypeInProgress == CalTypeOnboardCompass)
        {
            emit magCalSuccessfullSignal();
            appendStatusLog("Compass calibrated requires reboot.");
        }
        break;

    case StopCalibrationSuccessShowLog:
        emit calibrationComplete(m_calTypeInProgress);
        break;

    case StopCalibrationCancelled:
        emit resetStatusTextArea();
        hideAllCalAreas();
        break;

    default:
        // Assume failed
        hideAllCalAreas();
        appendStatusLog("Calibration failed");
        break;
    }
    m_calTypeInProgress = CalTypeNone;
}

void SensorsComponentController::updateAndEmitShowOrientationCalArea(bool show)
{
    m_showOrientationCalArea = show;
    emit showOrientationCalAreaChanged();
}

void SensorsComponentController::hideAllCalAreas(void)
{
    updateAndEmitShowOrientationCalArea(false);
}

/// @brief This function is handle the clicked event of next button. It is used to send the mavlink message to the device
///        that next button is clicked. Its mainly used in accelerometer calibration.
void SensorsComponentController::nextClicked(void)
{
    mavlink_message_t       msg;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];
    mavlink_msg_command_ack_pack_chan(MySerialPort::getInstance()->m_MSID,
                                      MySerialPort::getInstance()->getComponentID(),
                                      MySerialPort::getInstance()->getMavLinkChannel(),&msg,
                                      0,1,
                                      0,    // progress
                                      0,    // result_param2
                                      0,    // target_system
                                      0);   // target_component);
    len = mavlink_msg_to_send_buffer(buf, &msg);
    MySerialPort::getInstance()->write((char *)buf, len);

    if (m_calTypeInProgress == CalTypeLevelHorizon) {
        stopCalibration(StopCalibrationSuccess);
        emit levelHorizonCompletedSignal();
    }
}

/// @brief This function is handle the clicked event of cancel button. It will send the calibration cencel message to device through mavlink protocol.
///         This function will handle the calibration cancel message for all sensors.
void SensorsComponentController::cancelCalibration(void)
{
    m_cancelButton->setEnabled(false);

    if (m_calTypeInProgress == CalTypeOffboardCompass) {
        m_waitingForCancel = true;
        emit waitingForCancelChanged();
        m_compassCal.cancelCalibration();
    }
    else if (m_calTypeInProgress == CalTypeOnboardCompass) {
        cancelCompassCalibration();
        emit magCalFailedSignal();
        stopCalibration(StopCalibrationCancelled);
        appendStatusLog("Compass calibration cancel");
    }
    else  if (m_calTypeInProgress == CalTypeLevelHorizon) {
        m_waitingForCancel = true;
        stopCalibration(StopCalibrationCancelled);
        emit cancleLevelHorizonCalibrationSignal();
        appendStatusLog("Level horizon calibration cancel");

    }
    else {
        m_waitingForCancel = true;
        emit waitingForCancelChanged();
        // The firmware doesn't always allow us to cancel calibration. The best we can do is wait
        // for it to timeout.
        m_uas.stopCalibration();
    }
    disconnectSignals();
}

/// @brief This is a public slot that connects on mavlinkCommandResult signal. This slot will handle the functionality of
///        start the calibration of onboard compass. it first read the id of compass which is currently in use and then start
///        calibration message is sent for available compass.
void SensorsComponentController::mavlinkCommandResult(int command, int result)
{
    //qDebug()<<" command "<<command<<"MAV_CMD_DO_CANCEL_MAG_CAL "<<MAV_CMD_DO_CANCEL_MAG_CAL;
    if(command == MAV_CMD_DO_CANCEL_MAG_CAL)
    {
        disconnect(m_serialPort, &MySerialPort::mavlinkCommandResult,
                   this, &SensorsComponentController::mavlinkCommandResult);

        //qDebug()<<"MAV_RESULT_ACCEPTED : "<<MAV_RESULT_ACCEPTED<<"result "<<result;
        if(result == MAV_RESULT_ACCEPTED)
        {
            m_calTypeInProgress = CalTypeOnboardCompass;
            m_rgCompassCalProgress[0] = 0;
            m_rgCompassCalProgress[1] = 0;
            m_rgCompassCalProgress[2] = 0;
            m_rgCompassCalComplete[0] = false;
            m_rgCompassCalComplete[1] = false;
            m_rgCompassCalComplete[2] = false;

            startLogCalibration();
            uint8_t compassBits = 0;
            float compassDevId;
            float compassUse;
            float compassDevId2;
            float compassUse2;
            float compassDevId3;
            float compassUse3;

            // read compass id which is currently in use.
            m_readParameter.readFromDatabase("COMPASS_DEV_ID");
            compassDevId = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_USE");
            compassUse = m_readParameter.getParamValue();

            m_readParameter.readFromDatabase("COMPASS_DEV_ID2");
            compassDevId2 = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_USE2");
            compassUse2 = m_readParameter.getParamValue();

            m_readParameter.readFromDatabase("COMPASS_DEV_ID3");
            compassDevId3 = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_USE3");
            compassUse3 = m_readParameter.getParamValue();

            if(compassDevId > 0 && compassUse == 1)
            {
                compassBits |= 1 << 0;
            }
            else {
                m_rgCompassCalComplete[0] = true;
                m_rgCompassCalSucceeded[0] = true;
                m_rgCompassCalFitness[0] = 0;
            }

            if(compassDevId2 > 0 && compassUse2 == 1)
            {
                compassBits |= 1 << 1;
            }
            else {
                m_rgCompassCalComplete[1] = true;
                m_rgCompassCalSucceeded[1] = true;
                m_rgCompassCalFitness[1] = 0;
            }

            if(compassDevId3 > 0 && compassUse3 == 1)
            {
                compassBits |= 1 << 2;
            }
            else {
                m_rgCompassCalComplete[2] = true;
                m_rgCompassCalSucceeded[2] = true;
                m_rgCompassCalFitness[2] = 0;
            }

            float compassCalFit;
            Q_UNUSED(compassCalFit);
            m_readParameter.readFromDatabase(m_compassCalFitnessParam);
            compassCalFit = m_readParameter.getParamValue();
            m_restoreCompassCalFitness = true;
            //  appendStatusLog(tr("Rotate the vehicle randomly around all axes."));

            // Send start compass calibration message
            mavlink_message_t msg;
            uint16_t len;
            uint8_t buf[MAVLINK_MAX_PACKET_LEN];

            mavlink_msg_command_long_pack_chan(MySerialPort::getInstance()->m_MSID,
                                               MySerialPort::getInstance()->getComponentID(),
                                               MySerialPort::getInstance()->getMavLinkChannel(),
                                               &msg,
                                               1,
                                               1,   // target component
                                               MAV_CMD_DO_START_MAG_CAL,    // command id
                                               0,                                // 0=first transmission of command
                                               compassBits,                          // gyro cal
                                               0,                           // mag cal
                                               1,                      // ground pressure
                                               0,                         // radio cal
                                               0,                         // accel cal
                                               0,                      // PX4: airspeed cal, ArduPilot: compass mot
                                               0);

            len = mavlink_msg_to_send_buffer(buf, &msg);
            MySerialPort::getInstance()->write((char *)buf, len);

            //appendStatusLog(tr("Compass Calibration Running......"));
        }
        else {
            // Onboard mag cal is not supported
            m_compassCal.startCalibration();
        }
    }
    else if (command == MAV_CMD_DO_START_MAG_CAL && result != MAV_RESULT_ACCEPTED)
    {
      //  qDebug() << "Restore previous settings";
        //restorePreviousCompassCalFitness();
    }
}

/// @brief This function will return that compass setup is needed or not.
/// @return if it return true then compass setup is required else not required.
bool SensorsComponentController::compassSetupNeeded(void) const
{
    return m_sensorsComponent->compassSetupNeeded();
}

/// @brief This function is used to send the cancel compass calibration message using MAVLink protocol.
///        It will also reconnect the mavlinkcommandResult signal.
void SensorsComponentController::cancelCompassCalibration()
{
    mavlink_message_t msg;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];

    mavlink_msg_command_long_pack_chan(MySerialPort::getInstance()->m_MSID,
                                       MySerialPort::getInstance()->getComponentID(),
                                       MySerialPort::getInstance()->getMavLinkChannel(),
                                       &msg,
                                       1,
                                       1,   // target component
                                       MAV_CMD_DO_CANCEL_MAG_CAL,    // command id
                                       0,                                // 0=first transmission of command
                                       0,                          // gyro cal
                                       0,                           // mag cal
                                       0,                      // ground pressure
                                       0,                         // radio cal
                                       0,                         // accel cal
                                       0,                      // PX4: airspeed cal, ArduPilot: compass mot
                                       0);

    len = mavlink_msg_to_send_buffer(buf, &msg);
    MySerialPort::getInstance()->write((char *)buf, len);

    connect(m_serialPort, &MySerialPort::mavlinkCommandResult,
            this, &SensorsComponentController::mavlinkCommandResult,Qt::UniqueConnection);
}

/// @brief This function will return that accelerometer setup is needed or not.
/// @return if it return true then accelerometer setup is required else not required.
bool SensorsComponentController::accelSetupNeeded(void) const
{
    return m_sensorsComponent->accelSetupNeeded();
}

/// @brief This function is used to start the Accelerometer calibration. It will send the mavlink message to start the accelerometer calibration.
void SensorsComponentController::calibrateAccel(void)
{
    connectSignals();
    m_calTypeInProgress = CalTypeAccel;
    startLogCalibration();
    m_uas.startCalibration(UAS::StartCalibrationAccel);
}

/// @brief This function is used to start the compass calibration. It will send the mavlink message to start the compass calibration.
void SensorsComponentController::calibrateCompass(void)
{
    connectSignals();
    cancelCompassCalibration();
}

/// @brief This function is used to start the level horizon calibration. It will send the mavlink message to start the level horizon sensor calibration.
void SensorsComponentController::calibratelevelHorizon(void)
{
    connectSignals();
    m_calTypeInProgress = CalTypeLevelHorizon;
    startLogCalibration();
    appendStatusLog(tr("Hold the vehicle in its level flight position."));
    emit updtLevlImage();
    m_uas.startCalibration(UAS::StartCalibrationLevel);
}

/// @brief This is a public slot used to handle the result related to level horizon calibration.
void SensorsComponentController::handleLevelHorizonMessage(int command, int result)
{
    Q_UNUSED(command);

    if(m_calTypeInProgress == CalTypeLevelHorizon)
    {
        if(result == 0)
        {
            appendStatusLog("Level Horizon Completed");
            emit updtLevlImage();
            emit levelHorizonCompletedSignal();
        }
        else{
            appendStatusLog("Please hold the vehicle in its level flight position and click on Calibrate button");
            emit updtLevlImage();
        }
    }
}

/// @brief This function is used to start the pressure calibration. It will send the mavlink message to start the pressure calibration.
void SensorsComponentController::calibratePressure(void)
{
    connectSignals();
    m_calTypeInProgress = CalTypePressure;
    startLogCalibration();
    appendStatusLog(tr("Requesting pressure calibration..."));
    m_uas.startCalibration(UAS::StartCalibrationPressure);
}

/// @brief This is public slot used to handle the response coming from device when calibration is in progress.
/// @param severity coming from status text message
/// @param text message coming from status text message
void SensorsComponentController::handleStatusTextMessage(int severity, QString text)
{
    Q_UNUSED(severity);
  //  qDebug()<<"handleStatusTextMessage without filter :: "<<text;
    if(!text.contains("PreArm:") && !text.contains("EKF"))
        // if(!text.contains("EKF"))
    {
        if(text == "Initialising ArduPilot" || text == "Place vehicle level and press any key." ||text == "Place vehicle on its LEFT side and press any key."||text == "Place vehicle on its RIGHT side and press any key."||
            text == "Place vehicle nose DOWN and press any key."||text == "Place vehicle nose UP and press any key." ||text == "Place vehicle on its BACK and press any key."||text == "eg" || text == "deg" || text == "iomcu_fail"){
            emit leftStart();
        }
        else if(text == "Calibration FAILED"){
            emit calibrationFailed();
        }

        if(text=="Hold the vehicle in its level flight position."){
            emit updtLevlImage();
        }
        else if(text=="Initialising ArduPilot" || text=="trim over maximum of 10 degrees"){
            emit updtLevlImage();
        }
        else if(text.contains("Level Horizon Completed")){
            emit updtLevlImage();
        }
        else if(text.contains("Trim OK:")){
            emit updtLevlImage();
        }

        //___________Pressure Callibration--------

        else if(text=="Requesting pressure calibration..."){
            emit updatePressrImage();
        }
        else if(text=="Updating barometer calibration"){
            emit updatePressrImage();
        }
        else if(text=="Barometer calibration complete"){
            emit updatePressrImage();
        }

        if(text == "Place vehicle level and press any key."){
            emit levelMsgStart();
        }
        else if(text == "Place vehicle on its LEFT side and press any key."){
            emit leftMsgStart();
        }
        else if(text == "Place vehicle on its RIGHT side and press any key."){
            emit rightMsgStart();
        }
        else if(text == "Place vehicle nose DOWN and press any key."){
            emit downMsgStart();
        }
        else if(text == "Place vehicle nose UP and press any key."){
            emit upMsgStart();
        }
        else if(text == "Place vehicle on its BACK and press any key."){
            emit backMsgStart();
        }
        else if(text == "Initialising ArduPilot" || text == "eg" || text == "deg" ){
            emit emptyImage();
        }
       // qDebug()<<"handleStatusTextMessage :: "<<text;

        QString originalMessageText = text;
        text = text.toLower();
        if (m_calTypeInProgress == CalTypeAccel) {
            if (text == QStringLiteral("place vehicle level and press any key.")) {
                startVisualCalibration();
                // Reset all progress indication
                m_orientationCalDownSideDone = false;
                m_orientationCalUpsideDownSideDone = false;
                m_orientationCalLeftSideDone = false;
                m_orientationCalRightSideDone = false;
                m_orientationCalTailDownSideDone = false;
                m_orientationCalNoseDownSideDone = false;
                m_orientationCalDownSideInProgress = false;
                m_orientationCalUpsideDownSideInProgress = false;
                m_orientationCalLeftSideInProgress = false;
                m_orientationCalRightSideInProgress = false;
                m_orientationCalNoseDownSideInProgress = false;
                m_orientationCalTailDownSideInProgress = false;

                // Reset all visibility
                m_orientationCalDownSideVisible = false;
                m_orientationCalUpsideDownSideVisible = false;
                m_orientationCalLeftSideVisible = false;
                m_orientationCalRightSideVisible = false;
                m_orientationCalTailDownSideVisible = false;
                m_orientationCalNoseDownSideVisible = false;

                m_calTypeInProgress = CalTypeAccel;
                m_orientationCalDownSideVisible = true;
                m_orientationCalUpsideDownSideVisible = true;
                m_orientationCalLeftSideVisible = true;
                m_orientationCalRightSideVisible = true;
                m_orientationCalTailDownSideVisible = true;
                m_orientationCalNoseDownSideVisible = true;

                emit orientationCalSidesDoneChanged();
                emit orientationCalSidesVisibleChanged();
                emit orientationCalSidesInProgressChanged();
                updateAndEmitShowOrientationCalArea(true);
            }
            QString placeVehicle("place vehicle ");
            if (m_calTypeInProgress == CalTypeAccel && text.startsWith(placeVehicle))
            {
                text = text.right(text.length() - placeVehicle.length());
                if (text.startsWith("level")) {
                    m_orientationCalDownSideInProgress = true;
                    //m_nextButton->setEnabled(true);
                }
                else if (text.startsWith("on its left"))
                {
                    m_orientationCalDownSideDone =       true;
                    m_orientationCalDownSideInProgress = false;
                    m_orientationCalLeftSideInProgress = true;
                    //m_progressBar->setProperty("value", (qreal)(17 / 100.0));
                }
                else if (text.startsWith("on its right"))
                {
                    m_orientationCalLeftSideDone =       true;
                    m_orientationCalLeftSideInProgress = false;
                    m_orientationCalRightSideInProgress = true;
                    //m_progressBar->setProperty("value", (qreal)(34 / 100.0));
                }
                else if (text.startsWith("nose down"))
                {
                    m_orientationCalRightSideDone =       true;
                    m_orientationCalRightSideInProgress = false;
                    m_orientationCalNoseDownSideInProgress = true;
                    //m_progressBar->setProperty("value", (qreal)(51 / 100.0));
                }
                else if (text.startsWith("nose up"))
                {
                    m_orientationCalNoseDownSideDone =       true;
                    m_orientationCalNoseDownSideInProgress = false;
                    m_orientationCalTailDownSideInProgress = true;
                    //m_progressBar->setProperty("value", (qreal)(68 / 100.0));
                }
                else if (text.startsWith("on its back")) {
                    m_orientationCalTailDownSideDone =       true;
                    m_orientationCalTailDownSideInProgress = false;
                    m_orientationCalUpsideDownSideInProgress = true;
                    //m_progressBar->setProperty("value", (qreal)(85 / 100.0));
                }

                emit orientationCalSidesDoneChanged();
                emit orientationCalSidesInProgressChanged();
                emit orientationCalSidesRotateChanged();
            }
        }

        appendStatusLog(originalMessageText.replace("any", "Next"));
        //qDebug() << originalMessageText << severity;

        if (text.contains(QLatin1String("calibration successful"))) {
            stopCalibration(StopCalibrationSuccess);
            emit accelCalSuccessfullSignal();
            appendStatusLog("Accels calibrated requires reboot.");
            disconnectSignals();
            return;
        }

        if (text.startsWith(QStringLiteral("calibration cancelled"))) {
            stopCalibration(m_waitingForCancel ? StopCalibrationCancelled : StopCalibrationFailed);
            emit accelCalCancelSignal();
            disconnectSignals();
            return;
        }

        if (text.startsWith(QStringLiteral("calibration failed"))) {
            stopCalibration(StopCalibrationFailed);
            emit accelCalFailedSignal();
            disconnectSignals();
            return;
        }

        if( m_calTypeInProgress == CalTypePressure){
          //  qDebug()<<"Pressure Cal Text ::"<<text;
            if(text.startsWith(QStringLiteral("barometer calibration complete")))
            {
               // qDebug()<<"Pressure Cal message Inside loop ::"<<text;
                emit pressureCalCompletedSignal();
                disconnectSignals();
            }
        }

        if(m_calTypeInProgress == CalTypeOnboardCompass)
        {
           qDebug()<<"Compass Cal message :: "<<text;
            if(text.startsWith(QStringLiteral("Mag(0) good orientation")) || text.startsWith(QStringLiteral("Mag(1) good orientation"))
                    || text.startsWith(QStringLiteral("Mag(2) good orientation")))
            {
                appendStatusLog(text);
                emit magCalSuccessfullSignal();
                appendStatusLog("Compass Calibration requires reboot");
                disconnectSignals();
            }
            if(text.startsWith(QStringLiteral("mag(0) internal bad orientation")) || text.startsWith(QStringLiteral("mag(1) internal bad orientation"))
                    || text.startsWith(QStringLiteral("mag(2) internal bad orientation")))
            {
              //  qDebug()<<"Compass Cal message Inside loop ::"<<text;
                emit magCalFailedSignal();
                disconnectSignals();
            }
        }
    }
}

/// @brief This function used to send reboot vehicle command to the device using MAVLink protocol.
///         After accelerometer and compass calibration user have to reboot the device to reload the parameters.
///         It will autoconnect the device after reboot.
void SensorsComponentController::rebootVehicle()
{
    disconnectSignals();
    autoDisconnect = true;

    mavlink_message_t       msg;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];

    SettingsHandler::getInstance()->setManualRebootFlag(1);
    mavlink_msg_command_long_pack_chan(MySerialPort::getInstance()->m_MSID,
                                       MySerialPort::getInstance()->getComponentID(),
                                       MySerialPort::getInstance()->getMavLinkChannel(),
                                       &msg,
                                       1,
                                       1,
                                       MAV_CMD_PREFLIGHT_REBOOT_SHUTDOWN,
                                       0,
                                       1,
                                       0,
                                       0,
                                       0,
                                       0,
                                       0,
                                       0);

    len = mavlink_msg_to_send_buffer(buf, &msg);
    MySerialPort::getInstance()->write((char *)buf, len);
//    MySerialPort::getInstance()->autoConnect();
}
