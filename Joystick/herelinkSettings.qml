import QtQuick 2.11
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.11
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2

import SettingsHandlerLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import AudioModuleLib 1.0
import JoystickManagerLib 1.0
import JoystickConfigControllerLib 1.0
import MainWindowGlobalContextLib 1.0
import SensorComponentControllerLib 1.0
import GCSLogsLib 1.0
import "../GenericComp"
import "../"
import "./"


Rectangle{
    id: herelinkSettingsWindow
    objectName: LocalStrings.getLocalTextValue("hrlinkStting")
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundSecondaryColor()
    property int rcMode: 1;
    readonly property real _maxButtons: 16
    property var _activeJoystick: joystickManager.activeJoystick
    property var name
    property string t: LocalStrings.getLocalTextValue("hrlinkStting")
    property int channelButtonIndex: 0;
    property int oneButtonIndex: 0;
    property int twoButtonIndex: 0;
    property int threeButtonIndex: 0;
    property int fourButtonIndex: 0;
    property int fiveButtonIndex: 0;
    property int channelIndex: 0;

    Connections {
        target: _activeJoystick
        onRawButtonPressedChanged: {
            if (joysticSettingsRepet.itemAt(index)) {
                joysticSettingsRepet.itemAt(index).pressed = pressed
            }
        }
    }
    Connections{
        target : joystickManager
        onActiveJoystickChanged:{
            _activeJoystick  = joystickManager.activeJoystick
        }
    }
    Connections {
        target: _activeJoystick
        onAxisReverseChanged: {
            if (axisReverse.checked !== _activeJoystick.axisReverse[index]) {
                axisReverse.checked = _activeJoystick.axisReverse[index]
            }
        }
    }
    onFocusChanged: {
        if(focus)
        {
            joystickManager.init()
            _activeJoystick = joystickManager.activeJoystick
            controller.setManager(joystickManager)
            gimbleSettingsSwitch.checked = _activeJoystick.joystickEnabled
            if(MainWindowGlobalContext.getHerelinkFlagStatus() === 1){
                generalLabel.visible = false
                buttonAssignmentLabel.visible =false
                centerLabel.visible = false
                reverseLabel.visible = false
                sensorCalImage.visible = false

                skipButton.visible = false
                cancelButton.visible = false
                nextButton.visible = false

                centerLabel1.visible = false
                reverseLabel1.visible = false
            }
            else{
            }
        }
    }

    MessageBox{
        id: herelinkSettingsMessage
        messageDescription: LocalStrings.getLocalTextValue("joystickNote")
        onOkButtonClickSignal: {
            herelinkSettingsMessage.hide()
        }
    }
    GenericTabBar {
        id: flightModesRect
        modelData: [{name:LocalStrings.getLocalTextValue("joystickSettings"),qmlUri:""}]
        tabRecHeight: StyleGlobalConsts.getRectHeight()* 1.165

        Rectangle{
            id: herelinkSettingsRect
            width: StyleGlobalConsts.getRectWidth() * 1.4
            height: StyleGlobalConsts.getRectHeight()*1.09
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.top: parent.top
            anchors.topMargin: parent.height *0.1049
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.177
            z:1
            ScrollView {
                id: herelinkSettingsRectScrollView
                clip: true
                anchors.fill: parent
                ScrollBar.vertical.policy: ScrollBar.AlwaysOn
                bottomPadding: parent.height*0.2
                Flickable {
                    id : herelinkSettingsFlickable
                    contentHeight: (MainWindowGlobalContext.getHerelinkFlagStatus() === 1) ? StyleGlobalConsts.getHerelinkSettingsScrollViewHeight() * 0.4 : StyleGlobalConsts.getHerelinkSettingsScrollViewHeight() *0.98
                    width: parent.width
                    anchors.centerIn: parent.Center

                    Label{
                        id: generalLabel
                        anchors.left: parent.left
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.099
                        anchors.top: parent.top
                        anchors.topMargin: parent.height * 0.07
                        text:LocalStrings.getLocalTextValue("enablejoy")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Bold"
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }

                    GCSSwitch {
                        id: gimbleSettingsSwitch
                        anchors.left: generalLabel.right
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.04
                        anchors.verticalCenter: generalLabel.verticalCenter

                        onCheckedChanged: {
                            if (gimbleSettingsSwitch.checked) {
                                GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("enblJoyBtn"))
                                activeJoystickCombobox.visible = true
                                GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("actvJoyWnd"))
                            } else {
                                activeJoystickCombobox.visible = false
                            }
                            _activeJoystick.joystickEnabled = checked
                        }
                    }

                    GenericComboBox{
                        id: activeJoystickCombobox
                        visible: false
                        titleText: LocalStrings.getLocalTextValue("activeJoystick")
                        anchors.verticalCenter: generalLabel.verticalCenter
                        anchors.left: gimbleSettingsSwitch.right
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.16
                        focus: true
                        model:              joystickManager.joystickNames
                        onActivated:        joystickManager.activeJoystickName = textAt(index)
                        Component.onCompleted: {
                            var index = activeJoystickCombobox.find(joystickManager.activeJoystickName)
                            if (index === -1) {
                                console.warn(qsTr("Active joystick name not in combo"), joystickManager.activeJoystickName)
                            } else {

                                activeJoystickCombobox.currentIndex = index
                            }
                        }
                        Connections {
                            target: joystickManager
                            onAvailableJoysticksChanged: {
                                var index = activeJoystickCombobox.find(joystickManager.activeJoystickName)
                                if (index >= 0) {
                                    activeJoystickCombobox.currentIndex = index
                                }
                            }
                        }
                    }

                    Label{
                        id: buttonAssignmentLabel
                        visible: _activeJoystick !== null
                        height: herelinkSettingsRect.height * 0.05
                        width: herelinkSettingsRect.width * 0.2
                        anchors.left: parent.left
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.0995
                        anchors.top: activeJoystickCombobox.bottom
                        anchors.topMargin: herelinkSettingsRect.height * 0.07
                        text: LocalStrings.getLocalTextValue("buttonAssignment")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Bold"
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                    Label{
                        id: reverseLabel
                        visible: _activeJoystick !== null
                        height: herelinkSettingsRect.height * 0.045
                        width: herelinkSettingsRect.width * 0.04
                        anchors.left: buttonAssignmentLabel.right
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.095
                        anchors.top: activeJoystickCombobox.bottom
                        anchors.topMargin: herelinkSettingsRect.height * 0.07
                        text: LocalStrings.getLocalTextValue("joystickReverse")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Bold"
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }

                    Label{
                        id: centerLabel
                        visible: _activeJoystick !== null // Only show when the joystick is connected
                        height: herelinkSettingsRect.height * 0.045
                        width: herelinkSettingsRect.width * 0.09
                        anchors.left: reverseLabel.right
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.015
                        anchors.top: activeJoystickCombobox.bottom
                        anchors.topMargin: herelinkSettingsRect.height * 0.07
                        text: LocalStrings.getLocalTextValue("joystickCenter")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Bold"
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                    Label{
                        id: reverseLabel1
                        visible: _activeJoystick !== null // Only show when the joystick is connected
                        height: herelinkSettingsRect.height * 0.045
                        width: herelinkSettingsRect.width * 0.04
                        anchors.left: centerLabel.right
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.39
                        anchors.top: activeJoystickCombobox.bottom
                        anchors.topMargin: herelinkSettingsRect.height * 0.07
                        text: LocalStrings.getLocalTextValue("joystickReverse")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Bold"
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                    Label{
                        id: centerLabel1
                        visible: _activeJoystick !== null // Only show when the joystick is connected
                        height: herelinkSettingsRect.height * 0.045
                        width: herelinkSettingsRect.width * 0.07
                        anchors.left: reverseLabel1.right
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.02
                        anchors.top: activeJoystickCombobox.bottom
                        anchors.topMargin: herelinkSettingsRect.height * 0.07
                        text: LocalStrings.getLocalTextValue("joystickCenter")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Bold"
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                    ColumnLayout {
                        id:         flowColumn
                        height: herelinkSettingsRect.height
                        width: herelinkSettingsRect.width
                        anchors.left: parent.left
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.04
                        anchors.top: reverseLabel.bottom
                        spacing:   StyleGlobalConsts.getRectHeight() * 0.07
                        GridLayout {
                            id: buttonFlow
                            Layout.preferredWidth:  parent.width*0.9
                            Layout.preferredHeight :  parent.height*0.9
                            Layout.alignment: Qt.AlignCenter
                            columns: 2
                            rowSpacing: 40
                            columnSpacing: 50
                            Repeater {
                                id:             joysticSettingsRepet
                                model:          _activeJoystick ?  _activeJoystick.totalButtonCount : []
                                Row {
                                    spacing:                8
                                    property bool pressed
                                    property var  currentAssignableAction: _activeJoystick ? _activeJoystick.assignableActions[index] : null
                                    Rectangle
                                    {
                                        id: channelLabelRect
                                        width: StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.5
                                        height: width
                                        radius: width/2
                                        border.width: 1
                                        border.color: StyleGlobalConsts.getHrLinkBoderClr()
                                        color: pressed ?  StyleGlobalConsts.getThemeColor() : StyleGlobalConsts.getTransparentColor()
                                        Text {
                                            id: channelLabelRectText
                                            text: index
                                            anchors.centerIn: parent
                                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                            font.weight: "DemiBold"
                                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                                            color: StyleGlobalConsts.getTextPrimaryColor()
                                        }
                                    }
                                    GenericComboBox
                                    {
                                        id: channelButtonCombobox
                                        model: _activeJoystick ? _activeJoystick.assignableActionTitles : []

                                        function _findCurrentButtonAction() {
                                            if(_activeJoystick) {
                                                var i = find(_activeJoystick.buttonActions[modelData])
                                                if(i < 0) i = 0
                                                currentIndex = i
                                            }
                                        }

                                        Component.onCompleted:
                                            _findCurrentButtonAction()


                                        onModelChanged: {
                                            _findCurrentButtonAction()
                                            name = _activeJoystick.getButtonAction(index)
                                            if(name.includes("RC Channel")) {

                                                reverseCheckbox.enabled = true
                                                centerCheckbox.enabled = true
                                            }
                                            else {
                                                reverseCheckbox.enabled = false
                                                centerCheckbox.enabled = false
                                                reverseCheckbox.checked = false
                                                centerCheckbox.checked = false
                                            }
                                        }


                                        onActivated: {
                                            _activeJoystick.setButtonAction(modelData, textAt(index))
                                            var name1 = _activeJoystick.getButtonAction(modelData)
                                            if(name1.includes("RC Channel")) {

                                                reverseCheckbox.enabled = true
                                                centerCheckbox.enabled = true
                                            }
                                            else {
                                                reverseCheckbox.enabled = false
                                                centerCheckbox.enabled = false
                                                reverseCheckbox.checked = false
                                                centerCheckbox.checked = false
                                            }
                                        }
                                        focus: true
                                    }


                                    Rectangle {
                                        id:reverseCenterCheckboxRect
                                        width: StyleGlobalConsts.getRectWidth() * 0.2
                                        height: reverseCheckbox.height
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: StyleGlobalConsts.getTransparentColor()
                                        GCSCheckbox{
                                            id : reverseCheckbox
                                            checked: _activeJoystick.getReverseButtn(index)
                                            anchors.left: parent.left

                                            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.02
                                            checkable: true
                                            onCheckedChanged: {
                                                _activeJoystick.setReverseButtn(index,checked)
                                            }
                                        }
                                        GCSCheckbox{
                                            id : centerCheckbox
                                            anchors.left: reverseCheckbox.right
                                            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.04
                                            checked: _activeJoystick.getCentButtn(index)
                                            checkable: true
                                            onCheckedChanged :  {
                                                _activeJoystick.setCentButtn(index,checked)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        Column {
                            id:                 calCol
                            Layout.preferredWidth:  parent.width
                            Layout.alignment: Qt.AlignCenter
                            spacing: StyleGlobalConsts.getRectHeight() * 0.025
                            topPadding: parent.height * 0.105

                            Item {
                                height:         1
                                width:          1
                            }
                            Row {
                                spacing:            StyleGlobalConsts.getRectHeight() * 0.265
                                Column {
                                    spacing:            StyleGlobalConsts.getRectHeight() * 0.052
                                    anchors.verticalCenter: parent.verticalCenter
                                    leftPadding:  parent.width * 0.065
                                    Connections {
                                        target: controller
                                        onAxisValueChanged: {
                                            if (axisMonitorRepeater.itemAt(axis)) {
                                                axisMonitorRepeater.itemAt(axis).axis.axisValue = value
                                            }
                                        }
                                        onAxisDeadbandChanged: {
                                            if (axisMonitorRepeater.itemAt(axis)) {
                                                axisMonitorRepeater.itemAt(axis).axis.deadbandValue = value
                                            }
                                        }
                                    }

                                    Repeater {
                                        id:             axisMonitorRepeater
                                        model:          _activeJoystick ? _activeJoystick.axisCount : 0
                                        width:          parent.width
                                        Row {
                                            spacing:    StyleGlobalConsts.getRectHeight() * 0.042
                                            // Need this to get to loader from Connections above
                                            property Item axis: theAxis
                                            property Item reverse: axisReverse
                                            Label {
                                                id:     axisLabel
                                                text:   modelData
                                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                                font.weight: "Bold"
                                                font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                                                color: StyleGlobalConsts.getTabbarSelectionColor()
                                            }
                                            AxisMonitor {
                                                id:                     theAxis
                                                height:                 StyleGlobalConsts.getRectHeight() * 0.03
                                                width:                  StyleGlobalConsts.getRectHeight() * 0.385
                                                //                                            narrowIndicator:        true
                                                __barColor: StyleGlobalConsts.getThemeColor()

                                                mapped:                 true
                                                reversed:               false
                                                deadbandColor: StyleGlobalConsts.getSliderBckGrdColor()
                                                MouseArea {
                                                    id:                 deadbandMouseArea
                                                    anchors.fill:       parent.item
                                                    enabled:            controller.deadbandToggle
                                                    //                                                preventStealing:    true


                                                    property real startX
                                                    property real direction
                                                    onPressed: {
                                                        startX = mouseX
                                                        direction = startX > width/2 ? 1 : -1
                                                        parent.item.deadbandColor = StyleGlobalConsts.getSliderBckGrdColor()
                                                    }
                                                    onPositionChanged: {
                                                        var mouseToDeadband = 32768/(width/2) // Factor to have deadband follow the mouse movement
                                                        var newValue = parent.item.deadbandValue + direction*(mouseX - startX)*mouseToDeadband
                                                        if ((newValue > 0) && (newValue <32768)){parent.item.deadbandValue=newValue;}
                                                        startX = mouseX
                                                    }
                                                    onReleased: {
                                                        controller.setDeadbandValue(modelData,parent.item.deadbandValue)
                                                        parent.item.deadbandColor = StyleGlobalConsts.getSliderBckGrdColor()
                                                    }
                                                }
                                            }

                                            GCSCheckbox{
                                                id : axisReverse
                                                checked : _activeJoystick.axisReverse[index]
                                                checkable: true
                                                onCheckedChanged: {
                                                    if (checked !== _activeJoystick.axisReverse[index]) {
                                                        _activeJoystick.setAxisReverse(index, checked)
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                Column {
                                    id:joystImgCl
                                    visible: _activeJoystick !== null // Only show when the joystick is connected
                                    spacing: StyleGlobalConsts.getRectHeight() * 0.3
                                    anchors.verticalCenter: parent.verticalCenter

                                    Rectangle {
                                        width:          Math.round(herelinkSettingsRect.width*0.3-herelinkSettingsRect.width*0.01)//(10 * 35)
                                        height:         Math.round(width * 0.5625)
                                        radius:         1
                                        color:          StyleGlobalConsts.getTransparentColor()
                                        property bool hasStickPositions: controller.stickPositions.length === 4
                                        Image {
                                            id: sensorCalImage
                                            source: "qrc:/Assets/joystick.png"
                                            anchors.fill: parent
                                            fillMode: Image.PreserveAspectFit
                                        }
                                        Label {
                                            id: statusLabel
                                            text:           controller.statusText
                                            wrapMode:       Text.WordWrap
                                            color: StyleGlobalConsts.getThemeColor()
                                            horizontalAlignment: Text.AlignHCenter
                                            anchors.top: parent.top
                                            anchors.topMargin: parent.height*1.09
                                            anchors.horizontalCenter: parent.horizontalCenter
                                        }
                                        Rectangle {
                                            color:  "grey"
                                            width:  parent.width * 0.07
                                            height: width
                                            radius: width * 0.5
                                            visible: parent.hasStickPositions
                                            x:      (parent.width  * controller.stickPositions[0]) - (width  * 0.5)
                                            y:      (parent.height * controller.stickPositions[1]) - (height * 0.5)
                                        }

                                        Rectangle {
                                            color:  "grey"
                                            width:  parent.width * 0.07
                                            height: width
                                            radius: width * 0.5
                                            visible: parent.hasStickPositions
                                            x:      (parent.width  * controller.stickPositions[2]) - (width  * 0.5)
                                            y:      (parent.height * controller.stickPositions[3]) - (height * 0.5)
                                        }
                                    }
                                }
                                //---------------------------------------------------------------------
                                // Monitor
                            }
                            // Command Buttons
                            Row {
                                id : buttonsrows
                                spacing:  StyleGlobalConsts.getRectHeight() * 0.09
                                topPadding: parent.height*0.175
                                leftPadding:  parent.width * 0.056
                                GenericRoundButton{
                                    id:         skipButton
                                    visible: _activeJoystick !== null && joystickManager.activeJoystick.requiresCalibration
                                    focus: true
                                    textBtn: LocalStrings.getLocalTextValue("skip")
                                    palette {
                                        button: enabled ? skipButton.setActive(true) : skipButton.setActive(false)
                                    }
                                    enabled:    controller.calibrating ? controller.skipEnabled : false
                                    onClicked:  controller.skipButtonClicked()
                                }
                                GenericRoundButton {
                                    id : cancelButton
                                    visible: _activeJoystick !== null && joystickManager.activeJoystick.requiresCalibration
                                    focus: true
                                    textBtn: LocalStrings.getLocalTextValue("cancel")
                                    palette {
                                        button: enabled ? cancelButton.setActive(true) : cancelButton.setActive(false)
                                    }
                                    enabled:    controller.calibrating
                                    onClicked: {
                                        if(controller.calibrating)
                                            controller.cancelButtonClicked()
                                    }
                                }
                                GenericRoundButton {
                                    id : nextButton
                                    visible: _activeJoystick !== null && joystickManager.activeJoystick.requiresCalibration
                                    focus: true
                                    textBtn: controller.calibrating ? qsTr("Next") : qsTr("Start")
                                    palette {
                                        button: enabled ? nextButton.setActive(true) : nextButton.setActive(false)
                                    }
                                    enabled:    controller.calibrating ? controller.nextEnabled : true
                                    onClicked:  controller.nextButtonClicked()
                                }
                                Item {
                                    width: _activeJoystick !== null && joystickManager.activeJoystick.requiresCalibration ? StyleGlobalConsts.getRectHeight() * 0.55 : StyleGlobalConsts.getRectHeight() * 1.12// Adjust this width to push the update button further to the right
                                    height: 1 // Minimal height to avoid affecting the Row layout
                                }

                                GenericRoundButton{
                                    id: updateButton
                                    visible: _activeJoystick !== null
                                    textBtn: LocalStrings.getLocalTextValue("update")
                                    isActive:true
                                    onClicked: {
                                        _activeJoystick = joystickManager.activeJoystick
                                        herelinkSettingsMessage.show()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
