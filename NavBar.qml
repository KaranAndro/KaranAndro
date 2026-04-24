import QtQuick 2.12
import QtQuick.Window 2.12
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Dialogs 1.3
import QtQml 2.2
import Qt.labs.platform 1.0
import HandleMavlinkResponseLib 1.0
import SerialPortLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import UIUpdaterLib 1.0
import GPSUpdateLib 1.0
import WeatherForcastLib 1.0
import WeatherDBLib 1.0
import SettingsHandlerLib 1.0
import FlightLogsLib 1.0
import RegionOfInterestLib 1.0
import GCSLogsLib 1.0
import CommLinkSettingsLib 1.0
import FlightflyplanningLib 1.0
import UserManagementHandlerLib 1.0
import MissionStatisticsLib 1.0
import NetConnectivityLib 1.0
import MavlinkAdapterLib 1.0
import "GenericComp"
import "RPAConf"
import "ProjectModule"
import "LogDownloader"
import "qrc:/../Weather"
import "./MissionManager/Mission/MissionUpload"
import "./FlightLogs/NotificationModule"
import "VehicleManager/CommLink"
import "ProjectModule/PlanModule/"
import "UserManagmentModule/"
import "./MissionManager/Mission/MissionType"
import "./MissionManager/Mission/MapPlugin"

Rectangle {
    id:root
    z: 150
    objectName: LocalStrings.getLocalTextValue("navBar")
    color: StyleGlobalConsts.getNavigationBackgroundColor()
    signal onClickedNotification();
    property alias navBarActionsModel: navBarActions
    property string t: objectName
    property string header: ''
    property string navBarHeader: ""
    property var updateNavBar : onUpdateNavBar
    property int gpsSatelites : UIUpdater.satelliteVisible
    property double gpsHDOP : (UIUpdater.gpsHDOP).toFixed(1)
    property string currentPlanName: ""
    property var currentFlightBatteryRectVisibility :currentFlightBatteryRect
    property var motorRecVisibility: motorTestRec
    property var satteliteRectVisibility :gpsSatelliteRect
    property var modesRectVisibility :modesrect
    property var frametype: frameTypeRect
    property var frameClass: frameClassRect
    property var frameClassSep: frameClasseparator
    property var sep1 : separator
    property var sep3 :batterySep
    property var sep5 :modesSep
    property var sep2: menuDotSep
    property var sep6: separatorMotor
    property var frametypeSep: frameTypeseparator
    property string flightmode: UIUpdater.vehicleArmingStatus
    property string currentMode: UIUpdater.knownMode
    property double vehicleSpeed : UIUpdater.vfrGroundSpeed
    property double windSpeed : WeatherForcast.weatherWindspeed
    property double vehicalBatt : UIUpdater.sysBatteryVoltage
    property double battCurrent : UIUpdater.batteryCurrent
    property double currentConsumed : UIUpdater.currentConsumed
    property real startViewOptionCount: 10
    property var menuaction: menuAction
    property string connectText: ""

    Notification{
        id: notifiDialog
    }

    PlanDetails{
        id: planComp
    }

    visible: {
        if(getCurrentViewName() === LocalStrings.getLocalTextValue("aeroGCSLoginPage")){
            navBar.visible = false
        }
        else if(getCurrentViewName() === LocalStrings.getLocalTextValue("forgotPasswordWindow")){
            navBar.visible = false
        }
        else if(getCurrentViewName() === LocalStrings.getLocalTextValue("signUpWindow")){
            navBar.visible = false
        }
        else if(getCurrentViewName() === LocalStrings.getLocalTextValue("loginWindow")){
            navBar.visible = false
        }
        else if(getCurrentViewName() === LocalStrings.getLocalTextValue("userLogin")){
            navBar.visible = false
        }
        else if(getCurrentViewName() === LocalStrings.getLocalTextValue("flightLogsAnalysis")){
            if(resizeFlag === false)
            {
                navBar.visible = true
            }
            else{
                navBar.visible = false
            }
        }

        else{
            navBar.visible =  true
        }
    }

    FileDialog{
        id: fileDialog
        fileMode: FileDialog.Save
        nameFilters: [".kml"]
        onRejected: {
            fileDialog.close()
        }
    }

    GCSInfoAboutSec{
        id : aeroGCSInfoPopup
        onOkButtonClickSignal: aeroGCSInfoPopup.hide()
    }

    MissionTypeSelection{
        id:vehicleSelectId
    }


    LogListBinFile{
        id: binfilesMessageBox
        onOkButtonClickSignal: {
        }
        onCancelButtonClickSignal: {
            binfilesMessageBox.hide()
        }
    }

    MessageBox{
        id: messageBox
        messageDescription: LocalStrings.getLocalTextValue("serialPortMessage")
        onOkButtonClickSignal: {
            messageBox.hide()
        }
    }


    MessageBox{
        id: notLogFile
        messageDescription: LocalStrings.getLocalTextValue("logFileNotExist")
        onOkButtonClickSignal: {
            notLogFile.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessageFirmwareUpgrade
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: LocalStrings.getLocalTextValue("doYuConecDev")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessageFirmwareUpgrade.hide()
        }
        onCancelButtonClickSignal: {
            serialPortNotConnectedMessageFirmwareUpgrade.hide()
        }
    }

    MessageBox{
        id: drawPlanFirstMessage
        messageDescription: LocalStrings.getLocalTextValue("drawPlanFirst")
        onOkButtonClickSignal: drawPlanFirstMessage.hide()
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: LocalStrings.getLocalTextValue("doYuConecDev")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
            myserilpart.show()
        }
        onCancelButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }
    MessageBox{
        id: serialDisconnectedMessage
        onOkButtonClickSignal: {
            serialDisconnectedMessage.hide()
        }
    }

    MessageBox{
        id: appExitMessagebox
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: LocalStrings.getLocalTextValue("softwareExit")
        onOkButtonClickSignal: {
            appExitMessagebox.hide()
            mainWindowWithStackView.close();
            Qt.quit()
        }
        onCancelButtonClickSignal: {
            appExitMessagebox.hide()
        }
    }
    MessageBox{
        id: disconnectConfirmationMessagebox
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: LocalStrings.getLocalTextValue("disconnectConfirmation")
        onOkButtonClickSignal: {
            MySerialPort.closeSerialPort(1)
            disconnectConfirmationMessagebox.hide()
            if(getCurrentViewName() === LocalStrings.getLocalTextValue("rPAStackView")){
                mainStackView.push("WaypointFlyviewPlan.qml")
            }
        }
        onCancelButtonClickSignal: {
            disconnectConfirmationMessagebox.hide()
        }
    }

    MessageBox{
        id: onArmedMessagebox
        messageDescription: LocalStrings.getLocalTextValue("armedWarning")
        onOkButtonClickSignal: {
            onArmedMessagebox.hide()
        }
    }

    MessageBox{
        id: incorrectCustomerLoginMessage
        messageDescription: LocalStrings.getLocalTextValue("incorrectLogin");
        onOkButtonClickSignal: {
            incorrectCustomerLoginMessage.hide()
        }
    }
    MessageBox{
        id: subExpMessage
        messageDescription: LocalStrings.getLocalTextValue("subscriptionAlert_team")
        onOkButtonClickSignal: {
            subExpMessage.hide()
        }
    }
    function setConnectIcon(icnPath,status)
    {
        if(status === true)
        {
            serialPortRectimg.source = StyleGlobalConsts.getThemeAssetPath("Asset") + "connectSerial.png"
            connectText = LocalStrings.getLocalTextValue("disconnect")
        }
        else{
            serialPortRectimg.source = StyleGlobalConsts.getThemeAssetPath("Asset") + "disconnectSerial.png"
            connectText = LocalStrings.getLocalTextValue("connect")
        }
    }
    function setNavbarElementVisible(){
        separatorMotor.visible=false
        motorTestRec.visible=false
        separator.visible = false
        batterySep.visible = false
        modesSep.visible = false
        currentFlightBatteryRect.visible = false
        gpsSatelliteRect.visible = false
        modesrect.visible = false
        frameTypeRect.visible = false
        frameTypeseparator.visible = false
        frameClassRect.visible = false
        frameClasseparator.visible = false
    }

    ListModel {
        id: navBarActions
        ListElement { name: "menu"; isVisible: true; isEnable:true; imageUrl: "more-vertical.png"}
    }
    function handAction(action)
    {
        if(action === "menu"){
            if(UserManagementHandler.getLoginUserRole() === LocalStrings.getLocalTextValue("admin")){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    menuAction.menuItems = [LocalStrings.getLocalTextValue("vehicleType"),LocalStrings.getLocalTextValue("clrMissn"),LocalStrings.getLocalTextValue("flightLogs"), LocalStrings.getLocalTextValue("navbarGenSettingsTitle"),LocalStrings.getLocalTextValue("settingss")/*,LocalStrings.getLocalTextValue("weather")*/,connectText,LocalStrings.getLocalTextValue("offlineMaps"),LocalStrings.getLocalTextValue("navbarMapManagerTitle"),LocalStrings.getLocalTextValue("userMang"),LocalStrings.getLocalTextValue("about"),LocalStrings.getLocalTextValue("exit")]
                    menuAction.contextMenuItemHeight = menuAction.contextMenuHeight / 11
                }
                else{
                    menuAction.menuItems = [LocalStrings.getLocalTextValue("flightLogs"), LocalStrings.getLocalTextValue("navbarGenSettingsTitle"),LocalStrings.getLocalTextValue("settingss")/*,LocalStrings.getLocalTextValue("weather")*/,connectText,LocalStrings.getLocalTextValue("offlineMaps"),LocalStrings.getLocalTextValue("navbarMapManagerTitle"),LocalStrings.getLocalTextValue("userMang"),LocalStrings.getLocalTextValue("about"),LocalStrings.getLocalTextValue("exit")]
                    menuAction.contextMenuItemHeight = menuAction.contextMenuHeight / 9
                }
            }
            else{
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    menuAction.menuItems =  [LocalStrings.getLocalTextValue("vehicleType"),LocalStrings.getLocalTextValue("clrMissn"),LocalStrings.getLocalTextValue("flightLogs"), LocalStrings.getLocalTextValue("navbarGenSettingsTitle"),LocalStrings.getLocalTextValue("settingss")/*,LocalStrings.getLocalTextValue("weather")*/,connectText,LocalStrings.getLocalTextValue("offlineMaps"),LocalStrings.getLocalTextValue("navbarMapManagerTitle"),LocalStrings.getLocalTextValue("about"),LocalStrings.getLocalTextValue("exit")]
                    menuAction.contextMenuItemHeight = menuAction.contextMenuHeight / 10
                }
                else{
                    menuAction.menuItems =  [LocalStrings.getLocalTextValue("flightLogs"),LocalStrings.getLocalTextValue("navbarGenSettingsTitle"),LocalStrings.getLocalTextValue("settingss")/*,LocalStrings.getLocalTextValue("weather")*/,connectText,LocalStrings.getLocalTextValue("offlineMaps"),LocalStrings.getLocalTextValue("navbarMapManagerTitle"),LocalStrings.getLocalTextValue("about"),LocalStrings.getLocalTextValue("exit")]
                    menuAction.contextMenuItemHeight = menuAction.contextMenuHeight / 8
                }
            }
            menuAction.open(navBar.width*0.919, navBar.height*6.8)
        }
    }

    ContextMenu{
        id : menuAction
        visible: false
        contextMenuWidth:navBar.width*0.112
        contextMenuHeight: navBar.height * 11
        contextMenuItemHeight :contextMenuHeight / 10
        leftMargin: navBar.width*0.015
        textalign: left
        onItemOpened: handleMenuItems(selectedText)
        contextMenuRadius:10
    }

    function  handleMenuItems(menuItem){
        menuAction.close()
        if(LocalStrings.getLocalTextValue("vehicleType") === menuItem)
        {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("vhclTyp"))
            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                vehicleSelectId.show();
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("sltVhclTyp"))
            }
        }
        else if(LocalStrings.getLocalTextValue("clrMissn") === menuItem)
        {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clrMsn"))
            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clrMsnSuc"))
                mainStackView.mainWaypointsStackView.clearExistingMission()
                mainStackView.mainWaypointsStackView.waypointFlyViewFocus()
                mainStackView.mainWaypointsStackView.wpSwitchoff()
                mainStackView.mainWaypointsStackView.offlineMapVisible()
                RegionOfInterest.setIsROIAdded(false)
                isPlanSaved = false
                rallySwitchStatus = false
            }
        }
        else if(LocalStrings.getLocalTextValue("flightLogs") === menuItem)
        {
            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("flghtlogs"))
                FlightLogs.setFlightLogsByPlanName(false);
                mainStackView.push(mainStackView.flightLogs)
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("fltlgWndSuc"))
                mainWindowWithStackView.navBar.onUpdateNavBar(LocalStrings.getLocalTextValue("flightLogs"), LocalStrings.getLocalTextValue("flightLogs"))
            }
        }
        else if(LocalStrings.getLocalTextValue("navbarGenSettingsTitle") === menuItem)
        {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("gnrlSetg"))
            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                navBarActions.get(0).isVisible = false
                mainStackView.push("GCSStyleControl/Theme/ThemeGeneralSettings.qml");
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("gnrlStWdw"))
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("untsetPg"))
            }
        }
        else if(LocalStrings.getLocalTextValue("settingss") === menuItem)
        {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("stngs"))

            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                if(MySerialPort.isSerialPortOpen() === true){
                    navBarActions.get(0).isVisible = false
                    mainStackView.push("RPAConf/RPAStackView.qml");
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("stgWdwSuc"))
                }
                else{
                    serialPortNotConnectedMessage.show()
                }
            }
        }
        //        else if(LocalStrings.getLocalTextValue("weather") === menuItem)
        //        {
        //            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("wethr"))
        //            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
        //                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
        //                    onArmedMessagebox.show()
        //                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
        //                }
        //            }
        //            else{
        //                if(MySerialPort.isSerialPortOpen()){
        //                    WeatherDB.setWeatherFlag(0)
        //                    WeatherForcast.getWeatherData(UIUpdater.getGPSLatitudeValue(), UIUpdater.getGPSLongitudeValue())
        //                }
        //                else if(WeatherDB.weatherFlag()) {
        //                    WeatherForcast.getWeatherData(WeatherDB.getLat(), WeatherDB.getLongd())
        //                }
        //                else {
        //                    WeatherForcast.getWeatherData(mainStackView.mainInitialView.aeroMaplat,mainStackView.mainInitialView.aeroMaplon)
        //                }
        //                aeroGCSWeatherPopup.open();
        //                aeroGCSWeatherPopup.showData();
        //                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("wthrLdSuc"))
        //            }
        //        }
        else if(connectText === menuItem)
        {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("conctSrl"))
            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                if(getCurrentViewName() !== "MyserialPortWnd" || getCurrentViewName() !== "SerialPortPage") {
                    if (MySerialPort.isSerialPortOpen() === false) {
                        myserilpart.show()
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("cnctLdSuc"))
                    } else {
                        disconnectConfirmationMessagebox.show();
                    }
                }
            }
        }
        else if(LocalStrings.getLocalTextValue("userMang") === menuItem)
        {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("usrMngmnt"))
            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                if(UserManagementHandler.getLoginUserRole() === LocalStrings.getLocalTextValue("admin")){
                    userListDia.loadUsers()
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("usrMgSuc"))
                }
            }
        }
        else if(LocalStrings.getLocalTextValue("about") === menuItem)
        {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("abt"))
            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                aeroGCSInfoPopup.show()
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("abtWdwSuc"))
            }
        }
        else if(LocalStrings.getLocalTextValue("exit") === menuItem)
        {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("ext"))
            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                appExitMessagebox.show()
            }
        }
        else if(LocalStrings.getLocalTextValue("offlineMaps") === menuItem)
        {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("oflinMp"))
            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    NetConnectivity.checkConnectivity()
                    if(NetConnectivity.getNetworkAvailableFlag()){
                        mainStackView.mainWaypointsStackView.openOfflineMapDownload()
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("oflnMpSuc"))

                    }
                    else{
                        incorrectCustomerLoginMessage.messageDescription = "Please check your internet connection and try again"
                        incorrectCustomerLoginMessage.show()
                    }
                }
            }
        }
        else if(LocalStrings.getLocalTextValue("navbarMapManagerTitle") === menuItem)
        {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("mpMngr"))
            if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                    onArmedMessagebox.show()
                    GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                }
            }
            else{
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("mpMagrSuc"))
                mainStackView.push(mainStackView.mainMapManager);
            }
        }
    }

    function liveDataUpdate(){
        gpsSatteliteText.text = mainWindowWithStackView.currentGPSSatStatus
        currentModeText.text = mainWindowWithStackView.currentModeStatus
    }

    Rectangle {
        id:navBar
        visible: true
        width: mainWindowWithStackView.width
        height: Qt.platform.os == "android" ?  mainWindowWithStackView.height * 0.1 : mainWindowWithStackView.height * 0.045
        color : StyleGlobalConsts.getNavigationBackgroundColor()
        anchors.top: mainWindowWithStackView.top
        MouseArea {
            anchors.fill:parent
        }

        Rectangle{
            id : menuImageRect
            width: Qt.platform.os == "android" ? navBar.width * 0.05: navBar.height * 0.42
            height: Qt.platform.os == "android" ? navBar.height : navBar.height * 0.42
            anchors.left: navBar.left
            anchors.leftMargin: StyleGlobalConsts.windowWidth() * 0.02
            anchors.verticalCenter: navBar.verticalCenter
            color: StyleGlobalConsts.getTextFieldDisable()

            Image {
                id: menuImage
                width: Qt.platform.os == "android" ? StyleGlobalConsts.getPt_Custome(0.2): navBar.height * 0.55
                height: Qt.platform.os == "android" ? StyleGlobalConsts.getPt_Custome(0.2) : navBar.height * 0.55
                anchors.left: parent.left
                anchors.verticalCenter: menuImageRect.verticalCenter
                anchors.centerIn: parent.Center
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "menu.png"
            }
            MouseArea {
                id: menuImageMouseArea
                anchors.fill:parent
                onClicked: {
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkMnuBtn"))
                    if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                        if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                            onArmedMessagebox.show()
                        }else{
                            planComp.loadPlans()
                            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("plnLstWndw"))
                        }
                    }
                    else if(getCurrentViewName() === LocalStrings.getLocalTextValue("selectPlanStackView"))
                    {
                        mainStackView.pop()
                    }
                    else if(getCurrentViewName() === LocalStrings.getLocalTextValue("flightLogsAnalysis")){
                        mainStackView.pop()
                    }
                    else if(getCurrentViewName() === LocalStrings.getLocalTextValue("flightLogs1")){
                        mainStackView.pop()
                        mainWindowWithStackView.navBar.onUpdateNavBar(LocalStrings.getLocalTextValue("navbarFLyViewTitle"), LocalStrings.getLocalTextValue("navbarFLyViewTitle"))
                    }
                    else if(getCurrentViewName() === LocalStrings.getLocalTextValue("flightLogsAnalysis")){
                        mainStackView.pop()
                    }
                    else if(getCurrentViewName() === LocalStrings.getLocalTextValue("flgtStatusLgs")){
                        mainStackView.pop()
                    }
                    else
                    {
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("bckArwClk"))
                        mainStackView.pop()
                    }
                }
            }
        }

        Label {
            id: element
            anchors.left: menuImageRect.right
            anchors.leftMargin:Qt.platform.os == "android" ?  menuImage.width * (-0.5) : navBar.height * 0.36
            anchors.verticalCenter: parent.verticalCenter
            text:root.navBarHeader
            font.weight: "DemiBold"
            color: StyleGlobalConsts.getTextPrimaryColor()
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        }

        TextInput {
            id: element2
            anchors.left: element.right
            height: element.height * 1.2
            width: parent.width * 0.48
            anchors.leftMargin:Qt.platform.os == "android" ?  menuImage.width * (-0.5) : navBar.height * 0.2
            anchors.top: element.top
            text: root.currentPlanName
            verticalAlignment: Text.AlignVCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            color: StyleGlobalConsts.getTextPrimaryColor()
            wrapMode: Text.WrapAnywhere
            readOnly: true
            selectByMouse: true
        }
        Rectangle{
            id :totalFlagSeparator
            visible: false
            anchors.left: element.right
            anchors.leftMargin: menuImageRect.width *0.99
            width: 1
            height: navBar.height
            anchors.verticalCenter: navBar.verticalCenter
            color:StyleGlobalConsts.getSepratorColor()
        }
        Rectangle {
            id: totalFlagRect
            visible: false
            height: navBar.height * 0.91
            width: navBar.width * 0.06
            color: StyleGlobalConsts.getTransparentColor()
            anchors.left: totalFlagSeparator.right
            anchors.verticalCenter: parent.verticalCenter
            Text {
                id: flagText
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                color: StyleGlobalConsts.whiteColor()
                font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            }
        }
        Rectangle{
            id : buildTypeRect
            height: navBar.height
            width : navBar.width * 0.3
            anchors.left: parent.right
            anchors.leftMargin: Qt.platform.os == "android" ?navBar.width * 0.3: navBar.width * 0.3
            color: StyleGlobalConsts.getBuildTypClr()
            visible: MainWindowGlobalContext.getBuildType() === "Production" ? false : true
            Text {
                id: buildTypeText
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                text:MainWindowGlobalContext.getBuildType()
                font.weight: "Bold"
                color: StyleGlobalConsts.whiteColor()
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize() * 2
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            }
        }


        Rectangle {
            id: frameClassRect
            visible: false
            height: navBar.height * 0.91
            width: navBar.width * 0.06
            color: StyleGlobalConsts.getTransparentColor()
            anchors.right: frameClasseparator.left
            anchors.verticalCenter: parent.verticalCenter
            Image{
                id: frameClassImage
                width: frameClassRect.height * 0.6
                height: frameClassRect.height * 0.6
                anchors.left: frameClassRect.left
                anchors.leftMargin: frameClassRect.height * 0.05
                anchors.verticalCenter: frameClassRect.verticalCenter
                smooth: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  if(frameClasIndex === 1)
                             "qrc:/Assets/quad-x.png"
                         else if(frameClasIndex === 2)
                             "qrc:/Assets/Hexa-x.png"
                         else if(frameClasIndex === 3)
                             "qrc:/Assets/Octa-x.png"
                         else
                             ""
            }

            Label {
                id: frameClassText
                height: contentHeight + 5
                width: frameClassRect.width * 0.6
                text:if(frameClasIndex === 1)
                         "Quad"
                     else if(frameClasIndex === 2)
                         "Hexa"
                     else if(frameClasIndex === 3)
                         "Octa"
                     else
                         ""
                color: StyleGlobalConsts.getTabbarSelectionColor()
                anchors.left: frameClassImage.right
                anchors.leftMargin: frameClassRect.height * 0.2
                anchors.top: parent.top
                anchors.topMargin: parent.height*0.3
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                clip: true
            }
        }
        Rectangle{
            id :frameClasseparator
            visible: false
            anchors.right: frameTypeRect.left
            anchors.rightMargin: parent.width * 0.01
            width: 1
            height: navBar.height
            anchors.verticalCenter: navBar.verticalCenter
            color:StyleGlobalConsts.getSepratorColor()
        }



        Rectangle {
            id: frameTypeRect
            visible: false
            height: navBar.height * 0.91
            width: navBar.width * 0.06
            color: StyleGlobalConsts.getTransparentColor()
            anchors.right: frameTypeseparator.left
            anchors.verticalCenter: parent.verticalCenter
            Image{
                id: frameTypeImage
                width: frameTypeRect.height * 0.6
                height: frameTypeRect.height * 0.6
                anchors.left: frameTypeRect.left
                anchors.leftMargin: frameTypeRect.height * 0.05
                anchors.verticalCenter: frameTypeRect.verticalCenter
                smooth: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source: if(frameClasIndex === 1){
                            if(frametpeIndex === 0)
                                "qrc:/Assets/quad-plus.png"
                            else if(frametpeIndex === 1)
                                "qrc:/Assets/quad-x.png"
                        }
                        else if(frameClasIndex === 2){
                            if(frametpeIndex === 0)
                                "qrc:/Assets/Hexa-plus.png"
                            else if(frametpeIndex === 1)
                                "qrc:/Assets/Hexa-x.png"
                        }
                        else if(frameClasIndex === 3){
                            if(frametpeIndex === 0)
                                "qrc:/Assets/Octa-plus.png"
                            else if(frametpeIndex === 1)
                                "qrc:/Assets/Octa-x.png"
                        }
                   }

            Label {
                id: frameTypeText
                height: contentHeight + 5
                width: frameTypeRect.width * 0.6
                text:if(frametpeIndex === 0)
                         "Plus"
                     else if(frametpeIndex === 1)
                         "X"
                color: StyleGlobalConsts.getTabbarSelectionColor()
                anchors.left: frameTypeImage.right
                anchors.leftMargin: frameTypeRect.height * 0.3
                anchors.top: parent.top
                anchors.topMargin: parent.height*0.3
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                clip: true
            }
        }
        Rectangle{
            id :frameTypeseparator
            visible: false
            anchors.right: currentFlightBatteryRect.left
            width: 1
            height: navBar.height
            anchors.verticalCenter: navBar.verticalCenter
            color:StyleGlobalConsts.getSepratorColor()
        }




        Rectangle {
            id: currentFlightBatteryRect
            visible: false
            height: navBar.height * 0.91
            width: navBar.width * 0.06
            color: StyleGlobalConsts.getTransparentColor()
            anchors.right: separator.left
            anchors.verticalCenter: parent.verticalCenter
            Image{
                id: currentFlightBatteryImage
                width: currentFlightBatteryRect.height * 0.6
                height: currentFlightBatteryRect.height * 0.6
                anchors.left: currentFlightBatteryRect.left
                anchors.leftMargin: currentFlightBatteryRect.height * 0.05
                anchors.verticalCenter: currentFlightBatteryRect.verticalCenter
                smooth: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("asset") + "battery.png"
            }

            Label {
                id: currentFlightBatteryText
                height: contentHeight + 5
                width: currentFlightBatteryRect.width * 0.6
                text:vehicalBatt.toFixed(2) + " V"
                color: StyleGlobalConsts.getTabbarSelectionColor()
                anchors.left: currentFlightBatteryImage.right
                anchors.leftMargin: currentFlightBatteryRect.height * 0.1
                anchors.top: parent.top
                anchors.topMargin: parent.height*0.3
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                clip: true
            }
        }
        Rectangle{
            id :separator
            visible: false
            anchors.right: gpsSatelliteRect.left
            width: 1
            height: navBar.height
            anchors.verticalCenter: navBar.verticalCenter
            color:StyleGlobalConsts.getSepratorColor()
        }
        Rectangle{
            id :batterySep
            visible: false
            width: 1
            anchors.right: modesrect.left
            anchors.verticalCenter: navBar.verticalCenter
            color:StyleGlobalConsts.getSepratorColor()
            height: navBar.height
        }
        Rectangle {
            id: gpsSatelliteRect
            visible: false
            height: navBar.height * 0.8
            width: navBar.width * 0.09
            color: StyleGlobalConsts.getTransparentColor()
            anchors.right: batterySep.left
            anchors.verticalCenter: parent.verticalCenter
            Image{
                id: gpsSatteliteImage
                width: gpsSatelliteRect.height * 0.6
                height: gpsSatelliteRect.height * 0.6
                anchors.left: gpsSatelliteRect.left
                anchors.leftMargin: modesrect.height * 0.3
                anchors.verticalCenter: parent.verticalCenter
                smooth: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "gps.png"
            }
            Label {
                id: gpsSatteliteText
                height: gpsSatelliteRect.height * 0.45
                width: gpsSatelliteRect.width * 0.5
                verticalAlignment: Text.AlignVCenter
                anchors.top: parent.top
                anchors.topMargin:gpsSatteliteText.height *0.1
                text: gpsSatelites + " sats"
                color: StyleGlobalConsts.getTabbarSelectionColor()
                anchors.left: gpsSatteliteImage.right
                anchors.leftMargin: modesrect.height * 0.15
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                clip: true
            }
            Label {
                id: gpsHdopText
                height: gpsSatelliteRect.height * 0.45
                width: gpsSatelliteRect.width * 0.6
                verticalAlignment: Text.AlignVCenter
                anchors.top: gpsSatteliteText.bottom
                text: gpsHDOP + " hdop"
                color: StyleGlobalConsts.getTabbarSelectionColor()
                anchors.left: gpsSatteliteImage.right
                anchors.leftMargin: modesrect.height * 0.15
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                clip: true
            }
        }
        Rectangle{
            id :modesSep
            visible: false
            width: 1
            anchors.verticalCenter: navBar.verticalCenter
            color:StyleGlobalConsts.getSepratorColor()
            height: navBar.height
            anchors.right: motorTestRec.left
        }

        Rectangle {
            visible: false
            id: modesrect
            height: currentFlightBatteryRect.height *1.54
            width: currentFlightBatteryRect.width * 1.8
            color: StyleGlobalConsts.getTransparentColor()
            anchors.right: modesSep.left
            anchors.verticalCenter: navBar.verticalCenter
            Image{
                id: currentFlightSpeedImage
                width: modesrect.height * 0.3
                height: modesrect.height * 0.3
                anchors.left: modesrect.left
                anchors.leftMargin: modesrect.height * 0.2
                anchors.verticalCenter: flightArmedDisarmedStatus.verticalCenter
                smooth: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  "qrc:/Assets/HellaGCSTheme/modes.png"
            }
            Label{
                id : flightArmedDisarmedStatus
                width: contentWidth+10
                height: contentHeight
                color: StyleGlobalConsts.getTabbarSelectionColor()
                verticalAlignment: Text.AlignVCenter
                anchors.top: parent.top
                anchors.topMargin: parent.height*0.22
                anchors.left: currentFlightSpeedImage.right
                anchors.leftMargin: modesrect.height * 0.15
                anchors.right: currentFlightSpeedImage.right
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                text: flightmode
            }
            Label {
                id: currentModeText
                height: contentHeight
                width: modesrect.width * 0.36
                verticalAlignment: Text.AlignVCenter
                anchors.top: parent.top
                anchors.topMargin: parent.height/2
                text: mainWindowWithStackView.currentModeStatus
                font.weight: "Bold"
                color: StyleGlobalConsts.getTabbarSelectionColor()
                anchors.left: currentFlightSpeedImage.right
                anchors.leftMargin: modesrect.height * 0.15
                anchors.right: currentFlightSpeedImage.right
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()*0.78
                wrapMode: Text.WordWrap
                clip:false
            }
            Image{
                id: currentFlightModeImage
                visible: false
                width: modesrect.height*0.17
                height: modesrect.height*0.19
                anchors.right: parent.right
                anchors.rightMargin: (parent.width*0.053)
                anchors.top: parent.top
                anchors.topMargin: parent.height*0.53
                smooth: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:StyleGlobalConsts.getThemeAssetPath("asset") + 'down.png'
                rotation: currentFlightModeText.popup.visible ? 180 : 0
                property bool modesFlag: false
                MouseArea {
                    anchors.fill: currentFlightModeImage
                    onClicked: {
                        if(!currentFlightModeText.popup.visible && currentFlightModeImage.modesFlag===false){
                            currentFlightModeText.popup.visible = true
                            currentFlightModeText.model = UIUpdater.getCustomeModeList();
                            currentFlightModeImage.modesFlag=true
                        }else{
                            currentFlightModeText.popup.visible = false
                            currentFlightModeImage.modesFlag=false
                        }
                    }
                }
            }
            GenericComboBox {
                id: currentFlightModeText
                height: parent.height*0.1
                width: currentFlightModeImage.width*9.8
                indicatorHeight : 0
                indicatorWidth : 0
                visible: false
                popupWidth : parent.width*1.15
                xVal : -parent.width*0.07
                yVal : parent.height*0.89
                Component.onCompleted: {
                    model = UIUpdater.getCustomeModeList();
                }
                ismodelData : true
                isHighlightedEnable: true
                borderColor:StyleGlobalConsts.getTransparentColor()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                focus: true
                setText: currentMode
                onSetTextChanged: {
                    currentFlightModeText.currentIndex =  Flightflyplanning.changeFlightModePopupIndex(currentMode)
                }
                onActivated: {
                    Flightflyplanning.changeFlightMode(currentFlightModeText.currentIndex)
                }
                contentItem: Item {}
            }
            MouseArea{
                enabled: false
            }
        }

        Rectangle{
            id :separatorMotor
            visible: false
            anchors.right: notificationRect.left
            width: 1
            height: navBar.height
            anchors.verticalCenter: navBar.verticalCenter
            color:StyleGlobalConsts.getSepratorColor()
        }

        Rectangle {
            id: motorTestRec
            visible: false
            height: navBar.height * 0.91
            width: navBar.width * 0.06
            color: StyleGlobalConsts.getTransparentColor()
            anchors.right: separatorMotor.left
            anchors.verticalCenter: parent.verticalCenter

            Rectangle{
                id:toolRec
                visible: false
                width: motorTestRec.width*0.8
                height:motorTestRec.height*0.6
                anchors.top: motorTestRec.bottom
                border.color: "grey"
                color: StyleGlobalConsts.getBlackTransparentColor()
                radius:StyleGlobalConsts.getDropshadowRadius()-5
                Text{
                    id:txt
                    text:LocalStrings.getLocalTextValue("motorTest")
                    anchors.centerIn: parent
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Image{
                id: motortestImg
                enabled: UIUpdater.getFlightArmedDisArmedStatus() !== LocalStrings.getLocalTextValue("arm")?true:false
                width: motorTestRec.height * 0.65
                height: motorTestRec.height * 0.60
                anchors.centerIn: parent
                smooth: true
                fillMode: Image.PreserveAspectFit
                opacity:UIUpdater.getFlightArmedDisArmedStatus() !== LocalStrings.getLocalTextValue("arm")? 1.0 : 0.4
                source: "qrc:/assets/motorTest.png"
                MouseArea{
                    anchors.fill:parent
                    onClicked: {
                        if(UIUpdater.getFlightArmedDisArmedStatus() !== LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                            HandleMavlinkResponse.setMotorTestFlag(true)
                            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("motorTest"))
                            MavlinkAdapter.startMotorTest()
                        }
//                        else{
//                            onArmedMessagebox.messageDescription = "Drone is armed. Please disarm the drone then try motor test."
//                            onArmedMessagebox.show()
//                        }
                   }
                    hoverEnabled: true
                    onEntered: {
                        toolRec.visible=true
                    }
                    onExited: {
                        toolRec.visible=false
                    }
                }
            }
        }

        Rectangle {
            id: notificationRect
            visible: true
            height: navBar.height * 0.9
            width: navBar.width * 0.06
            color: StyleGlobalConsts.getTransparentColor()
            anchors.right: notiFicationSep.left
            anchors.verticalCenter: navBar.verticalCenter
            Image{
                id: notificationRectimg
                width: currentFlightBatteryRect.height * 0.6
                height: currentFlightBatteryRect.height * 0.58
                anchors.centerIn: parent
                smooth: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source: "qrc:/assets/HellaGCSTheme/notification.png"
                MouseArea{
                    anchors.fill:parent
                    onClicked: {
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("notfct"))
                        mainStackView.pop(mainStackView.mainSensorStackView);
                        notifiDialog.show()
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("ntfWndwSuc"))
                    }
                }
            }
        }

        Rectangle{
            id :notiFicationSep
            visible: true
            width: 1
            anchors.verticalCenter: navBar.verticalCenter
            color:StyleGlobalConsts.getSepratorColor()
            height: navBar.height
            anchors.right: serialPortRect.left
        }


        Rectangle {
            id: serialPortRect
            visible: true
            height: navBar.height * 0.9
            width: navBar.width * 0.06
            color: StyleGlobalConsts.getTransparentColor()
            anchors.verticalCenter: navBar.verticalCenter
            anchors.right: menuDotSep.left
            Image{
                id: serialPortRectimg
                width: currentFlightBatteryRect.height * 0.7
                height: currentFlightBatteryRect.height * 0.7
                anchors.centerIn: parent
                smooth: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("Asset") + "disconnectSerial.png"
            }
            MouseArea{
                anchors.fill: parent
                onClicked: {
                    if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm") && MySerialPort.isSerialPortOpen() === true){
                        if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                            onArmedMessagebox.show()
                            GCSLogs.w(t,LocalStrings.getLocalTextValue("armedWarning"))
                        }
                    }
                    else{
                        if(getCurrentViewName() !== "MyserialPortWnd" || getCurrentViewName() !== "SerialPortPage") {
                            if (MySerialPort.isSerialPortOpen() === false) {
                                myserilpart.show()
                                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("cnctLdSuc"))
                            } else {
                                disconnectConfirmationMessagebox.show();
                            }
                        }
                    }
                }
            }
        }
        Rectangle{
            id :menuDotSep
            visible: true
            width: 1
            anchors.verticalCenter: navBar.verticalCenter
            color:StyleGlobalConsts.getSepratorColor()
            height: navBar.height
            anchors.right: navRow.left
        }


        Row{
            id : navRow
            anchors.right: parent.right
            anchors.rightMargin: navBar.width * 0.009
            height: parent.height
            spacing: Qt.platform.os == "android" ?navBar.width * 0.012:navBar.width * 0.015
            Repeater{
                id : repeatActions
                model : navBarActions
                delegate:Rectangle{
                    id : navbarImgRect
                    width: visible ? (Qt.platform.os == "android" ? navBar.width * 0.05: navBar.height * 0.85) : 0
                    height: visible ? (Qt.platform.os == "android" ? navBar.height : navBar.height * 0.65) : 0
                    anchors.verticalCenter: parent.verticalCenter
                    color: StyleGlobalConsts.getTextFieldDisable()
                    visible: isVisible
                    enabled: isEnable
                    Image {
                        id: notificationImage
                        width: height*0.23
                        height: parent.height * 0.79
                        anchors.centerIn: parent
                        source: StyleGlobalConsts.getThemeAssetPath("asset") +imageUrl
                    }
                    MouseArea {
                        id: bellImageMouseArea
                        anchors.fill: parent
                        onClicked: handAction(name)
                    }
                }
            }
        }
    }

    function frameRectVisibility(){
        if(frameClasIndex == 1 || frameClasIndex == 2 || frameClasIndex == 3){
            frameClassRect.visible = true
            frameClasseparator.visible = true
        }
        else{
            frameClassRect.visible = false
            frameClasseparator.visible = false
        }

        if(frametpeIndex == 0 || frametpeIndex == 1){
            frameTypeRect.visible = true
            frameTypeseparator.visible = true
        }
        else{
            frameTypeRect.visible = false
            frameTypeseparator.visible = false
        }
    }

    function onUpdateNavBar(currentView, currentVeiwHeader){
        currentFlightBatteryRect.visible = false

        if(currentVeiwHeader !== "")
            header = currentVeiwHeader
        if (getCurrentViewName() === LocalStrings.getLocalTextValue("defenceInitialView")){
            navBarHeader = "Home"
            navBarActions.get(0).isVisible = true
            frameTypeRect.visible = false
            frameClassRect.visible = false
            frameClasseparator.visible = false
            frameTypeseparator.visible = false
            currentFlightBatteryRect.visible = false
            gpsSatelliteRect.visible = false
            motorTestRec.visible=false
            modesrect.visible = false
            separator.visible = false
            batterySep.visible = false
            separatorMotor.visible=false
            modesSep.visible = false
            menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "menu.png"
            menuImage.width = navBar.height * 0.55
            menuImage.height = navBar.height * 0.55
            currentFlightModeImage.visible=false
            totalFlagRect.visible = false
            totalFlagSeparator.visible =false
        }
        else if (currentView === LocalStrings.getLocalTextValue("themegenSettings")){
            menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "back-arrow.png"
            setNavbarElementVisible()
            totalFlagRect.visible = false
            totalFlagSeparator.visible =false
        }
        else if(currentView === LocalStrings.getLocalTextValue("rPAStackView"))
        {
            navBarActions.get(0).isVisible = false
            setNavbarElementVisible()
            menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "back-arrow.png"
            menuImage.width = navBar.height * 0.5
            menuImage.height = navBar.height * 0.55
            currentFlightModeImage.visible=false
            totalFlagSeparator.visible =false
        }
        else if(currentView === LocalStrings.getLocalTextValue("mapManager"))
        {
            navBarActions.get(0).isVisible = false
            setNavbarElementVisible()
            menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "back-arrow.png"
            menuImage.width = navBar.height * 0.5
            menuImage.height = navBar.height * 0.55
            currentFlightModeImage.visible=false
            totalFlagRect.visible = false
            totalFlagSeparator.visible =false
        }
        else{
            navBarActions.get(0).isVisible = true
            separator.visible = true
            batterySep.visible = true
            separatorMotor.visible=true
            motorTestRec.visible=true
            modesSep.visible = true
            frameRectVisibility()
            currentFlightBatteryRect.visible = true
            gpsSatelliteRect.visible = true
            modesrect.visible = true
            totalFlagRect.visible = false
            totalFlagSeparator.visible =false
            if((getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")))
            {
                menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "menu.png"
                menuImage.width = navBar.height * 0.55
                menuImage.height = navBar.height * 0.55
                navBarActions.get(0).isVisible = true
                currentFlightBatteryRect.visible = true
                gpsSatelliteRect.visible = true
                modesrect.visible = true
                separator.visible = true
                batterySep.visible = true
                separatorMotor.visible=true
                motorTestRec.visible=true
                currentFlightModeText.visible=true
                currentFlightModeText.enabled=true
                currentFlightModeImage.visible=true
                totalFlagRect.visible = false
                totalFlagSeparator.visible =false
            }else{
                currentFlightBatteryRect.visible = true
                menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "back-arrow.png"
                gpsSatelliteRect.visible = true
                modesrect.visible = true
                separator.visible = true
                batterySep.visible = true
                separatorMotor.visible=true
                motorTestRec.visible=true
                currentFlightModeText.visible=false
                currentFlightModeText.enabled=false
                currentFlightModeImage.visible=false
                totalFlagRect.visible = false
                totalFlagSeparator.visible =false
            }
            if(GPSUpdate.getIsGPSUpdateStarted())
                GPSUpdate.stopUpdates()
            if(currentVeiwHeader !== "")
                menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "menu.png"
            menuImage.width = navBar.height * 0.55
            menuImage.height = navBar.height * 0.55
            totalFlagRect.visible = false
            totalFlagSeparator.visible =false

            if(currentView === LocalStrings.getLocalTextValue("flightLogs")){
                navBarActions.get(0).isVisible = false
                menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "back-arrow.png"
                flagText.text = FlightLogs.getFileCount()
                totalFlagSeparator.visible =true
                totalFlagRect.visible = true
            }
            if(currentView === LocalStrings.getLocalTextValue("flightLogsAnalysis")){
                menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "back-arrow.png"
                totalFlagRect.visible = false
                totalFlagSeparator.visible =false
            }

            if(getCurrentViewName() === LocalStrings.getLocalTextValue("systemLogs")){
                menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "back-arrow.png"
                totalFlagRect.visible = false
                totalFlagSeparator.visible =false
            }
            if(getCurrentViewName() === LocalStrings.getLocalTextValue("SystemLogsView")){
                menuImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "back-arrow.png"
                totalFlagRect.visible = false
                totalFlagSeparator.visible =false
            }
        }
        root.currentPlanName = ""
    }

    function handleAction(name)
    {
        stack.pop(StackView.Immediate)
    }
}
