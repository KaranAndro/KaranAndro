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
import "../../../GenericComp"
import "../../../"

Rectangle {
    id : rcCalibrationWindow
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height:StyleGlobalConsts.getRectHeight() *0.32*0.891
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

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
            rcCalStatusLabelText.color = StyleGlobalConsts.getTabbarSelectedTxtColor()
        }
    }

    function refresh() {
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
            rcCalStatusLabelText.color = StyleGlobalConsts.getTabbarSelectedTxtColor()
        }

        rcCalibrationStatusUpdateTimer.start()

        RCCalibrationController.getRCRollPitchYawUpdatedChannels()
        rcThrottleChanIndex = RCCalibrationController.getRCThrottleChannels()
        rcRollChanIndex = RCCalibrationController.getRCRollChannel()
        rcPitchChanIndex = RCCalibrationController.getRCPitchChannel()
        rcYawChanIndex = RCCalibrationController.getRCYawChannel()
    }

    Rectangle {
        id : rcCalibrationMainRect
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() *0.32*0.891
        anchors.top: rcCalibrationWindow.top
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        Rectangle {
            id : rcCalibrationRect
            width: StyleGlobalConsts.getRectWidth() * 1.4
            height: StyleGlobalConsts.getRectHeight() *0.32*0.891
            anchors.top: parent.top
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            z:1
            Label{
                id: rcCalLabel
                visible: false
                height: rcCalibrationRect.height * 0.05
                width: contentWidth + 10
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os === "android" ?  StyleGlobalConsts.windowHeight() * 0.15 : StyleGlobalConsts.windowHeight() * 0.07
                anchors.top: parent.top
                GenericRPAHeader{
                    id : rccalibtext
                    textContent: LocalStrings.getLocalTextValue("rcCalLabel")
                }
            }


            Label{
                id: rcCalStatusLabelText
                visible: false
                height: contentHeight
                width: contentWidth
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.06
                anchors.top: rcCalLabel.bottom
                anchors.topMargin: rcCalLabel.height * 0.6
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize:  StyleGlobalConsts.getTextEditLabelPixelSize()
                color: StyleGlobalConsts.getTabbarSelectedTxtColor()
            }

            GCSSlider{
                id: gcsRollSlider
                anchors.top: rcCalLabel.bottom
                anchors.topMargin: parent.width * 0.042
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.1145
                sliderlabelText:LocalStrings.getLocalTextValue("roll")
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.446 * (-0.2)
                sliderValueText:UIUpdater.getRCRollPWMValue()
            }

            GCSSlider{
                id: gcsPitchSlider
                anchors.verticalCenter: gcsRollSlider.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin : Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.108
                sliderlabelText:LocalStrings.getLocalTextValue("pitch")
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.446 * (-0.25)
                sliderValueText:UIUpdater.getRCPitchPWMValue()
            }

            GCSSlider{
                id: gcsYawSlider
                anchors.top: gcsRollSlider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.left: parent.left
                anchors.leftMargin:  Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.1145
                sliderlabelText:LocalStrings.getLocalTextValue("yaw")
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.446 * (-0.2)
                sliderValueText:UIUpdater.getRCYawPWMValue()
            }

            GCSSlider{
                id: gcsThrottleSlider
                anchors.top: gcsPitchSlider.bottom
                anchors.topMargin: parent.width * 0.03
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.108
                sliderlabelMargin:  StyleGlobalConsts.getRectHeight() * 0.446 * (-0.25)
                sliderlabelText:LocalStrings.getLocalTextValue("throttle")
                sliderValueText:UIUpdater.getRCThrottlePWMValue()
            }

        }
    }

    Connections{
        target: MySerialPort
        onRcPWMChannelSignal: {
            gcsThrottleSlider.value  =  UIUpdater.getRCThrottlePWMValue()
            gcsRollSlider.value = UIUpdater.getRCRollPWMValue()
            gcsPitchSlider.value = UIUpdater.getRCPitchPWMValue()
            gcsYawSlider.value = UIUpdater.getRCYawPWMValue()
            gcsRollSlider.sliderValueText = UIUpdater.getRCRollPWMValue()
            gcsThrottleSlider.sliderValueText = UIUpdater.getRCThrottlePWMValue()
            gcsPitchSlider.sliderValueText = UIUpdater.getRCPitchPWMValue()
            gcsYawSlider.sliderValueText = UIUpdater.getRCYawPWMValue()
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
