import QtQuick 2.12
import QtQuick.Window 2.12
import QtPositioning 5.5
import QtLocation 5.14
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQml 2.2
import QtQuick.Dialogs 1.3
import Qt.labs.platform 1.0
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick.Dialogs 1.1

import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import SettingsHandlerLib 1.0
import TerrainSettingsLib 1.0
import SerialPortLib 1.0
import VehicleTypeManagerLib 1.0
import VerticalPlanGenerationLib 1.0
import MavlinkAdapterLib 1.0
import MissionStatisticsLib 1.0
import GCSLogsLib 1.0
import "../../../GenericComp"

Dialog{
    id: selectMissionTypeDialog
    modal: true
    focus: true
    objectName: "FlightTypeSelection"
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    height: Qt.platform.os == "android" ? (StyleGlobalConsts.windowHeight() * 0.8)    : (StyleGlobalConsts.windowHeight() * 0.31)
    width: Qt.platform.os == "android" ? (StyleGlobalConsts.windowWidth() * 0.425) : (StyleGlobalConsts.windowWidth() * 0.31)
    anchors.centerIn: ApplicationWindow.overlay
    background: Rectangle{
        color: StyleGlobalConsts.getTransparentColor()
        radius:parent.width*0.01
    }
    property bool isVerticalPlanLoaded:true
    property string t: LocalStrings.getLocalTextValue("flghtPlning")
    property string  altUnit: SettingsHandler.currentAltUnit

    function updateFlightAltitude() {
        if (altUnit === "m") {
            SettingsHandler.setFlightAltitude(10)
            SettingsHandler.setTakeOffAltitude(15)
            SettingsHandler.setLandAltitude(15)
            VehicleTypeManager.setWPRadiusParam(5)
        } else if (altUnit === "fts") {
            SettingsHandler.setFlightAltitude(SettingsHandler.convertMetersIntoFeets(altUnit,10))
            SettingsHandler.setTakeOffAltitude(SettingsHandler.convertMetersIntoFeets(altUnit,15))
            SettingsHandler.setLandAltitude(SettingsHandler.convertMetersIntoFeets(altUnit,15))
            VehicleTypeManager.setWPRadiusParam(SettingsHandler.convertMetersIntoFeets(altUnit,5))
        }
    }

    Rectangle {
        id : selectMissionTypeRect
        height: Qt.platform.os == "android" ? (StyleGlobalConsts.windowHeight() * 0.8)    : (StyleGlobalConsts.windowHeight() * 0.31)
        width: Qt.platform.os == "android" ? (StyleGlobalConsts.windowWidth() * 0.425) : (StyleGlobalConsts.windowWidth() * 0.31)
         anchors.centerIn: parent
        color:StyleGlobalConsts.getBackgroundPrimaryColor()
        radius:parent.width*0.01
        z : 10
        Rectangle{
            id:labelrec
            height:parent.height*0.15
            width:parent.width*0.89
            color:StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.horizontalCenter: parent.horizontalCenter
            Label {
                id : selectMissionLabel
                text:LocalStrings.getLocalTextValue("selectflt")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "DemiBold"
                font.pixelSize:StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        GCSSeperator{
            id : titleSep
            width: parent.width
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: labelrec.bottom
        }
        Rectangle{
            id: missionWaypointsRect
            width: parent.width * 0.2
            height: parent.height * 0.3
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.3
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.25
            color: StyleGlobalConsts.getTransparentColor()
            Image{
                id: waypointsImage
                width: parent.width
                height: parent.height
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getAssetPath() + "planTypeWaypoint.png"
                MouseArea{
                    id: waypointsMouseArea
                    width: parent.width
                    height: parent.height
                    hoverEnabled: true
                    onPressed:  {
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkWyptFltTyp"))
                        waypointsShadow.color = StyleGlobalConsts.getTextPrimaryColor()
                    }

                    onReleased: {
                        waypointsShadow.color = StyleGlobalConsts.getDropshadowColor()
                         mainStackView.mainWaypointsStackView.clearExistingMission()
                        mainStackView.mainWaypointsStackView.waypointFlyViewFocus()
                        mainStackView.mainWaypointsStackView.wpSwitchoff()
                        hide()
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("mvToFlyvw"))
                    }

                    onEntered:{
                        waypointsShadow.color = StyleGlobalConsts.getTextPrimaryColor()
                    }

                    onExited: {
                        waypointsShadow.color = StyleGlobalConsts.getDropshadowColor()
                    }
                }
            }

            Rectangle{
                width: parent.width
                height: parent.height * 0.23
                anchors.top: parent.bottom
                anchors.topMargin: parent.height*0.13
                anchors.horizontalCenter: parent.horizontalCenter
                color :StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: missionWaypointsRectLabel
                    anchors.centerIn: parent
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()*0.92
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    text:LocalStrings.getLocalTextValue("waypt")
                }
            }
        }

        DropShadow {
            id: waypointsShadow
            anchors.fill: missionWaypointsRect
            verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
            horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
            radius: StyleGlobalConsts.getDropshadowRadius()
            samples: StyleGlobalConsts.getDropshadowSamples()
            color: StyleGlobalConsts.getDropshadowColor()
            source: missionWaypointsRect
        }
        Rectangle{
            id: missionReadfromdeviceRect
            width: parent.width * 0.2
            height: parent.height * 0.3
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.3
            anchors.right: parent.right
            anchors.rightMargin: parent.width *0.25
            color: StyleGlobalConsts.getTransparentColor()
            Image{
                id: readfromdeviceImage
                width: parent.width
                height: parent.height
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:   StyleGlobalConsts.getAssetPath() + "planTypeRFD.png"
                MouseArea{
                    id: readfromdeviceMouseArea
                    width: parent.width
                    height: parent.height
                    hoverEnabled: true
                    onPressed:  {
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkRdDvFltTyp"))
                        readfromdeviceShadow.color = StyleGlobalConsts.getTextPrimaryColor()
                    }
                    onReleased: {
                        readfromdeviceShadow.color = StyleGlobalConsts.getDropshadowColor()
                        SettingsHandler.setMissionPlanType(5)
                        SettingsHandler.setMissionPlanType(0)
                        if(MySerialPort.isSerialPortOpen() === true)
                        {
                            Lists.clearDataMarkers();
                            pathController.clearGeoPath();
                            Lists.waypointDownload();
                            selectMissionTypeDialog.close()
                            commonProgressBar.start()
                            GCSLogs.i(t,LocalStrings.getLocalTextValue("downloadingMissionFromDevice"))
                            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("mvToFlyvw"))
                        }
                        else{
                            selectMissionTypeDialog.close()
                            serialPortNotConnectedMessage.show()
                        }
                    }

                    onEntered:{
                        readfromdeviceShadow.color = StyleGlobalConsts.getTextPrimaryColor()
                    }

                    onExited: {
                        readfromdeviceShadow.color = StyleGlobalConsts.getDropshadowColor()
                    }
                }
            }
            Rectangle{
                width: parent.width
                height: parent.height * 0.23
                anchors.top: parent.bottom
                anchors.topMargin: parent.height*0.13
                anchors.horizontalCenter: parent.horizontalCenter
                color : StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: missionReadfromdeviceRectLabel
                    anchors.centerIn: parent
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.pixelSize: Qt.platform.os == "android" ? StyleGlobalConsts.getTextEditLabelPixelSize() * 0.85 : StyleGlobalConsts.getTextEditLabelPixelSize()*0.92
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    text: LocalStrings.getLocalTextValue("readFromDevice")
                }
            }
        }
        DropShadow {
            id: readfromdeviceShadow
            anchors.fill: missionReadfromdeviceRect
            verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
            horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
            radius: StyleGlobalConsts.getDropshadowRadius()
            samples: StyleGlobalConsts.getDropshadowSamples()
            color: StyleGlobalConsts.getDropshadowColor()
            source: missionReadfromdeviceRect
        }


        GenericRoundButton {
            id : cancelButton
            anchors.right: parent.right
            anchors.rightMargin: parent.width *0.05
            anchors.bottom: parent.bottom
            anchors.bottomMargin: parent.width *0.05
            isActive: false
            textBtn : LocalStrings.getLocalTextValue("cancel")
            onClicked: {
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("cnlSlcFltgtyp"))
                selectMissionTypeDialog.visible = false
                cancelButton.setActive(true)

            }
        }
    }
    function show()
    {
        //pathController.clearAllGeoPaths()
        MissionStatistics.setEditPlanFlag(0)
        setProjectFlag = true
        VerticalPlanGeneration.setVerticalPlanFlag(0)
        selectMissionTypeDialog.visible = true
        TerrainSettings.setAltitudeMode("Relative")
        SettingsHandler.setFlightSpeed(4)
        updateFlightAltitude()
        SettingsHandler.setCameraAction(0)
        SettingsHandler.setObjectDropAction(0)
        SettingsHandler.setCameraTriggAtDistance(0)
    }
    function hide()
    {

        selectMissionTypeDialog.visible = false
    }

    ProgressBarCustom{
        id: commonProgressBar
        visible: false
        anchors.centerIn: parent
        description: LocalStrings.getLocalTextValue("downloadingMissionFromDevice")
        width: Qt.platform.os == "android" ?  StyleGlobalConsts.windowWidth() * 0.45 : StyleGlobalConsts.windowWidth() * 0.28
        height: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.34 : StyleGlobalConsts.windowHeight() * 0.2
        callAfterComplete:downloadComp
        updateProgress: updateProgressBar
        cancelButton: cancelDownload
    }

    function updateProgressBar()
    {
        return MySerialPort.getMissiDownloadProgress()*100
    }

    function downloadComp()
    {
        commonProgressBar.end()
        hide()
    }

    function cancelDownload(){
        MavlinkAdapter.stopRequestMission()
        commonProgressBar.end()
    }
}
