import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtGraphicalEffects 1.12
import ReadDatabaseLib 1.0
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import FlightModesControllerLib 1.0
import "../../GenericComp"
import "../../"
import MainWindowGlobalContextLib 1.0

Rectangle {
    id : flightModesWindow
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    property int flightmode1
    property int flightmode2
    property int flightmode3
    property int flightmode4
    property int flightmode5
    property int flightmode6
    property int flightCustomeMode
    property int flightModeChannel
    property int flightCurrentMode
    property bool parameterSetEnabled : false

    ReadDatabase
    {
        id: readData
    }

    MessageBox{
        id: flightModesMessage
        messageDescription:LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            flightModesMessage.hide()
        }
    }

    function pop()
    {
        flightModesUpdateTimer.stop()
    }

    function flightModeOne(){
        flightMode1Rect.border.color = StyleGlobalConsts.getThemeColor()
        flightMode6Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode4Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode3Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode2Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode5Rect.border.color = StyleGlobalConsts.getTransparentColor()

    }

    function flightModeTwo(){
        flightMode2Rect.border.color = StyleGlobalConsts.getThemeColor()
        flightMode6Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode4Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode3Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode5Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode1Rect.border.color = StyleGlobalConsts.getTransparentColor()

    }
    function flightModeThree(){
        flightMode3Rect.border.color = StyleGlobalConsts.getThemeColor()
        flightMode6Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode4Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode5Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode2Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode1Rect.border.color = StyleGlobalConsts.getTransparentColor()
    }

    function flightModeFour(){
        flightMode4Rect.border.color = StyleGlobalConsts.getThemeColor()
        flightMode5Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode6Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode3Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode2Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode1Rect.border.color = StyleGlobalConsts.getTransparentColor()
    }

    function flightModeFive(){
        flightMode5Rect.border.color = StyleGlobalConsts.getThemeColor()
        flightMode6Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode4Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode3Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode2Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode1Rect.border.color = StyleGlobalConsts.getTransparentColor()

    }

    function flightModeSix(){
        flightMode6Rect.border.color = StyleGlobalConsts.getThemeColor()
        flightMode5Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode4Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode3Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode2Rect.border.color = StyleGlobalConsts.getTransparentColor()
        flightMode1Rect.border.color = StyleGlobalConsts.getTransparentColor()

    }
    Timer{
        id: flightModesUpdateTimer
        interval: 500
        running: false
        repeat: true
        onTriggered: {

            flightCurrentMode = FlightModesController.getRcChannelPwmValue()
            if(flightCurrentMode === 1){
                flightModeOne()
            }
            else if(flightCurrentMode === 2){
                flightModeTwo()
            }
            else if(flightCurrentMode === 3){
                flightModeThree()
            }
            else if(flightCurrentMode === 4){
                flightModeFour()
            }
            else if(flightCurrentMode === 5){
                flightModeFive()
            }
            else if(flightCurrentMode === 6){
                flightModeSix()
            }
        }
    }
    onFocusChanged: {

        if(focus){
            FlightModesController.getAllUpdatedFlightModesFromDatabase()
            FlightModesController.getRcChannelPwmValue()
            flightModesUpdateTimer.start()

            flightmode1 = FlightModesController.getFlightMode1()
            flightMode1Combobox.currentIndex =  flightmode1

            flightmode2 = FlightModesController.getFlightMode2()
            flightMode2Combobox.currentIndex = flightmode2

            flightmode3 = FlightModesController.getFlightMode3()
            flightMode3Combobox.currentIndex = flightmode3

            flightmode4 = FlightModesController.getFlightMode4()
            flightMode4Combobox.currentIndex = flightmode4

            flightmode5 = FlightModesController.getFlightMode5()
            flightMode5Combobox.currentIndex = flightmode5

            flightmode6 = FlightModesController.getFlightMode6()
            flightMode6Combobox.currentIndex = flightmode6

            flightModeChannel = FlightModesController.getFlightModeChannel()
            flightModeChannelCombobox.currentIndex = flightModeChannel

            flightCustomeMode = FlightModesController.getSimpleMode()
            flightCustomModeCombobox.currentIndex = flightCustomeMode

            FlightModesController.getRcChannelPwmValue()

        }
    }

    GenericTabBar {
        id: flightModesRect
        modelData: [{name:LocalStrings.getLocalTextValue("flightMode"),qmlUri:""}]
        tabRecHeight: StyleGlobalConsts.getRectHeight() *0.716

        Rectangle {
            id : flightModesMainRect
            width: StyleGlobalConsts.getRectWidth()  * 1.4
            height: StyleGlobalConsts.getRectHeight() *0.645
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.top: parent.top
            anchors.topMargin: parent.height *0.105
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.177
            z:1
            Label{
                id: flightModesLabel
                height: flightModesRect.height * 0.05
                width: flightModesRect.width * 0.5
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os === "android" ?  StyleGlobalConsts.windowHeight() * 0.15 : StyleGlobalConsts.windowHeight() * 0.075  //0.35
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.14
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                text: LocalStrings.getLocalTextValue("parametersSetByOEM")
                color: StyleGlobalConsts.redColor()
            }


                GenericComboBox{
                    id: flightModeChannelCombobox
                    enabled: parameterSetEnabled
                    anchors.left: parent.left
                    anchors.leftMargin: Qt.platform.os === "android" ?  StyleGlobalConsts.windowHeight() * 0.15 : StyleGlobalConsts.windowHeight() * 0.075
                    anchors.top: flightModesLabel.bottom
                    anchors.topMargin: flightModesLabel.width * 0.025
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText: LocalStrings.getLocalTextValue("flightModeChannel")
                    model:[ LocalStrings.getLocalTextValue("noassign"),
                        LocalStrings.getLocalTextValue("chan1"),
                        LocalStrings.getLocalTextValue("chan2"),
                        LocalStrings.getLocalTextValue("chan3"),
                        LocalStrings.getLocalTextValue("chan4"),
                        LocalStrings.getLocalTextValue("chan5"),
                        LocalStrings.getLocalTextValue("chan6"),
                        LocalStrings.getLocalTextValue("chan7"),
                        LocalStrings.getLocalTextValue("chan8")]
                    background: Rectangle {
                        id : flightModeChannelRect
                        radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                        color: StyleGlobalConsts.getGenericComponentColor()
                        border.color: StyleGlobalConsts.getTransparentColor()
                    }
                }

                GenericComboBox{
                    id: flightMode1Combobox
                    enabled: parameterSetEnabled
                    anchors.left: parent.left
                    anchors.leftMargin: Qt.platform.os === "android" ?  StyleGlobalConsts.windowHeight() * 0.15 : StyleGlobalConsts.windowHeight() * 0.075
                    anchors.top: flightModeChannelCombobox.bottom
                    anchors.topMargin: flightModesLabel.width * 0.055
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText: LocalStrings.getLocalTextValue("flightMode1")
                    rangeText: LocalStrings.getLocalTextValue("pWM0-1230")
                    model:[ LocalStrings.getLocalTextValue("stabilise"),
                        LocalStrings.getLocalTextValue("acro"),
                        LocalStrings.getLocalTextValue("althold"),
                        LocalStrings.getLocalTextValue("Auto"),
                        LocalStrings.getLocalTextValue("guild"),
                        LocalStrings.getLocalTextValue("loit"),
                        LocalStrings.getLocalTextValue("rtl"),
                        LocalStrings.getLocalTextValue("circle"),
                        LocalStrings.getLocalTextValue("land1"),
                        LocalStrings.getLocalTextValue("drift"),
                        LocalStrings.getLocalTextValue("sport"),
                        LocalStrings.getLocalTextValue("flip"),
                        LocalStrings.getLocalTextValue("autotun"),
                        LocalStrings.getLocalTextValue("posH"),
                        LocalStrings.getLocalTextValue("brake"),
                        LocalStrings.getLocalTextValue("throw"),
                        LocalStrings.getLocalTextValue("avoidadsb"),
                        LocalStrings.getLocalTextValue("guidednogps"),
                        LocalStrings.getLocalTextValue("smart_Rtl"),
                        LocalStrings.getLocalTextValue("flowhold"),
                        LocalStrings.getLocalTextValue("follow"),
                        LocalStrings.getLocalTextValue("zigzg")]
                    background: Rectangle {
                        id : flightMode1Rect
                        radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                        color: StyleGlobalConsts.getGenericComponentColor()
                        border.color: StyleGlobalConsts.getTransparentColor()
                    }

                }

                GenericComboBox{
                    id: flightMode2Combobox
                    enabled: parameterSetEnabled
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: flightCustomModeCombobox.bottom
                    anchors.topMargin: flightModesLabel.width * 0.055
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText: LocalStrings.getLocalTextValue("flightMode2")
                    rangeText: LocalStrings.getLocalTextValue("pWM1231-1360")
                    model:[  LocalStrings.getLocalTextValue("stabilise"),
                        LocalStrings.getLocalTextValue("acro"),
                        LocalStrings.getLocalTextValue("althold"),
                        LocalStrings.getLocalTextValue("Auto"),
                        LocalStrings.getLocalTextValue("guild"),
                        LocalStrings.getLocalTextValue("loit"),
                        LocalStrings.getLocalTextValue("rtl"),
                        LocalStrings.getLocalTextValue("circle"),
                        LocalStrings.getLocalTextValue("land1"),
                        LocalStrings.getLocalTextValue("drift"),
                        LocalStrings.getLocalTextValue("sport"),
                        LocalStrings.getLocalTextValue("flip"),
                        LocalStrings.getLocalTextValue("autotun"),
                        LocalStrings.getLocalTextValue("posH"),
                        LocalStrings.getLocalTextValue("brake"),
                        LocalStrings.getLocalTextValue("throw"),
                        LocalStrings.getLocalTextValue("avoidadsb"),
                        LocalStrings.getLocalTextValue("guidednogps"),
                        LocalStrings.getLocalTextValue("smart_Rtl"),
                        LocalStrings.getLocalTextValue("flowhold"),
                        LocalStrings.getLocalTextValue("follow"),
                        LocalStrings.getLocalTextValue("zigzg")]
                    background: Rectangle {
                        id : flightMode2Rect
                        radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                        color: StyleGlobalConsts.getGenericComponentColor()
                        border.color: StyleGlobalConsts.getTransparentColor()
                    }

                }

                GenericComboBox{
                    id: flightMode3Combobox
                    enabled: parameterSetEnabled
                    anchors.right: parent.right
                    anchors.rightMargin:StyleGlobalConsts.windowHeight() * 0.075
                    anchors.top: flightCustomModeCombobox.bottom
                    anchors.topMargin: flightModesLabel.width * 0.055
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText: LocalStrings.getLocalTextValue("flightMode3")
                    rangeText: LocalStrings.getLocalTextValue("pWM1361-1490")
                    model:[  LocalStrings.getLocalTextValue("stabilise"),
                        LocalStrings.getLocalTextValue("acro"),
                        LocalStrings.getLocalTextValue("althold"),
                        LocalStrings.getLocalTextValue("Auto"),
                        LocalStrings.getLocalTextValue("guild"),
                        LocalStrings.getLocalTextValue("loit"),
                        LocalStrings.getLocalTextValue("rtl"),
                        LocalStrings.getLocalTextValue("circle"),
                        LocalStrings.getLocalTextValue("land1"),
                        LocalStrings.getLocalTextValue("drift"),
                        LocalStrings.getLocalTextValue("sport"),
                        LocalStrings.getLocalTextValue("flip"),
                        LocalStrings.getLocalTextValue("autotun"),
                        LocalStrings.getLocalTextValue("posH"),
                        LocalStrings.getLocalTextValue("brake"),
                        LocalStrings.getLocalTextValue("throw"),
                        LocalStrings.getLocalTextValue("avoidadsb"),
                        LocalStrings.getLocalTextValue("guidednogps"),
                        LocalStrings.getLocalTextValue("smart_Rtl"),
                        LocalStrings.getLocalTextValue("flowhold"),
                        LocalStrings.getLocalTextValue("follow"),
                        LocalStrings.getLocalTextValue("zigzg")]
                    background: Rectangle {
                        id : flightMode3Rect
                        radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                        color: StyleGlobalConsts.getGenericComponentColor()
                        border.color: StyleGlobalConsts.getTransparentColor()
                    }

                }

                GenericComboBox{
                    id: flightMode4Combobox
                    enabled: parameterSetEnabled
                    anchors.left: parent.left
                    anchors.leftMargin: Qt.platform.os === "android" ?  StyleGlobalConsts.windowHeight() * 0.15 : StyleGlobalConsts.windowHeight() * 0.075
                    anchors.top: flightMode1Combobox.bottom
                    anchors.topMargin: Qt.platform.os === "android" ? flightModesLabel.width * 0.12 : flightModesLabel.width * 0.055
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText: LocalStrings.getLocalTextValue("flightMode4")
                    rangeText: LocalStrings.getLocalTextValue("pWM1491-1620")
                    model:[  LocalStrings.getLocalTextValue("stabilise"),
                        LocalStrings.getLocalTextValue("acro"),
                        LocalStrings.getLocalTextValue("althold"),
                        LocalStrings.getLocalTextValue("Auto"),
                        LocalStrings.getLocalTextValue("guild"),
                        LocalStrings.getLocalTextValue("loit"),
                        LocalStrings.getLocalTextValue("rtl"),
                        LocalStrings.getLocalTextValue("circle"),
                        LocalStrings.getLocalTextValue("land1"),
                        LocalStrings.getLocalTextValue("drift"),
                        LocalStrings.getLocalTextValue("sport"),
                        LocalStrings.getLocalTextValue("flip"),
                        LocalStrings.getLocalTextValue("autotun"),
                        LocalStrings.getLocalTextValue("posH"),
                        LocalStrings.getLocalTextValue("brake"),
                        LocalStrings.getLocalTextValue("throw"),
                        LocalStrings.getLocalTextValue("avoidadsb"),
                        LocalStrings.getLocalTextValue("guidednogps"),
                        LocalStrings.getLocalTextValue("smart_Rtl"),
                        LocalStrings.getLocalTextValue("flowhold"),
                        LocalStrings.getLocalTextValue("follow"),
                        LocalStrings.getLocalTextValue("zigzg")]
                    background: Rectangle {
                        id : flightMode4Rect
                        radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                        color: StyleGlobalConsts.getGenericComponentColor()
                        border.color: StyleGlobalConsts.getTransparentColor()
                    }

                }

                GenericComboBox{
                    id: flightMode5Combobox
                    enabled: parameterSetEnabled
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: flightMode2Combobox.bottom
                    anchors.topMargin:  Qt.platform.os === "android" ? flightModesLabel.width * 0.12 : flightModesLabel.width * 0.055
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText: LocalStrings.getLocalTextValue("flightMode5")
                    rangeText: LocalStrings.getLocalTextValue("pWM1621-1749")
                    model:[ LocalStrings.getLocalTextValue("stabilise"),
                        LocalStrings.getLocalTextValue("acro"),
                        LocalStrings.getLocalTextValue("althold"),
                        LocalStrings.getLocalTextValue("Auto"),
                        LocalStrings.getLocalTextValue("guild"),
                        LocalStrings.getLocalTextValue("loit"),
                        LocalStrings.getLocalTextValue("rtl"),
                        LocalStrings.getLocalTextValue("circle"),
                        LocalStrings.getLocalTextValue("land1"),
                        LocalStrings.getLocalTextValue("drift"),
                        LocalStrings.getLocalTextValue("sport"),
                        LocalStrings.getLocalTextValue("flip"),
                        LocalStrings.getLocalTextValue("autotun"),
                        LocalStrings.getLocalTextValue("posH"),
                        LocalStrings.getLocalTextValue("brake"),
                        LocalStrings.getLocalTextValue("throw"),
                        LocalStrings.getLocalTextValue("avoidadsb"),
                        LocalStrings.getLocalTextValue("guidednogps"),
                        LocalStrings.getLocalTextValue("smart_Rtl"),
                        LocalStrings.getLocalTextValue("flowhold"),
                        LocalStrings.getLocalTextValue("follow"),
                        LocalStrings.getLocalTextValue("zigzg")]
                    background: Rectangle {
                        id : flightMode5Rect
                        radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                        color: StyleGlobalConsts.getGenericComponentColor()
                        border.color: StyleGlobalConsts.getTransparentColor()
                    }

                }

                GenericComboBox{
                    id: flightMode6Combobox
                    enabled: parameterSetEnabled
                    anchors.right: parent.right
                    anchors.rightMargin:StyleGlobalConsts.windowHeight() * 0.075
                    anchors.top: flightMode3Combobox.bottom
                    anchors.topMargin:  Qt.platform.os === "android" ? flightModesLabel.width * 0.12 : flightModesLabel.width * 0.055
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText: LocalStrings.getLocalTextValue("flightMode6")
                    rangeText: LocalStrings.getLocalTextValue("pWM1750")
                    model:[ LocalStrings.getLocalTextValue("stabilise"),
                        LocalStrings.getLocalTextValue("acro"),
                        LocalStrings.getLocalTextValue("althold"),
                        LocalStrings.getLocalTextValue("Auto"),
                        LocalStrings.getLocalTextValue("guild"),
                        LocalStrings.getLocalTextValue("loit"),
                        LocalStrings.getLocalTextValue("rtl"),
                        LocalStrings.getLocalTextValue("circle"),
                        LocalStrings.getLocalTextValue("land1"),
                        LocalStrings.getLocalTextValue("drift"),
                        LocalStrings.getLocalTextValue("sport"),
                        LocalStrings.getLocalTextValue("flip"),
                        LocalStrings.getLocalTextValue("autotun"),
                        LocalStrings.getLocalTextValue("posH"),
                        LocalStrings.getLocalTextValue("brake"),
                        LocalStrings.getLocalTextValue("throw"),
                        LocalStrings.getLocalTextValue("avoidadsb"),
                        LocalStrings.getLocalTextValue("guidednogps"),
                        LocalStrings.getLocalTextValue("smart_Rtl"),
                        LocalStrings.getLocalTextValue("flowhold"),
                        LocalStrings.getLocalTextValue("follow"),
                        LocalStrings.getLocalTextValue("zigzg")]
                    background: Rectangle {
                        id : flightMode6Rect
                        radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                        color: StyleGlobalConsts.getGenericComponentColor()
                        border.color: StyleGlobalConsts.getTransparentColor()
                    }

                }

                GenericComboBox{
                    id: flightCustomModeCombobox
                    enabled: parameterSetEnabled
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: flightModesLabel.bottom
                    anchors.topMargin: flightModesLabel.width * 0.025
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText: LocalStrings.getLocalTextValue("customMode")
                    model:[ LocalStrings.getLocalTextValue("off"),
                        LocalStrings.getLocalTextValue("simple"),
                        LocalStrings.getLocalTextValue("sup_simple"),
                        LocalStrings.getLocalTextValue("custom")]
                }

                GenericRoundButton{
                    id: updateButton
                    visible: false
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.068
                    anchors.right: parent.right
                    anchors.rightMargin:StyleGlobalConsts.windowHeight() * 0.075
                    isActive: true
                    textBtn: LocalStrings.getLocalTextValue("update")
                    onClicked: {
                        FlightModesController.setFlightMode1(flightMode1Combobox.currentIndex)
                        FlightModesController.setFlightMode2(flightMode2Combobox.currentIndex)
                        FlightModesController.setFlightMode3(flightMode3Combobox.currentIndex)
                        FlightModesController.setFlightMode4(flightMode4Combobox.currentIndex)
                        FlightModesController.setFlightMode5(flightMode5Combobox.currentIndex)
                        FlightModesController.setFlightMode6(flightMode6Combobox.currentIndex)
                        FlightModesController.setFlightModeChannel(flightModeChannelCombobox.currentIndex)
                        FlightModesController.setSimpleMode(flightCustomModeCombobox.currentIndex)
                        flightModesMessage.show()
                    }
                }
            }
        }
    }
