import QtQuick 2.0
import QtQuick 2.9
import QtQuick.Window 2.12
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import AudioModuleLib 1.0
import SettingsHandlerLib 1.0
import "qrc:/../../GenericComp"
import "qrc:/../../"


Rectangle {
    id : auralSettingsItem
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    objectName:LocalStrings.getLocalTextValue("auralSettings")
    property bool isAudioOnOff: AudioModule.getAudioStatus()
    onFocusChanged: {
        if(focus)
        {
            isAudioOnOff = AudioModule.getAudioStatus()
            soundSwitch.checked = isAudioOnOff
        }
    }

    Rectangle {
        id : settingsRect
        visible: false
        width: StyleGlobalConsts.getRectWidth()*2
        height: StyleGlobalConsts.getRectHeight()
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        anchors.left: parent.left
        anchors.leftMargin: StyleGlobalConsts.windowWidth() * 0.25
        anchors.top: auralSettingsItem.top
        anchors.horizontalCenter: auralSettingsItem.horizontalCenter

    Label{
        id : soundLabel
        anchors.top: settingsRect.top
        anchors.topMargin: settingsRect.height * 0.1
        anchors.left: parent.left
        anchors.leftMargin: settingsRect.height * 0.05
        width: soundLabelText.contentWidth
        height: soundLabelText.contentHeight
        Text{
            id: soundLabelText
            anchors.centerIn: parent
            text: LocalStrings.getLocalTextValue("soundLabelText")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
            font.weight: "DemiBold"
            color: StyleGlobalConsts.getTextSecondaryColor()
        }
    }

    GCSSwitch{
        id: soundSwitch
        anchors.left: soundLabel.right
        anchors.leftMargin: parent.width * 0.2
        anchors.verticalCenter: soundLabel.verticalCenter
        onCheckedChanged: {
            isAudioOnOff = soundSwitch.checked
            AudioModule.turnAudioOnOff(isAudioOnOff)
        }
    }

    Label{
        id: soundLabelNote
        anchors.top: soundLabel.bottom
        anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.02
        anchors.left: soundLabel.left
        text: LocalStrings.getLocalTextValue("soundLabelTextNote")
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
        color: StyleGlobalConsts.getTextSecondaryColor()
    }

    GenericRoundButton{
        id: updateButton
        anchors.bottom: parent.bottom
        anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.03
        anchors.right: parent.right
        anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.06
        isActive: true
        textBtn: LocalStrings.getLocalTextValue("update")
        onClicked: {
            SettingsHandler.readGeneralSettingsData()
            generalSettingsMessage.open()
        }
    }

    MessageBox{
        id: generalSettingsMessage
        messageDescription: LocalStrings.getLocalTextValue("paramUpdate")
        onOkButtonClickSignal: {
            generalSettingsMessage.hide()
        }
    }
    }
}
