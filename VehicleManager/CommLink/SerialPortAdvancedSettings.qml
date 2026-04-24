import QtQuick 2.5
import QtQuick.Controls 2.7
import QtQuick.Window 2.2
import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import QtQuick.Controls.Styles 1.3
import QtQuick.Dialogs 1.1
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import CommLinkSettingsLib 1.0
import "../../GenericComp"
import "../../"

Dialog{
    id: serialPortAdvancedSettings
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    width: StyleGlobalConsts.getPt_Custome(0.32, 0.3)
    height: StyleGlobalConsts.getPt_Custome(0.36, 0.32)
    property string messageDetails
    property string messageTitle: LocalStrings.getLocalTextValue("aeroGCS")
    property string messageDescription: ''
    signal okButtonClickSignal();
    signal cancelButtonClickSignal();
    anchors.centerIn: parent
    background: Rectangle
    {
        color : StyleGlobalConsts.getTransparentColor()
        radius: 10
    }

    MessageBox{
        id: telemTimeOutMessage
        messageDescription: LocalStrings.getLocalTextValue("telemTimeOutRangeMessage")
        onOkButtonClickSignal: {
            telemTimeOutMessage.hide()
        }
    }

    Rectangle{
        id :serialPortAdvancedSettingsRect
        width: serialPortAdvancedSettings.width
        height: serialPortAdvancedSettings.height
        radius: 10
        color: StyleGlobalConsts.getBackgroundSecondaryColor()

        Label {
            id: telemetryRatesLabel
            text: LocalStrings.getLocalTextValue("temelSettingsLabel")
            width: contentWidth
            height: contentHeight
            anchors.top: serialPortAdvancedSettingsRect.top
            anchors.topMargin: telemetryRatesLabel.height * 0.8
            anchors.left: serialPortAdvancedSettingsRect.left
            anchors.leftMargin: serialPortAdvancedSettingsRect.width * 0.115
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
            color: StyleGlobalConsts.getThemeColor()
        }


        Rectangle {
            id: telemetryRatesDivider
            width: parent.width * 0.9
            height: 1
            anchors.top: telemetryRatesLabel.bottom
            anchors.topMargin: telemetryRatesLabel.height * 0.4
            anchors.horizontalCenter: parent.horizontalCenter
            color: StyleGlobalConsts.getThemeColor()
            radius: 7
            opacity: 0.6
        }

        GenericComboBox{
            id: attitudeCombobox
            width: serialPortAdvancedSettingsRect.width * 0.32
            height: serialPortAdvancedSettingsRect.height * 0.082
            model: [LocalStrings.getLocalTextValue("-one"),
                LocalStrings.getLocalTextValue("singlezero"),
                LocalStrings.getLocalTextValue("one"),
                LocalStrings.getLocalTextValue("two"),
                LocalStrings.getLocalTextValue("three"),
                LocalStrings.getLocalTextValue("four"),
                LocalStrings.getLocalTextValue("five"),
                LocalStrings.getLocalTextValue("six"),
                LocalStrings.getLocalTextValue("seven"),
                LocalStrings.getLocalTextValue("eight"),
                LocalStrings.getLocalTextValue("nine"),
                LocalStrings.getLocalTextValue("ten"),
                LocalStrings.getLocalTextValue("fifty"),
                LocalStrings.getLocalTextValue("hundred")]
            currentIndex: 5
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            spacing: 1
            font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
            anchors.top: serialPortAdvancedSettingsRect.top
            anchors.topMargin: serialPortAdvancedSettingsRect.height * 0.2
            anchors.left: serialPortAdvancedSettingsRect.left
            anchors.leftMargin: serialPortAdvancedSettingsRect.width * 0.115
        }

        Label {
            id: attitudeSetingText
            text:LocalStrings.getLocalTextValue("attitude")
            width: contentWidth
            height: contentHeight
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()
            anchors.bottom: attitudeCombobox.top
            anchors.bottomMargin:  attitudeSetingText.height * 0.05
            anchors.left: attitudeCombobox.left
        }



        GenericComboBox{
            id: positionCombobox
            width: serialPortAdvancedSettingsRect.width * 0.32
            height: serialPortAdvancedSettingsRect.height * 0.082
            model: [LocalStrings.getLocalTextValue("-one"),
                LocalStrings.getLocalTextValue("singlezero"),
                LocalStrings.getLocalTextValue("one"),
                LocalStrings.getLocalTextValue("two"),
                LocalStrings.getLocalTextValue("three"),
                LocalStrings.getLocalTextValue("four"),
                LocalStrings.getLocalTextValue("five"),
                LocalStrings.getLocalTextValue("six"),
                LocalStrings.getLocalTextValue("seven"),
                LocalStrings.getLocalTextValue("eight"),
                LocalStrings.getLocalTextValue("nine"),
                LocalStrings.getLocalTextValue("ten"),
                LocalStrings.getLocalTextValue("twenty"),
                LocalStrings.getLocalTextValue("fifty"),
                LocalStrings.getLocalTextValue("hundred")]
            currentIndex: 4
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            spacing: 1
            font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
            anchors.top: serialPortAdvancedSettingsRect.top
            anchors.topMargin: serialPortAdvancedSettingsRect.height * 0.2
            anchors.right: serialPortAdvancedSettingsRect.right
            anchors.rightMargin: serialPortAdvancedSettingsRect.width * 0.115
        }

        Label {
            id: positionSetingText
            text:LocalStrings.getLocalTextValue("position")
            width: contentWidth
            height: contentHeight
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()
            anchors.bottom: positionCombobox.top
            anchors.bottomMargin: positionSetingText.height * 0.05
            anchors.left: positionCombobox.left
        }

        GenericComboBox{
            id: modeStatusCombobox
            width: serialPortAdvancedSettingsRect.width * 0.32
            height: serialPortAdvancedSettingsRect.height * 0.082
            model: [LocalStrings.getLocalTextValue("-one"),
                LocalStrings.getLocalTextValue("singlezero"),
                LocalStrings.getLocalTextValue("one"),
                LocalStrings.getLocalTextValue("two"),
                LocalStrings.getLocalTextValue("three"),
                LocalStrings.getLocalTextValue("four"),
                LocalStrings.getLocalTextValue("five"),
                LocalStrings.getLocalTextValue("six"),
                LocalStrings.getLocalTextValue("seven"),
                LocalStrings.getLocalTextValue("eight"),
                LocalStrings.getLocalTextValue("nine"),
                LocalStrings.getLocalTextValue("ten"),
                LocalStrings.getLocalTextValue("twentyfive"),
                LocalStrings.getLocalTextValue("thirtyfive"),
                LocalStrings.getLocalTextValue("fifty")]
            currentIndex: 3
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            spacing: 1
            font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
            anchors.top: attitudeCombobox.bottom
            anchors.topMargin: attitudeCombobox.height * 0.7
            anchors.left: serialPortAdvancedSettingsRect.left
            anchors.leftMargin: serialPortAdvancedSettingsRect.width * 0.115
        }

        Label {
            id: modeStatusText
            text: LocalStrings.getLocalTextValue("modestat")
            width: contentWidth
            height: contentHeight
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()
            anchors.bottom: modeStatusCombobox.top
            anchors.bottomMargin: modeStatusText.height * 0.05
            anchors.left: modeStatusCombobox.left
        }



        GenericComboBox{
            id: rcCombobox
            width: serialPortAdvancedSettingsRect.width * 0.32
            height: serialPortAdvancedSettingsRect.height * 0.082
            model: [LocalStrings.getLocalTextValue("-one"),
                LocalStrings.getLocalTextValue("singlezero"),
                LocalStrings.getLocalTextValue("one"),
                LocalStrings.getLocalTextValue("two"),
                LocalStrings.getLocalTextValue("three"),
                LocalStrings.getLocalTextValue("four"),
                LocalStrings.getLocalTextValue("five"),
                LocalStrings.getLocalTextValue("six"),
                LocalStrings.getLocalTextValue("seven"),
                LocalStrings.getLocalTextValue("eight"),
                LocalStrings.getLocalTextValue("nine"),
                LocalStrings.getLocalTextValue("ten"),
                LocalStrings.getLocalTextValue("twentyfive"),
                LocalStrings.getLocalTextValue("thirtyfive"),
                LocalStrings.getLocalTextValue("fifty") ]
            currentIndex: 3
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            spacing: 1
            font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
            anchors.top: attitudeCombobox.bottom
            anchors.topMargin: attitudeCombobox.height * 0.7
            anchors.right: serialPortAdvancedSettingsRect.right
            anchors.rightMargin: serialPortAdvancedSettingsRect.width * 0.115
        }

        Label {
            id: rcSettingText
            text:LocalStrings.getLocalTextValue("rc")
            width: contentWidth
            height: contentHeight
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()
            anchors.bottom: rcCombobox.top
            anchors.bottomMargin:  rcSettingText.height * 0.05
            anchors.left: rcCombobox.left
        }


        GenericComboBox{
            id: sensorCombobox
            width: serialPortAdvancedSettingsRect.width * 0.32
            height: serialPortAdvancedSettingsRect.height * 0.082
            model: [LocalStrings.getLocalTextValue("-one"),
                LocalStrings.getLocalTextValue("singlezero"),
                LocalStrings.getLocalTextValue("one"),
                LocalStrings.getLocalTextValue("two"),
                LocalStrings.getLocalTextValue("three"),
                LocalStrings.getLocalTextValue("four"),
                LocalStrings.getLocalTextValue("five"),
                LocalStrings.getLocalTextValue("six"),
                LocalStrings.getLocalTextValue("seven"),
                LocalStrings.getLocalTextValue("eight"),
                LocalStrings.getLocalTextValue("nine"),
                LocalStrings.getLocalTextValue("ten"),
                LocalStrings.getLocalTextValue("twentyfive"),
                LocalStrings.getLocalTextValue("fifty"),
                LocalStrings.getLocalTextValue("hundred")]
            currentIndex: 3
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            spacing: 1
            font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
            anchors.top: rcCombobox.bottom
            anchors.topMargin: rcCombobox.height * 0.7
            anchors.left: serialPortAdvancedSettingsRect.left
            anchors.leftMargin: serialPortAdvancedSettingsRect.width * 0.115
        }

        Label {
            id: sensorText
            text: LocalStrings.getLocalTextValue("sensor")
            width: contentWidth
            height: contentHeight
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()
            anchors.bottom: sensorCombobox.top
            anchors.bottomMargin: sensorText.height * 0.05
            anchors.left: sensorCombobox.left
        }


        Rectangle{
            id: connectResetRectangle
            width: serialPortAdvancedSettingsRect.width * 0.31
            height: serialPortAdvancedSettingsRect.height * 0.082
            anchors.top: rcCombobox.bottom
            anchors.topMargin: rcCombobox.height * 0.7
            anchors.left: rcCombobox.left
            anchors.rightMargin: serialPortAdvancedSettingsRect.width * 0.115
            color: StyleGlobalConsts.getTransparentColor()
            radius: 5

            Label {
                id: connectResetLabel
                text: LocalStrings.getLocalTextValue("connectResetLabel")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
                anchors.left: parent.left
                height: parent.height
                width: parent.width * 0.6
                color: StyleGlobalConsts.getTextSecondaryColor()
                verticalAlignment: Text.AlignVCenter
            }
            GCSCheckbox{
                id :connectResetCheckBox
                anchors.verticalCenter: connectResetLabel.verticalCenter
                anchors.right: parent.right
                checkable: true
                nextCheckState :{
                    if (checkState === Qt.Checked)
                    {
                        CommLinkSettings.setDTRBitValue(1)
                    }
                    else if (checkState === Qt.Unchecked)
                    {
                        CommLinkSettings.setDTRBitValue(0)
                    }
                }
            }

        }


        Rectangle {
            id: disconnectTimeRect
            width: serialPortAdvancedSettingsRect.width * 0.32
            height: serialPortAdvancedSettingsRect.height * 0.082
            anchors.top: sensorCombobox.bottom
            anchors.topMargin: sensorCombobox.height * 0.7
            anchors.left: serialPortAdvancedSettingsRect.left
            anchors.leftMargin: serialPortAdvancedSettingsRect.width * 0.115
            color: StyleGlobalConsts.getTransparentColor()
            radius: 5
            border.color: StyleGlobalConsts.getTextSecondaryColor()
            TextInput{
                id : disconnectTimeText
                height: parent.height
                width: parent.width
                verticalAlignment: Text.AlignVCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                inputMethodHints: Qt.ImhDigitsOnly
                validator: RegExpValidator { regExp: /[0-9]+/ }
                clip: true
                maximumLength: 4
                anchors.left: disconnectTimeRect.left
                anchors.leftMargin: (disconnectTimeRect.width * 0.1)
                color: StyleGlobalConsts.getTextPrimaryColor()
                text: ""
            }
        }
        Label {
            id: disconnectTimeLabel
            text: LocalStrings.getLocalTextValue("telemTimeOutLabel")
            width: contentWidth
            height: contentHeight
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()
            anchors.bottom: disconnectTimeRect.top
            anchors.bottomMargin:  rcSettingText.height * 0.05
            anchors.left: disconnectTimeRect.left
        }

        Label {
            id: disconnectTimeMinMaxLabel
            text: LocalStrings.getLocalTextValue("telemTimeOutRange")
            width: contentWidth * 0.2
            height: contentHeight
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()
            anchors.top: disconnectTimeRect.bottom
            anchors.topMargin:  rcSettingText.height * 0.05
            anchors.right: disconnectTimeRect.right
            anchors.rightMargin: disconnectTimeRect.height
        }

        GenericRoundButton{
            id : advancedSettingButton
            anchors.bottom: serialPortAdvancedSettingsRect.bottom
            anchors.bottomMargin: serialPortAdvancedSettingsRect.height * 0.08
            anchors.right: serialPortAdvancedSettingsRect.right
            anchors.rightMargin: serialPortAdvancedSettingsRect.width * 0.115
            textBtn:"Save"
            onClicked: {
                if(disconnectTimeText.text > 0 && disconnectTimeText.text <= 180){
                    MySerialPort.setDataStreamRate(sensorCombobox.currentText,
                                                   rcCombobox.currentText,
                                                   positionCombobox.currentText,
                                                   attitudeCombobox.currentText,
                                                   modeStatusCombobox.currentText,
                                                   1)
                    cancelButtonRect.color = StyleGlobalConsts.getTransparentColor()
                    cancelButtonRect.border.color = StyleGlobalConsts.getThemeColor()
                    cancelButtonText.color = StyleGlobalConsts.getThemeColor()
                    advancedSettingButtonRect.color = StyleGlobalConsts.getThemeColor()
                    advancedSettingButtonRect.border.color = StyleGlobalConsts.getThemeColor()
                    advancedButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
                    MySerialPort.setTelemTimeOut(disconnectTimeText.text )
                    hide()
                }
                else{
                    telemTimeOutMessage.show()
                }
            }
        }

        GenericRoundButton{
            id : cancelButton
            anchors.left: serialPortAdvancedSettingsRect.left
            anchors.leftMargin: serialPortAdvancedSettingsRect.width * 0.115
            anchors.bottom: serialPortAdvancedSettingsRect.bottom
            anchors.bottomMargin: serialPortAdvancedSettingsRect.height * 0.08
            textBtn: LocalStrings.getLocalTextValue("cancel")
            onClicked: {
                cancelButtonRect.color = StyleGlobalConsts.getThemeColor()
                cancelButtonRect.border.color = StyleGlobalConsts.getThemeColor()
                cancelButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
                advancedSettingButtonRect.color = StyleGlobalConsts.getTransparentColor()
                advancedSettingButtonRect.border.color = StyleGlobalConsts.getThemeColor()
                advancedButtonText.color = StyleGlobalConsts.getThemeColor()
                hide()
            }
        }
    }

    function hide()
    {
        serialPortAdvancedSettings.visible = false
    }

    function show()
    {
        serialPortAdvancedSettings.visible = true
        disconnectTimeText.text = MySerialPort.getTelemTimeOut()
    }
}
