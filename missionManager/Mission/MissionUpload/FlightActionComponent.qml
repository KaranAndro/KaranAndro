import QtQuick 2.12
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import QtQuick.Controls.Styles 1.4
import QtQuick.Controls.Material 2.2
import QtQuick.Layouts 1.3

import SerialPortLib 1.0
import FlightflyplanningLib 1.0
import FlightStatesticsLib 1.0
import SettingsHandlerLib 1.0
import HandleMavlinkResponseLib 1.0
import FlightNotificationsLib 1.0
import StyleGlobalConstsLib 1.0
import ProjectStructureLib 1.0
import MavlinkAdapterLib 1.0
import MainWindowGlobalContextLib 1.0
import AudioModuleLib 1.0
import LocalStringsLib 1.0
import UIUpdaterLib 1.0
import VideoManagerLib 1.0
import MissionStatisticsLib 1.0
import GCSLogsLib 1.0
import "../../../GenericComp"
import "../../../MissionManager"
import "../MapPlugin"
import "../../MissionDelegate"
import "../../../"
import "../../../VideoStreaming"
import "../"

Rectangle{
    id: flyActionRect
    height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.46 : StyleGlobalConsts.windowHeight() * 0.56
    width: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.115 : StyleGlobalConsts.windowHeight() * 0.08
    z : 10
    radius: wdgetRadius
    color: StyleGlobalConsts.getTextFieldDisable()
    property string t: LocalStrings.getLocalTextValue("flgtActn")

    function getAutomaticView(){
        flyActionRect.height = StyleGlobalConsts.windowHeight() * 0.56
        flightActionRect.visible = true
    }

    ListModel {
        id: flyviewCameraActions
        ListElement { name: "Takeoff"; isVisible: true; isEnable:true; imageUrl: "qrc:/Assets/HellaGCSTheme/take-off.png";}
        ListElement { name: "Land" ; isVisible: true; isEnable:true; imageUrl: "qrc:/Assets/HellaGCSTheme/land.png" }
        ListElement { name: "RTL" ; isVisible: true; isEnable:true; imageUrl: "qrc:/Assets/HellaGCSTheme/rtl.png" }
        ListElement { name: "Pause" ; isVisible: true; isEnable:true; imageUrl: "qrc:/Assets/HellaGCSTheme/pause.png" }
        ListElement { name: "Resume" ; isVisible: true; isEnable:true; imageUrl: "qrc:/Assets/HellaGCSTheme/play.png" }
        ListElement { name: "Arm" ; isVisible: true; isEnable:true; imageUrl: "qrc:/Assets/HellaGCSTheme/arm.png" }
        ListElement { name: "Disarm" ; isVisible: true; isEnable:true; imageUrl: "qrc:/Assets/HellaGCSTheme/disarm.png" }
        ListElement { name: "Object Drop"; isVisible: true; isEnable:true; imageUrl: "qrc:/assets/objectDrop.png";}
    }

    Rectangle{
        id : flightActionRect
        anchors.fill:parent
        color: StyleGlobalConsts.getTransparentColor()
        visible: true
        Column{
            id:flightActnColum
            anchors.fill:parent
            spacing:Qt.platform.os == "android" ? flightActionRect.width * 0.012 : StyleGlobalConsts.windowHeight() * 0.018
            Repeater{
                id : repeatActions
                model: flyviewCameraActions
                delegate:
                    Rectangle{
                    height: StyleGlobalConsts.windowHeight() * 0.65 * 0.0855
                    width: StyleGlobalConsts.windowHeight() * 0.08 * 0.695
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: StyleGlobalConsts.getTransparentColor()
                    Rectangle{
                        id:flyActionMainRec
                        height: StyleGlobalConsts.windowHeight() * 0.65 * 0.0855
                        width: StyleGlobalConsts.windowHeight() * 0.08 * 0.695
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: StyleGlobalConsts.getBackgroundPrimaryColor()
                        opacity: isSerialPortOpen? 0.9 : 0.5
                        radius: StyleGlobalConsts.windowWidth()

                        Image {
                            id: flyActionImg
                            width:Qt.platform.os == "android" ? takeoffRect.width * 0.8 : flyActionMainRec.width * 0.6
                            height:Qt.platform.os == "android" ? takeoffRect.height * 0.8 : flyActionMainRec.height * 0.6
                            mipmap: true
                            fillMode: Image.PreserveAspectFit
                            opacity: 1.0
                            source: imageUrl
                            anchors.centerIn: parent
                        }
                        MouseArea{
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: isSerialPortOpen
                            onEntered: {
                                if(index === 0){
                                    camWidgMenu.text=LocalStrings.getLocalTextValue("takeoff")
                                    dropShadowshowdisarmRect.visible = true
                                }
                                else if(index===1){
                                    camWidgMenu.text=LocalStrings.getLocalTextValue("land1")
                                    dropShadowshowdisarmRect.visible = true
                                }
                                else if(index===2){
                                    camWidgMenu.text=LocalStrings.getLocalTextValue("rtl")
                                    dropShadowshowdisarmRect.visible = true
                                }
                                else if(index===3){
                                    camWidgMenu.text=LocalStrings.getLocalTextValue("pause")
                                    dropShadowshowdisarmRect.visible = true
                                }
                                else if(index===4){
                                    camWidgMenu.text=LocalStrings.getLocalTextValue("resume")
                                    dropShadowshowdisarmRect.visible = true
                                }
                                else if(index===5){
                                    camWidgMenu.text=LocalStrings.getLocalTextValue("arm")
                                    dropShadowshowdisarmRect.visible = true
                                }
                                else if(index===6){
                                    camWidgMenu.text=LocalStrings.getLocalTextValue("disarm")
                                    dropShadowshowdisarmRect.visible = true
                                }
                                else if(index===7){
                                    camWidgMenu.text="Object Drop"
                                    dropShadowshowdisarmRect.visible = true
                                }
                                camWidgMenu.open(flyActionMainRec.width*1.5, flyActionMainRec.height*0.3);
                            }
                            onExited:{
                                camWidgMenu.close()
                                dropShadowshowdisarmRect.visible = false
                            }
                            onPressed: {
                                if(index === 0){
                                    flyActionImg.opacity = 0.6
                                    GCSLogs.i(t,LocalStrings.getLocalTextValue("takeoff")+" "+LocalStrings.getLocalLogsTextValue("btnClkd"))
                                    var fenceListCount = Geofence.getGeoFenceListCount()
                                    if(fenceListCount === 0){
                                        GCSLogs.w(t, LocalStrings.getLocalTextValue("geofenceWaypointValidation"));
                                        dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("geofenceWaypointValidation")
                                        dataValidationMessagebox.show()
                                    }
                                    else if(!Geofence.pointInsidePolygon(fenceListCount))
                                    {
                                        GCSLogs.w(t, LocalStrings.getLocalTextValue("missionOutsideOfFence"));
                                        waypointMessagebox.messageDescription = LocalStrings.getLocalTextValue("missionOutsideOfFence")
                                        waypointMessagebox.show()
                                        return
                                    }
                                    else{
                                        if(UIUpdater.getFlightArmedDisArmedStatus() === LocalStrings.getLocalTextValue("arm")){
                                            onArmedMessagebox.show()
                                            GCSLogs.w(t, LocalStrings.getLocalTextValue("takeoffWarning"));
                                        }
                                        else{
                                            flightLiveDetailsRect.resetVariables()
                                            cameraWypnt.clear()
                                            rallySwitchStatus = false

                                            if(MySerialPort.isSerialPortOpen() === true)
                                            {
                                                if(RallyPoint.getRallyCount() === 0){
                                                    RallyPoint.clearRallyPoint()
                                                }
                                                takeOffMarker.coordinate = QtPositioning.coordinate(currentLatitude,currentLongitude)
                                                if(MissionStatistics.getEditPlanFlag() === 1){
                                                    uploadMissionPlan()
                                                }
                                                else{
                                                    uploadMissionPlan()
                                                }
                                            }
                                            else{
                                                serialPortNotConnectedMessage.show()
                                                GCSLogs.w(t, LocalStrings.getLocalTextValue("deviceIsDisconnected"));
                                            }
                                        }
                                    }
                                }
                                else if(index === 1){
                                    if(MySerialPort.isSerialPortOpen() === true)
                                    {
                                        GCSLogs.i(t, LocalStrings.getLocalTextValue("land1")+" "+LocalStrings.getLocalLogsTextValue("btnClkd"))
                                        flyActionImg.opacity = 0.6
                                        coords = QtPositioning.coordinate(currentLatitude,currentLongitude)
                                        Flightflyplanning.flightLand()
                                    }
                                    else {
                                        GCSLogs.e(t,LocalStrings.getLocalLogsTextValue("srlPrtLndNt"))
                                        serialPortNotConnectedMessage.show()
                                    }
                                }
                                else if(index === 2){
                                    if(MySerialPort.isSerialPortOpen() === true)
                                    {
                                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("prsRtl"))
                                        flyActionImg.opacity = 0.6
                                        // MavlinkAdapter.sendDoSprayerCommand(0)
                                        Flightflyplanning.setMissionReturnToLaunch()
                                        FlightNotifications.addFlightLogs(droneId, "", "Flight", ProjectStructure.getFlightId(), LocalStrings.getLocalTextValue("flgtRtlCmmd"))
                                        var coordinate = QtPositioning.coordinate(currentLatitude,currentLongitude)
                                        flightCoveredArea = flightCoveredArea + total_area
                                        flightCoveredArea = flightCoveredArea.toFixed(2)
                                        flightCoveredArea= flightCoveredArea +" " + areaUnit
                                    }
                                    else{
                                        serialPortNotConnectedMessage.show()
                                    }
                                }
                                else if(index === 3){
                                    if(MySerialPort.isSerialPortOpen() === true)
                                    {
                                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("prsPaus"))
                                        flyActionImg.opacity = 0.6
                                        Flightflyplanning.setBrakeFlightMode(1)
                                        FlightNotifications.addFlightLogs(droneId, "", "Flight", ProjectStructure.getFlightId(), LocalStrings.getLocalTextValue("flgtPauseCmmd"))
                                    }
                                    else{
                                        serialPortNotConnectedMessage.show()
                                    }
                                }
                                else if(index === 4){
                                    if(MySerialPort.isSerialPortOpen() === true)
                                    {
                                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("prsRsum"))
                                        flyActionImg.opacity = 0.6
                                        Flightflyplanning.setMissionToContinueState()
                                        Flightflyplanning.setBrakeFlightMode(0)
                                        FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, "", "Flight", ProjectStructure.getFlightId(), LocalStrings.getLocalTextValue("flgtMisnstrtcmd"))
                                    }
                                    else{
                                        serialPortNotConnectedMessage.show()
                                    }
                                }
                                else if(index === 5){
                                    flyActionImg.opacity = 0.6
                                    GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("armBtn"))
                                    if(UIUpdater.getFlightArmedDisArmedStatus() === "Disarm" && MySerialPort.isSerialPortOpen() === true)
                                    {
                                        onManualArmedMessagebox.show()
                                    }
                                    if(MySerialPort.isSerialPortOpen() === false){
                                        serialPortNotConnectedMessage.show()
                                    }
                                }
                                else if(index === 6){
                                    GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("darmBtn"))
                                    flyActionImg.opacity = 0.6
                                    if(UIUpdater.getFlightArmedDisArmedStatus() === "Arm"&& MySerialPort.isSerialPortOpen() === true){
                                        firstDisarmConfirmationBox.show()
                                    }
                                    if(MySerialPort.isSerialPortOpen() === false){
                                        serialPortNotConnectedMessage.show()
                                    }
                                }
                                else if(index === 7){
                                    flyActionImg.opacity = 0.6
                                    if(MySerialPort.isSerialPortOpen() === true){
                                      MavlinkAdapter.sendServoToggle()
                                      if(MavlinkAdapter.getObjectDropPwmValues()===true){
                                          camWidgMenu.text="High"
                                          dropShadowshowdisarmRect.visible = true
                                      }
                                      else{
                                          camWidgMenu.text="Low"
                                          dropShadowshowdisarmRect.visible = true
                                      }
                                    }
                                    else{
                                       serialPortNotConnectedMessage.show()
                                    }
                                }
                            }
                            onReleased: {
                                if(index === 0)
                                {
                                    flyActionImg.opacity = 1.0
                                }
                                else if(index === 1)
                                {
                                    flyActionImg.opacity = 1.0
                                }
                                else if(index === 2)
                                {
                                    flyActionImg.opacity = 1.0
                                }
                                else if(index === 3) {
                                    flyActionImg.opacity = 1.0
                                }
                                else if(index === 4) {
                                    flyActionImg.opacity = 1.0
                                }
                                else if(index === 5) {
                                    flyActionImg.opacity = 1.0
                                }
                                else if(index === 6) {
                                    flyActionImg.opacity = 1.0
                                }
                                else if(index === 7) {
                                    flyActionImg.opacity = 1.0
                                }
                            }
                        }
                    }

                    ToolTip{
                        id: camWidgMenu
                        width: Math.max(implicitWidth, contentWidth * 1.155)
                        height: Math.max(implicitHeight, contentHeight * 1.65)
                        visible: false
                        spacing: 0
                        enabled: true
                        x: flyActionMainRec.width * 1.3
                        y: flyActionMainRec.height*0.25
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        palette.toolTipText: StyleGlobalConsts.getTextPrimaryColor()
                        background: Rectangle{
                            id:camWidgMenubackrec
                            anchors.fill: parent
                            border.color: "grey"
                            color: StyleGlobalConsts.getBlackTransparentColor()
                            radius:StyleGlobalConsts.getDropshadowRadius()-5
                            clip: true
                        }
                    }

                    DropShadow {
                        id: dropShadowshowdisarmRect
                        visible: false
                        anchors.fill: flyActionMainRec
                        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
                        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
                        radius: StyleGlobalConsts.getDropshadowRadius()
                        samples: StyleGlobalConsts.getDropshadowSamples()
                        color: StyleGlobalConsts.getDropshadowColor()
                        source: flyActionMainRec
                    }
                }
            }
        }
    }
}
