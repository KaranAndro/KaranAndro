import QtQuick 2.0
import QtQuick.Controls 2.5
import SensorComponentControllerLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import UIUpdaterLib 1.0
import QtQuick 2.12
import QtQuick.Window 2.12
import QtGraphicalEffects 1.12
import SetFlightParametersLib 1.0
import ReadDatabaseLib 1.0
import CompassSensorParametersLib 1.0
import "../../../GenericComp"
import "../../../"
import GCSLogsLib 1.0

Dialog {
    id: compassCalItem
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    anchors.centerIn: ApplicationWindow.overlay
    closePolicy: Popup.NoAutoClose
    property int imageChanger :0
    property int campassCalPercentage : 0
    property int lastCampassCalPercentage : 0

    /*Compass Configuration*/
    property double compassDeclinationAngle
    property int compassFitnessIndex
    property var compassDecVal;

    background: Rectangle
    {
        anchors.fill: parent
        color : StyleGlobalConsts.getTransparentColor()
    }

    SetFlightParameters
    {
        id : serialParamSettings
    }
    ReadDatabase
    {
        id: readdata

    }

    Connections{
        target: MySerialPort
        onParamDownloadSuccessfully:{
            if(controller.compassSetupNeeded === true)
            {
                calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalReq")
                calibrationLabelText.color = StyleGlobalConsts.redColor()
                rebootButton.visible = false
                calibrateButton.visible = true
            }
            else{
                calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalReady")
                calibrationLabelText.color = StyleGlobalConsts.getTabbarSelectedTxtColor()
                rebootButton.visible = false
                calibrateButton.visible = true
            }
        }}

    onFocusChanged: {
        if(focus)
        {
            sensorCalImgTimer.stop();
            calibrateButton.focus = true
            cancelButton.setActive(false)

            if(controller.compassSetupNeeded === true)
            {
                calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalReq")
                calibrationLabelText.color = StyleGlobalConsts.redColor()
            }
            else{
                calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalReady")
                calibrationLabelText.color =StyleGlobalConsts.getTabbarSelectedTxtColor()
            }
            calibrateButton.setActive(true)
        }
    }

    property string calibrateText: LocalStrings.getLocalTextValue("calibrateText")
    readonly property string compassHelp: LocalStrings.getLocalTextValue("compassHelp")
    property string compassCalStart : LocalStrings.getLocalTextValue("rotateVehicleAllAxes")
    property string compassCalRunning : LocalStrings.getLocalTextValue("compassCalibRun")
    property string compassCalCancel : LocalStrings.getLocalTextValue("compassCalibCancel")

    readonly property int calTypeCompass:  1   ///< Calibrate compass
    readonly property int calTypeAccel:    2   ///< Calibrate accel
    readonly property int calTypeSet:      3   ///< Set orientations only
    signal calibrationComplete();

    SensorComponentController{
        id:                         controller
        statusLog:                  statusLog
        onWaitingForCancelChanged: {
            if (controller.waitingForCancel) {
                statusLog.text = LocalStrings.getLocalTextValue("statusLog")
            }
        }

        onCalibrationComplete: {
            switch (calType) {
            case SensorComponentController.CalTypeAccel:
                statusLog.text = LocalStrings.getLocalTextValue("accelCalReady")
                calibrationLabelText.text = LocalStrings.getLocalTextValue("accelCalReady")
                calibrationLabelText.color = StyleGlobalConsts.redColor()
                sensorCalImgTimer.stop();
                break
            case SensorComponentController.CalTypeOffboardCompass:
                statusLog.text = LocalStrings.getLocalTextValue("compassCalReady")
                calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalReady")
                calibrationLabelText.color = StyleGlobalConsts.redColor()
                sensorCalImgTimer.stop();
                break
            case SensorComponentController.CalTypeOnboardCompass:
                statusLog.text  = LocalStrings.getLocalTextValue("compassCalReady")
                calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalReady")
                calibrationLabelText.color = StyleGlobalConsts.redColor()
                sensorCalImgTimer.stop();
                statusLog.text = LocalStrings.getLocalTextValue("compassCalRquired")
                break
            }
        }
    }

    MessageBox{
        id: compassConfMessage
        messageDescription:LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            compassConfMessage.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDetails:  LocalStrings.getLocalTextValue("ok")
        messageDescription:LocalStrings.getLocalTextValue("deviceNotConnectedMsg")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
            serialPortDialog.showSerialPort()

        }
        onCancelButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    MessageBox{
        id: compassDecValueMessage
        messageDescription: LocalStrings.getLocalTextValue("compassDeclanation")
        onOkButtonClickSignal: {
            compassDeclinationRect.textBoxText = ""
            compassDecValueMessage.hide()
        }
    }

    /*end msg box Compass Configuration*/


    function updated(){
        lastCampassCalPercentage = campassCalPercentage
        campassCalPercentage = UIUpdater.getMagCalPercentage()
        if(campassCalPercentage > 100)
            sensorCalImgTimer.stop()
        return campassCalPercentage+1 // Assuming this value is already within 0-100 range
    }


    Timer{
        id: sensorCalImgTimer
        interval: 500
        running: true
        repeat: true
        onTriggered: {
            lastCampassCalPercentage = campassCalPercentage
            campassCalPercentage = UIUpdater.getMagCalPercentage()
            if(campassCalPercentage === 99){
                campassCalPercentage = campassCalPercentage + 1
                calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalReady")
                calibrationLabelText.color = StyleGlobalConsts.getTabbarSelectedTxtColor()
                sensorCalImgTimer.stop()
                rebootButton.enabled = true
                rebootButton.opacity=1.0
            }

        }
    }

    Rectangle{
        id: compassRect
        visible: true
        width: StyleGlobalConsts.getRectWidth() * 0.86
        height: StyleGlobalConsts.getRectHeight() * 0.75//0.4407
        anchors.left: parent.left
        anchors.leftMargin: width * 0.88
        anchors.top: parent.top
        anchors.topMargin: height*0.4
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        radius: StyleGlobalConsts.getSwitchRadius() * 0.12

        Label{
            id: calibrationLabelText
            width: parent.width * 0.80
            height: parent.width * 0.03
            anchors.left : compassCalProgressBar.left
            anchors.top: compassRect.top
            anchors.topMargin: parent.width * 0.018
            text: LocalStrings.getLocalTextValue("calibrateCompass")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize:  StyleGlobalConsts.getRPASettingsLabelPixelSize()
            color: StyleGlobalConsts.getTabbarSelectedTxtColor()
        }

        GCSSeperator{
            id: popupSep
            width: parent.width
            anchors.top: parent.top
            anchors.topMargin: parent.width * 0.06
        }

        Label{
            id: calibrationLabels
            anchors.top: popupSep.bottom
            anchors.topMargin: parent.width * 0.035
            anchors.left : parent.left
            anchors.leftMargin : parent.width * 0.066
            text: currentCompassString
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color: StyleGlobalConsts.getButtonBorderColor()
        }

        GenericProgressBar{
            id: compassCalProgressBar
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: calibrationLabels.bottom
            anchors.topMargin: parent.width * 0.018
            // callAfterComplete:comp
            updateProgress:updated
            // cancelButton: cancelProgressBa
        }

        ScrollView{
            id: statusLabel
            width: parent.width * 0.8
            height: parent.height * 0.21
            anchors.left : parent.left
            anchors.leftMargin : parent.width * 0.06
            anchors.top: compassCalProgressBar.bottom
            anchors.topMargin: parent.width * 0.013
            ScrollBar.vertical.policy: ScrollBar.AlwaysOff
            TextArea{
                id: statusLog
                enabled: false
                text: calibrateText
                color: StyleGlobalConsts.getButtonBorderColor()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                font.letterSpacing: 0.15
                cursorPosition: length-1
                clip: true
            }
        }

        Rectangle{
            id:compassDroneRect
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin:parent.height * 0.26
            width:parent.width*0.25
            height:parent.height*0.32
            color:StyleGlobalConsts.getTransparentColor()
            Image{
                id:canvasImage
                anchors.fill:parent
                source: "qrc:/assets/HellaGCSTheme/compassDrone.png"
                fillMode: Image.PreserveAspectFit
                antialiasing: true
            }
        }

        Rectangle{
            id:compassRotationRect
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: compassDroneRect.bottom
            width:parent.width*0.1
            height:parent.height*0.15
            color:StyleGlobalConsts.getTransparentColor()

            Image{
                id:canvasImageRotation
                anchors.fill:parent
                source:"qrc:/assets/HellaGCSTheme/compassRotation.png"
                fillMode: Image.PreserveAspectFit
                antialiasing: true
            }
        }

        GenericRoundButton{
            id: calibrateButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.04
            anchors.right: compassCalProgressBar.right
            isActive: true
            textBtn: LocalStrings.getLocalTextValue("calibrate")
            onClicked: {
                rebootButton.enabled = false
                rebootButton.opacity=0.5
                compassCalProgressBar.start()
                statusLog.text = compassCalStart + "\n" + compassCalRunning
                calibrateButton.visible = false
                rebootButton.visible = true
                controller.calibrateCompass()
                campassCalPercentage = 0
                lastCampassCalPercentage = 0
                sensorCalImgTimer.start()
                calibrationLabelText.text = LocalStrings.getLocalTextValue("calibrationInProcess")
                calibrationLabelText.color = StyleGlobalConsts.getTabbarSelectedTxtColor()
            }
        }

        GenericRoundButton{
            id: cancelButton
            anchors.verticalCenter: calibrateButton.verticalCenter
            anchors.left: compassCalProgressBar.left
            //anchors.right: compassCalProgressBar.right
            isActive: true
            textBtn:LocalStrings.getLocalTextValue("cancel")
            onClicked: {
                if (sensorCalImgTimer.running) {
                    compassCalProgressBar.end()
                    statusLog.text = statusLog.text + "\n" + compassCalCancel
                    calibrateButton.visible = true
                    rebootButton.visible = false
                    controller.cancelCalibration()
                    sensorCalImgTimer.stop()
                    campassCalPercentage = 0
                    lastCampassCalPercentage = 0
                    calibrationLabelText.text = LocalStrings.getLocalTextValue("cancelCompCalibration")
                    calibrationLabelText.color = StyleGlobalConsts.redColor()
                    calibrateButton.setActive(true)
                    cancelButton.setActive(false)
                }
                else{
                    hide()
                }
            }
        }

        GenericRoundButton{
            id: rebootButton
            visible: false
            anchors.right: compassCalProgressBar.right
            anchors.verticalCenter: calibrateButton.verticalCenter
            isActive: true
            textBtn:LocalStrings.getLocalTextValue("reboot")
            onClicked: {
                controller.rebootVehicle()
                sensorCalImgTimer.stop()
                calibrationLabelText.text = LocalStrings.getLocalTextValue("rebootVehicle")
                calibrationLabelText.color = StyleGlobalConsts.getTabbarSelectedTxtColor()
                rebootButton.setActive(true)
                cancelButton.setActive(false)
            }
        }
    }

    function hide()
    {
        compassCalItem.visible = false
    }

    function show()
    {
        compassCalItem.visible = true
        sensorCalImgTimer.stop();
        calibrateButton.focus = true
        cancelButton.setActive(false)

        if(controller.compassSetupNeeded === true)
        {
            calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalReq")
            calibrationLabelText.color = StyleGlobalConsts.redColor()
        }
        else{
            calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalReady")
            calibrationLabelText.color = StyleGlobalConsts.getTabbarSelectedTxtColor()
        }
        calibrateButton.setActive(true)
    }

    Connections{
        target: controller
        onMagCalSuccessfullSignal:{
            calibrateButton.visible = true
            sensorCalImgTimer.stop()
            calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalReady")
            calibrationLabelText.color = StyleGlobalConsts.getTabbarSelectedTxtColor()
        }
        onMagCalFailedSignal:{
            calibrateButton.visible = true
            sensorCalImgTimer.stop();
            calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCalFail")
            calibrationLabelText.color = StyleGlobalConsts.redColor()
        }
    }
}
