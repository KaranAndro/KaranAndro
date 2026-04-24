import QtQuick.Particles 2.0
import QtQuick 2.12
import QtQuick.Window 2.12
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Dialogs 1.2
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick 2.9
import QtCharts 2.2

import SerialPortLib 1.0
import SettingsHandlerLib 1.0
import SelectPlanBackendLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MissionStatisticsLib 1.0
import VerticalPlanGenerationLib 1.0
import FileOpenWrapperLib 1.0
import FlightLogsLib 1.0
import GCSLogsLib 1.0
import MainWindowGlobalContextLib 1.0
import ProjectStructureLib 1.0

import "../../GenericComp"
import "../../"
import "../../UserManagmentModule"

Dialog{
    id: systemLog
    visible:false
    modal:  true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    parent: ApplicationWindow.overlay
    objectName:LocalStrings.getLocalTextValue("systemLogs")
    closePolicy: Popup.NoAutoClose
    property string t: LocalStrings.getLocalTextValue("SystemLogs")
    property var sessionID
    property string fc: ""
    background:Rectangle {
        color: StyleGlobalConsts.getTransparentColor()
    }

    onFocusChanged: {
        if(focus && getCurrentViewName() === objectName){
            logsListView.model = GCSLogs.getAllSessionIds()
            fc = GCSLogs.getSessionIDCount()

        }
    }
    function show(){

        systemLog.visible =true
        logsListView.model = GCSLogs.getAllSessionIds()
        fc = GCSLogs.getSessionIDCount()

    }
    function close(){
        systemLog.visible =false
    }
    Connections{
        target: GCSLogs
        onFileSysLogsSaved:{
            sysLogFileSavedMessage.messageDescription = LocalStrings.getLocalTextValue("sysLogsFileDownld")
            sysLogFileSavedMessage.show()
        }
    }

    MessageBox{
        id: sysLogFileSavedMessage
        onOkButtonClickSignal: {
            sysLogFileSavedMessage.hide()
        }
    }
    Rectangle{
        id: parentRect
        width: StyleGlobalConsts.windowWidth()*0.86
        height:StyleGlobalConsts.windowHeight()*0.88
        color:StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.horizontalCenter:   parent.horizontalCenter
        anchors.bottom:  parent.bottom
        radius: StyleGlobalConsts.getSwitchRadius() * 0.20

        Rectangle{
            id: headerRect
            width: parent.width * 0.9999
            height: parent.height * 0.07045
            color:StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.horizontalCenter:   parent.horizontalCenter
            radius: StyleGlobalConsts.getSwitchRadius() * 0.4
            Label{
                id: headerLabel
                width: parent.width
                height: parent.height
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.355
                anchors.left: arrowIcon.right
                anchors.leftMargin: arrowIcon.width *0.03
                anchors.horizontalCenter: parent.horizontalCenter
                text: fc
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            Rectangle{
                id : arrowIcon
                width: parent.width * 0.046
                height: parent.height * 0.40
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin:parent.width* 0.02
                color:StyleGlobalConsts.getTransparentColor()
                visible:true
                Image {
                    id: menuImage
                    height: parent.height * 0.55
                    width: parent.width * 0.5
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width * 0.0001
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.centerIn: parent.Center
                    source:"qrc:/assets/HellaGCSTheme/backArrow.png"
                    antialiasing: true
                    mipmap: true
                    fillMode: Image.PreserveAspectFit

                }
                MouseArea {
                    id: menuImageMouseArea
                    anchors.fill:parent
                    onClicked: {
                        systemLog.visible=false
                        userListDia.loadUsers()
                    }
                }
            }

            GCSSeperator {
                width: parent.width
                anchors.bottom: parent.bottom
                color: StyleGlobalConsts.getThemeColor()
                anchors.left: parent.left

            }

        }

        Rectangle{
            id: logsRect
            width: parent.width * 0.99999
            height: parent.height * 0.98
            color:StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.005
            anchors.horizontalCenter:   parent.horizontalCenter
            anchors.top:  headerRect.bottom

            Component{
                id: logsDelegate
                Rectangle{
                    id: viewListRect
                    width: logsRect.width
                    height: logsRect.height * 0.06
                    anchors.horizontalCenter: parent.horizontalCenter
                    color:StyleGlobalConsts.getBackgroundPrimaryColor()
                    property int ind: index
                    Rectangle{
                        id: sessionIDsRect
                        width: viewListRect.width * 0.3
                        height: viewListRect * height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: viewListRect.left
                        Label{
                            id: sessionIDValueLabel
                            width: parent.width
                            height: parent.height
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width*0.219
                            text:  model.modelData
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                            color: StyleGlobalConsts.getMsgBoxColor()
                        }
                    }

                    Rectangle{
                        id : downloadIcon
                        width: viewListRect.height * 0.90
                        height: viewListRect.height * 0.54
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin:parent.width* 0.04
                        color:StyleGlobalConsts.getTransparentColor()
                        Image {
                            id: sysLogsdownIcon
                            source: "qrc:/assets/HellaGCSTheme/Vector.png"
                            height: parent.height * 0.6
                            width: parent.width * 0.6
                            anchors.rightMargin:  parent.width * 0.04
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.horizontalCenter: parent.horizontalCenter
                            smooth: true
                            fillMode: Image.PreserveAspectFit
                        }
                        MouseArea{
                            id: sysLogsdownMouseArea
                            height: downloadIcon.height
                            width: downloadIcon.width
                            anchors.centerIn: parent
                            onClicked: {
                                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkdwnlBtn"))
                                warningMessageBox.open()
                            }
                        }
                    }
                    MessageBox {
                        id: warningMessageBox
                        messageTitle: "Warning"
                        messageDescription: LocalStrings.getLocalTextValue("sytmLogsWrnMsg")
                        onOkButtonClickSignal: {
                            sysLogFileDialog.open()
                            warningMessageBox.hide()
                        }
                    }
                    FileDialog {
                        id: sysLogFileDialog
                        selectFolder: true
                        onAccepted: {
                            sessionID = model.modelData;
                            GCSLogs.setSysLogsFilePath(Lists.getJSONFile(sysLogFileDialog.folder),sessionID)
                            sysLogFileDialog.close();
                        }
                        onRejected: {
                            sysLogFileDialog.close()
                        }
                    }
                    MouseArea{
                        id: logsMouseArea
                        height: viewListRect.height
                        width: viewListRect.width * 0.8
                        onClicked: {
                            logsListView.currentIndex = ind
                            sessionID =model.modelData
                            GCSLogs.setSessionId(sessionID)
                            systemLog.visible=false
                            systemLogView.show()

                        }
                    }
                    GCSSeperator {
                        width: parent.width
                        anchors.bottom: parent.bottom
                        opacity:0.08
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }
            }

            Rectangle{
                id : sysLogsHeaderRect
                height: parent.height * 0.055
                width: parent.width
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: logsRect.top
                anchors.topMargin: parent.height*0.03
                color:StyleGlobalConsts.getGenericComponentColor()

                Rectangle{
                    id : sessionIDLabelRect
                    width: sysLogsHeaderRect.width * 0.3
                    height: sysLogsHeaderRect.height
                    anchors.top: sysLogsHeaderRect.top
                    anchors.left: parent.left
                    color:StyleGlobalConsts.getGenericComponentColor()
                    Label{
                        id: timestampLabel
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width*0.219
                        text:LocalStrings.getLocalTextValue("sysLogsTimestamp")
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color:StyleGlobalConsts.getTabbarSelectionColor()
                    }

                }
                GCSSeperator{
                    width: parent.width
                    anchors.bottom: parent.bottom
                    opacity:0.08
                    color: StyleGlobalConsts.getTabbarSelectionColor()
                }
            }

            ListView{
                id: logsListView
                anchors.top: sysLogsHeaderRect.bottom
                anchors.left: parent.left
                height: parent.height * 0.9
                width: logsRect.width
                delegate: logsDelegate
                clip: true
            }
        }
    }
}
