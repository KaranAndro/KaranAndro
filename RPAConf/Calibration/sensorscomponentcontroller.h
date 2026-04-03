/*
 * sensorcomponentController.h
 *
 *  Created on: 24-Aug-2019
 *  Author: Hemant Suryawanshi
 *  e_mail: hemant.suryawanshi@pdrl.in
 *  Description : SensorComponentController class is responsible to handle all the operations related to the sensors.
 *                It handles the calibration of Compass sensor, Accelerometer sensor, Pressure sensor and Level horizon sensor.
 *   Copyright: PDRL@2019
 */


#ifndef SENSORSCOMPONENTCONTROLLER_H
#define SENSORSCOMPONENTCONTROLLER_H

#include <QObject>
#include <RPAConf/Calibration/sensorscomponent.h>
#include <QQmlProperty>
#include <QQuickItem>
#include <RPAConf/Calibration/uas.h>
#include <RPAConf/Calibration/Compass/compasscal.h>
#include <VehicleManager/CommLink/myserialport.h>
#include <VehicleManager/CommLink/readdatabase.h>

class SensorsComponentController : public QObject
{
    Q_OBJECT
public:
    explicit SensorsComponentController(QObject *parent = nullptr);

    Q_PROPERTY(QQuickItem* statusLog MEMBER m_statusLog)
    Q_PROPERTY(QQuickItem* progressBar MEMBER m_progressBar)

    Q_PROPERTY(QQuickItem* nextButton MEMBER m_nextButton)
    Q_PROPERTY(QQuickItem* cancelButton MEMBER m_cancelButton)
    Q_PROPERTY(QQuickItem* orientationCalAreaHelpText MEMBER m_orientationCalAreaHelpText)

    Q_PROPERTY(bool compassSetupNeeded  READ compassSetupNeeded NOTIFY setupNeededChanged)
    Q_PROPERTY(bool accelSetupNeeded    READ accelSetupNeeded   NOTIFY setupNeededChanged)

    Q_PROPERTY(bool showOrientationCalArea MEMBER m_showOrientationCalArea NOTIFY showOrientationCalAreaChanged)

    Q_PROPERTY(bool orientationCalDownSideDone MEMBER m_orientationCalDownSideDone NOTIFY orientationCalSidesDoneChanged)
    Q_PROPERTY(bool orientationCalUpsideDownSideDone MEMBER m_orientationCalUpsideDownSideDone NOTIFY orientationCalSidesDoneChanged)
    Q_PROPERTY(bool orientationCalLeftSideDone MEMBER m_orientationCalLeftSideDone NOTIFY orientationCalSidesDoneChanged)
    Q_PROPERTY(bool orientationCalRightSideDone MEMBER m_orientationCalRightSideDone NOTIFY orientationCalSidesDoneChanged)
    Q_PROPERTY(bool orientationCalNoseDownSideDone MEMBER m_orientationCalNoseDownSideDone NOTIFY orientationCalSidesDoneChanged)
    Q_PROPERTY(bool orientationCalTailDownSideDone MEMBER m_orientationCalTailDownSideDone NOTIFY orientationCalSidesDoneChanged)

    Q_PROPERTY(bool orientationCalDownSideVisible MEMBER m_orientationCalDownSideVisible NOTIFY orientationCalSidesVisibleChanged)
    Q_PROPERTY(bool orientationCalUpsideDownSideVisible MEMBER m_orientationCalUpsideDownSideVisible NOTIFY orientationCalSidesVisibleChanged)
    Q_PROPERTY(bool orientationCalLeftSideVisible MEMBER m_orientationCalLeftSideVisible NOTIFY orientationCalSidesVisibleChanged)
    Q_PROPERTY(bool orientationCalRightSideVisible MEMBER m_orientationCalRightSideVisible NOTIFY orientationCalSidesVisibleChanged)
    Q_PROPERTY(bool orientationCalNoseDownSideVisible MEMBER m_orientationCalNoseDownSideVisible NOTIFY orientationCalSidesVisibleChanged)
    Q_PROPERTY(bool orientationCalTailDownSideVisible MEMBER m_orientationCalTailDownSideVisible NOTIFY orientationCalSidesVisibleChanged)

    Q_PROPERTY(bool orientationCalDownSideInProgress MEMBER m_orientationCalDownSideInProgress NOTIFY orientationCalSidesInProgressChanged)
    Q_PROPERTY(bool orientationCalUpsideDownSideInProgress MEMBER m_orientationCalUpsideDownSideInProgress NOTIFY orientationCalSidesInProgressChanged)
    Q_PROPERTY(bool orientationCalLeftSideInProgress MEMBER m_orientationCalLeftSideInProgress NOTIFY orientationCalSidesInProgressChanged)
    Q_PROPERTY(bool orientationCalRightSideInProgress MEMBER m_orientationCalRightSideInProgress NOTIFY orientationCalSidesInProgressChanged)
    Q_PROPERTY(bool orientationCalNoseDownSideInProgress MEMBER m_orientationCalNoseDownSideInProgress NOTIFY orientationCalSidesInProgressChanged)
    Q_PROPERTY(bool orientationCalTailDownSideInProgress MEMBER m_orientationCalTailDownSideInProgress NOTIFY orientationCalSidesInProgressChanged)

    Q_PROPERTY(bool orientationCalDownSideRotate MEMBER m_orientationCalDownSideRotate NOTIFY orientationCalSidesRotateChanged)
    Q_PROPERTY(bool orientationCalUpsideDownSideRotate MEMBER m_orientationCalUpsideDownSideRotate NOTIFY orientationCalSidesRotateChanged)
    Q_PROPERTY(bool orientationCalLeftSideRotate MEMBER m_orientationCalLeftSideRotate NOTIFY orientationCalSidesRotateChanged)
    Q_PROPERTY(bool orientationCalRightSideRotate MEMBER m_orientationCalRightSideRotate NOTIFY orientationCalSidesRotateChanged)
    Q_PROPERTY(bool orientationCalNoseDownSideRotate MEMBER m_orientationCalNoseDownSideRotate NOTIFY orientationCalSidesRotateChanged)
    Q_PROPERTY(bool orientationCalTailDownSideRotate MEMBER m_orientationCalTailDownSideRotate NOTIFY orientationCalSidesRotateChanged)

    Q_PROPERTY(bool waitingForCancel MEMBER m_waitingForCancel NOTIFY waitingForCancelChanged)

    Q_PROPERTY(bool compass1CalSucceeded READ compass1CalSucceeded NOTIFY compass1CalSucceededChanged)
    Q_PROPERTY(bool compass2CalSucceeded READ compass2CalSucceeded NOTIFY compass2CalSucceededChanged)
    Q_PROPERTY(bool compass3CalSucceeded READ compass3CalSucceeded NOTIFY compass3CalSucceededChanged)

    Q_PROPERTY(double compass1CalFitness READ compass1CalFitness NOTIFY compass1CalFitnessChanged)
    Q_PROPERTY(double compass2CalFitness READ compass2CalFitness NOTIFY compass2CalFitnessChanged)
    Q_PROPERTY(double compass3CalFitness READ compass3CalFitness NOTIFY compass3CalFitnessChanged)


    bool compassSetupNeeded(void) const;
    bool accelSetupNeeded(void) const;

    typedef enum {
        CalTypeAccel,
        CalTypeOnboardCompass,
        CalTypeOffboardCompass,
        CalTypeLevelHorizon,
        CalTypePressure,
        CalTypeNone
    } CalType;
    Q_ENUM(CalType)

    enum StopCalibrationCode {
        StopCalibrationSuccess,
        StopCalibrationSuccessShowLog,
        StopCalibrationFailed,
        StopCalibrationCancelled
    };

    bool compass1CalSucceeded(void) const { return m_rgCompassCalSucceeded[0]; }
    bool compass2CalSucceeded(void) const { return m_rgCompassCalSucceeded[1]; }
    bool compass3CalSucceeded(void) const { return m_rgCompassCalSucceeded[2]; }

    double compass1CalFitness(void) const { return m_rgCompassCalFitness[0]; }
    double compass2CalFitness(void) const { return m_rgCompassCalFitness[1]; }
    double compass3CalFitness(void) const { return m_rgCompassCalFitness[2]; }

    void connectSignals();
    void disconnectSignals();
signals:
    void showGyroCalAreaChanged(void);
    void showOrientationCalAreaChanged(void);
    void orientationCalSidesDoneChanged(void);
    void orientationCalSidesVisibleChanged(void);
    void orientationCalSidesInProgressChanged(void);
    void orientationCalSidesRotateChanged(void);
    void resetStatusTextArea(void);
    void waitingForCancelChanged(void);
    void setupNeededChanged(void);
    void calibrationComplete(CalType calType);
    void compass1CalSucceededChanged(bool compass1CalSucceeded);
    void compass2CalSucceededChanged(bool compass2CalSucceeded);
    void compass3CalSucceededChanged(bool compass3CalSucceeded);
    void compass1CalFitnessChanged(double compass1CalFitness);
    void compass2CalFitnessChanged(double compass2CalFitness);
    void compass3CalFitnessChanged(double compass3CalFitness);
    void setAllCalButtonsEnabled(bool enabled);

    void accelCalSuccessfullSignal();
    void accelCalFailedSignal();
    void accelCalCancelSignal();
    void magCalSuccessfullSignal();
    void magCalFailedSignal();
    void levelHorizonCompletedSignal();
    void pressureCalCompletedSignal();
    void accelTextAppendSignal();
    void cancleLevelHorizonCalibrationSignal();
    void updtLevlImage();
    void updatePressrImage();
    void leftStart();
    void rightStart();
    void calibrationFailed();
    void levelMsgStart();
    void leftMsgStart();
    void rightMsgStart();
    void downMsgStart();
    void upMsgStart();
    void backMsgStart();
    void emptyImage();


private slots:
    void handleStatusTextMessage(int severity, QString text);
    void mavlinkCommandResult(int command, int result);
    void handleLevelHorizonMessage(int command, int result);

private:
    QQuickItem* m_statusLog;
    QQuickItem* m_progressBar;
    QQuickItem* m_nextButton;
    QQuickItem* m_cancelButton;
    QQuickItem* m_orientationCalAreaHelpText;

    uint8_t m_rgCompassCalProgress[3];
    bool    m_rgCompassCalComplete[3];
    bool    m_rgCompassCalSucceeded[3];
    float   m_rgCompassCalFitness[3];

    bool m_orientationCalDownSideDone;
    bool m_orientationCalUpsideDownSideDone;
    bool m_orientationCalLeftSideDone;
    bool m_orientationCalRightSideDone;
    bool m_orientationCalNoseDownSideDone;
    bool m_orientationCalTailDownSideDone;

    bool m_orientationCalDownSideVisible;
    bool m_orientationCalUpsideDownSideVisible;
    bool m_orientationCalLeftSideVisible;
    bool m_orientationCalRightSideVisible;
    bool m_orientationCalNoseDownSideVisible;
    bool m_orientationCalTailDownSideVisible;

    bool m_orientationCalDownSideInProgress;
    bool m_orientationCalUpsideDownSideInProgress;
    bool m_orientationCalLeftSideInProgress;
    bool m_orientationCalRightSideInProgress;
    bool m_orientationCalNoseDownSideInProgress;
    bool m_orientationCalTailDownSideInProgress;

    bool m_orientationCalDownSideRotate;
    bool m_orientationCalUpsideDownSideRotate;
    bool m_orientationCalLeftSideRotate;
    bool m_orientationCalRightSideRotate;
    bool m_orientationCalNoseDownSideRotate;
    bool m_orientationCalTailDownSideRotate;

    QString m_sensorLogBuffer;
    bool m_showOrientationCalArea;
    CalType m_calTypeInProgress;
    bool m_waitingForCancel;
    bool autoDisconnect;
    bool m_restoreCompassCalFitness;
    float m_previousCompassCalFitness;
    static QString m_compassCalFitnessParam;

    UAS m_uas;
    CompassCal m_compassCal;
    MySerialPort* m_serialPort;
    ReadDatabase m_readParameter;
    SensorsComponent* m_sensorsComponent;

    static const int m_supportedFirmwareCalVersion = 2;

    void startLogCalibration(void);
    void startVisualCalibration(void);
    void appendStatusLog(const QString& text);
    void refreshParams(void);
    void hideAllCalAreas(void);
    void resetInternalState(void);
    void cancelCompassCalibration();
    void stopCalibration(StopCalibrationCode code);
    void updateAndEmitShowOrientationCalArea(bool show);

public slots:
    Q_INVOKABLE void calibrateAccel(void);
    Q_INVOKABLE void calibrateCompass(void);
    Q_INVOKABLE void calibratelevelHorizon(void);
    Q_INVOKABLE void calibratePressure(void);
    Q_INVOKABLE void cancelCalibration(void);
    Q_INVOKABLE void nextClicked(void);
    Q_INVOKABLE void rebootVehicle();
};

#endif // SENSORSCOMPONENTCONTROLLER_H
