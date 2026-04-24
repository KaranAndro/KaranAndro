import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls.Material 2.2
import QtQuick.Layouts 1.3
import QtLocation 5.6
import QtPositioning 5.5
import QtQuick.Controls 2.5
import SerialPortLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import FlightNotificationsLib 1.0
import ProjectStructureLib 1.0
import HandleMavlinkResponseLib 1.0
import UIUpdaterLib 1.0
import SettingsHandlerLib 1.0
import AudioModuleLib 1.0
import NotificationDownloadLib 1.0
import VehicleTypeManagerLib 1.0
import JoystickManagerLib 1.0
import JoystickConfigControllerLib 1.0
import BluetoothLinkLib 1.0
import CommLinkSettingsLib 1.0
import GCSLogsLib 1.0
import "RPAConf"
import "MissionManager"
import "ProjectModule"
import "ProjectModule/PlanModule"
import "MissionManager/Mission/MissionType"
import "FlightLogs/Analysis"
import "FlightLogs"
import "FlightLogs/Logs"
import "FlightLogs/NotificationModule"
import "MissionManager/Mission/MissionUpload"
import "qrc:/../Weather"
import "VehicleManager/CommLink"
import "GCSStyleControl/Theme"
import "GenericComp"
import "geoShapes"
import "OfflineMaps"
import "UserManagmentModule"

ApplicationWindow {
    id: mainWindowWithStackView
    title: LocalStrings.getLocalTextValue("Aerogcstitle")
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    visible: true
    signal sendPush()
    signal sendPushFlyview()
    signal flyviewPlanUpload()

    MyserilPort{
        id:myserilpart
    }

    color:  StyleGlobalConsts.getBackgroundPrimaryColor()
    property int sequenceNumber: 0
    property string serialPortStatus
    property string t: LocalStrings.getLocalTextValue("windowStackView")

    property bool isManual: false

    property string selectedTeam
    property string serialPortStatusMonitor : serialPortStatus
    property bool enableAeromeghServices: false
    property string name: ""
    property string textcolor: ""
    property string aeroGCSDefaultFonts: aeroGCSFonts.defaultFontLoader

    property int syncTimerCount: 0
    property var navBar: navBarObj
    property var myserilpart : myserilpart

    property string vehicleSpeed: "0.0 " + SettingsHandler.getUnitSpeed()
    property string windSpeed: "0.0 " + SettingsHandler.getUnitSpeed()
    property string vehicalBatt: "0.0 V"
    property string battCurrent: "0.0 mA"

    property bool setProjectFlag: true
    property bool isPlanSaved: false
    property bool setCircularMissionFlag: false
    property double currentConsumed : UIUpdater.currentConsumed
    property bool isUserEdit: false
    property string loginUserId: ""
    property bool isVehicleupdate : false
    property bool rallySwitchStatus: false
    property int cameraActionStatus : 0
    property int objectDropStatus: 0
    property var nearbyZones: []
    property bool replayScreenFlag:false
    property bool resizeFlag: false
    property int frameClasIndex
    property int frametpeIndex
    property bool motorTestFlag : false
    property bool manualEditActive: false

    onClosing: {
        if(Qt.platform.os == "android")
        {
            close.accepted = false
            appClosing.show()
        }
    }


    WeathPopup{
        id : aeroGCSWeatherPopup
        onOkButtonClickSignal: aeroGCSWeatherPopup.hide()
    }
    AeroGCSFonts{
        id: aeroGCSFonts
    }


    NavBar{
        id: navBarObj
    }

    JoystickConfigController {
        id: controller
    }

    JoystickManager{
        id: joystickManager
    }

    UserManagement{
        id:userListDia
    }

    SystemLogs{
        id:systemLogs
    }

    SystemLogsView{
        id:systemLogView
    }

    property string currentGPSSatStatus
    property string currentBatteryStatus
    property string currentModeStatus
    property string currentBatteryInAmpereStatus
    property string currentBatteryRemainStatus

    Timer{
        id: serialPortStatusMonitorTimer
        interval: 500
        running: true
        repeat: true
        onTriggered: {
            serialPortStatus = ""
            if(MySerialPort.isSerialPortOpen() === true && MySerialPort.getSerialPortParamFlag() === 1 )
            {
                serialPortStatus = LocalStrings.getLocalTextValue("serialPortStatus")
                currentBatteryInAmpereStatus = UIUpdater.batteryCurrent.toFixed(0)  + " A"
                currentBatteryRemainStatus = currentConsumed.toFixed(0) + "mAh"
                currentBatteryStatus = UIUpdater.getSystemBatteryVoltage().toFixed(2) + " V"
                currentModeStatus = UIUpdater.getCustomeMode()
                currentGPSSatStatus = UIUpdater.getGPSSatelliteVisibleValue() + LocalStrings.getLocalTextValue("satsUnit")
                navBarObj.setConnectIcon("serialPortConnect1.png",true)
                navBarObj.currentFlightBatteryRectVisibility.visible = true
                navBarObj.motorRecVisibility.visible=true
                navBarObj.satteliteRectVisibility.visible = true
                navBarObj.modesRectVisibility.visible = true
                navBarObj.frameRectVisibility()
                navBarObj.sep1.visible = true
                navBarObj.sep3.visible = true
                navBarObj.sep5.visible = true
                navBarObj.sep2.visible = true
                navBarObj.sep6.visible = true
            }

            else{
                serialPortStatus =  LocalStrings.getLocalTextValue("serialPortStatusdis")
                navBarObj.setConnectIcon("serialPortDisconnect1.png",false)
                currentBatteryStatus = LocalStrings.getLocalTextValue("na")
                currentModeStatus = LocalStrings.getLocalTextValue("na")
                currentGPSSatStatus = LocalStrings.getLocalTextValue("na")
                navBarObj.currentFlightBatteryRectVisibility.visible = false
                navBarObj.motorRecVisibility.visible=false
                navBarObj.modesRectVisibility.visible = false
                navBarObj.satteliteRectVisibility.visible = false
                navBarObj.frametype.visible = false
                navBarObj.frametypeSep.visible = false
                navBarObj.frameClass.visible = false
                navBarObj.frameClassSep.visible = false
                navBarObj.sep1.visible = false
                navBarObj.sep3.visible = false
                navBarObj.sep5.visible = false
                navBarObj.sep2.visible = true
                navBarObj.sep6.visible = false

            }
            navBarObj.navBarHeader = navBarObj.header  +  " - " +loginUserId
            navBarObj.liveDataUpdate()
        }
    }

    function update()
    {
        sequenceNumber = UIUpdater.getSequenceNumberOfMissionWaypoint()
        var progCount = Lists.updatePlanUplaodProgressvalue(sequenceNumber)
        return (progCount*100)
    }

    function planUploaded(){
        planUploadProgressBar.end()
        flightPlanUploadMessagebox.show()
        GCSLogs.i(t,LocalStrings.getLocalTextValue("planUploadMessage"))
    }


    ProgressBarCustom{
        id: planUploadProgressBar
        visible: false
        anchors.centerIn: parent
        description: LocalStrings.getLocalTextValue("waitUploadingPlan")
        width: Qt.platform.os == "android" ?  StyleGlobalConsts.windowWidth() * 0.45 : StyleGlobalConsts.windowWidth() * 0.28
        height: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.34 : StyleGlobalConsts.windowHeight() * 0.2
        callAfterComplete: planUploaded
        updateProgress:update
        updateInterval : 100
    }

    MessageBox{
        id: serialPortDisconnectedMessage
        messageDescription: LocalStrings.getLocalTextValue("deviceIsDisconnected")
        onOkButtonClickSignal: {
            if(getPreviousViewName() === "RPAConf/RPAStackView.qml")
            {
                myserilpart.hide()
            }
            else{
                serialPortDisconnectedMessage.hide()
            }
        }
    }

    MessageBox{
        id: appClosing
        messageDescription: LocalStrings.getLocalTextValue("softwareExit")
        messageDetails : LocalStrings.getLocalTextValue("yes")
        onOkButtonClickSignal: {
            Qt.quit()
        }
        onCancelButtonClickSignal: {
            appClosing.close()
        }
    }

    MessageBox{
        id: mainWndwMessageBox
        messageDescription: LocalStrings.getLocalTextValue("deviceIsDisconnected")
        onOkButtonClickSignal: {
            mainWndwMessageBox.hide()
        }
    }

    MessageBox{
        id: vehicleTypeMsg
        messageDescription: LocalStrings.getLocalTextValue("vehicleTypeMsg")
        messageDetails: LocalStrings.getLocalTextValue("unSupportedVehicle")
        onOkButtonClickSignal: {
            MySerialPort.closeSerialPort(1)
            vehicleTypeMsg.hide()
        }
    }

    MessageBox{
        id: sensorsStackViewDisconnectMessgebox
        onOkButtonClickSignal: {
            sensorsStackViewDisconnectMessgebox.hide()
            if(getCurrentViewName() === LocalStrings.getLocalTextValue("rPAStackView")){
                mainStackView.push("WaypointFlyviewPlan.qml")
            }
        }
    }

    MessageBox{
        id: commLinkErrormessage
        messageDescription: LocalStrings.getLocalTextValue("communicationLinkError")
        onOkButtonClickSignal: {
            commLinkErrormessage.hide()
            myserilpart.show()
        }
    }

    MessageBox{
        id: unableToFetchUserDetails
        messageDescription: LocalStrings.getLocalTextValue("unableToFetchUserDetails")
        onOkButtonClickSignal: {
            unableToFetchUserDetails.hide()
        }
    }


    MessageBox{
        id: rebootVehicleMessage
        messageDescription: LocalStrings.getLocalTextValue("deviceIsDisconnected")
        onOkButtonClickSignal: {
            rebootVehicleMessage.hide()
        }
    }

    MessageBox{
        id: flightPlanUploadMessagebox
        messageDescription: LocalStrings.getLocalTextValue("planUploadMessage")
        onOkButtonClickSignal: {
            flightPlanUploadMessagebox.hide()
            flyviewPlanUpload()
        }
    }

    MessageBox{
        id: flyviewDisconnectMessage
        onOkButtonClickSignal:{
            flyviewDisconnectMessage.hide()
            if(getCurrentViewName()===LocalStrings.getLocalTextValue("rPAStackView")){
                mainStackView.push("WaypointFlyviewPlan.qml")
            }
        }
    }

    MessageBox{
        id: generalGlobalMessageBox
        messageDescription: ""
        onOkButtonClickSignal:{
            generalGlobalMessageBox.hide()
        }
    }

    MessageBox{
        id: userDetailsHandleMessageBox
        messageDescription: ""
        onOkButtonClickSignal:{
            userDetailsHandleMessageBox.hide()

        }
    }

    Rectangle{
        id: stackViewRectangle
        width: mainWindowWithStackView.width
        height: mainWindowWithStackView.height
        color: StyleGlobalConsts.getTransparentColor()

        StackView {
            id: mainStackView
            initialItem: {
                return userLogin
            }

            anchors.fill: parent
            background: Rectangle{
                color: StyleGlobalConsts.getTextFieldDisable()
            }


            property DefenceInitialView mainInitialView: DefenceInitialView{

            }

            property MapManager mainMapManager: MapManager{

            }


            property FlightTypeSelection mainFlightTypeSelectionView: FlightTypeSelection{

            }

            property WaypointFlyviewPlan mainWaypointsStackView: WaypointFlyviewPlan{

            }

            property NewProject mainNewProjectStackView: NewProject{

            }

            property RPAStackView mainSensorStackView: RPAStackView{

            }


            property FlightLogsAnalysis flightLogsAnalysis: FlightLogsAnalysis{

            }

            property FlightStatusLogs flightStatusLogs: FlightStatusLogs{

            }

            property FlightLogs flightLogs: FlightLogs{

            }

            property UserLogin userLogin: UserLogin{


            }
        }
    }

    function getPreviousViewName()
    {
        var previousItem = mainStackView.get(mainStackView.depth-1-1) //index start from 0 and depth start from 1, need to go extra one view back
        return previousItem.objectName
    }
    function getCurrentViewName()
    {
        var previousItem = mainStackView.get(mainStackView.depth-1) //index start from 0 and depth start from 1, need to go extra one view back
        if(previousItem !== undefined)
            return previousItem.objectName
        return ""
    }


    Connections{
        target:VehicleTypeManager
        onVehicleTypeNotSupported:{
            vehicleTypeMsg.show()
        }
    }

    Connections{
        target: HandleMavlinkResponse
        onFirmwareChecksum:{
            generalGlobalMessageBox.messageDescription = msg
            generalGlobalMessageBox.show()
        }
    }

    Connections{
        target: Lists
        onWaypointUploadSignal:{
            planUploadProgressBar.start()
        }
    }

    Connections{
        target: BluetoothLink
        onDisconnected:{
            FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, "", "Flight", ProjectStructure.getFlightId(),  "Serial Port Disconnected.")
            MySerialPort.setSerialPortParamFlag(0)
            mainWndwMessageBox.messageDescription =  LocalStrings.getLocalTextValue("portDisconnected")
            mainWndwMessageBox.show()
        }
    }

    Connections{
        target: MySerialPort
        onShowMessageBoxSerialPortDisconnected :
        {
            AudioModule.speak(LocalStrings.getLocalTextValue("droneDisconnected"),true)
            if(LocalStrings.getLocalTextValue("navbarFLyViewTitle") === getCurrentViewName())
            {
                flyviewDisconnectMessage.messageDescription = LocalStrings.getLocalTextValue("deviceIsDisconnected")
                flyviewDisconnectMessage.show()
                mainWndwMessageBox.hide()
                FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, "", "Flight", ProjectStructure.getFlightId(), LocalStrings.getLocalTextValue("deviceIsDisconnected"))
                MySerialPort.setSerialPortParamFlag(0)
            }

            else if(getCurrentViewName() === LocalStrings.getLocalTextValue("rPAStackView")){
                FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, "", "Flight", ProjectStructure.getFlightId(),  LocalStrings.getLocalTextValue("deviceIsDisconnected"))
                sensorsStackViewDisconnectMessgebox.messageDescription =   LocalStrings.getLocalTextValue("portDisconnected")
                sensorsStackViewDisconnectMessgebox.show()
                MySerialPort.setSerialPort
            }

            else{
                if(MySerialPort.getSerialPortParamFlag() === 1){

                    FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, "", "Flight", ProjectStructure.getFlightId(),  "Serial Port Disconnected.")
                    mainWndwMessageBox.messageDescription =   LocalStrings.getLocalTextValue("portDisconnected")
                    mainWndwMessageBox.show()
                    MySerialPort.setSerialPortParamFlag(0)
                }
            }
        }

        onManualRebootSignal : {
            AudioModule.speak(LocalStrings.getLocalTextValue("communicationLinkNotEstablished"),true)
            FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, "", "Flight", ProjectStructure.getFlightId(),  "Reboot vehicle.")
            rebootVehicleMessage.messageDescription =  LocalStrings.getLocalTextValue("communicationLinkNotEstablished")
            rebootVehicleMessage.show()
        }
        onCommLostFromTransmitter:{
            if(MySerialPort.getSerialPortParamFlag() === 1){
                AudioModule.speak(LocalStrings.getLocalTextValue("deviceIsDisconnected"),true)
                flyviewDisconnectMessage.messageDescription = LocalStrings.getLocalTextValue("deviceIsDisconnected")
                flyviewDisconnectMessage.show()
                serialPortStatus =  LocalStrings.getLocalTextValue("serialPortStatusdis")
                FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, "", "Flight", ProjectStructure.getFlightId(), LocalStrings.getLocalTextValue("deviceIsDisconnected"))
            }
        }
        onResendheartbeatSignal : {
            AudioModule.speak(LocalStrings.getLocalTextValue("portConnected"),true)
            flyviewDisconnectMessage.messageDescription =  LocalStrings.getLocalTextValue("portConnected")
            serialPortStatus =  LocalStrings.getLocalTextValue("serialPortStatus")
            flyviewDisconnectMessage.show()
        }
        onCommLinkError:{
            commLinkErrormessage.show()
        }
    }
}


