import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import QtQuick.Dialogs 1.1
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
Dialog{
    id: rcPWMSettingPopup
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    width:  Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.5 : StyleGlobalConsts.windowWidth() * 0.32
    height:   Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.57 : StyleGlobalConsts.windowHeight() * 0.38

    property string messageDetails

    property string messageTitle: LocalStrings.getLocalTextValue("rCPWMSetting")
    property string messageDescription: ''
    property string messageDescriptionPWM: ''

    signal okButtonClickSignal();
    signal cancelButtonClickSignal();
    anchors.centerIn: ApplicationWindow.overlay

    onFocusChanged: {
        if(focus)
        {
            okButtonBgRect.color = StyleGlobalConsts.getThemeColor()
            okButtonText.color = StyleGlobalConsts.whiteColor()
            cancelButtonBgRect.color = StyleGlobalConsts.getTransparentColor()
            cancelButtonText.color = StyleGlobalConsts.getThemeColor()
            okButton.focus = true
        }
    }

    background: Rectangle
    {
        color : StyleGlobalConsts.getTransparentColor()
        radius: 7
    }

    property string wrap: Text.WordWrap

    property alias messageDescriptionPWM : messageDesc2Text.text

    property alias messageDescription : messageDescText.text

    Rectangle {
        id: messageBoxRectangle
        width: rcPWMSettingPopup.width
        height: rcPWMSettingPopup.height
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        radius: 10

        Label {
            id: messageTitleText
            text: messageTitle
            width:contentWidth
            height: contentHeight
            verticalAlignment: Text.AlignVCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
            font.letterSpacing: 1
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.05
            anchors.top: parent.top
            anchors.topMargin: messageTitleText.height * 0.5
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            font.weight: "DemiBold"
            color: StyleGlobalConsts.getTextSecondaryColor()

        }


        Rectangle{
            id : dividerLineRectangle
            width: rcPWMSettingPopup.width - (rcPWMSettingPopup.width * 0.1)
            height: 1.5
            radius: 2
            color: StyleGlobalConsts.getThemeColor()
            anchors.top: messageTitleText.bottom
            anchors.topMargin: messageTitleText.height * 0.4
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Rectangle{
            id: messageDescLabel
            height: Qt.platform.os == "android" ? messageBoxRectangle.height * 0.17 : messageBoxRectangle.height * 0.15
            width: parent.width * 0.38
            anchors.top: dividerLineRectangle.top
            anchors.topMargin: messageDescLabel.height * 0.8
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.05
            border.color: StyleGlobalConsts.getTextSecondaryColor()
            color: StyleGlobalConsts.getTransparentColor()
            radius: 5
            Text{
                id: messageDescText
                text: ""
                width: messageDescLabel.width * 0.9
                height: messageDescLabel.height
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.letterSpacing: 1
                font.weight: "Normal"
                verticalAlignment: Text.AlignVCenter
                anchors.left: messageDescLabel.left
                anchors.leftMargin: messageDescLabel.width * 0.1
                anchors.top: messageDescLabel.top
                font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
                wrapMode: Text.Wrap
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
        }
        Label{
            id : rcTurnOffLabel
            height: contentHeight
            width: contentWidth + 10
            anchors.top: messageDescLabel.top
            anchors.left: messageDescLabel.left
            anchors.topMargin: - messageDescLabel.height * 0.5
            text: LocalStrings.getLocalTextValue("rCTurnOffPWM")
            color: StyleGlobalConsts.getThemeColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
            font.weight: "DemiBold"
            background: Rectangle{
                color: StyleGlobalConsts.getTransparentColor()
                radius: 5
            }
        }


        Rectangle{
            id: messageDesc2Label
            height: Qt.platform.os == "android" ? messageBoxRectangle.height * 0.17 : messageBoxRectangle.height * 0.15
            width: parent.width * 0.38
            anchors.top: dividerLineRectangle.top
            anchors.topMargin: messageDesc2Label.height * 0.8
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.05
            border.color: StyleGlobalConsts.getTextSecondaryColor()
            color: StyleGlobalConsts.getTransparentColor()
            radius: 5
            Text{
                id: messageDesc2Text
                text: ""
                width: messageDesc2Label.width * 0.9
                height: messageDesc2Label.height
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.letterSpacing: 1
                font.weight: "Normal"
                verticalAlignment: Text.AlignVCenter
                anchors.left: messageDesc2Label.left
                anchors.top: messageDesc2Label.top
                anchors.leftMargin: messageDesc2Label.width * 0.1
                font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
                wrapMode: Text.Wrap
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
        }
        Label{
            id : rcTurnOnLabel
            height: contentHeight
            width: contentWidth + 10
            anchors.top: messageDesc2Label.top
            anchors.left: messageDesc2Label.left
            anchors.topMargin: - messageDesc2Label.height * 0.5
            text: LocalStrings.getLocalLogsTextValue("rCTurnOnPWM")
            color: StyleGlobalConsts.getThemeColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
            font.weight: "DemiBold"
            background: Rectangle{
                color: StyleGlobalConsts.getTransparentColor()
                radius: 5
            }
        }



        Label{
            id: messageText
            text: LocalStrings.getLocalTextValue("notePressTrimButt")
            height: messageBoxRectangle.height * 0.26
            width: parent.width * 0.85
            anchors.top: messageDesc2Label.bottom
            anchors.topMargin: dividerLineRectangle.width * 0.02
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.05
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.05

            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.letterSpacing: 1
            font.weight: "Normal"
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
            wrapMode: Text.WordWrap
            color: StyleGlobalConsts.getTextPrimaryColor()
            background: Rectangle{
                id: messageLabel
                height: parent.height
                width: parent.width
                color: StyleGlobalConsts.getTransparentColor()
                radius: 5
            }
        }

        RoundButton{
            id: okButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.04
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.05
            width: StyleGlobalConsts.defaultButtonWidth()
            height: StyleGlobalConsts.defaultButtonHeight()
            radius: StyleGlobalConsts.defaultButtonRadius()
            focus: true
            Text{
                id: okButtonText
                anchors.centerIn: okButton
                text: LocalStrings.getLocalTextValue("ok")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
                color: StyleGlobalConsts.whiteColor()
                font.letterSpacing: 0.5
            }
            onClicked: {
                rcPWMSettingPopup.okButtonClickSignal()
                okButtonBgRect.color = StyleGlobalConsts.getThemeColor()
                okButtonText.color = StyleGlobalConsts.whiteColor()
                cancelButtonBgRect.color = StyleGlobalConsts.getTransparentColor()
                cancelButtonText.color = StyleGlobalConsts.getThemeColor()
            }
            background: Rectangle{
                id: okButtonBgRect
                width: parent.width
                height: parent.height
                radius: parent.radius
                color: StyleGlobalConsts.getThemeColor()
                border.width: 1
                border.color: StyleGlobalConsts.getThemeColor()
            }
        }

        RoundButton{
            id: cancelButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.04
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.05
            width: StyleGlobalConsts.defaultButtonWidth()
            height: StyleGlobalConsts.defaultButtonHeight()
            radius: StyleGlobalConsts.defaultButtonRadius()
            Text{
                id: cancelButtonText
                anchors.centerIn: cancelButton
                text:LocalStrings.getLocalTextValue("cancel")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
                color: StyleGlobalConsts.getThemeColor()
                font.letterSpacing: 0.5
            }
            onClicked: {
                rcPWMSettingPopup.cancelButtonClickSignal()
                cancelButtonBgRect.color = StyleGlobalConsts.getThemeColor()
                cancelButtonText.color = StyleGlobalConsts.whiteColor()
                okButtonBgRect.color = StyleGlobalConsts.getTransparentColor()
                okButtonText.color = StyleGlobalConsts.getThemeColor()
            }
            background: Rectangle{
                id: cancelButtonBgRect
                width: parent.width
                height: parent.height
                radius: parent.radius
                color: StyleGlobalConsts.getTransparentColor()
                border.width: 1
                border.color: StyleGlobalConsts.getThemeColor()
            }
        }
    }

    function hide()
    {
        rcPWMSettingPopup.visible = false
    }

    function show()
    {
        rcPWMSettingPopup.visible = true
        okButtonText.text = LocalStrings.getLocalTextValue("ok")
        cancelButton.visible = true
    }
}
