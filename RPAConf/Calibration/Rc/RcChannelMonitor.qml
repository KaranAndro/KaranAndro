import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtGraphicalEffects 1.12
import ReadDatabaseLib 1.0

import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import FlightModesControllerLib 1.0
import UIUpdaterLib 1.0
import RCCalibrationControllerLib 1.0
import MainWindowGlobalContextLib 1.0
import GCSLogsLib 1.0

import "../../../GenericComp"
import "../../../"

Rectangle {
    id : rcCalibrationWindow
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 1.06 * 0.891
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property double tabRecWeight: StyleGlobalConsts.getRectWidth() * 1.4
    property string rcStatusLogs: ""

    property int rcThrottleChanIndex
    property int rcRollChanIndex
    property int rcPitchChanIndex
    property int rcYawChanIndex

    property int frameClassIndex

    ReadDatabase
    {
        id: readData
    }

    Timer{
        id: rcCalibrationTimer
        interval: 1000
        running: false
        repeat: true
        onTriggered: {
            RCCalibrationController.rcChannelsPWMChanged()

        }
    }

    Timer{
        id: rcCalibrationStatusUpdateTimer
        interval: 1000
        running: false
        repeat: true
        onTriggered: {
            rcCalibrationStatusFromFrameType()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDescription: LocalStrings.getLocalTextValue("serialPortNotConnect")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }


    MessageBox{
        id: rcAttitudeChanValidate
        onOkButtonClickSignal: {
            rcAttitudeChanValidate.hide()
        }
    }

    MessageBox{
        id: rcCalibrationCalInst3
        onOkButtonClickSignal: {
            rcCalibrationCalInst3.hide()
            rcCalibrationCalInst4.messageDescription = LocalStrings.getLocalTextValue("detectedRCValues") +
                    "<br>" +
                    "<br>Channel - 1 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(0) + " | " + RCCalibrationController.getRCCalibratedMaxValues(0) + "   "  + "            Channel - 9 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(8) + " | " + RCCalibrationController.getRCCalibratedMaxValues(8) +
                    "<br>Channel - 2 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(1) + " | " + RCCalibrationController.getRCCalibratedMaxValues(1) + "            Channel - 10 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(9) + " | " + RCCalibrationController.getRCCalibratedMaxValues(9) +
                    "<br>Channel - 3 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(2) + " | " + RCCalibrationController.getRCCalibratedMaxValues(2) + "            Channel - 11 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(10) + " | " + RCCalibrationController.getRCCalibratedMaxValues(10) +
                    "<br>Channel - 4 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(3) + " | " + RCCalibrationController.getRCCalibratedMaxValues(3) + "            Channel - 12 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(11) + " | " + RCCalibrationController.getRCCalibratedMaxValues(11) +
                    "<br>Channel - 5 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(4) + " | " + RCCalibrationController.getRCCalibratedMaxValues(4) + "            Channel - 13 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(12) + " | " + RCCalibrationController.getRCCalibratedMaxValues(12) +
                    "<br>Channel - 6 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(5) + " | " + RCCalibrationController.getRCCalibratedMaxValues(5) + "            Channel - 14 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(13) + " | " + RCCalibrationController.getRCCalibratedMaxValues(13) +
                    "<br>Channel - 7 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(6) + " | " + RCCalibrationController.getRCCalibratedMaxValues(6) + "            Channel - 15 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(14) + " | " + RCCalibrationController.getRCCalibratedMaxValues(14) +
                    "<br>Channel - 8 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(7) + " | " + RCCalibrationController.getRCCalibratedMaxValues(7) + "            Channel - 16 : <\t>" + RCCalibrationController.getRCCalibratedMinValues(15) + " | " + RCCalibrationController.getRCCalibratedMaxValues(15)

            rcCalibrationCalInst4.show()
        }
    }

    MessageBox{
        id: rcCalibrationCalInst4
        height: StyleGlobalConsts.getPt_Custome(0.20, 0.2)
        onOkButtonClickSignal: {
            rcCalibrationCalInst4.hide()
            nextButton.visible = true
            nextButton.textBtn = "Completed"
            calDonelButton.visible = false
            rcCalibrationTimer.stop()
        }
    }

    MessageBox{
        id: rcCalibrationCalInst2
        onOkButtonClickSignal: {
            rcCalibrationCalInst2.hide()
            RCCalibrationController.setRCCalibratedPWMTrimValues()
            RCCalibrationController.writeRCCalibratedPWMValues()
            rcCalibrationCalInst3.messageDescription = LocalStrings.getLocalTextValue("rcCalInst3") + UIUpdater.getRCChannelCounts()
            rcCalibrationCalInst3.show()
        }
    }

    MessageBox{
        id: rcCalibrationCalInst1
        onOkButtonClickSignal: {
            rcCalibrationCalInst1.hide()
            calDonelButton.visible = true
        }
    }
    MessageBox{
        id: rcCalibrationMessage
        onOkButtonClickSignal: {
            rcCalibrationMessage.hide()
            rcCalibrationCalInst1.messageDescription = LocalStrings.getLocalTextValue("rcCalInst1")
            rcCalibrationCalInst1.show()
        }
    }

    function pop()
    {
        rcCalibrationTimer.stop()
        rcCalibrationStatusUpdateTimer.stop()
    }

    function rcCalibrationStatusFromFrameType(){
        readData.readFromDatabase("FRAME_CLASS");
        frameClassIndex = readData.getParamValue();

        if(frameClassIndex === 0)
        {
            rcCalStatusLabelText.text = LocalStrings.getLocalTextValue("rcCalReq")
            rcCalStatusLabelText.color = StyleGlobalConsts.redColor()
            RCCalibrationController.clearRcSetupNeeded()
        }

        else if(RCCalibrationController.rcSetupNeeded() === true)
        {
            rcCalStatusLabelText.text = LocalStrings.getLocalTextValue("rcCalReq")
            rcCalStatusLabelText.color = StyleGlobalConsts.redColor()
        }

        else{
            rcCalStatusLabelText.text = LocalStrings.getLocalTextValue("rcCalReady")
            rcCalStatusLabelText.color = StyleGlobalConsts.getTextSecondaryColor()
        }
    }

    function refresh(){
      //  mainWindowWithStackView.navBar.onUpdateNavBarSubTitle(LocalStrings.getLocalTextValue("rcCalLabel"))
        readData.readFromDatabase("FRAME_CLASS");
        frameClassIndex = readData.getParamValue();
        if(RCCalibrationController.rcSetupNeeded() === true)
        {
            rcCalStatusLabelText.text = LocalStrings.getLocalTextValue("rcCalReq")
            rcCalStatusLabelText.color = StyleGlobalConsts.redColor()
        }
        else if(RCCalibrationController.rcSetupNeeded() === true && frameClassIndex === 0)
        {
            rcCalStatusLabelText.text = LocalStrings.getLocalTextValue("rcCalReq")
            rcCalStatusLabelText.color = StyleGlobalConsts.redColor()
        }
        else if(frameClassIndex === 0)
        {
            rcCalStatusLabelText.text = LocalStrings.getLocalTextValue("rcCalReq")
            rcCalStatusLabelText.color = StyleGlobalConsts.redColor()
        }
        else{
            rcCalStatusLabelText.text = LocalStrings.getLocalTextValue("rcCalReady")
            rcCalStatusLabelText.color = StyleGlobalConsts.getTextSecondaryColor()
        }

        rcCalibrationStatusUpdateTimer.start()

        RCCalibrationController.getRCRollPitchYawUpdatedChannels()

    }

    Rectangle {
        id : rcCalibrationMainRect
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() * 1.06 * 0.891
        anchors.top: rcCalibrationWindow.top
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        Rectangle {
            id : rcCalibrationRect
            width: StyleGlobalConsts.getRectWidth() * 1.4
            height: StyleGlobalConsts.getRectHeight() * 1.06 * 0.891
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.top: parent.top
            z:1
            Label{
                id: rcCalLabel
                visible: false
                height: rcCalibrationRect.height * 0.05
                width: contentWidth + 10
                anchors.left: parent.left
                anchors.top: parent.top
                GenericRPAHeader{
                    id : rccalibtext
                    textContent: LocalStrings.getLocalTextValue("rcCalLabel")
                }
            }


            Label{
                id: rcCalStatusLabelText
                height: contentHeight
                width: contentWidth
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.06
                anchors.top: rcCalLabel.bottom
                anchors.topMargin: rcCalLabel.height * 0.9
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize:  StyleGlobalConsts.getTextEditLabelPixelSize()
                color:StyleGlobalConsts.getTextSecondaryColor()
            }

            GenericRoundButton{
                id: calibrateButton
                anchors.bottom:  parent.bottom
                anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.035//064
                anchors.right: parent.right
                anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.075
                textBtn:LocalStrings.getLocalTextValue("calibrate")
                onClicked: {

                    rcCalibrationStatusUpdateTimer.stop()
                    calibrateButton.visible = false
                    rcCalibrationTimer.start()
                    RCCalibrationController.saveRCCalCurrentValues()
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkCalBtnRcClblr"))
                    rcCalStatusLabelText.text = LocalStrings.getLocalTextValue("calibratingrc")
                    rcCalStatusLabelText.color = StyleGlobalConsts.getTextSecondaryColor()
                    rcCalibrationMessage.messageDescription = LocalStrings.getLocalTextValue("beforeRCCal")
                    rcCalibrationMessage.show()
                }
            }

            GenericRoundButton{
                id: nextButton
                visible: false
                anchors.bottom:  parent.bottom
                anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.066
                anchors.right: parent.right
                anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.075
                isActive:true
                textBtn:LocalStrings.getLocalTextValue("next")
                onClicked: {
                    calDonelButton.visible = true
                }
            }

            GenericRoundButton{
                id: calDonelButton
                visible: false
                anchors.bottom:  parent.bottom
                anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.066
                anchors.right: parent.right
                anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.075
                isActive:true
                textBtn:LocalStrings.getLocalTextValue("clickWdone")
                onClicked: {
                    rcCalibrationCalInst2.messageDescription = LocalStrings.getLocalTextValue("rcCalInst2")
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkWhnDnBtnRcClbr"))
                    rcCalibrationCalInst2.show()
                }
            }

            GCSSlider{
                id: gcsRcChannel1Slider
                anchors.top: rcCalStatusLabelText.top
                anchors.topMargin: parent.width * 0.03
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.14
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.235)
                sliderlabelText:LocalStrings.getLocalTextValue("chan1")
                sliderValueText:RCCalibrationController.getChannel1PwmValue()
            }

            GCSSlider{
                id: gcsRcChannel2Slider
                anchors.top: gcsRcChannel1Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.14
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.235)
                sliderlabelText:LocalStrings.getLocalTextValue("chan2")
                sliderValueText:RCCalibrationController.getChannel2PwmValue()
            }

            GCSSlider{
                id: gcsRcChannel3Slider
                anchors.top: gcsRcChannel2Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.14
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.235)
                sliderlabelText:LocalStrings.getLocalTextValue("chan3")
                sliderValueText:RCCalibrationController.getChannel3PwmValue()
            }

            GCSSlider{
                id: gcsRcChannel4Slider
                anchors.top: gcsRcChannel3Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.14
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.235)
                sliderlabelText:LocalStrings.getLocalTextValue("chan4")
                sliderValueText:RCCalibrationController.getChannel4PwmValue()
            }


            GCSSlider{
                id: gcsRcChannel5Slider
                anchors.top: gcsRcChannel4Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.14
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.235)
                sliderlabelText:LocalStrings.getLocalTextValue("chan5")
                sliderValueText:RCCalibrationController.getChannel5PwmValue()
            }

            GCSSlider{
                id: gcsRcChannel6Slider
                anchors.top: gcsRcChannel5Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.14
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.235)
                sliderlabelText:LocalStrings.getLocalTextValue("chan6")
                sliderValueText:RCCalibrationController.getChannel6PwmValue()
            }

            GCSSlider{
                id: gcsRcChannel7Slider
                anchors.top: gcsRcChannel6Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width *0.14
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.235)
                sliderlabelText:LocalStrings.getLocalTextValue("chan7")
                sliderValueText:RCCalibrationController.getChannel7PwmValue()
            }

            GCSSlider{
                id: gcsRcChannel8Slider
                anchors.top: gcsRcChannel7Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.14
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.235)
                sliderlabelText:LocalStrings.getLocalTextValue("chan8")
                sliderValueText:RCCalibrationController.getChannel8PwmValue()
            }

            GCSSlider{
                id: gcsRcChannel9Slider
                anchors.top: rcCalStatusLabelText.top
                anchors.topMargin: parent.width * 0.03
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.13
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.262)
                sliderlabelText:LocalStrings.getLocalTextValue("chan9")
                sliderValueText:RCCalibrationController.getChannel5PwmValue()
            }

            GCSSlider{
                id: gcsRcChannel10Slider
                anchors.top: gcsRcChannel9Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.13
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.262)
                sliderlabelText:LocalStrings.getLocalTextValue("chan10")
                sliderValueText:RCCalibrationController.getChannel6PwmValue()
            }
            GCSSlider{
                id: gcsRcChannel11Slider
                anchors.top: gcsRcChannel2Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.13
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.262)
                sliderlabelText:LocalStrings.getLocalTextValue("chan11")
                sliderValueText:RCCalibrationController.getChannel7PwmValue()
            }
            GCSSlider{
                id: gcsRcChannel12Slider
                anchors.top: gcsRcChannel11Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.13
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.262)
                sliderlabelText:LocalStrings.getLocalTextValue("chan12")
                sliderValueText:RCCalibrationController.getChannel8PwmValue()
            }
            GCSSlider{
                id: gcsRcChannel13Slider
                anchors.top: gcsRcChannel12Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.13
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.262)
                sliderlabelText:LocalStrings.getLocalTextValue("chan13")
                sliderValueText:RCCalibrationController.getChannel8PwmValue()
            }

            GCSSlider{
                id: gcsRcChannel14Slider
                anchors.top: gcsRcChannel13Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.13
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.262)
                sliderlabelText:LocalStrings.getLocalTextValue("chan14")
                sliderValueText:RCCalibrationController.getChannel5PwmValue()
            }
            GCSSlider{
                id: gcsRcChannel15Slider
                anchors.top: gcsRcChannel14Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.13
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.262)
                sliderlabelText:LocalStrings.getLocalTextValue("chan15")
                sliderValueText:RCCalibrationController.getChannel6PwmValue()
            }

            GCSSlider{
                id: gcsRcChannel16Slider
                anchors.top: gcsRcChannel15Slider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.13
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.55 * (-0.262)
                sliderlabelText:LocalStrings.getLocalTextValue("chan16")
                sliderValueText:RCCalibrationController.getChannel7PwmValue()
            }
        }
    }

    Connections{
        target: MySerialPort
        onRcPWMChannelSignal: {
            gcsRcChannel1Slider.value = RCCalibrationController.getChannel1PwmValue()
            gcsRcChannel2Slider.value = RCCalibrationController.getChannel2PwmValue()
            gcsRcChannel3Slider.value = RCCalibrationController.getChannel3PwmValue()
            gcsRcChannel4Slider.value = RCCalibrationController.getChannel4PwmValue()
            gcsRcChannel5Slider.value = RCCalibrationController.getChannel5PwmValue()
            gcsRcChannel6Slider.value = RCCalibrationController.getChannel6PwmValue()
            gcsRcChannel7Slider.value = RCCalibrationController.getRCChannelValueAtIndex(6)
            gcsRcChannel8Slider.value = RCCalibrationController.getRCChannelValueAtIndex(7)

            gcsRcChannel9Slider.value = RCCalibrationController.getRCChannelValueAtIndex(8)
            gcsRcChannel10Slider.value = RCCalibrationController.getRCChannelValueAtIndex(9)
            gcsRcChannel11Slider.value = RCCalibrationController.getRCChannelValueAtIndex(10)
            gcsRcChannel12Slider.value = RCCalibrationController.getRCChannelValueAtIndex(11)
            gcsRcChannel13Slider.value = RCCalibrationController.getRCChannelValueAtIndex(12)
            gcsRcChannel14Slider.value = RCCalibrationController.getRCChannelValueAtIndex(13)
            gcsRcChannel15Slider.value = RCCalibrationController.getRCChannelValueAtIndex(14)
            gcsRcChannel16Slider.value = RCCalibrationController.getRCChannelValueAtIndex(15)


            gcsRcChannel1Slider.sliderValueText = RCCalibrationController.getChannel1PwmValue()
            gcsRcChannel2Slider.sliderValueText  = RCCalibrationController.getChannel2PwmValue()
            gcsRcChannel3Slider.sliderValueText  = RCCalibrationController.getChannel3PwmValue()
            gcsRcChannel4Slider.sliderValueText  = RCCalibrationController.getChannel4PwmValue()
            gcsRcChannel5Slider.sliderValueText  = RCCalibrationController.getChannel5PwmValue()
            gcsRcChannel6Slider.sliderValueText  = RCCalibrationController.getChannel6PwmValue()
            gcsRcChannel7Slider.sliderValueText  = RCCalibrationController.getRCChannelValueAtIndex(6)
            gcsRcChannel8Slider.sliderValueText  = RCCalibrationController.getRCChannelValueAtIndex(7)


            gcsRcChannel9Slider.sliderValueText  = RCCalibrationController.getRCChannelValueAtIndex(8)
            gcsRcChannel10Slider.sliderValueText  = RCCalibrationController.getRCChannelValueAtIndex(9)
            gcsRcChannel11Slider.sliderValueText  = RCCalibrationController.getRCChannelValueAtIndex(10)
            gcsRcChannel12Slider.sliderValueText  = RCCalibrationController.getRCChannelValueAtIndex(11)
            gcsRcChannel13Slider.sliderValueText  = RCCalibrationController.getRCChannelValueAtIndex(12)
            gcsRcChannel14Slider.sliderValueText  = RCCalibrationController.getRCChannelValueAtIndex(13)
            gcsRcChannel15Slider.sliderValueText  = RCCalibrationController.getRCChannelValueAtIndex(14)
            gcsRcChannel16Slider.sliderValueText  = RCCalibrationController.getRCChannelValueAtIndex(15)
        }
    }

    Connections{
        target: RCCalibrationController

        onRcPWMMaxValueChanged:{
        }

        onRcPWMMinValueChanged : {
        }
    }
}
