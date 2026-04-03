import QtQuick 2.12
import QtQuick.Window 2.12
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
import VehicleTypeManagerLib 1.0
import SerialPortLib 1.0
import GCSLogsLib 1.0
import "../../../GenericComp"

Dialog{
    id:missionTypyMainDialog
    modal: true
    focus: true
    objectName: "MissionTypeSelection"
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    height: Qt.platform.os == "android" ? (StyleGlobalConsts.windowHeight() * 0.8)    : (StyleGlobalConsts.windowHeight() * 0.31)
    width: Qt.platform.os == "android" ? (StyleGlobalConsts.windowWidth() * 0.425) : (StyleGlobalConsts.windowWidth() * 0.31)
    anchors.centerIn:parent
    background: Rectangle{
        color: StyleGlobalConsts.getTransparentColor()
        radius:parent.width*0.01
    }
    property string t: LocalStrings.getLocalTextValue("mssnSlctn")
    FlightTypeSelection{
        id: selectFlightType
    }
    Rectangle{
        id:missionTypyMainRec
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
                id : missionTypeLabel
                text:LocalStrings.getLocalTextValue("selectvehtype")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Bold"
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter

            }
        }

        GCSSeperator{
            id : seperator
            width: parent.width
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: labelrec.bottom
        }

        Rectangle{
            id: multirotorrec
            width: parent.width * 0.132
            height:  parent.width * 0.132
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.3
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.25
            color:StyleGlobalConsts.getBackgroundPrimaryColor()
            Image{
                id: multirotorImage
                width: parent.width
                height: parent.height
                anchors.centerIn: parent
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  "qrc:/Assets/multirotor.png"

                MouseArea{
                    id: multirotorMouseArea
                    width: parent.width
                    height: parent.height
                    hoverEnabled: true
                    onReleased: {
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkMltVchlTyp"))
                        hide()
                        SettingsHandler.setVehicleTypeFromUI(0)
                        VehicleTypeManager.setVehicleTypeFromUI(0)
                        selectFlightType.show()
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("slctFlgtTy"))
                    }
                }
            }

            Rectangle{
                width: parent.width
                height: parent.height * 0.245
                anchors.top: parent.bottom
                anchors.topMargin: parent.height*0.35
                anchors.horizontalCenter: parent.horizontalCenter
                color : StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: multirotorRectLabel
                    anchors.centerIn: parent
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()*0.91
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    text:LocalStrings.getLocalTextValue("multiRotor")
                }
            }
        }

        Rectangle{
            id: vtolRect
            width: parent.width * 0.132
            height: parent.height * 0.24
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.3
            anchors.right: parent.right
            anchors.rightMargin: parent.width *0.25
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            Image{
                id: vtolImage
                width: parent.width
                height: parent.height
                anchors.centerIn: parent
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  "qrc:/Assets/vtol.png"
                MouseArea{
                    id: vtolMouseArea
                    width: parent.width
                    height: parent.height
                    hoverEnabled: true
                    onReleased: {
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkVtlVchlTyp"))
                        hide()
                        SettingsHandler.setVehicleTypeFromUI(2)
                        VehicleTypeManager.setVehicleTypeFromUI(2)
                        selectFlightType.show()
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("slctFlgtTy"))
                    }
                }
            }

            Rectangle{
                width: vtolRect.width
                height: vtolRect.height * 0.245
                anchors.top: parent.bottom
                anchors.topMargin: parent.height*0.35
                anchors.horizontalCenter: parent.horizontalCenter
                color : StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: vtolRectLabel
                    anchors.centerIn: parent
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()*0.91
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    text:LocalStrings.getLocalTextValue("vtol")
                }
            }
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
                hide()
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("cnlSlcVhcltyp"))
            }
        }

    }
    function show()
    {
        missionTypyMainDialog.visible = true
        if(MySerialPort.isSerialPortOpen() === true){
            if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("plane") || VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadPlane"))
            {
                vtolRect.enabled = true
                vtolRect.opacity = 1.0
                multirotorrec.enabled = false
                multirotorrec.opacity = 0.4
            }
            else{
                vtolRect.enabled = false
                vtolRect.opacity = 0.4
                multirotorrec.enabled = true
                multirotorrec.opacity = 1.0
            }
        }
        else{
            vtolRect.enabled = false
            vtolRect.opacity = 0.4
            multirotorrec.enabled = true
            multirotorrec.opacity = 1.0
        }
    }
    function hide()
    {
        missionTypyMainDialog.visible = false
    }
}
