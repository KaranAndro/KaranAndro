import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.2
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.12
import ReadDatabaseLib 1.0
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import VehicleTypeManagerLib 1.0
import RCCalibrationControllerLib 1.0
import MainWindowGlobalContextLib 1.0
import "../../../"
import "../../../GenericComp"

Rectangle {
    id: rcCaliSettWindow
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() *0.37*0.891
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    property int rcSafetyEnableVal

    ReadDatabase
    {
        id: readData
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDescription: LocalStrings.getLocalTextValue("serialPortNotConnect")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }
    MessageBox{
        id:paramUpdateMessage
        messageDescription: LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            paramUpdateMessage.hide()
        }
    }

    function refresh() {
        readData.readFromDatabase("PILOT_THR_BHV");
        rcSafetyEnableVal = readData.getParamValue();
        if(rcSafetyEnableVal === 1)
        {
            rcSafetyEnableSwitch.checked = true
        }
        else{
            rcSafetyEnableSwitch.checked = false
        }
    }

    function updateParam()
    {
        if(MySerialPort.isSerialPortOpen()){
            RCCalibrationController.setRCSafetyEnable(rcSafetyEnableVal)
            paramUpdateMessage.show()
        }
        else{
            serialPortNotConnectedMessage.open()
        }
    }

    Rectangle {
        id: rcCaliSettRect
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() *0.37*0.891
        anchors.top: rcCaliSettWindow.top
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1

        Label{
            id: rcSafetyEnableLabel
            height: rcCaliSettRect.height * 0.05
            width: rcCaliSettRect.width * 0.3
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.getRectWidth() * 0.085
            anchors.top: parent.top
            anchors.topMargin: rcCaliSettRect.height * 0.286
            text:LocalStrings.getLocalTextValue("enableRCSafetySwitch")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color:  StyleGlobalConsts.getTabbarSelectionColor()
        }

        Label{
            id:rcSafetySwitchNoteLabel
            width: rcSafetyEnableLabel.width
            height: rcSafetyEnableLabel.height
            anchors.left: rcSafetyEnableLabel.left
            anchors.top: rcSafetyEnableLabel.bottom
            anchors.topMargin: rcCaliSettRect.height * 0.08
            text: LocalStrings.getLocalTextValue("rcSafetySwitchNote")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.letterSpacing: 1
            font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
            color: StyleGlobalConsts.redColor()
        }

        GCSSwitch{
            id: rcSafetyEnableSwitch
            anchors.left: rcSafetyEnableLabel.left
            anchors.leftMargin: rcSafetyEnableLabel.width * 0.67
           anchors.verticalCenter: rcSafetyEnableLabel.verticalCenter
            onCheckedChanged: {
                if(rcSafetyEnableSwitch.checked === true)
                {
                    rcSafetyEnableVal = 1
                }
                else{
                    rcSafetyEnableVal = 0
                }
            }
        }

        GenericRoundButton{
            id: updateButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: rcCaliSettRect.height * 0.28
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.075
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("update")
            onClicked: {
                updateParam()                
            }
        }
    }

}
