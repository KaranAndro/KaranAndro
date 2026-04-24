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
import ProjectStructureLib 1.0
import SelectPlanBackendLib 1.0
import SerialPortLib 1.0
import CommLinkSettingsLib 1.0
import "../../../VehicleManager/CommLink"
import "../../../GenericComp"
import "../../../"


Dialog{
    id:vehicleTypyMainDialog
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    width: Qt.platform.os == "android" ? (StyleGlobalConsts.windowWidth() * 0.425) : (StyleGlobalConsts.windowWidth() * 0.34)
    height: Qt.platform.os == "android" ? (StyleGlobalConsts.windowHeight() * 0.8)    : (StyleGlobalConsts.windowHeight() * 0.33)
    anchors.centerIn:parent

    MissionTypeSelection{
        id: vehicleSelectId
    }
    MessageBox{
        id: serialPortNotConnectedMessage
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: LocalStrings.getLocalTextValue("doYuConecDev")
        onOkButtonClickSignal: {
            vehicleTypyMainDialog.hide()
            serialPortNotConnectedMessage.hide()
            myserilpart.show()
        }
        onCancelButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    Rectangle{
        id:vehicleTypyMainRec
        height: Qt.platform.os == "android" ? (StyleGlobalConsts.windowHeight() * 0.8)    : (StyleGlobalConsts.windowHeight() * 0.3305556)
        width: Qt.platform.os == "android" ? (StyleGlobalConsts.windowWidth() * 0.425) : (StyleGlobalConsts.windowWidth() * 0.3515625)
        anchors.centerIn: parent
        color:StyleGlobalConsts.getBackgroundPrimaryColor()
        radius:parent.width*0.021
        z : 10
        border.color: "red"
        Label {
            id : vehicleTypeLabel
            text:LocalStrings.getLocalTextValue("selctMissnTyp")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.weight: Font.DemiBold
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()*0.785
            color: StyleGlobalConsts.getTextPrimaryColor()
            anchors.left: parent.left
            anchors.leftMargin: parent.height*0.072
            anchors.top: parent.top
            anchors.topMargin: (vehicleTypyMainRec.height * 0.0255)
        }

        GCSSeperator{
            id : seperator
            width: parent.width
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.14
            color: StyleGlobalConsts.getThemeColor()
        }

        Rectangle{
            id: manualrec
            width: parent.width * 0.11
            height: parent.height * 0.22
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.37
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.278
            color: StyleGlobalConsts.getBackgroundSecondaryColor()
            Image{
                id: manualImage
                width: parent.width
                height: parent.height
                anchors.centerIn: parent
                mipmap: true
                opacity: 1.0
                source:  "qrc:/Assets/Manual.png"
                MouseArea{
                    id: manualMouseArea
                    anchors.fill:parent
                    hoverEnabled: true
                    onClicked: {
                        if(MySerialPort.isSerialPortOpen())
                        {
                            isManual = true
                            VehicleTypeManager.setWPRadiusParam(0)
                            hide()
                            ProjectStructure.isManualPlanCreate()
                            mainStackView.push(mainStackView.mainWaypointsStackView)
                        }
                        else{
                            hide()
                            serialPortNotConnectedMessage.show()
                        }
                    }
                }
            }

            Rectangle{
                width: parent.width
                height: parent.height * 0.245
                anchors.top: parent.bottom
                anchors.topMargin: parent.height*0.35
                anchors.horizontalCenter: parent.horizontalCenter
                color : StyleGlobalConsts.getBackgroundSecondaryColor()
                Label{
                    id: manualRectLabel
                    anchors.centerIn: parent
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()*0.91
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    text:LocalStrings.getLocalTextValue("manual")
                }
            }
        }

        Rectangle{
            id: autoRect
            width: parent.width * 0.11
            height: parent.height * 0.22
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.37
            anchors.right: parent.right
            anchors.rightMargin: parent.width *0.278
            color: StyleGlobalConsts.getBackgroundSecondaryColor()
            Image{
                id: autoIcon
                width: parent.width
                height: parent.height
                anchors.centerIn: parent
                mipmap: true
                opacity: 1.0
                source:  "qrc:/Assets/Automatic.png"
                MouseArea{
                    id: autoMouseArea
                    width: parent.width
                    height: parent.height
                    hoverEnabled: true
                    onReleased: {
                        hide()
                        SettingsHandler.setTakeOffAltitude(15)
                        SettingsHandler.setLandAltitude(15)
                        VehicleTypeManager.setWPRadiusParam(5)
                        vehicleSelectId.show()
                    }
                }
            }

            Rectangle{
                width: autoRect.width
                height: autoRect.height * 0.245
                anchors.top: parent.bottom
                anchors.topMargin: parent.height*0.35
                anchors.horizontalCenter: parent.horizontalCenter
                color : StyleGlobalConsts.getBackgroundSecondaryColor()
                Label{
                    id: autoRectLabel
                    anchors.centerIn: parent
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()*0.91
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    text:LocalStrings.getLocalTextValue("atomtv")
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
            }
        }
    }
    function show()
    {
        isManual = false
        vehicleTypyMainDialog.visible = true
    }

    function hide()
    {
        vehicleTypyMainDialog.visible = false
    }
}
