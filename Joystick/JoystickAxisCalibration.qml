import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2

import ReadDatabaseLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import FlightModesControllerLib 1.0
import UIUpdaterLib 1.0
import RCCalibrationControllerLib 1.0
import MainWindowGlobalContextLib 1.0
import "../GenericComp"
import "../"
import "./"

Rectangle {
    id : joystickAxisWindow
    width: StyleGlobalConsts.getRectWidth()
    height: StyleGlobalConsts.getRectHeight() * 0.65
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property int imageChanger :0

    Rectangle {
        id : calibrationMainRect
        height: joystickAxisWindow.height
        width: joystickAxisWindow.width
        color: StyleGlobalConsts.getBackgroundPrimaryColor()



        Rectangle {
            id : joysticCalibrationRect
            width: StyleGlobalConsts.getRectWidth()
            height: StyleGlobalConsts.getRectHeight() * 0.85
            color: StyleGlobalConsts.getBackgroundSecondaryColor()
            anchors.top: calibrationMainRect.top
            anchors.horizontalCenter: calibrationMainRect.horizontalCenter


            Rectangle{
                id: imageRect
                width: StyleGlobalConsts.getRectHeight() * 0.6
                height: (StyleGlobalConsts.getRectHeight() * 0.85) * 0.45
                anchors.verticalCenter: joysticCalibrationRect.verticalCenter
                color: StyleGlobalConsts.getBackgroundSecondaryColor()

                Image {
                    id: sensorCalImage
                    source: "qrc:/Assets/joystick.png"
                    anchors.fill: parent
                }
            }

            GCSSeperator {
                id : subLineRect
                height:  imageRect.height
                width: 1
                anchors.left: imageRect.right
                anchors.verticalCenter: imageRect.verticalCenter
            }


            Label{
                id : channelMonitorLabe
                height: parent.width * 0.04
                width: parent.width * 0.25
                anchors.top: joysticCalibrationRect.top
                anchors.topMargin: parent.width * 0.03
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.1
                text: LocalStrings.getLocalTextValue("ChanMoni")
                verticalAlignment: Text.AlignVCenter
                font.weight: "DemiBold"
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            }

            Label{
                id : rcChannel1Label
                anchors.verticalCenter: gcsRcChannel1Slider.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.54
                text:LocalStrings.getLocalTextValue("chan1")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                width: joysticCalibrationRect.width * 0.1

            }
            GCSSlider{
                id: gcsRcChannel1Slider
                anchors.top: channelMonitorLabe.bottom
                anchors.topMargin: parent.width * 0.01
                anchors.left: rcChannel1Label.right
                anchors.leftMargin:  Qt.platform.os == "android" ? rcChannel1Label.width * 0.35 : rcChannel1Label.width * 0.35
                width: StyleGlobalConsts.windowWidth() * 0.12
                implicitWidth: StyleGlobalConsts.windowWidth() * 0.12
                gcsSliderHandleWidth : 15
                gcsSliderHandleHeight : 15
            }

            Label{
                id: rcChannel1Value
                anchors.verticalCenter: gcsRcChannel1Slider.verticalCenter
                anchors.left: gcsRcChannel1Slider.right
                anchors.leftMargin: rcChannel1Label.width * 0.05
                text: RCCalibrationController.getChannel1PwmValue()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                opacity: 0.5
            }

            Label{
                id : rcChannel2Label
                anchors.verticalCenter: gcsRcChannel2Slider.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.54
                text:LocalStrings.getLocalTextValue("chan2")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()

                width: joysticCalibrationRect.width * 0.1
            }

            GCSSlider{
                id: gcsRcChannel2Slider
                anchors.top: gcsRcChannel1Slider.bottom
                anchors.topMargin: parent.width * 0.02
                anchors.left: rcChannel2Label.right
                anchors.leftMargin: rcChannel2Label.width * 0.35
                width: StyleGlobalConsts.windowWidth() * 0.12
                implicitWidth: StyleGlobalConsts.windowWidth() * 0.12
                gcsSliderHandleWidth : 15
                gcsSliderHandleHeight : 15
            }

            Label{
                id: rcChannel2Value
                anchors.verticalCenter: gcsRcChannel2Slider.verticalCenter
                anchors.left: gcsRcChannel2Slider.right
                anchors.leftMargin: rcChannel2Label.width * 0.05
                text: RCCalibrationController.getChannel2PwmValue()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                opacity: 0.5
            }

            Label{
                id : rcChannel3Label
                anchors.verticalCenter: gcsRcChannel3Slider.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.54
                text:LocalStrings.getLocalTextValue("chan3")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                width: joysticCalibrationRect.width * 0.1
            }

            GCSSlider{
                id: gcsRcChannel3Slider
                anchors.top: gcsRcChannel2Slider.bottom
                anchors.topMargin: parent.width * 0.02
                anchors.left: rcChannel3Label.right
                anchors.leftMargin: rcChannel3Label.width * 0.35
                width: StyleGlobalConsts.windowWidth() * 0.12
                implicitWidth: StyleGlobalConsts.windowWidth() * 0.12
                gcsSliderHandleWidth : 15
                gcsSliderHandleHeight : 15
            }
            Label{
                id: rcChannel3Value
                anchors.verticalCenter: gcsRcChannel3Slider.verticalCenter
                anchors.left: gcsRcChannel3Slider.right
                anchors.leftMargin: rcChannel3Label.width * 0.05
                text: RCCalibrationController.getChannel3PwmValue()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                opacity: 0.5
            }

            Label{
                id : rcChannel4Label
                anchors.verticalCenter: gcsRcChannel4Slider.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.54
                text: LocalStrings.getLocalTextValue("chan4")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                width: joysticCalibrationRect.width * 0.1
            }
            GCSSlider{
                id: gcsRcChannel4Slider
                anchors.top: gcsRcChannel3Slider.bottom
                anchors.topMargin: parent.width * 0.02
                anchors.left: rcChannel4Label.right
                anchors.leftMargin: rcChannel4Label.width * 0.35
                width: StyleGlobalConsts.windowWidth() * 0.12
                implicitWidth: StyleGlobalConsts.windowWidth() * 0.12
                gcsSliderHandleWidth : 15
                gcsSliderHandleHeight : 15
            }
            Label{
                id: rcChannel4Value
                anchors.verticalCenter: gcsRcChannel4Slider.verticalCenter
                anchors.left: gcsRcChannel4Slider.right
                anchors.leftMargin: rcChannel4Label.width * 0.05
                text: RCCalibrationController.getChannel4PwmValue()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                opacity: 0.5
            }

            Label{
                id : rcChannel5Label
                anchors.verticalCenter: gcsRcChannel5Slider.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.54
                text: LocalStrings.getLocalTextValue("chan5")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                width: joysticCalibrationRect.width * 0.1

            }
            GCSSlider{
                id: gcsRcChannel5Slider
                anchors.top: gcsRcChannel4Slider.bottom
                anchors.topMargin: parent.width * 0.02
                anchors.left: rcChannel5Label.right
                anchors.leftMargin: rcChannel5Label.width * 0.35
                width: StyleGlobalConsts.windowWidth() * 0.12
                implicitWidth: StyleGlobalConsts.windowWidth() * 0.12
                gcsSliderHandleWidth : 15
                gcsSliderHandleHeight : 15
            }
            Label{
                id: rcChannel5Value
                anchors.verticalCenter: gcsRcChannel5Slider.verticalCenter
                anchors.left: gcsRcChannel5Slider.right
                anchors.leftMargin: rcChannel5Label.width * 0.05
                text: RCCalibrationController.getChannel5PwmValue()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                opacity: 0.5
            }

            Label{
                id : rcChannel6Label
                anchors.verticalCenter: gcsRcChannel6Slider.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.54
                text:LocalStrings.getLocalTextValue("chan6")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                width: joysticCalibrationRect.width * 0.1
            }
            GCSSlider{
                id: gcsRcChannel6Slider
                anchors.top: gcsRcChannel5Slider.bottom
                anchors.topMargin: parent.width * 0.02
                anchors.left: rcChannel6Label.right
                anchors.leftMargin: rcChannel6Label.width * 0.35
                width: StyleGlobalConsts.windowWidth() * 0.12
                implicitWidth: StyleGlobalConsts.windowWidth() * 0.12
                gcsSliderHandleWidth : 15
                gcsSliderHandleHeight : 15
            }
            Label{
                id: rcChannel6Value
                anchors.verticalCenter: gcsRcChannel6Slider.verticalCenter
                anchors.left: gcsRcChannel6Slider.right
                anchors.leftMargin: rcChannel6Label.width * 0.05
                text: RCCalibrationController.getChannel6PwmValue()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                opacity: 0.5
            }

            Label{
                id : rcChannel7Label
                anchors.verticalCenter: gcsRcChannel7Slider.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.54
                text:LocalStrings.getLocalTextValue("chan7")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                width: joysticCalibrationRect.width * 0.1
            }
            GCSSlider{
                id: gcsRcChannel7Slider
                anchors.top: gcsRcChannel6Slider.bottom
                anchors.topMargin: parent.width * 0.02
                anchors.left: rcChannel7Label.right
                anchors.leftMargin: rcChannel7Label.width * 0.35
                width: StyleGlobalConsts.windowWidth() * 0.12
                implicitWidth: StyleGlobalConsts.windowWidth() * 0.12
                gcsSliderHandleWidth : 15
                gcsSliderHandleHeight : 15
            }
            Label{
                id: rcChannel7Value
                anchors.verticalCenter: gcsRcChannel7Slider.verticalCenter
                anchors.left: gcsRcChannel7Slider.right
                anchors.leftMargin: rcChannel7Label.width * 0.05
                text: RCCalibrationController.getChannel7PwmValue()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                opacity: 0.5
            }

            Label{
                id : rcChannel8Label
                anchors.verticalCenter: gcsRcChannel8Slider.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.54
                text:LocalStrings.getLocalTextValue("chan8")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                width: joysticCalibrationRect.width * 0.1
            }
            GCSSlider{
                id: gcsRcChannel8Slider
                anchors.top: gcsRcChannel7Slider.bottom
                anchors.topMargin: parent.width * 0.02
                anchors.left: rcChannel8Label.right
                anchors.leftMargin: rcChannel8Label.width * 0.35
                width: StyleGlobalConsts.windowWidth() * 0.12
                implicitWidth: StyleGlobalConsts.windowWidth() * 0.12
                gcsSliderHandleWidth : 15
                gcsSliderHandleHeight : 15
            }
            Label{
                id: rcChannel8Value
                anchors.verticalCenter: gcsRcChannel8Slider.verticalCenter
                anchors.left: gcsRcChannel8Slider.right
                anchors.leftMargin: rcChannel8Label.width * 0.05
                text: RCCalibrationController.getChannel8PwmValue()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                opacity: 0.5
            }



            GenericRoundButton{
                id: skipButton
                anchors.bottom: parent.bottom
                anchors.right: cancelButton.left
                anchors.rightMargin:skipButton.height
                textBtn:LocalStrings.getLocalTextValue("start")
            }


            GenericRoundButton{
                id: cancelButton
                anchors.bottom: parent.bottom
                anchors.right: startButton.left
                anchors.rightMargin:cancelButton.height
                textBtn:LocalStrings.getLocalTextValue("cancel")
            }

            GenericRoundButton{
                id: startButton
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.06
                isActive:true
                textBtn:LocalStrings.getLocalTextValue("update")
            }
        }
    }
}





