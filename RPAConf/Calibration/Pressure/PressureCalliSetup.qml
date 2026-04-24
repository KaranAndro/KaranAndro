import QtQuick 2.0
import QtQuick.Controls 2.5
import SensorComponentControllerLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import "../../../GenericComp"
import "../../../"
import QtQuick.Dialogs 1.1
import QtGraphicalEffects 1.12


Rectangle {
    id: pressureCalItem
    height: StyleGlobalConsts.getRectHeight() *0.49//*0.891
    width: StyleGlobalConsts.getRectWidth() * 1.4
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property string calibrateText: LocalStrings.getLocalTextValue("pressureCalibrate")
    PressureCalibrationWindow{
        id:pressrCalbObj
    }

    function refresh(){

    }

    Rectangle
    {
        id: pressureCalRect
        visible: true
        height: StyleGlobalConsts.getRectHeight() *0.49
        width: StyleGlobalConsts.getRectWidth() * 1.4
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1
        Label{
            id: calibrationLabelText
            anchors.top: pressureCalRect.top
            anchors.topMargin: pressureCalRect.width * 0.055
            anchors.horizontalCenter: parent.horizontalCenter
            text:LocalStrings.getLocalTextValue("calPres")
            font.weight: "Bold"
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize:  StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getTabbarSelectedTxtColor()
        }

        Label{
            id: detailsLabel
            anchors.top: calibrationLabelText.bottom
            anchors.topMargin: pressureCalRect.width * 0.043
            anchors.horizontalCenter: parent.horizontalCenter
            text: LocalStrings.getLocalTextValue("followInstr")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getButtonBorderColor();
        }

        Label{
            id: statusLabel
            anchors.top: pressureCalRect.top
            anchors.topMargin: pressureCalRect.width * 0.132
            anchors.horizontalCenter: parent.horizontalCenter
            text: LocalStrings.getLocalTextValue("pressureCalibrate")
            color: StyleGlobalConsts.getButtonBorderColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()//16
        }

        GenericRoundButton{
            id: calibrateButton
            anchors.top: detailsLabel.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.09
            anchors.horizontalCenter: parent.horizontalCenter
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("calibrate")
            onClicked: {
                pressrCalbObj.prssurValue()
                calibrationLabelText.text = LocalStrings.getLocalTextValue("calibratingLevelHor")
                calibrationLabelText.color = StyleGlobalConsts.getTextSecondaryColor()
                pressrCalbObj.show()
            }
        }
    }
}
