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

import GCSLogsLib 1.0
import SelectPlanBackendLib 1.0
import ProjectStructureLib 1.0
import SerialPortLib 1.0
import SettingsHandlerLib 1.0
import MissionStatisticsLib 1.0
import VerticalPlanGenerationLib 1.0
import FileOpenWrapperLib 1.0
import FlightLogsLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import "../../GenericComp"
import "../../"
import "../../FlightLogs/Logs"

Dialog{
    id: systemLogView
    visible:false
    modal:  true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    parent: ApplicationWindow.overlay
    objectName:LocalStrings.getLocalTextValue("SystemLogsView")
    closePolicy: Popup.NoAutoClose
    property string t: LocalStrings.getLocalTextValue("SystemLogsView")
    property var sessionID:GCSLogs.getSessionId()
    property string fc: ""
    background:Rectangle {
        color: StyleGlobalConsts.getTransparentColor()
    }

    function show(){
        systemLogView.visible =true
        systemEntryLogs()
    }

    function close(){
        systemLogView.visible =false
    }

    function systemEntryLogs() {
        var sessionID =  GCSLogs.getSessionId()
        var logDataStringList = GCSLogs.getLogsAsStringForSession(sessionID);
        var logModel = logDataStringList;
        listView.model = logModel;

    }

    Rectangle {
        id: systemLogsRect
        width: StyleGlobalConsts.windowWidth()*0.86
        height:StyleGlobalConsts.windowHeight()*0.88
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.horizontalCenter:   parent.horizontalCenter
        anchors.bottom:  parent.bottom
        radius: StyleGlobalConsts.getSwitchRadius() * 0.20

        Rectangle{
            id: systemHederLogsRect
            width: parent.width * 0.9999
            height: parent.height * 0.1045
            anchors.top: parent.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.01
            anchors.horizontalCenter:   parent.horizontalCenter
            color: StyleGlobalConsts.getTransparentColor()
            Rectangle{
                id : arrowIcon
                width: parent.width * 0.025
                height: parent.height * 0.40
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin:parent.width* 0.02
                color: StyleGlobalConsts.getTransparentColor()
                visible:true
                Image {
                    id: menuImage
                    height: parent.height * 0.55
                    width: parent.width * 0.6
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width * 0.0001
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.centerIn: parent.Center
                    fillMode: Image.PreserveAspectFit
                    source:"qrc:/assets/HellaGCSTheme/backArrow.png"
                    antialiasing: true
                    mipmap: true
                }
                MouseArea {
                    id: menuImageMouseArea
                    anchors.fill:parent
                    onClicked: {
                        systemLogs.show()
                        systemLogView.close()
                    }
                }
            }

            Rectangle{
                id: systemLogsSearchRect
                height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.07 * StyleGlobalConsts.getRatio() : StyleGlobalConsts.windowHeight() * 0.045 * StyleGlobalConsts.getRatio()
                width: systemLogListRect.width * 0.32
                anchors.verticalCenter: parent.verticalCenter
                anchors.right :parent.right
                anchors.rightMargin: parent.width * 0.038
                anchors.top:parent.top
                anchors.topMargin: parent.height*0.30
                color: StyleGlobalConsts.getGenericComponentColor()
                radius: 10
                Image {
                    id: searchIconImage
                    height: parent.height * 0.38
                    width:  parent.height * 0.36
                    anchors.right: parent.right
                    anchors.rightMargin: parent.width * 0.02
                    anchors.verticalCenter: parent.verticalCenter
                    mipmap: true
                    fillMode: Image.PreserveAspectFit
                    source: StyleGlobalConsts.getThemeAssetPath("asset") + "searchIcon.png"
                }
                TextInput {
                    id: logSearchText
                    height: parent.height
                    width: parent.width * 0.75
                    color:StyleGlobalConsts.getSystLogtxtInptColor()
                    verticalAlignment: Text.AlignVCenter
                    anchors.left: parent.left
                    clip: true
                    focus: true
                    text : ""
                    anchors.leftMargin: parent.width * 0.03
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                    property string placeholderText: LocalStrings.getLocalTextValue("searchLog")
                    onCursorPositionChanged: {
                        var sessionID1 =  GCSLogs.getSessionId()
                        var sytm = GCSLogs.getSearchAsStringForSession(logSearchText.text)
                        listView.model = sytm
                        if(logSearchText.text.length === 0){
                            systemEntryLogs()
                        }
                    }
                    Text {
                        width: logSearchText.width
                        height: logSearchText.height
                        text: LocalStrings.getLocalTextValue("searchLog")
                        opacity: 0.6
                        anchors.left: parent.left
                        verticalAlignment: Text.AlignVCenter
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        visible: !logSearchText.text && !logSearchText.activeFocus
                        anchors.top: logSearchText.top
                        clip: true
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
            id: systemLogListRect
            height: parent.height * 0.90
            width: parent.width
            anchors.top: systemHederLogsRect.bottom
            anchors.horizontalCenter:   parent.horizontalCenter
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            Component{
                id: systemLogsDelegComp
                Rectangle{
                    id: listViewListRect
                    width: systemLogListRect.width
                    height: systemLogListRect.height * 0.065
                    property int i: index
                    anchors.horizontalCenter: parent.horizontalCenter
                    property bool current: ListView.isCurrentItem
                    property bool focused: ListView.view.activeFocus
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()

                    GCSSeperator {
                        width: parent.width
                        anchors.bottom: parent.bottom
                        opacity:0.08
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }

                    Label{
                        id: logNameRect
                        width: listViewListRect.width * 0.16
                        height: listViewListRect.height * 0.6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: listViewListRect.left
                        anchors.leftMargin: parent.width * 0.064
                        text:  model.modelData.split(',')[0]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }
                    Label{
                        id: tagLabel
                        width: listViewListRect.width * 0.1
                        height: listViewListRect.height * 0.6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: logNameRect.right
                        anchors.leftMargin: logSysLabel.width * 0.066
                        text:  model.modelData.split(',')[1]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }

                    Label{
                        id: userNameLabel
                        width: listViewListRect.width * 0.12
                        height: listViewListRect.height * 0.6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: tagLabel.right
                        text:  model.modelData.split(',')[2]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }

                    Label{
                        id: categoryLabel
                        width: listViewListRect.width * 0.158
                        height: listViewListRect.height * 0.6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: userNameLabel.right
                        text:  model.modelData.split(',')[3]
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }

                    Label{
                        id: logsLabel
                        width: listViewListRect.width
                        height: listViewListRect.height * 0.6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left:  categoryLabel.right
                        text:  model.modelData.split(',')[4]
                        verticalAlignment: Text.AlignVCenter
                        wrapMode: Label.WordWrap
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }
                }
            }
            ListView{
                id: listView
                width: systemLogListRect.width
                height: systemLogListRect.height * 0.9
                anchors.top: listHeaderRect.bottom
                anchors.bottom: parent.bottom
                delegate: systemLogsDelegComp
                clip: true
            }

            Rectangle{
                id : listHeaderRect
                visible: true
                height: parent.height * 0.060
                width: systemLogListRect.width
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: systemLogListRect.top
                anchors.topMargin: parent.height*0.05
                color: StyleGlobalConsts.getBackgroundSecondaryColor()
                GCSSeperator {
                    width: listHeaderRect.width
                    anchors.top: sysLogsNameLabelRect.bottom

                }

                Rectangle{
                    id : sysLogsNameLabelRect
                    width: listHeaderRect.width * 0.16
                    height: listHeaderRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: listHeaderRect.left
                    anchors.leftMargin: sysLogsNameLabelRect.width * 0.4
                    color: StyleGlobalConsts.getTransparentColor()

                    Label{
                        id: logTimeLabel
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        text: LocalStrings.getLocalTextValue("time")
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }

                Rectangle{
                    id :sysLogsTypeLabelRect
                    width: listHeaderRect.width * 0.1
                    height: listHeaderRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: sysLogsNameLabelRect.right
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: logSysLabel
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.top: parent.top
                        text: LocalStrings.getLocalTextValue("tag")
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }

                Rectangle{
                    id : userLabelRect
                    width: listHeaderRect.width * 0.125
                    height: listHeaderRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: sysLogsTypeLabelRect.right
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: userNameLabel
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.top: parent.top
                        text: LocalStrings.getLocalTextValue("placeHolderUserName")
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }
                Rectangle{
                    id : categoryLabelRect
                    width: listHeaderRect.width * 0.16
                    height: listHeaderRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: userLabelRect.right
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: categoryLabel
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.top: parent.top
                        text:LocalStrings.getLocalTextValue("categry")
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }
                Rectangle{
                    id : logsLabelRect
                    width: listHeaderRect.width * 0.18
                    height: listHeaderRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: categoryLabelRect.right
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: logsCreatedLabel
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.top: parent.top
                        text:LocalStrings.getLocalTextValue("log")
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }
            }
        }
    }
}
