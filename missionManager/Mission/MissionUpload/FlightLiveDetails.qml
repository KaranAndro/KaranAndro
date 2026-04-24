import QtQuick 2.12
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtCharts 2.0
import QtQuick.Dialogs 1.2
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import QtQuick.Controls.Styles 1.4
import QtQuick.Controls.Material 2.2
import QtQuick.Layouts 1.3

import SerialPortLib 1.0
import HandleMavlinkResponseLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import AudioModuleLib 1.0
import LocalStringsLib 1.0
import UIUpdaterLib 1.0
import MissionHelperLib 1.0
import "../../../GenericComp"
import "../../../MissionManager"
import "../MapPlugin"
import "../../MissionDelegate"
import "../../../"
import "../../../VideoStreaming"
import "../"

Rectangle{
    id: flightLiveDetailsRect
    width :Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.55: StyleGlobalConsts.windowWidth() * 0.315
    height:Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.18 : StyleGlobalConsts.windowHeight() * 0.1645
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    opacity: isSerialPortOpen? 0.9 : 0.5
    z :10
    radius: wdgetRadius
    property var coveredrect: coveredRect
    property var coveredrectLabel: coveredAreaText
    property var coveredflightDistanceText: coveredFlightDistanceText
    property var flightaltitudeUnit: flightAltitudeUnit
    property var coveredflightTimeText: coveredFlightTimeText
    property string vehicleSpeed : UIUpdater.vfrGroundSpeed.toFixed(2) + " "+speedUnit
    property string copiedText: ""
    property string currentBatteryInAmpereStatus: UIUpdater.batteryCurrent.toFixed(0)  + " A"
    property string currentBatteryRemainStatus: UIUpdater.currentConsumed.toFixed(0) + " mAh"

    function copyText(text) {
            copiedText = text;
        }

    MouseArea {
        anchors.fill:parent
    }

    function resetVariables()
    {
        distFromCurrent = 0.0
        distFromHome = 0.0
        flightCoveredDistance = 0.0
        flightCoveredArea = 0
        coveredFlightTimeText.text = "00:00:00"
        cameraWypnt.clear()
        pathController.clearCompletedPath()
        HandleMavlinkResponse.clearErrorMessage()
    }

    Connections {
        target: MySerialPort
        onRssiStrength: {
            rssilable.text = rssi + " %";
        }
    }

    Rectangle{
        id: coveredRect
        visible: false
        height: flightLiveDetailsRect.height * 0.4
        width: flightLiveDetailsRect.width * 0.23
        color: StyleGlobalConsts.getTransparentColor()
        anchors.right:Qt.platform.os == "android" ? homePointRect.right : parent.right
        anchors.rightMargin: parent.width*0.023
        anchors.top: parent.top
        anchors.topMargin: parent.height*0.05
        clip: false
        Label {
            id: coveredareaLabel
            text: LocalStrings.getLocalTextValue("area")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color: StyleGlobalConsts.getTextPrimaryColor()
            anchors.left: parent.left
            anchors.top:coveredRect.top
            font.bold: true
            clip: true
        }
        Label {
            id: coveredAreaText
            visible: false
            text: flightCoveredArea
            width: coveredRect.width*2.2
            height: coveredRect.height
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()*1.2
            color: StyleGlobalConsts.getTextPrimaryColor()
            anchors.top:coveredareaLabel.bottom
            anchors.left: parent.left
            clip: false
        }
    }

    Rectangle {
        id: currentAltitudeRect
        height: flightLiveDetailsRect.height * 0.4
        width: flightLiveDetailsRect.width * 0.2
        color:StyleGlobalConsts.getTransparentColor()
        anchors.left: parent.left
        anchors.leftMargin: parent.width*0.04
        anchors.top: parent.top
        anchors.topMargin: parent.height*0.05
        Label {
            id: currentAltitudeLable
            enabled: false
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.21
            text: LocalStrings.getLocalTextValue("alt")
            color: StyleGlobalConsts.getTabbarSelectionColor()
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.08
            font.bold: true
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            clip: true
        }
        Image{
            id: altImage
            width: parent.height * 0.45
            height: parent.height * 0.4
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            fillMode: Image.PreserveAspectFit
            opacity: 1.0
            source: "qrc:/assets/height.png"
        }
        TextEdit {
            id: currentAltitudeText
            enabled: false
            verticalAlignment: Text.AlignVCenter
            anchors.verticalCenter: altImage.verticalCenter
            anchors.left: altImage.right
            anchors.leftMargin: parent.width * 0.06
            text: currentFlyAltitude.toFixed(2) + " " +altUnit
            color: StyleGlobalConsts.getTabbarSelectionColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            clip: true
        }

        Label{
            visible: false
            id : flightAltitudeUnit
            color: StyleGlobalConsts.getTabbarSelectionColor()
            opacity: 0.6
            text: altUnit
            verticalAlignment: Text.AlignVCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            anchors.left: currentAltitudeText.right
            anchors.leftMargin: (currentAltitudeText.width * 0.8)
        }
    }

    Rectangle {
        id: coveredFlightTimeRect
        height: flightLiveDetailsRect.height * 0.4
        width: flightLiveDetailsRect.width * 0.24
        color:StyleGlobalConsts.getTransparentColor()
        anchors.top: parent.top
        anchors.topMargin: parent.height*0.05
        anchors.left: parent.left
        anchors.leftMargin: parent.width*0.274

        Label {
            id: coveredFlightTimeLabel
            anchors.left:  parent.left
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.21
            text: LocalStrings.getLocalTextValue("time")
            color: StyleGlobalConsts.getTabbarSelectionColor()
            font.bold: true
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            clip: true
        }
        Image{
            id: covrdFlgtImage
            width: height
            height: parent.height * 0.32
            anchors.top: coveredFlightTimeLabel.bottom
            anchors.topMargin: parent.height * 0.139
            anchors.left: parent.left
            fillMode: Image.PreserveAspectFit
            opacity: 1.0
            source: "qrc:/assets/alarmClock.png"
        }
        Text {
            id: coveredFlightTimeText
            anchors.left: covrdFlgtImage.right
            anchors.leftMargin: parent.width * 0.1
            anchors.verticalCenter: covrdFlgtImage.verticalCenter
            text: flightTime
            color: StyleGlobalConsts.getTabbarSelectionColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            clip: true
        }
    }

    Rectangle{
        id:homePointRect
        height: flightLiveDetailsRect.height * 0.4
        width: flightLiveDetailsRect.width * 0.25
        anchors.left: parent.left
        anchors.leftMargin: parent.width*0.53
        anchors.top: parent.top
        anchors.topMargin: parent.height*0.05
        color:StyleGlobalConsts.getTransparentColor()

        Label {
            id : homePointdistancetextLabel
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.21
            text: LocalStrings.getLocalTextValue("distToHome")
            font.bold: true
            color: StyleGlobalConsts.getTabbarSelectionColor()
            anchors.left: parent.left
            clip: true
        }
        Image{
            id: homePointImage
            width: parent.height * 0.7
            height: parent.height * 0.6
            anchors.top: homePointdistancetextLabel.bottom
            anchors.left: parent.left
            fillMode: Image.PreserveAspectFit
            opacity: 1.0
            source: "qrc:/assets/distnHome.png"
        }
        Text {
            id : homePointDistanceTextLabel
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            anchors.verticalCenter: homePointImage.verticalCenter
            anchors.left: homePointImage.right
            anchors.leftMargin: parent.width * 0.1
            text: distFromHome.toFixed(3) + " " +altUnit
            color: StyleGlobalConsts.getTabbarSelectionColor()
            clip: true
        }
    }

    Rectangle{
        id:coveredFlightDistanceRect
        height: flightLiveDetailsRect.height * 0.4
        width: flightLiveDetailsRect.width * 0.2
        color: StyleGlobalConsts.getTransparentColor()
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: parent.height*0.05

        Label {
            id: coveredFlightDistanceLabel
            enabled: false
            text: LocalStrings.getLocalTextValue("distance")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.21
            anchors.left: parent.left
            font.bold: true
            color: StyleGlobalConsts.getTabbarSelectionColor()
            clip: true
        }
        Image{
            id: coveredFlightDistanceImage
            width: parent.height * 0.3
            height: parent.height * 0.3
            anchors.top: coveredFlightDistanceLabel.bottom
            anchors.topMargin: parent.height * 0.139
            anchors.left: parent.left
            fillMode: Image.PreserveAspectFit
            opacity: 1.0
            source: "qrc:/assets/location.png"
        }
        Text {
            id: coveredFlightDistanceText
            enabled: false
            text: flightCoveredDistance + " "+ flightAltitudeUnit.text
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            anchors.verticalCenter: coveredFlightDistanceImage.verticalCenter
            anchors.left: coveredFlightDistanceImage.right
            anchors.leftMargin: parent.width * 0.12
            color: StyleGlobalConsts.getTabbarSelectionColor()
            clip: true
        }
    }
    Rectangle {
        id: rssiRect
        height: flightLiveDetailsRect.height * 0.4
        width: flightLiveDetailsRect.width * 0.2
        anchors.left: parent.left
        anchors.leftMargin: parent.width * 0.04
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height*0.05
        color:StyleGlobalConsts.getTransparentColor()

        Label {
            id: rssiLabel
            enabled: false
            text: LocalStrings.getLocalTextValue("rssi")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.15
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.08
            font.bold: true
            color: StyleGlobalConsts.getTabbarSelectionColor()
            clip: true
        }
        Image{
            id: rssiRectimg
            width: rssiRect.height * 0.4
            height: rssiRect.height * 0.4
            anchors.top: rssiLabel.bottom
            anchors.topMargin: parent.height * 0.06
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.08
            fillMode: Image.PreserveAspectFit
            opacity: 1.0
            source:  StyleGlobalConsts.getThemeAssetPath("Asset") + "rcCalibration.png"
        }

        Label {
            id: rssilable
            font.weight: "DemiBold"
            color: StyleGlobalConsts.getTabbarSelectionColor()
            anchors.left: rssiRectimg.right
            anchors.leftMargin: parent.width*0.12
            anchors.verticalCenter: rssiRectimg.verticalCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        }
    }

    Rectangle {
        id: batteryInAmp
        height: flightLiveDetailsRect.height * 0.4
        width: flightLiveDetailsRect.width * 0.2
        color: StyleGlobalConsts.getTransparentColor()
        anchors.left: parent.left
        anchors.leftMargin: parent.width * 0.274
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height*0.05

        Label {
            id: batteryInAmpLabel
            enabled: false
            text: LocalStrings.getLocalTextValue("amp")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.15
            anchors.left: parent.left
            font.bold: true
            color: StyleGlobalConsts.getTabbarSelectionColor()
        }
        Image{
            id: currentAmpereFlightBatteryImage
            width: height
            height: parent.height * 0.32
            anchors.top: batteryInAmpLabel.bottom
            anchors.topMargin: parent.height * 0.13
            anchors.left: parent.left
            fillMode: Image.PreserveAspectFit
            opacity: 1.0
            source: "qrc:/Assets/ampere.png"
        }
        Label {
            id: currentFlightCurrentText
            text: currentBatteryInAmpereStatus
            color: StyleGlobalConsts.getTabbarSelectionColor()
            anchors.top: parent.top
            anchors.topMargin:parent.height *0.4
            anchors.left: currentAmpereFlightBatteryImage.right
            anchors.leftMargin: parent.width * 0.14
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        }
        Label {
            id: currentFlightMeleCurrentText
            text: currentBatteryRemainStatus
            color: StyleGlobalConsts.getTabbarSelectionColor()
            anchors.left: currentAmpereFlightBatteryImage.right
            anchors.leftMargin: parent.width * 0.14
            anchors.top: currentFlightCurrentText.bottom
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        }
    }


    Rectangle{
        id:speedRect
        height: flightLiveDetailsRect.height * 0.4
        width: flightLiveDetailsRect.width * 0.2
        anchors.left: parent.left
        anchors.leftMargin: parent.width*0.53
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height*0.05
        color:StyleGlobalConsts.getTransparentColor()

        Label {
            id : speedRectLabel
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.15
            text: LocalStrings.getLocalTextValue("speed")
            font.bold: true
            color: StyleGlobalConsts.getTabbarSelectionColor()
            anchors.left: parent.left
            clip: true
        }
        Image{
            id: speedRectimg
            width: rssiRect.height * 0.4
            height: rssiRect.height * 0.4
            anchors.top: speedRectLabel.bottom
            anchors.topMargin: parent.height * 0.08
            anchors.left: parent.left
            fillMode: Image.PreserveAspectFit
            opacity: 1.0
            source:  "qrc:/assets/speedMtr.png"
        }
        Text {
            id : speedRectText
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            anchors.left: speedRectimg.right
            anchors.leftMargin: parent.width*0.14
            anchors.verticalCenter: speedRectimg.verticalCenter
            text: vehicleSpeed
            color: StyleGlobalConsts.getTabbarSelectionColor()
            clip: true
        }
    }
}
