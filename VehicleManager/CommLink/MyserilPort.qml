import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects  1.12
import QtQuick 2.6
import QtQuick.Controls.Material 2.2
import QtQuick.Layouts 1.3
import QtQuick 2.2
import QtQuick.Dialogs 1.1

import SerialPortLib 1.0
import CommLinkSettingsLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import SettingsHandlerLib 1.0
import MainWindowGlobalContextLib 1.0
import AudioModuleLib 1.0
import BluetoothLinkLib 1.0
import VehicleTypeManagerLib 1.0
import MissionStatisticsLib 1.0
import RegionOfInterestLib 1.0
import NoflyZoneDatabaseLib 1.0

import GCSLogsLib 1.0
import "../../GenericComp"
import "../../"

Dialog {
    id:mainWindowSerialPort
    objectName: LocalStrings.getLocalTextValue("myserialPortWnd")
    visible: false
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    width: StyleGlobalConsts.windowWidth()*0.28
    height: StyleGlobalConsts.windowHeight() *0.35
    anchors.centerIn:parent
    background: Rectangle{
        anchors.fill: parent
        color: StyleGlobalConsts.getTransparentColor()
    }
    property var connectionTargetMessage: null
    property var droneRegistrationCheck: null
    property int dataBit : 8;
    property int parity : 0;
    property var nextScreen;
    property int screen;
    property int selectedInterface: 0
    property var subEditConfig: BluetoothLink.m_config
    property string t: LocalStrings.getLocalTextValue("myserilPort")


    function show()
    {
        mainWindowSerialPort.visible=true
        connectButton.setActive(true)
        cancelButton.setActive(false)
        bluetootshScan.setActive(false)
        bluetoothStop.setActive(false)
        mainWindowSerialPort.connectionTargetMessage = MySerialPort
        serialUpdateTimer.start()
        selectedInterface = MySerialPort.getInterFace()
        tcpHostAddr.text = MySerialPort.getHostAddr()
        hostPortNum.text = MySerialPort.getHostPort()
        MySerialPort.setInterFace(selectedInterface)
        interfaceCombobox.currentIndex = selectedInterface
        if(selectedInterface === 0)
        {
            tcpHostLabel.visible = false
            listeningPortLabel.visible = false
            mainTcpsettingsRect.visible = false
            portTextRect.visible = false
            flowControlSelector.visible = true
            handshakeLabel.visible = false
            parityRect.visible = true
            dataBitRect.visible = true
            baudRateSelector.visible = true
            baudRateSLabel.visible = false
            serialPortLabel.visible = false
            serialPortSelector.visible = true

            deviceLabel.visible = false
            deviceStrLabel.visible = false
            deviceStrLabelRec.visible=false
            addressLabel.visible = false
            addressStrLabel.visible = false
            addressStrLabelRec.visible=false
            bluetoothLabel.visible=false
            currentDevice.visible = false
            bluetootshScan.visible = false
            bluetoothStop.visible = false
            cancelButton.visible = true
        }
        else if(selectedInterface == 1)
        {
            tcpHostLabel.visible = true
            listeningPortLabel.visible = true
            mainTcpsettingsRect.visible = true
            portTextRect.visible = true
            flowControlSelector.visible = false
            handshakeLabel.visible = false
            parityRect.visible = false
            dataBitRect.visible = false
            baudRateSelector.visible = false
            baudRateSLabel.visible = false
            serialPortLabel.visible = false
            serialPortSelector.visible = false

            deviceLabel.visible = false
            deviceStrLabel.visible = false
            deviceStrLabelRec.visible=false
            addressLabel.visible = false
            addressStrLabel.visible = false
            addressStrLabelRec.visible=false
            bluetoothLabel.visible=false
            currentDevice.visible = false
            bluetootshScan.visible = false
            bluetoothStop.visible = false
            cancelButton.visible = true
        }
        else if(selectedInterface == 2)
        {
            tcpHostLabel.visible = true
            listeningPortLabel.visible = true
            mainTcpsettingsRect.visible = true
            portTextRect.visible = true
            flowControlSelector.visible = false
            handshakeLabel.visible = false
            parityRect.visible = false
            dataBitRect.visible = false
            baudRateSelector.visible = false
            baudRateSLabel.visible = false
            serialPortLabel.visible = false
            serialPortSelector.visible = false

            deviceLabel.visible = false
            deviceStrLabel.visible = false
            deviceStrLabelRec.visible=false
            addressLabel.visible = false
            addressStrLabel.visible = false
            addressStrLabelRec.visible=false
            bluetoothLabel.visible=false
            currentDevice.visible = false
            bluetootshScan.visible = false
            bluetoothStop.visible = false
            cancelButton.visible = true
        }
        else if(selectedInterface == 3)
        {
            tcpHostLabel.visible = false
            listeningPortLabel.visible = false
            mainTcpsettingsRect.visible = false
            portTextRect.visible = false
            flowControlSelector.visible = false
            handshakeLabel.visible = false
            parityRect.visible = false
            dataBitRect.visible = false
            baudRateSelector.visible = false
            baudRateSLabel.visible = false
            serialPortLabel.visible = false
            serialPortSelector.visible = false

            deviceLabel.visible = true
            deviceStrLabel.visible = true
            deviceStrLabelRec.visible=true
            addressStrLabelRec.visible=true
            addressLabel.visible = true
            addressStrLabel.visible = true
            bluetoothLabel.visible=false
            currentDevice.visible = true
            bluetootshScan.visible = true
            bluetoothStop.visible = true
            cancelButton.visible = false
        }
    }

    function hide()
    {
        mainWindowSerialPort.visible = false
    }


    NoflyZoneDatabase{
        id: noflyObj
    }

    BusyIndicator {
        id: busyIndicator
        visible : Qt.platform.os === "android" ? false :true
        z: 99
        height: StyleGlobalConsts.windowHeight() * 0.1
        width:  StyleGlobalConsts.windowWidth() * 0.1
        anchors.centerIn: parent
        palette.dark: StyleGlobalConsts.getThemeColor()
        running: false
    }

    function onPop()
    {
        mainWindowSerialPort.connectionTargetMessage = null
        serialUpdateTimer.stop()
    }

    function setNextScreen(screen)
    {
        nextScreen = screen;
        if(nextScreen === 0)
        {
            mainStackView.push(mainStackView.mainNewProjectStackView)
        }
        if(nextScreen === 1)
        {
            mainStackView.push(mainStackView.mainSensorStackView)
        }
    }
    MessageBox{
        id: noInternetMssgBox
        messageDescription: LocalStrings.getLocalTextValue("cannotFetchDroneDetails")
        onOkButtonClickSignal: {
            noInternetMssgBox.hide()
        }
    }

    ProgressBarCustom{
        id: progressBar
        visible: false
        anchors.centerIn: parent
        description: LocalStrings.getLocalTextValue("paramDownload")
        width: Qt.platform.os == "android" ?  StyleGlobalConsts.windowWidth() * 0.45 : StyleGlobalConsts.windowWidth() * 0.28
        height: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.34 : StyleGlobalConsts.windowHeight() * 0.2
        callAfterComplete:comp
        updateProgress:update
        cancelButton: cancelProgressBar
    }


    function cancelProgressBar(){
        disconnectConfirmationMessagebox.show()
    }
    function comp()
    {
        AudioModule.speak("Drone Connected",true)
        if(MySerialPort.getSerialPortParamFlag() === 1){
           // MySerialPort.callAfterParameterDownload()
            progressBar.end()
            serialPortMessage.show()
        }
        else{
            MySerialPort.setSerialPortParamFlag(0)
            MySerialPort.closeSerialPort(0)
        }
    }

    function update()
    {
        var progCount = MySerialPort.updateProgressBarValue()
        if(progCount>100)
            serialUpdateTimer.stop()
        return (progCount * 100)
    }

    MessageBox{
        id: serialPortMessage
        messageDescription: LocalStrings.getLocalTextValue("serialPortConnected")
        onOkButtonClickSignal: {
            // noflyObj.getZonesInsideCircleDirect(SettingsHandler.getHomeLatitude(),SettingsHandler.getHomeLongitude())
            nearbyZones = noflyObj.getFilteredZones(SettingsHandler.getHomeLatitude(), SettingsHandler.getHomeLongitude());

            serialPortMessage.hide()
        }
    }

    MessageBox{
        id: disconnectConfirmationMessagebox
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: LocalStrings.getLocalTextValue("disconnectConfirmation")
        onOkButtonClickSignal: {
            MySerialPort.closeSerialPort(1)
            disconnectConfirmationMessagebox.hide()
        }
        onCancelButtonClickSignal: {
            comp()
            disconnectConfirmationMessagebox.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDescription: LocalStrings.getLocalTextValue("unableToConnectPort")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
            mainWindowSerialPort.show()
        }
    }

    MessageBox{
        id: isBluetoothTurnedOn
        messageDescription: LocalStrings.getLocalTextValue("bluetoothStatus")
        onOkButtonClickSignal: {
            isBluetoothTurnedOn.hide()
        }
    }

    MessageBox{
        id: serialPortAlreadyConnectedMessage
        messageDescription: LocalStrings.getLocalTextValue("portAlreadyConnected")
        onOkButtonClickSignal: {
            serialPortAlreadyConnectedMessage.hide()
        }
    }

    Timer{
        id: serialUpdateTimer
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            if(SettingsHandler.isAndroid())
            {
                serialPortSelector.model = CommLinkSettings.getSerialPort()
                serialUpdateTimer.stop()
            }
            else{
                serialPortSelector.model = CommLinkSettings.getSerialPort()
            }
        }
    }

    Rectangle {
        id : mainWindowRect
        height: mainWindowSerialPort.height
        width: mainWindowSerialPort.width
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
    }

    Rectangle {
        id : mainCommLinKRect
        anchors.left: mainWindowRect.left
        anchors.right : mainWindowRect.right
        anchors.bottom: mainWindowRect.bottom
        anchors.top: mainWindowRect.top
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
    }


    /*-------------------------- Communication Link Settings ---------------------------*/

    Rectangle{
        id  : commLinkSettingsOuterRect
        width: (StyleGlobalConsts.windowWidth() *0.42)
        height:  (StyleGlobalConsts.windowHeight() *0.38)
        anchors.centerIn: parent
        radius: parent.width*0.01
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        Rectangle{
            id: commLinkSettingsRect
            width: (StyleGlobalConsts.windowWidth() *0.42)
            height:  (StyleGlobalConsts.windowHeight() *0.38)
            anchors.centerIn: parent
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            radius: parent.width*0.01
            Label {
                id : vehicleTypeLabel
                text:LocalStrings.getLocalTextValue("connectaircraft")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                font.weight: "DemiBold"
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: parent.left
                anchors.leftMargin: commLinkSettingsRect.width*0.06
                anchors.top: parent.top
                anchors.topMargin: (parent.height * 0.032)
            }

            Rectangle{
                id: closeButtonBgRect
                width: StyleGlobalConsts.defaultButtonHeight()*0.9
                height: StyleGlobalConsts.defaultButtonHeight()*0.9
                radius: StyleGlobalConsts.defaultButtonHeight()
                anchors.right: parent.right
                anchors.rightMargin: commLinkSettingsRect.width*0.02
                anchors.top: parent.top
                anchors.topMargin: (parent.height * 0.025)
                color:StyleGlobalConsts.getTransparentColor()//getBackgroundSecondaryColor()
                Image {
                    id: closeImage
                    source: "qrc:/Assets/HellaGCSTheme/closeBtn.png"
                    height: closeButtonBgRect.height * 0.45
                    width: closeButtonBgRect.width * 0.45
                    anchors.centerIn: parent
                    smooth: true
                    fillMode: Image.PreserveAspectFit
                }

                MouseArea {
                    id : closeImageMouseArea
                    anchors.fill: parent
                    onClicked: {
                        mainWindowSerialPort.close()
                    }
                }
            }




            GCSSeperator{
                id : seperator
                width: parent.width
                height:1
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.13
                //  color: StyleGlobalConsts.getThemeColor()
                //  opacity:0.3
            }

            Rectangle {
                id : commLinkLabelRect
                visible: true
                height: commLinkSettingsRect.height * 0.09
                width: commLinkSettingsRect.width * 0.34
                anchors.left: parent.left
                anchors.leftMargin: parent.width*0.06
                anchors.top: seperator.top
                anchors.topMargin: commLinkSettingsRect.height * 0.11
                color: StyleGlobalConsts.getTransparentColor()

                GenericComboBox {
                    id : interfaceCombobox
                    titleText:LocalStrings.getLocalTextValue("commlinkSettings")
                    anchors.bottom: parent.bottom
                    model:[
                        LocalStrings.getLocalTextValue("serial"),
                        LocalStrings.getLocalTextValue("tcp"),
                        LocalStrings.getLocalTextValue("udp"),
                        LocalStrings.getLocalTextValue("blueth"),
                    ]
                    onActivated: {
                        if(currentIndex === 0)
                        {
                            tcpHostLabel.visible = false
                            listeningPortLabel.visible = false
                            mainTcpsettingsRect.visible = false
                            portTextRect.visible = false
                            flowControlSelector.visible = true
                            handshakeLabel.visible = false
                            parityRect.visible = true
                            dataBitRect.visible = true
                            baudRateSelector.visible = true
                            baudRateSLabel.visible = false
                            serialPortLabel.visible = false
                            serialPortSelector.visible = true

                            deviceLabel.visible = false
                            deviceStrLabel.visible = false
                            deviceStrLabelRec.visible=false
                            addressLabel.visible = false
                            addressStrLabel.visible = false
                            addressStrLabelRec.visible=false
                            bluetoothLabel.visible=false
                            currentDevice.visible = false
                            bluetootshScan.visible = false
                            bluetoothStop.visible = false
                            cancelButton.visible = true
                            selectedInterface = 0
                        }
                        else if(currentIndex === 1)
                        {
                            tcpHostLabel.visible = true
                            listeningPortLabel.visible = true
                            mainTcpsettingsRect.visible = true
                            portTextRect.visible = true
                            flowControlSelector.visible = false
                            handshakeLabel.visible = false
                            parityRect.visible = false
                            dataBitRect.visible = false
                            baudRateSelector.visible = false
                            baudRateSLabel.visible = false
                            serialPortLabel.visible = false
                            serialPortSelector.visible = false

                            deviceLabel.visible = false
                            deviceStrLabel.visible = false
                            deviceStrLabelRec.visible=false
                            addressLabel.visible = false
                            addressStrLabel.visible = false
                            addressStrLabelRec.visible=false
                            bluetoothLabel.visible=false
                            currentDevice.visible = false
                            bluetootshScan.visible = false
                            bluetoothStop.visible = false
                            cancelButton.visible = true
                            selectedInterface = 1
                        }
                        else if(currentIndex === 2)
                        {
                            tcpHostLabel.visible = true
                            listeningPortLabel.visible = true
                            mainTcpsettingsRect.visible = true
                            portTextRect.visible = true
                            flowControlSelector.visible = false
                            handshakeLabel.visible = false
                            parityRect.visible = false
                            dataBitRect.visible = false
                            baudRateSelector.visible = false
                            baudRateSLabel.visible = false
                            serialPortLabel.visible = false
                            serialPortSelector.visible = false

                            deviceLabel.visible = false
                            deviceStrLabel.visible = false
                            deviceStrLabelRec.visible=false
                            addressLabel.visible = false
                            addressStrLabel.visible = false
                            addressStrLabelRec.visible=false
                            bluetoothLabel.visible=false
                            currentDevice.visible = false
                            bluetootshScan.visible = false
                            bluetoothStop.visible = false
                            cancelButton.visible = true
                            selectedInterface = 2
                        }
                        else if(currentIndex === 3)
                        {
                            tcpHostLabel.visible = false
                            listeningPortLabel.visible = false
                            mainTcpsettingsRect.visible = false
                            portTextRect.visible = false
                            flowControlSelector.visible = false
                            handshakeLabel.visible = false
                            parityRect.visible = false
                            dataBitRect.visible = false
                            baudRateSelector.visible = false
                            baudRateSLabel.visible = false
                            serialPortLabel.visible = false
                            serialPortSelector.visible = false

                            deviceLabel.visible = true
                            deviceStrLabel.visible = true
                            deviceStrLabelRec.visible=true
                            addressLabel.visible = true
                            addressStrLabel.visible = true
                            addressStrLabelRec.visible=true
                            bluetoothLabel.visible=false
                            currentDevice.visible = true
                            bluetootshScan.visible = true
                            bluetoothStop.visible = true
                            cancelButton.visible = false
                            selectedInterface = 3
                        }
                        MySerialPort.setInterFace(selectedInterface)
                    }
                }
            }


            Label{
                id: deviceLabel
                anchors.bottom: deviceStrLabelRec.top
                anchors.bottomMargin:(commLinkSettingsRect.height * 0.03)
                anchors.left: commLinkSettingsRect.left
                anchors.leftMargin: commLinkSettingsRect.width*0.06
                width: deviceLabelText.contentWidth + 10
                height: mainTcpsettingsRect.height * 0.285
                Text{
                    id: deviceLabelText
                    anchors.left: parent.left
                    text: LocalStrings.getLocalTextValue("device")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }
            Rectangle{
                id : deviceStrLabelRec
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: Qt.platform.os == "android" ?commLinkSettingsRect.width * 0.13:StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.47
                anchors.top: tcpHostLabel.bottom
                anchors.topMargin: commLinkSettingsRect.height * 0.029
                anchors.left: commLinkSettingsRect.left
                anchors.leftMargin: commLinkSettingsRect.width*0.06
                visible: false
                border.color: StyleGlobalConsts.getGenericComponentColor()
                border.width: 0.7
                radius: StyleGlobalConsts.defaultButtonRadius()
                color: StyleGlobalConsts.getGenericComponentColor()

                Label{
                    id: deviceStrLabel
                    anchors.left: deviceStrLabelRec.left
                    anchors.top: deviceStrLabelRec.top
                    anchors.topMargin:commLinkSettingsRect.height * 0.02
                    anchors.leftMargin: commLinkSettingsRect.width * 0.02
                    Text{
                        id: deviceField
                        text:subEditConfig.devName
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    }
                }
            }
            Label{
                id: addressLabel
                anchors.bottom: addressStrLabelRec.top
                anchors.bottomMargin:(commLinkSettingsRect.height * 0.03)
                anchors.left: deviceStrLabelRec.right
                anchors.leftMargin: commLinkSettingsRect.width*0.135
                width: addressLabelText.contentWidth + 10
                height: portTextRect.height * 0.3
                Text{
                    id: addressLabelText
                    anchors.left: parent.left
                    text: LocalStrings.getLocalTextValue("addr")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id:addressStrLabelRec
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: Qt.platform.os == "android" ?commLinkSettingsRect.width * 0.13:StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.47
                anchors.verticalCenter: deviceStrLabelRec.verticalCenter
                anchors.left: deviceStrLabelRec.right
                anchors.leftMargin: commLinkSettingsRect.width*0.135
                visible: false
                border.color: StyleGlobalConsts.getGenericComponentColor()
                border.width: 0.7
                radius: StyleGlobalConsts.defaultButtonRadius()
                color: StyleGlobalConsts.getGenericComponentColor()
                Label{
                    id: addressStrLabel
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter: addressStrLabelRec.verticalCenter
                    anchors.left: addressStrLabelRec.left
                    anchors.leftMargin: 15
                    Text{
                        id: addressField
                        anchors.centerIn: parent
                        text:subEditConfig.address
                        width: addressField.width
                        height: addressField.height
                        verticalAlignment: Text.AlignVCenter
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        anchors.left: addressStrLabel.left
                        anchors.top: addressStrLabel.top
                    }
                }
            }
            Label {
                id: bluetoothLabel
                visible: false
                height: commLinkSettingsRect.height * 0.09
                width: commLinkSettingsRect.width * 0.34
                anchors.right: parent.right
                anchors.rightMargin: parent.width*0.2
                anchors.top: seperator.top
                anchors.topMargin: commLinkSettingsRect.height * 0.002
                Text{
                    id: bluetoothText
                    anchors.centerIn: bluetoothLabel
                    text: LocalStrings.getLocalTextValue("bluethdevic")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()*0.7
                    color: StyleGlobalConsts.getThemeColor()
                }
            }
            GenericComboBox {
                id : currentDevice
                model:subEditConfig.nameList
                anchors.right: parent.right
                anchors.rightMargin: parent.width*0.057
                anchors.top: seperator.top
                anchors.topMargin: commLinkSettingsRect.height * 0.11
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()*0.65
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                titleText:LocalStrings.getLocalTextValue("bluethdevic")
                onCurrentIndexChanged: {
                    subEditConfig.devName = subEditConfig.getDeviceNameAt(currentIndex)
                    subEditConfig.setDevName(subEditConfig.getDeviceNameAt(currentIndex))
                    busyIndicator.running = false
                    if(busyIndicator.running === false){
                        interfaceCombobox.enabled=true
                        connectButton.enabled=true
                    }
                }
            }
            Rectangle{
                id : mainTcpsettingsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: Qt.platform.os == "android" ?commLinkSettingsRect.width * 0.13:StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.47
                anchors.top: tcpHostLabel.bottom
                anchors.topMargin: commLinkSettingsRect.height * 0.02
                anchors.left: commLinkSettingsRect.left
                anchors.leftMargin: commLinkSettingsRect.width*0.06
                visible: false
                border.color: StyleGlobalConsts.getGenericComponentColor()
                border.width: 0.7
                radius: StyleGlobalConsts.defaultButtonRadius()
                color: StyleGlobalConsts.getGenericComponentColor()//StyleGlobalConsts.getTransparentColor()
                TextInput{
                    id: tcpHostAddr
                    width: mainTcpsettingsRect.width
                    height: mainTcpsettingsRect.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: mainTcpsettingsRect.horizontalCenter
                    anchors.verticalCenter: mainTcpsettingsRect.verticalCenter
                    anchors.left: mainTcpsettingsRect.left
                    anchors.leftMargin: 15
                    maximumLength: 30
                    clip: true
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    focus: true
                    text: MySerialPort.getHostAddr()
                    property string placeholderText: LocalStrings.getLocalTextValue("enterSimulIP")
                    Text {
                        width: tcpHostAddr.width
                        height: tcpHostAddr.height
                        text: LocalStrings.getLocalTextValue("tcphostaddr")
                        verticalAlignment: Text.AlignVCenter
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()*0.65
                        visible: !tcpHostAddr.text
                        anchors.left: tcpHostAddr.left
                        anchors.top: tcpHostAddr.top
                    }
                }
            }

            Label{
                id: tcpHostLabel
                anchors.top: seperator.bottom
                anchors.topMargin:(commLinkSettingsRect.height * 0.28)
                anchors.left: commLinkSettingsRect.left
                anchors.leftMargin: commLinkSettingsRect.width*0.06
                width: tcpHostLabelText.contentWidth + 10
                height: mainTcpsettingsRect.height * 0.3
                Text{
                    id: tcpHostLabelText
                    anchors.centerIn: tcpHostLabel
                    text: LocalStrings.getLocalTextValue("hostaddr")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id : portTextRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: Qt.platform.os == "android" ?commLinkSettingsRect.width * 0.13:StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.47
                anchors.verticalCenter: mainTcpsettingsRect.verticalCenter
                anchors.left: mainTcpsettingsRect.right
                anchors.leftMargin: commLinkSettingsRect.width*0.135
                visible: false
                border.color: StyleGlobalConsts.getGenericComponentColor()
                border.width: 0.7
                radius: StyleGlobalConsts.defaultButtonRadius()
                color: StyleGlobalConsts.getGenericComponentColor()
                TextInput{
                    id: hostPortNum
                    width: portTextRect.width
                    height: portTextRect.height
                    text: MySerialPort.getHostPort()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: portTextRect.horizontalCenter
                    anchors.verticalCenter: portTextRect.verticalCenter
                    anchors.left: portTextRect.left
                    anchors.leftMargin: 15
                    maximumLength: 30
                    clip: true
                    focus: true
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    validator: RegExpValidator { regExp: /[0-9]+/ }
                    property string placeholderText: LocalStrings.getLocalTextValue("enterSimulPort")
                    Text {
                        width: hostPortNum.width
                        height: hostPortNum.height
                        text: LocalStrings.getLocalTextValue("hostport")
                        verticalAlignment: Text.AlignVCenter
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        visible: !hostPortNum.text
                        anchors.left: hostPortNum.left
                        anchors.top: hostPortNum.top
                    }
                }
            }

            Label {
                id: listeningPortLabel
                anchors.bottom: portTextRect.top
                anchors.bottomMargin:(commLinkSettingsRect.height * 0.02)
                anchors.left: mainTcpsettingsRect.right
                anchors.leftMargin: commLinkSettingsRect.width*0.135
                width: listeningPortLabelText.contentWidth + 10
                height: portTextRect.height * 0.3
                Text{
                    id: listeningPortLabelText
                    anchors.centerIn: listeningPortLabel
                    text: LocalStrings.getLocalTextValue("listeningPort")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            GenericComboBox {
                id : serialPortSelector
                anchors.top: tcpHostLabel.bottom
                anchors.topMargin: commLinkSettingsRect.height * 0.014
                anchors.left: commLinkSettingsRect.left
                anchors.leftMargin: commLinkSettingsRect.width*0.06
                visible: false
                font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()*0.65
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                titleText: LocalStrings.getLocalTextValue("serialPort")
            }

            Label{
                id: serialPortLabel
                visible: false
                anchors.top: seperator.bottom
                anchors.topMargin:(commLinkSettingsRect.height * 0.22)
                anchors.left: commLinkSettingsRect.left
                anchors.leftMargin: commLinkSettingsRect.width*0.071
                width: tcpHostLabelText.contentWidth + 10
                height: mainTcpsettingsRect.height * 0.3
                text: LocalStrings.getLocalTextValue("serialPort")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()*0.7
                color: StyleGlobalConsts.getThemeColor()
            }

            Label{
                id:  baudRateSLabel
                visible: false
                anchors.top: seperator.bottom
                anchors.topMargin:(commLinkSettingsRect.height * 0.42)
                anchors.left: commLinkSettingsRect.left
                anchors.leftMargin: commLinkSettingsRect.width*0.071
                width: listeningPortLabelText.contentWidth + 10
                height: portTextRect.height * 0.3
                text: LocalStrings.getLocalTextValue("baudRate")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()*0.7
                color: StyleGlobalConsts.getThemeColor()
            }

            GenericComboBox {
                id : baudRateSelector
                anchors.top: baudRateSLabel.bottom
                anchors.topMargin: commLinkSettingsRect.height * 0.07
                anchors.left: commLinkSettingsRect.left
                anchors.leftMargin: commLinkSettingsRect.width*0.06
                font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()*0.65
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                titleText: LocalStrings.getLocalTextValue("baudRate")
                model: [ LocalStrings.getLocalTextValue("baud9600"),
                    LocalStrings.getLocalTextValue("baud19200"),
                    LocalStrings.getLocalTextValue("baud38400"),
                    LocalStrings.getLocalTextValue("baud57600"),
                    LocalStrings.getLocalTextValue("baud115200")]
            }

            Rectangle{
                id: dataBitRect
                anchors.top: seperator.bottom
                anchors.topMargin:-(commLinkSettingsRect.height * 0.01)
                anchors.left: commLinkSettingsRect.left
                anchors.leftMargin: commLinkSettingsRect.width*0.565
                width: commLinkSettingsRect.width*0.36
                height: Qt.platform.os == "android" ?commLinkSettingsRect.width * 0.13:commLinkSettingsRect.width * 0.105
                color: StyleGlobalConsts.getTransparentColor()
                Label{
                    id: dataBitsText
                    anchors.top: parent.top
                    anchors.topMargin: parent.height * 0.355
                    anchors.left: parent.left
                    height: dataBitRect.height
                    width: dataBitRect.width * 0.2
                    text: LocalStrings.getLocalTextValue("dataBits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }

                Button{
                    id : dataBitsOption1
                    height: dataBitRect.height*0.4
                    width: dataBitRect.width * 0.2
                    anchors.left: parent.left
                    anchors.bottom: dataBitRect.bottom
                    background: Rectangle {
                        id: dataBitsOption1BgRect
                        color: StyleGlobalConsts.getTransparentColor()
                        border.width: 0.5
                        border.color:StyleGlobalConsts.getTextSecondaryColor()
                        radius: 6
                    }
                    Text{
                        id: dataBitsOption1Text
                        anchors.centerIn: dataBitsOption1
                        text:LocalStrings.getLocalTextValue("six")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Normal"
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                    onClicked: {
                        dataBit = 6;
                    }
                    onPressed: {
                        dataBitsOption1BgRect.opacity = 0.6
                        dataBitsOption1Text.opacity = 0.6
                    }
                    onReleased: {
                        dataBitsOption1BgRect.opacity = 1.0
                        dataBitsOption1Text.opacity = 1.0
                    }
                    onPressedChanged: {
                        dataBitsOption1BgRect.opacity = 1.0
                        dataBitsOption1Text.opacity = 1.0
                    }
                }

                Button{
                    id : dataBitsOption2
                    height: dataBitRect.height*0.4
                    width: dataBitRect.width * 0.2
                    anchors.horizontalCenter: dataBitRect.horizontalCenter
                    anchors.bottom: dataBitRect.bottom
                    background: Rectangle {
                        id: dataBitsOption2BgRect
                        color: StyleGlobalConsts.getTransparentColor()
                        border.width: 0.5
                        border.color:StyleGlobalConsts.getTextSecondaryColor()
                        radius: 6
                    }
                    Text{
                        id: dataBitsOption2Text
                        anchors.centerIn: dataBitsOption2
                        text:LocalStrings.getLocalTextValue("seven")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Normal"
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                    onClicked: {
                        dataBit = 7;
                    }
                    onPressed: {
                        dataBitsOption2BgRect.opacity = 0.6
                        dataBitsOption2Text.opacity = 0.6
                    }
                    onReleased: {
                        dataBitsOption2BgRect.opacity = 1.0
                        dataBitsOption2Text.opacity = 1.0
                    }
                    onPressedChanged: {
                        dataBitsOption2BgRect.opacity = 1.0
                        dataBitsOption2Text.opacity = 1.0
                    }
                }

                Button{
                    id : dataBitsOption3
                    height: dataBitRect.height*0.4
                    width: dataBitRect.width * 0.2
                    anchors.right: dataBitRect.right
                    anchors.bottom: dataBitRect.bottom
                    background: Rectangle {
                        id: dataBitsOption3BgRect
                        color: StyleGlobalConsts.getTransparentColor()
                        border.width: 0.5
                        border.color: StyleGlobalConsts.getTextSecondaryColor()
                        radius: 6
                    }
                    Text{
                        id: dataBitsOption3Text
                        anchors.centerIn: dataBitsOption3
                        text:LocalStrings.getLocalTextValue("eight")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Normal"
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                    onClicked: {
                        dataBit = 8;
                    }
                    onPressed: {
                        dataBitsOption3BgRect.opacity = 0.6
                        dataBitsOption3Text.opacity = 0.6
                    }
                    onReleased: {
                        dataBitsOption3BgRect.opacity = 1.0
                        dataBitsOption3Text.opacity = 1.0
                    }
                    onPressedChanged: {
                        dataBitsOption3BgRect.opacity = 1.0
                        dataBitsOption3Text.opacity = 1.0
                    }
                }
            }

            /*----------------------------- Parity Bits Row----------------------------------*/
            Rectangle{
                id: parityRect
                anchors.top: seperator.bottom
                anchors.topMargin:(commLinkSettingsRect.height * 0.19)
                anchors.left: commLinkSettingsRect.left
                anchors.leftMargin: commLinkSettingsRect.width*0.565
                width: commLinkSettingsRect.width*0.355
                height: Qt.platform.os == "android" ?commLinkSettingsRect.width * 0.13:commLinkSettingsRect.width * 0.105
                color: StyleGlobalConsts.getTransparentColor()

                Label{
                    id: parityText
                    anchors.top: parent.top
                    anchors.topMargin: parent.height * 0.37
                    anchors.left: parityRect.left
                    height: parityRect.height
                    width: parityRect.width * 0.2
                    text: LocalStrings.getLocalTextValue("parity")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }

                Button{
                    id : parityOption1
                    height: parityRect.height*0.4
                    width: parityRect.width * 0.2
                    anchors.left: parityText.left
                    anchors.bottom: parityRect.bottom
                    background: Rectangle {
                        id: parityOption1BgRect
                        color: StyleGlobalConsts.getTransparentColor()
                        border.width: 0.5
                        border.color: StyleGlobalConsts.getTextSecondaryColor()
                        radius: 6
                    }
                    Text{
                        id: parityOption1Text
                        anchors.centerIn: parityOption1
                        text: LocalStrings.getLocalTextValue("none")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Normal"
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                    onClicked: {
                        parity = 0
                    }
                    onPressed: {
                        parityOption1BgRect.opacity = 0.6
                        parityOption1Text.opacity = 0.6
                    }
                    onReleased: {
                        parityOption1BgRect.opacity = 1.0
                        parityOption1Text.opacity = 1.0
                    }
                    onPressedChanged: {
                        parityOption1BgRect.opacity = 1.0
                        parityOption1Text.opacity = 1.0
                    }
                }

                Button{
                    id : parityOption2
                    height: parityRect.height*0.4
                    width: parityRect.width * 0.2
                    anchors.horizontalCenter:parityRect.horizontalCenter
                    anchors.bottom: parityRect.bottom
                    background: Rectangle {
                        id: parityOption2BgRect
                        color: StyleGlobalConsts.getTransparentColor()
                        border.width: 0.5
                        border.color: StyleGlobalConsts.getTextSecondaryColor()
                        radius: 6
                    }
                    Text{
                        id: parityOption2Text
                        anchors.centerIn: parityOption2
                        text:LocalStrings.getLocalTextValue("even")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Normal"
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                    onClicked: {
                        parity = 2
                    }
                    onPressed: {
                        parityOption2BgRect.opacity = 0.6
                        parityOption2Text.opacity = 0.6
                    }
                    onReleased: {
                        parityOption2BgRect.opacity = 1.0
                        parityOption2Text.opacity = 1.0
                    }
                    onPressedChanged: {
                        parityOption2BgRect.opacity = 1.0
                        parityOption2Text.opacity = 1.0
                    }
                }

                Button{
                    id : parityOption3
                    height: parityRect.height*0.4
                    width: parityRect.width * 0.2
                    anchors.right:parityRect.right
                    anchors.bottom: parityRect.bottom
                    background: Rectangle {
                        id: parityOption3BgRect
                        color: StyleGlobalConsts.getTransparentColor()
                        border.width: 0.5
                        border.color: StyleGlobalConsts.getTextSecondaryColor()
                        radius: 6
                    }
                    Text{
                        id: parityOption3Text
                        anchors.centerIn: parityOption3
                        text: LocalStrings.getLocalTextValue("odd")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Normal"
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                    onClicked: {
                        parity = 3
                    }
                    onPressed: {
                        parityOption3BgRect.opacity = 0.6
                        parityOption3Text.opacity = 0.6
                    }
                    onReleased: {
                        parityOption3BgRect.opacity = 1.0
                        parityOption3Text.opacity = 1.0
                    }
                    onPressedChanged: {
                        parityOption3BgRect.opacity = 1.0
                        parityOption3Text.opacity = 1.0
                    }
                }
            }
            Label{
                id: handshakeLabel
                visible: false
                anchors.top: seperator.bottom
                anchors.topMargin:(commLinkSettingsRect.height * 0.419)
                anchors.left: flowControlSelector.left
                width: listeningPortLabelText.contentWidth + 10
                height: portTextRect.height * 0.3
                text: LocalStrings.getLocalTextValue("hWHandshake")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()*0.7
                color: StyleGlobalConsts.getThemeColor()
            }

            GenericComboBox {
                id : flowControlSelector
                anchors.verticalCenter: baudRateSelector.verticalCenter
                anchors.right: commLinkSettingsRect.right
                anchors.rightMargin: commLinkSettingsRect.width*0.06
                font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()*0.7
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                titleText:LocalStrings.getLocalTextValue("hWHandshake")
                model: [LocalStrings.getLocalTextValue("none"),
                    LocalStrings.getLocalTextValue("rtsORcts"),
                    LocalStrings.getLocalTextValue("xonORxoff")]
            }
        }
        GenericRoundButton{
            id : connectButton
            visible: true
            anchors.right: commLinkSettingsRect.right
            anchors.rightMargin: commLinkSettingsRect.width * 0.06
            anchors.bottom: commLinkSettingsRect.bottom
            anchors.bottomMargin: commLinkSettingsRect.height * 0.1
            textBtn:LocalStrings.getLocalTextValue("connect")
            isActive: false
            onClicked: {
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkOn")+" "+LocalStrings.getLocalTextValue("connect")+" "+LocalStrings.getLocalLogsTextValue("buttonInConnAircraftPopup"))
                connectButton.setActive(false)
                cancelButton.setActive(false)
                if(selectedInterface === 0)
                {
                    CommLinkSettings.connectSerialPort(serialPortSelector.currentText.split(' ')[0], baudRateSelector.currentText,
                                                       dataBit, parity,flowControlSelector.currentIndex)
                    GCSLogs.i(t,"Serial "+" "+serialPortSelector.currentText.split(' ')[0]+" "+baudRateSelector.currentText+" "+dataBit+" "+parity+" "+flowControlSelector.currentIndex)

                    MySerialPort.openSerialPort();
                    if(MySerialPort.isSerialPortOpen())
                    {

                    }
                    isVehicleupdate = false

                }
                else if(selectedInterface === 2 || selectedInterface === 1)
                {
                    MySerialPort.setHostAddr(tcpHostAddr.text)
                    MySerialPort.setHostPort(hostPortNum.text)
                    MySerialPort.openSerialPort();
                    if(MySerialPort.isSerialPortOpen())
                    {

                    }
                    isVehicleupdate = false

                }
                else(selectedInterface === 3 )
                {
                        if(subEditConfig){
                            BluetoothLink._connect()
                        }
                        if(Lists.getListCount() === 1){
                            Lists.clearDataMarkers()
                            pathController.clearGeoPath()
                        }
                        isVehicleupdate = false
                    }
                hide()
            }
        }

        GenericRoundButton {
            id : cancelButton
            visible: false
            anchors.left: connectButton.left
            anchors.leftMargin: -(commLinkSettingsRect.width *0.15)
            anchors.bottom: commLinkSettingsRect.bottom
            anchors.bottomMargin: commLinkSettingsRect.height * 0.1
            textBtn:LocalStrings.getLocalTextValue("cancel")
            onClicked: {
                cancelButton.setActive(true)
                connectButton.setActive(false)
                mainWindowSerialPort.close()
                //                MySerialPort.closeSerialPort(1)
            }
        }

        GenericRoundButton {
            id : bluetootshScan
            anchors.left: connectButton.left
            anchors.leftMargin: -(commLinkSettingsRect.width *0.15)
            anchors.bottom: commLinkSettingsRect.bottom
            anchors.bottomMargin: commLinkSettingsRect.height * 0.1
            textBtn: LocalStrings.getLocalTextValue("scan")
            isActive: false
            onClicked: {
                if(subEditConfig && subEditConfig.isBluetoothAvailable())
                {
                    subEditConfig.startScan()
                    busyIndicator.running = true
                    if(busyIndicator.running === true){
                        interfaceCombobox.enabled=false
                        connectButton.enabled=false
                    }
                }
                else
                    isBluetoothTurnedOn.show()

                bluetootshScan.setActive(true)
                bluetoothStop.setActive(false)
            }
        }



        GenericRoundButton {
            id : bluetoothStop
            anchors.left: commLinkSettingsRect.left
            anchors.leftMargin: commLinkSettingsRect.width * 0.06
            anchors.bottom: commLinkSettingsRect.bottom
            anchors.bottomMargin: commLinkSettingsRect.height * 0.1
            textBtn: LocalStrings.getLocalTextValue("stop")
            isActive: false

            onClicked: {
                if(subEditConfig)
                    subEditConfig.stopScan()
                busyIndicator.running = false
                if(busyIndicator.running === false){
                    interfaceCombobox.enabled=true
                    connectButton.enabled=true
                }
                bluetootshScan.setActive(false)
                bluetoothStop.setActive(true)

            }

        }

    }

    Connections{
        target: mainWindowSerialPort.connectionTargetMessage
        onShowMessageBoxToConnectSerialPort :
        {
            progressBar.start()
        }
        onShowMessageBoxUnableToConnectSeralPort :
        {
            AudioModule.speak(LocalStrings.getLocalTextValue("unableToConnectPort"),true)
            serialPortNotConnectedMessage.messageDescription = LocalStrings.getLocalTextValue("unableToConnectPort")
            serialPortNotConnectedMessage.show()
        }
        onShowMessageBoxSerialPortAlreadyConnected :
        {
            serialPortAlreadyConnectedMessage.show()
            AudioModule.speak(LocalStrings.getLocalTextValue("serialPortAlreadyConnected"),true)
        }
        onCommLinkError:{
            MySerialPort.setSerialPortParamFlag(0)
            MySerialPort.closeSerialPort(0)
            progressBar.end()
            AudioModule.speak(LocalStrings.getLocalTextValue("communicationLinkError1"),true)
        }
    }
}
