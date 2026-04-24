import QtQuick 2.0
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2
import SettingsHandlerLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import QtMultimedia 5.4
import MainWindowGlobalContextLib 1.0
import SerialPortLib 1.0
import TerrainSettingsLib 1.0
import ReadDatabaseLib 1.0
import GCSLogsLib 1.0
import "../../../GenericComp"
import "../../../"

Rectangle {
    id: terrainSettingsWindow
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 0.32
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    property int terrainRadiusVal
    property int terrainEnableVal
    property int terrainFollowVal

    property bool isDownloadComplete: false
    property var progCount

    ReadDatabase{
        id: readData
    }

    function refresh(){
        readData.readFromDatabase("TERRAIN_ENABLE");
        terrainEnableVal = readData.getParamValue();
        if(terrainEnableVal === 1)
        {
            terrainEnableSwitch.checked = true
            terrainRadiusRect.enabled = true
            terrainFollowSwitch.enabled = true

            readData.readFromDatabase("TERRAIN_FOLLOW");
            terrainFollowVal = readData.getParamValue();
            if(terrainFollowVal === 1)
            {
                terrainFollowSwitch.checked = 1
            }
            else{
                terrainFollowSwitch.checked = 0
            }

            readData.readFromDatabase("TERRAIN_SPACING");
            terrainRadiusVal = readData.getParamValue();
            if(terrainRadiusVal === 0)
                terrainRadiusVal = 20
            terrainRadiusRect.textBoxText = terrainRadiusVal
        }
        else{
            terrainEnableSwitch.checked = false
            terrainRadiusRect.enabled = false
            terrainFollowSwitch.enabled = false
        }
    }

    MessageBox{
        id: generalSettingsMessage
        messageDescription: LocalStrings.getLocalTextValue("paramUpdate")
        onOkButtonClickSignal: {
            generalSettingsMessage.hide()
        }
    }

    MessageBox{
        id: generalSettingsParamValid
        messageDescription: LocalStrings.getLocalTextValue("terrainRdsRange")
        onOkButtonClickSignal: {
            terrainRadiusRect.textBoxText = ""
            generalSettingsParamValid.hide()
        }
    }

    Rectangle{
        id: terrainSettingsRect
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() * 0.35
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.top: parent.top
        z:1

        Label{
            id: terrainEnableLabel
            height: terrainSettingsRect.height * 0.05
            width: terrainSettingsRect.width * 0.3
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.062
            anchors.top: parent.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.1
            text:LocalStrings.getLocalTextValue("enable")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: terrainEnableSwitch
            anchors.left: terrainEnableLabel.left
            anchors.leftMargin: terrainEnableLabel.width * 0.25
            anchors.verticalCenter: terrainEnableLabel.verticalCenter
            onCheckedChanged: {
                if(terrainEnableSwitch.checked === true)
                {
                    terrainFollowSwitch.checkable = true
                    terrainEnableVal = 1

                    terrainRadiusRect.enabled = true
                    terrainFollowSwitch.enabled = true

                    readData.readFromDatabase("TERRAIN_FOLLOW");
                    terrainFollowVal = readData.getParamValue();
                    if(terrainFollowVal === 1)
                    {
                        terrainFollowSwitch.checked = 1
                    }
                    else{
                        terrainFollowSwitch.checked = 0
                    }

                    readData.readFromDatabase("TERRAIN_SPACING");
                    terrainRadiusVal = readData.getParamValue();
                    if(terrainRadiusVal === 0)
                        terrainRadiusVal = 20
                    terrainRadiusRect.textBoxText = terrainRadiusVal
                }
                else{
                    terrainFollowSwitch.checkable = false
                    terrainEnableVal = 0
                    terrainRadiusRect.enabled = false
                    terrainFollowSwitch.enabled = false
                    terrainFollowSwitch.checked = 0
                }
            }
        }

        Label{
            id: terrainFollowLabel
            height: terrainSettingsRect.height * 0.05
            width: terrainSettingsRect.width * 0.25
            anchors.left: terrainEnableLabel.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() *  0.332
            anchors.verticalCenter: terrainEnableLabel.verticalCenter
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            text: LocalStrings.getLocalTextValue("follow")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color:StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: terrainFollowSwitch
            anchors.left: terrainFollowLabel.left
            anchors.leftMargin: terrainEnableLabel.width * 0.25
            anchors.verticalCenter: terrainFollowLabel.verticalCenter
            onCheckedChanged: {
                if(terrainFollowSwitch.checked === true)
                {
                    terrainFollowVal = 1
                }
                else{
                    terrainFollowVal = 0
                }
            }
        }

        GenericRectangle{
            id: terrainRadiusRect
            anchors.left: terrainFollowLabel.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.31//0.35
            anchors.top: parent.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.085
            textBoxTitle: LocalStrings.getLocalTextValue("terrainRadius")
            textBoxUnit: LocalStrings.getLocalTextValue("meter")
            textBoxRange: LocalStrings.getLocalTextValue("min1_5000")
            validator: IntValidator{bottom: 1;top: 5000;}
        }

        GenericRoundButton{
            id: updateButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin:  StyleGlobalConsts.windowHeight() * 0.068
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.075
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("update")
            onClicked: {
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkUpdtBtnTrn"))
                if(terrainRadiusRect.textBoxText >= 1 && terrainRadiusRect.textBoxText <= 5000){
                    terrainRadiusVal = terrainRadiusRect.textBoxText
                    TerrainSettings.setTerrainEnable(terrainEnableVal)
                    TerrainSettings.setTerrainFollow(terrainFollowVal)
                    TerrainSettings.setTerrainRadius(terrainRadiusVal)
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("updtParmTrn"))
                    generalSettingsMessage.messageDescription = LocalStrings.getLocalTextValue("paramUpdate")
                    GCSLogs.i(t,LocalStrings.getLocalTextValue("paramUpdate") + " "+"Tern Radis : "+ terrainRadiusVal)
                    generalSettingsMessage.show()
                }
                else{
                    generalSettingsParamValid.show()
                    GCSLogs.i(t,LocalStrings.getLocalTextValue("terrainRdsRange"))
                }
            }
        }
    }
}
