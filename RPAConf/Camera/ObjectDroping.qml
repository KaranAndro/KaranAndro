import QtQuick 2.0
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import LocalStringsLib 1.0
import SerialPortLib 1.0
import CameraGimbleControllerLib 1.0
import StyleGlobalConstsLib 1.0
import QtQuick.Dialogs 1.2
import QtMultimedia 5.4
import VideoManagerLib 1.0
import ReadDatabaseLib 1.0
import MavlinkAdapterLib 1.0
import SettingsHandlerLib 1.0
import MissionHelperLib 1.0
import "../../GenericComp"
import "../../"
import GCSLogsLib 1.0
Rectangle {
    id : objectDropWindow
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property int auxObjTrigger: CameraGimbleController.loadAuxObjDropTrigger()

    ReadDatabase
    {
        id: readData
    }

    function refresh(){

    }

    MessageBox{
        id: generalSettingsMessage
        messageDescription: LocalStrings.getLocalTextValue("paramUpdate")
        onOkButtonClickSignal: {
            generalSettingsMessage.hide()
        }
    }

    GenericTabBar {
        id: objectDropRect
        modelData: [{name:"Objectdrop Settings",qmlUri:""}]
        tabRecHeight: StyleGlobalConsts.getRectHeight() *0.36
        Rectangle {
            id : objectDropMainRect
            width: StyleGlobalConsts.getRectWidth()  * 1.4
            height: StyleGlobalConsts.getRectHeight() *0.25
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.top: parent.top
            anchors.topMargin: parent.height *0.12
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.177
            z:1
            //            GenericComboBox {
            //                id : rcChannelCombobox
            //                visible: false
            //                model: [LocalStrings.getLocalTextValue("chan5"),
            //                    LocalStrings.getLocalTextValue("chan6"),
            //                    LocalStrings.getLocalTextValue("chan7"),
            //                    LocalStrings.getLocalTextValue("chan8"),
            //                    LocalStrings.getLocalTextValue("chan9"),
            //                    LocalStrings.getLocalTextValue("chan10"),
            //                    LocalStrings.getLocalTextValue("chan11"),
            //                    LocalStrings.getLocalTextValue("chan12"),
            //                    LocalStrings.getLocalTextValue("chan13"),
            //                    LocalStrings.getLocalTextValue("chan14"),
            //                    LocalStrings.getLocalTextValue("chan15"),
            //                    LocalStrings.getLocalTextValue("chan16")]
            //                anchors.left: parent.left
            //                anchors.leftMargin: Qt.platform.os === "android" ?  StyleGlobalConsts.windowHeight() * 0.15 : StyleGlobalConsts.windowHeight() * 0.075  //0.35
            //                anchors.top: parent.top
            //                anchors.topMargin: parent.height * 0.14
            //                titleText: LocalStrings.getLocalTextValue("rcChannel")
            //                onCurrentIndexChanged: {
            //                    rcObjTrigger = rcChannelCombobox.currentIndex + 5
            //                }
            //            }

            GenericComboBox {
                id : servoAuxCombobox
                model: [LocalStrings.getLocalTextValue("aux1"),
                    LocalStrings.getLocalTextValue("aux2"),
                    LocalStrings.getLocalTextValue("aux3"),
                    LocalStrings.getLocalTextValue("aux4")]
                anchors.left: parent.left
                anchors.leftMargin: Qt.platform.os === "android" ?  StyleGlobalConsts.windowHeight() * 0.15 : StyleGlobalConsts.windowHeight() * 0.075  //0.35
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.17
                titleText: LocalStrings.getLocalTextValue("auxilaryPin")
                currentIndex: auxObjTrigger - 9
                onCurrentIndexChanged: {
                    auxObjTrigger = servoAuxCombobox.currentIndex + 9;
                }
            }

            GenericRoundButton{
                id: updateButton
                anchors.bottom: parent.bottom
                anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.068
                anchors.right: parent.right
                anchors.rightMargin:StyleGlobalConsts.windowHeight() * 0.075
                isActive: true
                textBtn: LocalStrings.getLocalTextValue("update")
                onClicked: {
                    CameraGimbleController.saveAuxObjDropTrigger(auxObjTrigger)
                    generalSettingsMessage.show()
                }
            }
        }
    }
}
