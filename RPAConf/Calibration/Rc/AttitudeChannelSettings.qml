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
    height: StyleGlobalConsts.getRectHeight() *0.55*0.891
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

    function pop()
    {
        rcCalibrationTimer.stop()
        rcCalibrationStatusUpdateTimer.stop()
    }

    function refresh() {
       // mainWindowWithStackView.navBar.onUpdateNavBarSubTitle(LocalStrings.getLocalTextValue("rcCalLabel"))
        RCCalibrationController.getRCRollPitchYawUpdatedChannels()
        rcThrottleChanIndex = RCCalibrationController.getRCThrottleChannels()
        rcThrottleChanCombobox.currentIndex = rcThrottleChanIndex - 1
        rcRollChanIndex = RCCalibrationController.getRCRollChannel()
        rcRollChanCombobox.currentIndex = rcRollChanIndex - 1
        rcPitchChanIndex = RCCalibrationController.getRCPitchChannel()
        rcPitchChanCombobox.currentIndex = rcPitchChanIndex - 1
        rcYawChanIndex = RCCalibrationController.getRCYawChannel()
        rcYawChanCombobox.currentIndex = rcYawChanIndex - 1
    }

    Rectangle {
        id : rcCalibrationMainRect
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() *0.55*0.891
        anchors.top: rcCalibrationWindow.top
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        Rectangle {
            id : rcCalibrationRect
            width: StyleGlobalConsts.getRectWidth() * 1.4
            height:StyleGlobalConsts.getRectHeight() *0.55*0.891
            anchors.top: parent.top
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            z:1
            Label{
                id: rcCalLabel
                visible: false
                height: rcCalibrationRect.height * 0.05
                width: contentWidth + 10
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os === "android" ?  StyleGlobalConsts.windowHeight() * 0.15 : StyleGlobalConsts.windowHeight() * 0.1
                anchors.top: parent.top
                GenericRPAHeader{
                    id : rccalibtext
                    textContent: LocalStrings.getLocalTextValue("rcCalLabel")
                }
            }

            GenericComboBox {
                id : rcThrottleChanCombobox
                model: [LocalStrings.getLocalTextValue("chan1"),
                    LocalStrings.getLocalTextValue("chan2"),
                    LocalStrings.getLocalTextValue("chan3"),
                    LocalStrings.getLocalTextValue("chan4"),
                    LocalStrings.getLocalTextValue("chan5"),
                    LocalStrings.getLocalTextValue("chan6"),
                    LocalStrings.getLocalTextValue("chan7"),
                    LocalStrings.getLocalTextValue("chan8") ]
                anchors.top: rcCalLabel.bottom
                anchors.topMargin: parent.width * 0.058
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.062
                titleText: LocalStrings.getLocalTextValue("throttle")
                focus: true
            }

            GenericComboBox {
                id : rcRollChanCombobox
                model: [LocalStrings.getLocalTextValue("chan1"),
                    LocalStrings.getLocalTextValue("chan2"),
                    LocalStrings.getLocalTextValue("chan3"),
                    LocalStrings.getLocalTextValue("chan4"),
                    LocalStrings.getLocalTextValue("chan5"),
                    LocalStrings.getLocalTextValue("chan6"),
                    LocalStrings.getLocalTextValue("chan7"),
                    LocalStrings.getLocalTextValue("chan8") ]
                anchors.top: rcCalLabel.bottom
                anchors.topMargin: parent.width * 0.058
                anchors.left: rcThrottleChanCombobox.right
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.089
                titleText:LocalStrings.getLocalTextValue("roll")
                focus: true
            }


            GenericComboBox {
                id: rcPitchChanCombobox
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.062
                anchors.top: rcThrottleChanCombobox.bottom
                anchors.topMargin:  parent.width * 0.0525
                titleText: LocalStrings.getLocalTextValue("pitch")
                model: [LocalStrings.getLocalTextValue("chan1"),
                    LocalStrings.getLocalTextValue("chan2"),
                    LocalStrings.getLocalTextValue("chan3"),
                    LocalStrings.getLocalTextValue("chan4"),
                    LocalStrings.getLocalTextValue("chan5"),
                    LocalStrings.getLocalTextValue("chan6"),
                    LocalStrings.getLocalTextValue("chan7"),
                    LocalStrings.getLocalTextValue("chan8") ]
            }

            GenericComboBox{
                id: rcYawChanCombobox
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ?  parent.width * 0.22 : parent.width * 0.063
                anchors.top: rcCalLabel.bottom
                anchors.topMargin: parent.width * 0.058
                titleText: "Yaw"
                model: [ LocalStrings.getLocalTextValue("chan1"),
                    LocalStrings.getLocalTextValue("chan2"),
                    LocalStrings.getLocalTextValue("chan3"),
                    LocalStrings.getLocalTextValue("chan4"),
                    LocalStrings.getLocalTextValue("chan5"),
                    LocalStrings.getLocalTextValue("chan6"),
                    LocalStrings.getLocalTextValue("chan7"),
                    LocalStrings.getLocalTextValue("chan8")]
            }

            /*---------------------------- Update Button -----------------------------*/
            GenericRoundButton{
                id: updateButton
                anchors.bottom: parent.bottom
                anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.068
                anchors.right: parent.right
                anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.075
                isActive:true
                textBtn:  LocalStrings.getLocalTextValue("update")
                onClicked: {

                    rcThrottleChanIndex = rcThrottleChanCombobox.currentIndex
                    rcRollChanIndex = rcRollChanCombobox.currentIndex
                    rcPitchChanIndex = rcPitchChanCombobox.currentIndex
                    rcYawChanIndex = rcYawChanCombobox.currentIndex
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkUpdtBtnRcClbr"))
                    if(MySerialPort.isSerialPortOpen())
                    {
                        if(rcThrottleChanIndex !== rcRollChanIndex && rcThrottleChanIndex !== rcPitchChanIndex &&
                                rcThrottleChanIndex !== rcYawChanIndex   && rcRollChanIndex !== rcPitchChanIndex &&
                                rcPitchChanIndex !== rcYawChanIndex  && rcRollChanIndex !== rcYawChanIndex)
                        {
                            RCCalibrationController.setRCAttitudeChannels(rcThrottleChanIndex,
                                                                          rcRollChanIndex,
                                                                          rcPitchChanIndex,
                                                                          rcYawChanIndex   )
                            rcAttitudeChanValidate.messageDescription = LocalStrings.getLocalTextValue("parameterMessage")
                            rcAttitudeChanValidate.show()

                        }
                        else{
                            rcAttitudeChanValidate.messageDescription = LocalStrings.getLocalTextValue("attitudeValuesMsg")
                            rcAttitudeChanValidate.show()
                        }
                    }
                    else
                    {
                        serialPortNotConnectedMessage.open();
                    }
                }
            }

        }

    }

}
