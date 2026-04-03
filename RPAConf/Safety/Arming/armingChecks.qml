import QtQuick 2.0
import QtQuick.Controls 2.5
import QtQuick.Controls.Styles 1.4
import QtQuick.Dialogs 1.2
import ArmingCheckLib 1.0
import ReadDatabaseLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import QtGraphicalEffects 1.12
import MainWindowGlobalContextLib 1.0
import "../../../GenericComp"
import "../../../"

Rectangle {
    id: armingChecksItem
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 0.72
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    enabled: false

    property bool isAllClicked: false

    ReadDatabase{
        id: readdata
    }

    ArmingCheck{
        id: m_armingCheck
    }

    function refresh() {
        readdata.readFromDatabase("ARMING_CHECK");
        var armingVal = readdata.getParamValue()
        if(armingVal & (1<<0))
        {
            allACSwitch.checked = true
            barometerACSwitch.checked = true
            compassACSwitch.checked = true
            gpsLockACSwitch.checked = true
            insLockACSwitch.checked = true
            parametersLockACSwitch.checked = true
            rcChannelsACSwitch.checked = true
            boardVtgACSwitch.checked = true
            batteryLevelACSwitch.checked = true
            airspeedACSwitch.checked = true
            loggingAvailableACSwitch.checked = true
            hssACSwitch.checked = true
            gpsConfACSwitch.checked = true
        }
        if(armingVal & (1<<1))
        {
            barometerACSwitch.checked = true
        }
        if(armingVal & (1<<2))
        {
            compassACSwitch.checked = true
        }
        if(armingVal & (1<<3))
        {
            gpsLockACSwitch.checked = true
        }
        if(armingVal & (1<<4))
        {
            insLockACSwitch.checked = true
        }
        if(armingVal & (1<<5))
        {
            parametersLockACSwitch.checked = true
        }
        if(armingVal & (1<<6))
        {
            rcChannelsACSwitch.checked = true
        }
        if(armingVal & (1<<7))
        {
            boardVtgACSwitch.checked = true
        }
        if(armingVal & (1<<8))
        {
            batteryLevelACSwitch.checked = true
        }
        if(armingVal & (1<<9))
        {
            airspeedACSwitch.checked = true
        }
        if(armingVal & (1<<10))
        {
            loggingAvailableACSwitch.checked = true
        }
        if(armingVal & (1<<11))
        {
            hssACSwitch.checked = true
        }
        if(armingVal & (1<<12))
        {
            gpsConfACSwitch.checked = true
        }
    }

    function checkChangeFunction(state)
    {
        if(state === LocalStrings.getLocalTextValue("allLabel"))
        {
            barometerACSwitch.checked = false
            compassACSwitch.checked = false
            gpsLockACSwitch.checked = false
            insLockACSwitch.checked = false
            parametersLockACSwitch.checked = false
            rcChannelsACSwitch.checked = false
            boardVtgACSwitch.checked = false
            batteryLevelACSwitch.checked = false
            airspeedACSwitch.checked = false
            loggingAvailableACSwitch.checked = false
            hssACSwitch.checked = false
            gpsConfACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("allLabel"))
        {
            allACSwitch.checked = false
        }

        if(state === LocalStrings.getLocalTextValue("barometer"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("compass1"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("gpsLock"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("insLock"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("parameters"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("rcChannel1"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("boardVtg"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("batteryLevel"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("airspeed"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("loggingAvailable"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("hss"))
        {
            allACSwitch.checked = false
        }
        if(state === LocalStrings.getLocalTextValue("gpsConf"))
        {
            allACSwitch.checked = false
        }
    }

    MessageBox{
        id: armingChecksMessage
        messageTitle: LocalStrings.getLocalTextValue("gcs_title")
        messageDescription: LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            armingChecksMessage.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDetails:  LocalStrings.getLocalTextValue("ok")
        messageDescription: LocalStrings.getLocalTextValue("serialPortNotConnected")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
            serialPortDialog.showSerialPort()
        }
        onCancelButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    Rectangle{
        id: armingChecksRect
        visible: true
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() * 0.72
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1

        Label{
            id: parametersEnableNote
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            anchors.top: parent.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.068
            text: LocalStrings.getLocalTextValue("parametersSetByOEM")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
            color: StyleGlobalConsts.redColor()
        }

        Label{
            id: allACLabel
            anchors.top: parent.top
            anchors.topMargin: armingChecksRect.height * 0.28
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() *  0.075
            text: LocalStrings.getLocalTextValue("all")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: allACSwitch
            anchors.left: allACLabel.left
            anchors.leftMargin: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.17 : StyleGlobalConsts.windowHeight() * 0.11
            anchors.verticalCenter: allACLabel.verticalCenter
            onPressed: {
                isAllClicked = true
            }
            onCheckedChanged: {
                if(allACSwitch.checked === true)
                {
                    barometerACSwitch.checked = true
                    compassACSwitch.checked = true
                    gpsLockACSwitch.checked = true
                    insLockACSwitch.checked = true
                    parametersLockACSwitch.checked = true
                    rcChannelsACSwitch.checked = true
                    boardVtgACSwitch.checked = true
                    batteryLevelACSwitch.checked = true
                    airspeedACSwitch.checked = true
                    loggingAvailableACSwitch.checked = true
                    hssACSwitch.checked = true
                    gpsConfACSwitch.checked = true
                }
                else{
                    if(isAllClicked === true)
                    {
                        var all
                        checkChangeFunction(LocalStrings.getLocalTextValue("allLabel"))
                    }
                    else{
                        var all1
                        checkChangeFunction(LocalStrings.getLocalTextValue("allLabel1"))
                    }
                    allACSwitch.checked = false
                }
            }
        }

        Label{
            id: barometerACLabel
            anchors.top: allACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.15
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() *  0.075
            text: LocalStrings.getLocalTextValue("barometer1")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: barometerACSwitch
            anchors.left: barometerACLabel.left
            anchors.leftMargin:  Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.17 : StyleGlobalConsts.windowHeight() * 0.11
            anchors.verticalCenter: barometerACLabel.verticalCenter

            onCheckedChanged: {
                if(barometerACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("barometer"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: compassACLabel
            anchors.top: allACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.15
            anchors.left: barometerACLabel.left
            anchors.leftMargin:Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.36 : StyleGlobalConsts.windowHeight() * 0.3
            text: LocalStrings.getLocalTextValue("compass2")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: compassACSwitch
            anchors.left: compassACLabel.left
            anchors.leftMargin:  Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.17 : StyleGlobalConsts.windowHeight() * 0.122
            anchors.verticalCenter: compassACLabel.verticalCenter
            onCheckedChanged: {
                if(compassACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("compass1"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: gpsLockACLabel
            anchors.top: allACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.15
            anchors.left: airspeedACLabel.left
            anchors.leftMargin: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.34 : StyleGlobalConsts.windowHeight() *  0.287
            text: LocalStrings.getLocalTextValue("gPSLock")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: gpsLockACSwitch
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.052
            anchors.verticalCenter: gpsLockACLabel.verticalCenter
            onCheckedChanged: {
                if(gpsLockACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("gpsLock"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: insACLabel
            anchors.top: barometerACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.13
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() *  0.075
            text: LocalStrings.getLocalTextValue("iNS")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: insLockACSwitch
            anchors.left: insACLabel.left
            anchors.leftMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.17 : StyleGlobalConsts.windowHeight() * 0.11
            anchors.verticalCenter: insACLabel.verticalCenter
            onCheckedChanged: {
                if(insLockACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("insLock"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: parametersACLabel
            anchors.top: airspeedACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.13
            anchors.left: loggingAvailableACLabel.left
            anchors.leftMargin:Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.36 : StyleGlobalConsts.windowHeight() * 0.3
            text: LocalStrings.getLocalTextValue("parameters1")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: parametersLockACSwitch
            anchors.left: parametersACLabel.left
            anchors.leftMargin:  Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.17 : StyleGlobalConsts.windowHeight() * 0.11
            anchors.verticalCenter: parametersACLabel.verticalCenter
            onCheckedChanged: {
                if(parametersLockACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("parameters"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: rcChannelsACLabel
            anchors.top: gpsLockACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.13
            anchors.left: parametersACLabel.left
            anchors.leftMargin:Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.36 : StyleGlobalConsts.windowHeight() *0.287
            text: LocalStrings.getLocalTextValue("rCChannels")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: rcChannelsACSwitch
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.052
            anchors.verticalCenter: rcChannelsACLabel.verticalCenter
            onCheckedChanged: {
                if(rcChannelsACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("rcChannel1"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: boardVtgACLabel
            anchors.top: loggingAvailableACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.13
            anchors.left: hssACLabel.left
            anchors.leftMargin:Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.36 : StyleGlobalConsts.windowHeight() * 0.3
            text: LocalStrings.getLocalTextValue("boardVoltage")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: boardVtgACSwitch
            anchors.left: boardVtgACLabel.left
            anchors.leftMargin:  Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.17 : StyleGlobalConsts.windowHeight() * 0.122
            anchors.verticalCenter: boardVtgACLabel.verticalCenter
            onCheckedChanged: {
                if(boardVtgACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("boardVtg"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: batteryLevelACLabel
            anchors.top: parametersACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.13
            anchors.left: boardVtgACLabel.left
            anchors.leftMargin:Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.36 : StyleGlobalConsts.windowHeight() * 0.3
            text: LocalStrings.getLocalTextValue("batteryLevel1")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: batteryLevelACSwitch
            anchors.left: batteryLevelACLabel.left
            anchors.leftMargin:  Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.17 : StyleGlobalConsts.windowHeight() * 0.11
            anchors.verticalCenter: batteryLevelACLabel.verticalCenter
            onCheckedChanged: {
                if(batteryLevelACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("batteryLevel"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: airspeedACLabel
            anchors.top: allACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.15
            anchors.left: compassACLabel.left
            anchors.leftMargin: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.34 : StyleGlobalConsts.windowHeight() *  0.3 //0.35
            text: LocalStrings.getLocalTextValue("airspeed1")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: airspeedACSwitch
            anchors.left: airspeedACLabel.left
            anchors.leftMargin:  Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.17 : StyleGlobalConsts.windowHeight() * 0.11

            anchors.verticalCenter: airspeedACLabel.verticalCenter
            onCheckedChanged: {
                if(airspeedACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("airspeed"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: loggingAvailableACLabel
            anchors.top: compassACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.13
            anchors.left: insACLabel.left
            anchors.leftMargin:Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.36 : StyleGlobalConsts.windowHeight() * 0.3
            text: LocalStrings.getLocalTextValue("loggingAvailable1")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: loggingAvailableACSwitch
            anchors.left: loggingAvailableACLabel.left
            anchors.leftMargin:  Qt.platform.os == "android"?StyleGlobalConsts.windowHeight() * 0.23 : StyleGlobalConsts.windowHeight() * 0.122
            anchors.verticalCenter: loggingAvailableACLabel.verticalCenter
            onCheckedChanged: {
                if(loggingAvailableACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("loggingAvailable"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: hssACLabel
            anchors.top: insACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.13
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() *  0.075
            text: LocalStrings.getLocalTextValue("hardwareSafety")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: hssACSwitch
            anchors.left: hssACLabel.left
            anchors.leftMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.17 : StyleGlobalConsts.windowHeight() * 0.11
            anchors.verticalCenter: hssACLabel.verticalCenter
            onCheckedChanged: {
                if(hssACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("hss"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        Label{
            id: gpsConfACLabel
            anchors.top: rcChannelsACLabel.bottom
            anchors.topMargin: armingChecksRect.height * 0.13
            anchors.left: batteryLevelACLabel.left
            anchors.leftMargin:Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.36 : StyleGlobalConsts.windowHeight() * 0.287
            text: LocalStrings.getLocalTextValue("gpsConfig")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: gpsConfACSwitch
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.052
            anchors.verticalCenter: gpsConfACLabel.verticalCenter
            onCheckedChanged: {
                if(gpsConfACSwitch.checked === false)
                {
                    isAllClicked = false
                    checkChangeFunction(LocalStrings.getLocalTextValue("gpsConf"))
                }
                if(barometerACSwitch.checked === true && compassACSwitch.checked === true && gpsLockACSwitch.checked === true &&
                        insLockACSwitch.checked === true && parametersLockACSwitch.checked === true && rcChannelsACSwitch.checked === true &&
                        boardVtgACSwitch.checked === true && batteryLevelACSwitch.checked === true && airspeedACSwitch.checked === true &&
                        loggingAvailableACSwitch.checked === true && hssACSwitch.checked === true && gpsConfACSwitch.checked === true)
                {
                    allACSwitch.checked = true
                }
            }
        }

        GenericRoundButton{
            id: updateButton
            visible: false
            anchors.bottom: parent.bottom
            anchors.bottomMargin:StyleGlobalConsts.windowHeight() * 0.068
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.052
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("update")
            onClicked: {
                if(allACSwitch.checked === true)
                {
                    m_armingCheck.sendArmingCheckMsg(true,
                                                     false,
                                                     false,
                                                     false,
                                                     false,
                                                     false,
                                                     false,
                                                     false,
                                                     false,
                                                     false,
                                                     false,
                                                     false,
                                                     false);
                }
                else{
                    m_armingCheck.sendArmingCheckMsg(allACSwitch.checked,
                                                     barometerACSwitch.checked,
                                                     compassACSwitch.checked,
                                                     gpsLockACSwitch.checked,
                                                     insLockACSwitch.checked,
                                                     parametersLockACSwitch.checked,
                                                     rcChannelsACSwitch.checked,
                                                     boardVtgACSwitch.checked,
                                                     batteryLevelACSwitch.checked,
                                                     airspeedACSwitch.checked,
                                                     loggingAvailableACSwitch.checked,
                                                     hssACSwitch.checked,
                                                     gpsConfACSwitch.checked);
                }
                armingChecksMessage.show();
            }
        }
    }
}
