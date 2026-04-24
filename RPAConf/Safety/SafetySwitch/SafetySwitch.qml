import QtQuick 2.0
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import SerialPortLib 1.0
import ReadDatabaseLib 1.0
import safetyLib 1.0
import "../../../GenericComp"
import "../../../"

Rectangle {
    id: safetySettingsWindow
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 0.30
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    property int safetyEnableVal

    ReadDatabase{
        id: readData
    }

    SafetyController{
        id: safetyController
    }

    function refresh() {
        readData.readFromDatabase("BRD_SAFETY_DEFLT");
        safetyEnableVal = readData.getParamValue();
        if(safetyEnableVal === 1)
        {
            safetyEnableSwitch.checked = true
        }
        else{
            safetyEnableSwitch.checked = false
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
        id: safetySettingsMessage
        messageDescription: LocalStrings.getLocalTextValue("paramUpdate")
        onOkButtonClickSignal: {
            safetySettingsMessage.hide()
        }
    }

    Rectangle{
        id: safetySettingsRect
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() * 0.30
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1

        Label{
            id: safetyEnableLabel
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.062
            anchors.top: parent.top
            anchors.topMargin: safetySettingsRect.height * 0.33
            text:LocalStrings.getLocalTextValue("enableSafetySwitch")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color:StyleGlobalConsts.getTextSecondaryColor()
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        }

        GCSSwitch{
            id: safetyEnableSwitch
            anchors.left: safetyEnableLabel.right
            anchors.leftMargin: safetyEnableLabel.width * 0.3
            anchors.verticalCenter: safetyEnableLabel.verticalCenter
            onCheckedChanged: {
                if(safetyEnableSwitch.checked === true)
                {
                    safetyEnableVal = 1
                }
                else{
                    safetyEnableVal = 0
                }
            }
        }

        GenericRoundButton{
            id: updateButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.068
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.075
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("update")
            onClicked: {
                if(MySerialPort.isSerialPortOpen()){
                    safetyController.setSafetyEnable(safetyEnableVal)
                    safetySettingsMessage.messageDescription = LocalStrings.getLocalTextValue("paramUpdate")
                    safetySettingsMessage.show()
                }
                else{
                    serialPortNotConnectedMessage.open()
                }
            }
        }
    }
}
