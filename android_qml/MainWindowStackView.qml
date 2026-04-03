import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls.Material 2.2
import QtQuick.Layouts 1.3
import SerialPortLib 1.0
import QtLocation 5.6
import QtPositioning 5.5
import QtQuick.Controls 2.5
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import DroneDetailsHelperLib 1.0
import FlightNotificationsLib 1.0
import ProjectStructureLib 1.0
import HandleMavlinkResponseLib 1.0
import UIUpdaterLib 1.0
import SettingsHandlerLib 1.0
import AudioModuleLib 1.0
import AeromeghAccountHandlerLib 1.0
import ReadTeamsLib 1.0
import NotificationDownloadLib 1.0
import GPSUpdateLib 1.0
import org.freedesktop.gstreamer.GLVideoItem 1.0
import NetConnectivityLib 1.0
import SynchDataHandlerLib 1.0
import OemLicenseActLib 1.0
import VehicleTypeManagerLib 1.0
import BluetoothLinkLib 1.0
import "../"
import "../FlightLogs/Analysis"
import "../FlightLogs"
import "../FlightLogs/Logs"
import "Projectmodule"
import "Projectmodule/Planmodule"
import "GCSLogin"
import "GCSLogin/Loginactivation"
import "FlightLogs/NotificationModule"


ApplicationWindow {
    id: mainWindowWithStackView
    title: LocalStrings.getLocalTextValue("Aerogcstitle")
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    visibility: Window.FullScreen
    visible: true
    signal sendPush()
    signal sendPushFlyview()
    signal flyviewPlanUpload()
    // signal startSyncTimer()

    color:  StyleGlobalConsts.getBackgroundPrimaryColor()
    //   property alias firmwareUpgradeDialog: firmwareUpgradeDialog
    property int sequenceNumber: 0
    property string serialPortStatus

    property string selectedTeam : " " //" - " + ReadTeams.getTeamName()
    property string selectedTeamName : " " //" - " + ReadTeams.getTeamName()


    property string serialPortStatusMonitor : serialPortStatus
    property bool enableAeromeghServices: false
    property string name: ""
    property string aeroGCSDefaultFonts: aeroGCSFonts.defaultFontLoader

    property int syncTimerCount: 0
    property var navBar: navBarObj
    property var syncComp: syncComponent
    property var syncStatusTimerID: syncStatusTimer

    property string vehicleSpeed: "0.0 " + SettingsHandler.getUnitSpeed()
    property string windSpeed: "0.0 " + SettingsHandler.getUnitSpeed()
    property string vehicalBatt: "0.0 V"
    property string battCurrent: "0.0 mA"

    signal liveStreamONSignal()
    signal liveStreamOFFSignal()
    onClosing: {
        close.accepted = false
        appClosing.show()
    }


    SyncComp{
        id:syncComponent
        onStartSyncTimer:{
            console.log("comes in start sync timer")
            navBarObj.navBarActionsModel.setProperty(6, "imageUrl", "cloudSync.png");
            syncStatusTimer.restart()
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


    Dashboard {
        id : dashboardObj
    }

    Timer{
        id: syncStatusTimer
        interval: 300000 //60000
        running: false
        repeat: true
        onTriggered: {
            console.log("Comes in syncStatus timer")
            if(AeromeghAccountHandler.getAeroMeghLoginStatus() === true){
                navBarObj.notSyncImageStatus.source = StyleGlobalConsts.getThemeAssetPath("asset") + "no-sync.png"
            }
        }
    }


    Timer{
        id: networkStatusMonitorTimer
        interval: 3000
        running: true
        repeat: true
        onTriggered: {
            NetConnectivity.checkConnectivity()
            if(NetConnectivity.getNetworkAvailableFlag()){


                navBarObj.networkImageStatus.source = StyleGlobalConsts.getThemeAssetPath("asset") + "internet.png"
            }
            else{
                navBarObj.networkImageStatus.source = StyleGlobalConsts.getThemeAssetPath("asset") + "no-internet.png"
            }
        }
    }

    property string currentGPSSatStatus
    property string currentBatteryStatus
    property string currentModeStatus

    Timer{
        id: serialPortStatusMonitorTimer
        interval: 500
        running: true
        repeat: true
        onTriggered: {
            serialPortStatus = ""
            // console.log("getSerialPortParamFlag : ", MySerialPort.getSerialPortParamFlag(), "isSerialPortOpen : " ,MySerialPort.isSerialPortOpen())
            if(MySerialPort.isSerialPortOpen() === true && MySerialPort.getSerialPortParamFlag() === 1)
            {
                serialPortStatus = LocalStrings.getLocalTextValue("serialPortStatus")
                navBarObj.navBarActionsModel.setProperty(2, "imageUrl", "serialPortConnect1.png");
                currentBatteryStatus = UIUpdater.getSystemBatteryVoltage().toFixed(2) + " V"
                currentModeStatus = UIUpdater.getCustomeMode()
                currentGPSSatStatus = UIUpdater.getGPSSatelliteVisibleValue()


            }
            else{
                serialPortStatus =  LocalStrings.getLocalTextValue("serialPortStatusdis")
                navBarObj.navBarActionsModel.setProperty(2, "imageUrl", "serialPortDisconnect1.png");

                currentBatteryStatus = "NA"
                currentModeStatus = "NA"
                currentGPSSatStatus = "NA"

            }
            navBarObj.navBarHeader = navBarObj.header  + selectedTeam//serialPortStatus
            dashboardObj.liveDataUpdate()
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
        console.log("plan upload")
        flightPlanUploadMessagebox.show()
    }

    ProgressBarCustom{
        id: planUploadProgressBar
        visible: false
        anchors.centerIn: parent
        description: "Please wait while uploading plan."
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
            if(getPreviousViewName() === "RPAConf/SensorsStackView.qml")
            {
                mainStackView.pop(mainStackView.mainMyserilPortStackView)
            }
            else{
                serialPortDisconnectedMessage.hide()
                mainStackView.pop(mainStackView.mainDashboardStackView)
            }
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
        id: vehicleTypeMsg
        messageDescription: LocalStrings.getLocalTextValue("vehicleTypeMsg")
        messageDetails: "unSupportedVehicle"
        onOkButtonClickSignal: {
            MySerialPort.closeSerialPort(1)
            vehicleTypeMsg.hide()
        }
    }

    MessageBox{
        id: sensorsStackViewDisconnectMessgebox
        onOkButtonClickSignal: {
            sensorsStackViewDisconnectMessgebox.hide()
            mainStackView.pop(mainStackView.mainDashboardStackView)
        }
    }

    MessageBox{
        id: commLinkErrormessage
        messageDescription: "Communication link error!"
        onOkButtonClickSignal: {
            commLinkErrormessage.hide()
            //   mainStackView.pop(mainStackView.mainDashboardStackView)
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
            console.log(" FROM flightPlanUploadMessagebox-------------------")
            flightPlanUploadMessagebox.hide()
            mainStackView.push(mainStackView.mainFlyViewStackView)
            if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                console.log("flyviewPlanUpload signal emitted")
                flyviewPlanUpload()
            }
        }
    }

    MessageBox{
        id: flyviewDisconnectMessage
        onOkButtonClickSignal:{
            flyviewDisconnectMessage.hide()
        }
    }

    MessageBox{
        id: generalGlobalMessageBox
        messageDescription: ""
        messageDetails:"checksum"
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
        anchors.top: mainWindowWithStackView.top
        anchors.topMargin:mainWindowWithStackView.height
        color: StyleGlobalConsts.getTransparentColor()
        border.color: "#333333"
        DropArea {
            width: parent.width
            height:parent.height
            //            Rectangle {
            //                anchors.fill: parent
            //                color: "white"
            //                visible: parent.containsDrag
            //            }
        }
        FlyViewVideo {
            id: videoView
            visible: true
            Component.onCompleted: {
    //            VideoManager.setToolbox()
            }
        }
        //        GstGLVideoItem {
        //            id: video
        //            objectName: "videoItem"
        //            //anchors.centerIn: parent
        //            anchors.left: parent.left
        //            width: parent.width/2
        //            height: parent.height/2
        //            z : 1000
        //        }
        StackView {
            id: mainStackView
            initialItem: {
                if(MainWindowGlobalContext.getNPNTFlagStatus() === 1){
                    aeroGCSLoginPage
                    //                    mainDashboardStackView
                }
                else{
                    if(StyleGlobalConsts.isOem())
                    {
                        if(OemLicenseAct.isActivationFound() === true)
                        {
                            if(SettingsHandler.getCurrentTeamName()===""){
                                selectedTeam = ""
                            }
                            else{
                                selectedTeam = " - " + SettingsHandler.getCurrentTeamName()
                                selectedTeamName = SettingsHandler.getCurrentTeamName()
                            }
                            AeromeghAccountHandler.checkPreviousLogin() // for load stored aeromegh services token
                            return mainDashboardStackView
                        }
                    }
                    else
                    {
                        if(AeromeghAccountHandler.checkPreviousLogin() === true)
                        {
                            selectedTeam = " - " + SettingsHandler.getCurrentTeamName()
                            selectedTeamName = SettingsHandler.getCurrentTeamName()
                            return mainDashboardStackView
                        }
                        if(OemLicenseAct.isActivationFound())
                            return mainDashboardStackView
                    }
                    return login
                }
            }
            anchors.fill: parent
            background: Rectangle{
                color: "transparent"
            }

            property LoginPage login: LoginPage{
                onSendSignUp: {
                    mainStackView.push(mainStackView.signUp)
                }
                onSendPush: {
                    mainStackView.push(mainStackView.mainDashboardStackView)
                    //  navBarObj.interactive = true
                }
                onSendForgotPassword: {
                    mainStackView.push(mainStackView.forgotPassword)
                }
            }

            property SignUpPage signUp: SignUpPage{
                onSendLogin:{
                    mainStackView.pop()
                }
                onSendPush: {
                    mainStackView.push(mainStackView.mainDashboardStackView)
                }
            }

            property DroneDetailsPage droneDetails: DroneDetailsPage{
                onSendPush: {
                    mainStackView.push(mainStackView.mainNewProjectStackView)
                    //                    mainStackView.pop()
                }

            }

            property ForgotPasswordWindow forgotPassword: ForgotPasswordWindow{
                onSendLogin:{
                    mainStackView.pop()
                }

            }

            property AeroGCSLoginPage aeroGCSLoginPage: AeroGCSLoginPage{
                onSendPushLogin:{
                    mainStackView.push(mainStackView.mainLoginStackView)
                }
                onSendPushDashboard:{
                    mainStackView.push(mainStackView.mainDashboardStackView)
                    navBarObj.interactive = true
                }
            }
            property LogInStackview mainLoginStackView: LogInStackview{
                onSendPushDashBoard: {
                    mainStackView.push(mainStackView.mainDashboardStackView)
                }
            }
            property Dashboard mainDashboardStackView: Dashboard{
                onSendPushNewProject: {
                    mainStackView.push(mainStackView.mainNewProjectStackView)
                }
                onSendPushMyserial: {
                    mainStackView.push(mainStackView.mainMyserilPortStackView)
                }
                onSendPushMyProject:{
                    mainStackView.push(mainStackView.mainPlanDetailsStackView)
                }
                onSendPushNotifications: {
                    //  Notification.defCategory = 1
                    mainStackView.push(mainStackView.mainNotificationStackView)
                }
                onOpenPopup: {
                    aeroGCSWeatherPopup.open()
                    aeroGCSWeatherPopup.showData()
                }
            }
            property NewProject mainNewProjectStackView: NewProject{
                onSendPush: {
                    mainStackView.push(mainStackView.mainSelectLocationStackView)
                }
                onSendPushMyserial: {
                    mainStackView.push(mainStackView.mainMyserilPortStackView)
                }

            }
            property MyserilPort mainMyserilPortStackView: MyserilPort{
                onSendPushNewProject: {
                    mainStackView.push(mainStackView.mainNewProjectStackView)
                }
                onSendPushDroneDetails: {
                    mainStackView.replace(mainStackView.droneDetails)
                }
            }
            property SelectLocation mainSelectLocationStackView: SelectLocation{
                onSendPushNext: {
                    mainStackView.push(mainStackView.mainFlightTypeStackView)
                }
            }
            property FlightType mainFlightTypeStackView: FlightType{
                onSendPushNext: {
                    console.log("called from onSendPushNext ------")
                    mainStackView.push(mainStackView.mainWaypointsStackView)
                }
                onSendCorrridorWidget :{
                    //   mainStackView.push(mainStackView.mainCorridorStackView)
                }
            }
            property Waypoints mainWaypointsStackView: Waypoints{
                onSendPushSave: {
                    mainStackView.push(mainStackView.mainFlightApprovedStackView)
                    mainStackView.mainFlightApprovedStackView.flightApproved1Init()
                    //mainStackView.push(mainStackView.mainFlyViewStackView)
                }
                onSendPushMyserial: {
                    mainStackView.push(mainStackView.mainMyserilPortStackView)
                }
            }
            property FlightApproved1 mainFlightApprovedStackView: FlightApproved1{
                onSendPushUpload: {
                    mainStackView.push(mainStackView.mainFlyViewStackView)
                }
            }
            property FlightLogsAnalysis flightLogsAnalysis: FlightLogsAnalysis{

            }
            property FlightStatusLogs flightStatusLogs: FlightStatusLogs{

            }

            property FlightLogs flightLogs: FlightLogs{

            }

            property NewFlyView mainFlyViewStackView: NewFlyView{
                onSendPop:{
                    videoView.visible = false
                }
            }
            property Notification mainNotificationStackView: Notification{
            }

            property PlanDetails    mainPlanDetailsStackView: PlanDetails{
                onSendPush: {
                    mainStackView.push(mainStackView.mainSelectPlanStackView)
                }
            }

            property MyProject mainMyProjectStackView: MyProject{
                onSendPush: {
                    mainStackView.push(mainStackView.mainSelectPlanStackView)
                }
            }

            property SensorsStackView mainSensorStackView: SensorsStackView{
                onSendPushMyserial: {

                    mainStackView.push(mainStackView.mainMyserilPortStackView)
                }
            }
            property SelectPlanStackView mainSelectPlanStackView: SelectPlanStackView{
                onSendPushMyserial: {
                }
            }
            property RPALogs mainRPALogsStackView: RPALogs{
            }

            property SystemSettings mainSystemSettingsStackView: SystemSettings{
            }

            property ProjectSyncUI mainProjectSync: ProjectSyncUI{
            }

            property DroneRequest droneRequest: DroneRequest{
                onSendPush: {
                    mainStackView.pop(mainStackView.mainDashboardStackView)
                }
            }


            //           property FimwareFlasher fimwareFlasherWdw: FimwareFlasher{
            //           }

            property ThemeGeneralSettings themeGeneralSettings: ThemeGeneralSettings{
            }

        }


    }
    function exitToDashBoard()
    {
        mainStackView.pop(mainStackView.mainDashboardStackView)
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
            console.log(" onVehicleTypeNotSupported ")
        }
    }

    Connections{
        target: GPSUpdate
        onGpsSignalLost:{
            if(GPSUpdate.getIsGPSUpdateStarted())
                GPSUpdate.stopUpdates()
            gpsLostMessageBox.show()
        }
    }

    MessageBox{
        id: gpsLostMessageBox
        messageDescription: LocalStrings.getLocalTextValue("gpsLostMessage")
        onOkButtonClickSignal: {
            gpsLostMessageBox.hide()
        }
    }

    Connections{
        target: SynchDataHandler
        onResCodeRecd:{
            if(AeromeghAccountHandler.getAeroMeghLoginStatus() === true)
            {

                if(SynchDataHandler.getResponceCode()===400){
                    userDetailsHandleMessageBox.messageDescription = "Unable to sync, "+LocalStrings.getLocalTextValue("missingBody")
                    userDetailsHandleMessageBox.show()
                }
                else if(SynchDataHandler.getResponceCode()===404){
                    userDetailsHandleMessageBox.messageDescription = "Unable to sync, "+LocalStrings.getLocalTextValue("noTeamFound")
                    userDetailsHandleMessageBox.show()
                }
                else if(SynchDataHandler.getResponceCode()===403){
                    userDetailsHandleMessageBox.messageDescription = "Unable to sync, "+LocalStrings.getLocalTextValue("invalidToken")
                    userDetailsHandleMessageBox.show()
                }
                else if(SynchDataHandler.getResponceCode()===500){
                    userDetailsHandleMessageBox.messageDescription = "Unable to sync, "+LocalStrings.getLocalTextValue("serverError")
                    userDetailsHandleMessageBox.show()
                }
            }
        }
    }



    Connections{
        target: ReadTeams
        onTeamSelected:{
            console.log("onTeamSelected ", AeromeghAccountHandler.getAeroMeghLoginStatus())

            if(AeromeghAccountHandler.getAeroMeghLoginStatus() === true)
            {
                console.log("onTeamSelected if " , AeromeghAccountHandler.getAeroMeghLoginStatus())
                selectedTeam = " - "+ ReadTeams.getTeamName()
                selectedTeamName = ReadTeams.getTeamName()
                SettingsHandler.saveCurrentTeamName(ReadTeams.getTeamName())
            }
        }
        onNoInternet:{
            if(AeromeghAccountHandler.getAeroMeghLoginStatus() === true)
            {
                unableToFetchUserDetails.show()
            }
        }
        onResResCode:{
            console.log("AeromeghAccountHandler.getAeroMeghLoginStatus()", AeromeghAccountHandler.getAeroMeghLoginStatus())
            if(AeromeghAccountHandler.getAeroMeghLoginStatus() === true)
            {
                console.log("AeromeghAccountHandler.getAeroMeghLoginStatus()", AeromeghAccountHandler.getAeroMeghLoginStatus())
                if(ReadTeams.getResponceCode()===400){
                    userDetailsHandleMessageBox.messageDescription = "Unable to get user details, "+LocalStrings.getLocalTextValue("missingBody")
                    userDetailsHandleMessageBox.show()
                }
                else if(ReadTeams.getResponceCode()===403){
                    userDetailsHandleMessageBox.messageDescription = "Unable to get user details, "+LocalStrings.getLocalTextValue("invalidToken")
                    userDetailsHandleMessageBox.show()
                }
                else if(ReadTeams.getResponceCode()===404){
                    userDetailsHandleMessageBox.messageDescription = "Unable to get user details."
                    userDetailsHandleMessageBox.show()
                }
                else if(ReadTeams.getResponceCode()===500){
                    userDetailsHandleMessageBox.messageDescription = "Unable to get user details, "+LocalStrings.getLocalTextValue("serverError")
                    userDetailsHandleMessageBox.show()
                }
            }

        }
        onSubExpCannotSync:{
            console.log("Show message")
            cannotperformSync.messageDescription = LocalStrings.getLocalTextValue("cannotPerformSync")
            cannotperformSync.show()
        }
    }

    MessageBox{
        id: cannotperformSync
        messageDescription: ""
        onOkButtonClickSignal: {
            cannotperformSync.close()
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
            console.log("onWaypointUploadSignal emitted plan is uploading.............   ")
        }
    }

    Connections{
        target: BluetoothLink
        onDisconnected:{
            AudioModule.speak("Drone Disconnected",true)
            if(MySerialPort.isSerialPortOpen() === false &&  (MySerialPort.getSerialPortParamFlag() === 1)){
                console.log("bluetooth disconnected........")
                FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(),  "Serial Port Disconnected.")
                MySerialPort.setSerialPortParamFlag(0)
                mainWndwMessageBox.messageDescription = LocalStrings.getLocalTextValue("portDisconnected")
                mainWndwMessageBox.show()
            }
        }
    }

    Connections{
        target: MySerialPort
        onShowMessageBoxSerialPortDisconnected :
        {
            AudioModule.speak("Drone Disconnected",true)
            if(LocalStrings.getLocalTextValue("navbarFLyViewTitle") === getCurrentViewName())
            {
                console.log("emit onShowMessageBoxSerialPortDisconnected")
                flyviewDisconnectMessage.messageDescription = LocalStrings.getLocalTextValue("deviceIsDisconnected")
                flyviewDisconnectMessage.show()
                mainWndwMessageBox.hide()
                FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), LocalStrings.getLocalTextValue("deviceIsDisconnected"))
                MySerialPort.setSerialPortParamFlag(0)
            }

            else if(getCurrentViewName() === "SensorsStackView"){
                console.log("flight Id",MySerialPort.droneIdProperty, DroneDetailsHelper.getCurrentDroneName())
                FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(),  LocalStrings.getLocalTextValue("deviceIsDisconnected"))
                sensorsStackViewDisconnectMessgebox.messageDescription =  LocalStrings.getLocalTextValue("portDisconnected")
                sensorsStackViewDisconnectMessgebox.show()
                MySerialPort.setSerialPort
            }

            else{
                if(MySerialPort.getSerialPortParamFlag() === 1){
                    console.log("serial port signal emitted-----------")
                    console.log("flight Id",MySerialPort.droneIdProperty, DroneDetailsHelper.getCurrentDroneName())
                    FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(),  "Serial Port Disconnected.")
                    mainWndwMessageBox.messageDescription =  LocalStrings.getLocalTextValue("portDisconnected")
                    mainWndwMessageBox.show()
                    MySerialPort.setSerialPortParamFlag(0)
                }
            }
        }

        onManualRebootSignal : {
            console.log("onManualRebootSignal emitted....." , SettingsHandler.getManualRebootFlag())
            AudioModule.speak("Communication link not established.Please wait",true)
            FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(),  "Reboot vehicle.")
            rebootVehicleMessage.messageDescription =  "Communication link not established.Please wait..."
            rebootVehicleMessage.show()
        }
        onCommLostFromTransmitter:{
            if(MySerialPort.getSerialPortParamFlag() === 1){
                console.log("emit onCommLostFromTransmitter")
                AudioModule.speak(LocalStrings.getLocalTextValue("deviceIsDisconnected"),true)
                flyviewDisconnectMessage.messageDescription = LocalStrings.getLocalTextValue("deviceIsDisconnected")
                flyviewDisconnectMessage.show()
                serialPortStatus =  LocalStrings.getLocalTextValue("serialPortStatusdis")
                FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), LocalStrings.getLocalTextValue("deviceIsDisconnected"))
            }
        }
        onResendheartbeatSignal : {
            console.log("emit onResendheartbeatSignal")
            AudioModule.speak(LocalStrings.getLocalTextValue("portConnected"),true)
            flyviewDisconnectMessage.messageDescription = LocalStrings.getLocalTextValue("portConnected")
            serialPortStatus =  LocalStrings.getLocalTextValue("serialPortStatus")
            flyviewDisconnectMessage.show()
        }
        onCommLinkError:{
            AudioModule.speak("Communication link error",true)
            commLinkErrormessage.show()
            MySerialPort.setSerialPortParamFlag(0)
        }
    }
}


