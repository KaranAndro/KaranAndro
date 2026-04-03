import QtQuick 2.0
import QtQuick.Controls 2.5
import SensorComponentControllerLib 1.0
import SerialPortLib 1.0
//import SerialPortSettingsLib 1.0
import QtQuick.Controls 2.12
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import "././"
import "../../../GenericComp"
import QtQuick.Dialogs 1.1
import QtGraphicalEffects 1.12

Rectangle {
    id: accelCalItem
    objectName: qsTr("AccelCalWindow")
    height: StyleGlobalConsts.getRectHeight() *0.49//*0.891
    width: StyleGlobalConsts.getRectWidth() * 1.4
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property string calibrateText: LocalStrings.getLocalTextValue("calibrateAccText")
    readonly property string gyroHelp: LocalStrings.getLocalTextValue("gyroHelp")
    readonly property string accelHelp: LocalStrings.getLocalTextValue("accelHelp")

    readonly property int calTypeCompass:  1   ///< Calibrate compass
    readonly property int calTypeAccel:    2   ///< Calibrate accel
    readonly property int calTypeSet:      3   ///< Set orientations only
    property int imageChanger :0

    SensorComponentController{
        id:                         controller

        onCalibrationComplete: {
            switch (calType) {
            case SensorComponentController.CalTypeAccel:
                calibrationLabelText.text = LocalStrings.getLocalTextValue("aceelCompleteMessage")
                calibrationLabelText.color = StyleGlobalConsts.getThemeColor()
                break
            case SensorComponentController.CalTypeOffboardCompass:
                calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCompleteMessage")
                calibrationLabelText.color = StyleGlobalConsts.getThemeColor()
                break
            case SensorComponentController.CalTypeOnboardCompass:
                calibrationLabelText.text = LocalStrings.getLocalTextValue("calibrationCompleted")
                calibrationLabelText.color = StyleGlobalConsts.getThemeColor()
                break
            }

        }
    }

    Accelerometer{
        id:accelroId
        visible: false
    }


    function refresh(){
        if(focus){
            calibrationLabelText.color = StyleGlobalConsts.getTextSecondaryColor()
            if (controller.accelSetupNeeded === true) {
                calibrationLabelText.text = LocalStrings.getLocalTextValue("accelCalReq")
                calibrationLabelText.color = StyleGlobalConsts.redColor()
            }
            else{
                calibrationLabelText.text = LocalStrings.getLocalTextValue("accelCalReady")
                calibrationLabelText.color = StyleGlobalConsts.getThemeColor()
            }
        }
    }

    KeyNavigation.tab: calibrateButton
    Keys.onReleased: {
        if(event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
        {
            calibrateButton.color = StyleGlobalConsts.getThemeColor()
        }
    }
    Rectangle
    {
        id: accelCalRect
        visible: true
        height: StyleGlobalConsts.getRectHeight() *0.49
        width: StyleGlobalConsts.getRectWidth() * 1.4
        anchors.top: accelCalItem.top
        anchors.topMargin: parent.height*0.2
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1
        Label{
            id: calibrationLabelText
            anchors.top: accelCalRect.top
            anchors.topMargin: accelCalRect.width * 0.055
            anchors.horizontalCenter: parent.horizontalCenter
            text: LocalStrings.getLocalTextValue("accCalibration")
            font.weight: "Bold"
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize:  StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getTabbarSelectedTxtColor()
        }

        Label{
            id: detailsLabel
            anchors.top: calibrationLabelText.bottom
            anchors.topMargin: accelCalRect.width * 0.043
            anchors.horizontalCenter: parent.horizontalCenter
            text: LocalStrings.getLocalTextValue("followInstr")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getButtonBorderColor();
        }

        Label{
            id: statusLabel
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: accelCalRect.top
            anchors.topMargin: accelCalRect.width * 0.132
            text: LocalStrings.getLocalTextValue("calibrateAccText")
            color: StyleGlobalConsts.getButtonBorderColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
        }

        GenericRoundButton{
            id: calibrateButton
            anchors.top: detailsLabel.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.09
            anchors.horizontalCenter: parent.horizontalCenter
            isActive: true
            textBtn:LocalStrings.getLocalTextValue("calibrate")
            onClicked: {
               accelroId.acceleroShow()

            }
        }
    }

    Connections{
        target: controller
        onAccelCalSuccessfullSignal:{
            calibrationLabelText.text = LocalStrings.getLocalTextValue("accelCalReady")
            calibrationLabelText.color = StyleGlobalConsts.getThemeColor()
        }
        onAccelCalCancelSignal:{
            calibrationLabelText.text = LocalStrings.getLocalTextValue("accCalibration")
            calibrationLabelText.color = StyleGlobalConsts.redColor()
        }
        onAccelCalFailedSignal:{
            calibrationLabelText.text = LocalStrings.getLocalTextValue("accCalibrationFail")
            calibrationLabelText.color = StyleGlobalConsts.redColor()
        }
        onAccelTextAppendSignal:{
            imageChanger++
        }
    }
}
