import QtQuick.Particles 2.0
import QtQuick 2.12
import QtQuick.Window 2.12
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import ProjectStructureLib 1.0
import QtQuick.Dialogs 1.2
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import SerialPortLib 1.0
import SettingsHandlerLib 1.0
import SelectPlanBackendLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MissionStatisticsLib 1.0
import VerticalPlanGenerationLib 1.0
import FileOpenWrapperLib 1.0
import FlightLogsLib 1.0
import "../"
import "../../GenericComp"
import "../../"
import "../../ProjectModule/PlanModule"
import GCSLogsLib 1.0

Dialog{
    id: planDetailsComp
    visible:false
    modal:  true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    parent: ApplicationWindow.overlay
    objectName:LocalStrings.getLocalTextValue("planDetailsText")
    closePolicy: Popup.NoAutoClose
    property var myFirstProjectPlan : myFirstProjectWindow
    property string t: LocalStrings.getLocalTextValue("planDetailsText")
    property int fc;
    background:Rectangle {
        anchors.fill: parent
        color: StyleGlobalConsts.getTransparentColor()

    }


    MessageBox{
        id: planerrormessage
        onOkButtonClickSignal: {
            MissionStatistics.setEditPlanFlag(0)
            setProjectFlag = true
            planerrormessage.hide()
        }
    }

    function loadPlans(){
        planDetailsComp.visible = true
        closeButtons.setActive(false)
        contextMenu.close()
        VerticalPlanGeneration.setVerticalPlanFlag(0)
        SettingsHandler.readGeneralSettingsData();
        SettingsHandler.updateUnits();
        ProjectStructure.loadAllPlans()
        fc=SelectPlanBackend.getPlanListCount()
        condition()
    }

    function condition(){
        if(SelectPlanBackend.getPlanListCount()>0 || planSearchText.length>0){
            planSearchRect.visible = true
            projectListRect.visible = true
            noplanimagerec.visible = false
            planControlsRect.anchors.topMargin =StyleGlobalConsts.windowHeight() * 0.025
        }
        else{
            projectListRect.visible = true
            planSearchRect.visible = false
            noplanimagerec.visible = true
        }
    }

    Rectangle{
        id: myFirstProjectWindow
        visible:true  
        width:parent.width*0.87
        height:parent.height*0.89
        anchors.horizontalCenter:   parent.horizontalCenter
        anchors.bottom:  parent.bottom
        radius: StyleGlobalConsts.getSwitchRadius() * 0.35
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        MessageBox{
            id: serialPortNotConnectedMessage
            messageDetails: LocalStrings.getLocalTextValue("yes")
            messageDescription: LocalStrings.getLocalTextValue("serialPortNotConnected")
            onOkButtonClickSignal: {
                serialPortNotConnectedMessage.hide()
            }
            onCancelButtonClickSignal: {
                serialPortNotConnectedMessage.hide()
            }
        }

        MessageBox{
            id: subscriptionAlert
            width:  Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.4 : StyleGlobalConsts.windowWidth() * 0.3
            height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.35 : StyleGlobalConsts.windowHeight() * 0.25
            messageDetails :  LocalStrings.getLocalTextValue("ok")
            messageDescription: LocalStrings.getLocalTextValue("planSubscriptionAlert")
            onOkButtonClickSignal: {
                subscriptionAlert.close()
            }
        }

        MessageBox{
            id: kmlSaveMessage
            onOkButtonClickSignal: kmlSaveMessage.hide()
        }

        MessageBox{
            id: emptyPlanMessage
            messageDetails:  LocalStrings.getLocalTextValue("no")
            messageDescription :  LocalStrings.getLocalTextValue("planNotAvailable")
            onOkButtonClickSignal: {
                emptyPlanMessage.hide()
            }
        }

        MessageBox{
            id: deletePlanMessage
            messageDetails:  LocalStrings.getLocalTextValue("yes")
            messageDescription: LocalStrings.getLocalTextValue("deletePlan")
            onOkButtonClickSignal: {
                deletePlanMessage.hide()
                ProjectStructure.deletPlan(SelectPlanBackend.dataList[listView.currentIndex].filePath)
                FlightLogs.deleteFilesByPlanName(SelectPlanBackend.dataList[listView.currentIndex].name)
                ProjectStructure.loadAllPlans()
                condition()
            }
            onCancelButtonClickSignal: {
                deletePlanMessage.hide()
            }
        }

        Rectangle{
            id: planControlsRect
            height: StyleGlobalConsts.windowHeight() * 0.070
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.09 : StyleGlobalConsts.windowHeight() * 0.025
            anchors.rightMargin: parent.width * 0.015
            color:StyleGlobalConsts.getTransparentColor()
            radius: StyleGlobalConsts.getSwitchRadius() * 0.35

            Label {
                id: totalProjects
                text: LocalStrings.getLocalTextValue("plans")
                height: contentHeight
                width: contentWidth
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.045
                anchors.verticalCenter: parent.verticalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()

            }

            Image {
                id: newPlanBtn
                visible: true
                width:Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.15 : StyleGlobalConsts.windowWidth() * 0.015
                height:Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.15 : StyleGlobalConsts.windowWidth() * 0.015
                anchors.left: totalProjects.right
                anchors.leftMargin: parent.width * 0.01
                anchors.verticalCenter: parent.verticalCenter
                fillMode: Image.PreserveAspectFit
                source: "qrc:/Assets/addIcon.png"
                antialiasing: true
                mipmap: true
                MouseArea {
                    id: newPlanBtnMouseArea
                    anchors.fill:parent
                    onClicked : {
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkaddBtnPln"))
                        MissionStatistics.setEditPlanFlag(0)
                        setProjectFlag = true                     
                        SelectPlanBackend.setnewProjectFlag(1);
                        mainStackView.mainWaypointsStackView.clearExistingMission()
                        mainStackView.mainWaypointsStackView.waypointFlyViewFocus()
                        mainStackView.mainWaypointsStackView.wpSwitchoff()
                        planDetailsComp.close()
                    }
                }
            }

            Rectangle{
                id: planSearchRect
                height:StyleGlobalConsts.windowHeight() * 0.04 * StyleGlobalConsts.getRatio()
                width: projectListRect.width * 0.266
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: newPlanBtn.right
                anchors.leftMargin: parent.width * 0.043           
                color: StyleGlobalConsts.getGenericComponentColor()
                radius: 5
                Image {
                    id: searchIconImage
                    height: parent.height * 0.40
                    width:  parent.height * 0.32
                    anchors.right: parent.right
                    anchors.rightMargin:  parent.width * 0.04
                    anchors.verticalCenter: parent.verticalCenter
                    mipmap: true
                    fillMode: Image.PreserveAspectFit
                    source: StyleGlobalConsts.getThemeAssetPath("asset") + "searchIcon.png"
                }
                TextInput {
                    id: planSearchText
                    height: parent.height
                    width: parent.width * 0.75
                    color:StyleGlobalConsts.getSystLogtxtInptColor()
                    anchors.verticalCenter: parent.verticalCenter
                    verticalAlignment: Text.AlignVCenter
                    anchors.left: parent.left
                    clip: true
                    focus: true
                    text : ""
                    anchors.leftMargin: parent.width * 0.03
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                    property string placeholderText: LocalStrings.getLocalTextValue("searchPlans")
                    onCursorPositionChanged: {
                        ProjectStructure.loadSearchedPlans(planSearchText.text)
                        if(planSearchText.text.length === 0){
                            ProjectStructure.loadAllPlans();
                        }
                    }
                    Text {
                        text: LocalStrings.getLocalTextValue("searchPlans")
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width*0.03
                        verticalAlignment: Text.AlignVCenter
                        anchors.verticalCenter: parent.verticalCenter
                        color: StyleGlobalConsts.getMsgBoxColor()
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        visible: !planSearchText.text && !planSearchText.activeFocus
                        anchors.top: planSearchText.top
                        clip: true
                    }
                }
            }

            GenericRoundButton{
                id: closeButtons
                visible: true
                isActive: true
                anchors.verticalCenter: parent.verticalCenter
                anchors.right :parent.right
                anchors.rightMargin: parent.width*0.01
                textBtn: LocalStrings.getLocalTextValue("close")

                onClicked: {
                    planDetailsComp.close()
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkClsBtnPln"))
                }
            }
            GCSSeperator {
                id:gcsSeparator
                width: myFirstProjectWindow.width
                anchors.top: closeButtons.bottom
                anchors.topMargin: planSearchRect.height * 0.45
                color: StyleGlobalConsts.getThemeColor()
            }
            Rectangle{
                id: planTotalrect
                height: planControlsRect.height * 0.97
                width:  planControlsRect.width * 0.5
                anchors.top: gcsSeparator.bottom
                border.color: StyleGlobalConsts.getTransparentColor()
                color: StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: planTotalLabelCount
                    anchors.left: parent.left
                    anchors.leftMargin: planTotalrect.width * 0.09
                    text: LocalStrings.getLocalTextValue("totalPlans")
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter:  planTotalrect.verticalCenter
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }

                Text {
                    id:totalPlanText
                    text:fc
                    anchors.left: planTotalLabelCount.right
                    anchors.leftMargin: parent.width*0.009
                    anchors.verticalCenter:  planTotalrect.verticalCenter
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                    clip: true
                }
            }

        }

        Rectangle{
            id: projectListRect
            height: parent.height*1.04
            width: parent.width
            anchors.top: planControlsRect.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.07
            color:StyleGlobalConsts.getBackgroundPrimaryColor()
            Component{
                id: planDelegComp
                Rectangle{
                    id: listViewListRect
                    width: projectListRect.width*0.97
                    height: projectListRect.height*0.057
                    anchors.leftMargin: projectListRect.width * 0.04
                    property int i: index
                    property bool current: ListView.isCurrentItem
                    property bool focused: ListView.view.activeFocus
                    color:StyleGlobalConsts.getBackgroundPrimaryColor()
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            listView.currentIndex = i
                            listView.focus = listView.currentItem
                            setProjectFlag = false
                            pathController.clearCompletedPath()
                            ProjectStructure.setFlightId(ProjectStructure.getFlightIdForExistingPlan())
                            SelectPlanBackend.setPlanName(SelectPlanBackend.dataList[listView.currentIndex].filePath)
                            SelectPlanBackend.setPlan(SelectPlanBackend.dataList[listView.currentIndex].name)
                            MissionStatistics.getMissionType()
                            MissionStatistics.setEditPlanFlag(1)
                            SelectPlanBackend.setnewProjectFlag(1)

                            if(!MissionStatistics.readMissionStatistics(SelectPlanBackend.dataList[listView.currentIndex].filePath))
                            {
                                planerrormessage.messageDescription = LocalStrings.getLocalTextValue("planErrorMessage")
                                planerrormessage.show()
                                return;
                            }

                            if(!mainStackView.mainWaypointsStackView.openWaypointPlans())
                            {
                                planerrormessage.messageDescription = LocalStrings.getLocalTextValue("planErrorMessage")
                                planerrormessage.show()
                                return;
                            }

                           // mainStackView.mainWaypointsStackView.wpSwitchoff()
                            planDetailsComp.visible = false
                            GCSLogs.i(t,planNameLabel.text + LocalStrings.getLocalLogsTextValue("plnLoadSucc"))
                        }
                    }

                    GCSSeperator {
                        id:listViewSeparator
                        width: projectListRect.width* 10
                        anchors.top: planNameRect.bottom
                        anchors.topMargin: listViewListRect.height * 0.05
                        opacity:0.08
                        color: StyleGlobalConsts.getTabbarSelectionColor()

                    }
                    Rectangle {
                        id: planNameRect
                        height: listViewListRect.height * 0.72
                        width: listViewListRect.width * 0.18
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: listViewListRect.left
                        anchors.leftMargin: parent.width * 0.006
                        color:StyleGlobalConsts.getTransparentColor()
                        Label{
                            id: planNameLabel
                            width: planNameRect.width * 0.09
                            height: planNameRect.height * 0.30
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width * 0.22
                            text:model.modelData.name
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                            color: StyleGlobalConsts.getMsgBoxColor()
                        }
                    }

                    Label{
                        id: planTypeLabel
                        width: listViewListRect.width * 0.185
                        height: listViewListRect.height * 0.6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: planNameRect.right
                        anchors.leftMargin: noOfPlanCountLabel.width * 0.29
                        text: model.modelData.planType
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }

                    Label{
                        id: totalDistanceLabel
                        width: listViewListRect.width * 0.184
                        height: listViewListRect.height * 0.6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: planTypeLabel.right
                        anchors.leftMargin: totalDistanceNameLabel.width * 0.001
                        text: model.modelData.vehicleType
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color:StyleGlobalConsts.getMsgBoxColor()
                    }

                    Label{
                        id: flightTimeLabel
                        width: listViewListRect.width * 0.187
                        height: listViewListRect.height * 0.6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: totalDistanceLabel.right
                        anchors.leftMargin:flightTimeNameLabel.width*0.023
                        text: model.modelData.duration
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }

                    Label{
                        id: flightTimeUpdationLabel
                        width: listViewListRect.width * 0.187
                        height: listViewListRect.height * 0.6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left:  flightTimeLabel.right
                        anchors.leftMargin:dateCreatedNameLabel.width*0.00098
                        text: model.modelData.updateTime
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }
                    Label{
                        id: remarkStatusLabel
                        visible : false
                        width: listViewListRect.width * 0.18
                        height: listViewListRect.height * 0.6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left:  flightTimeUpdationLabel.right
                        anchors.leftMargin: noOfPlanCountLabel.width * 0.3
                        text: model.modelData.remarkStatus
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }
                    Rectangle{
                        id: projecDetailLabel
                        width: listViewListRect.width * 0.06
                        height: listViewListRect.height * 0.4
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        color:StyleGlobalConsts.getTransparentColor()
                        Image {
                            id: projectMenuIcon
                            source: StyleGlobalConsts.getThemeAssetPath("asset") + "more-vertical.png"
                            height: parent.height * 0.78
                            width: parent.width * 0.7
                            anchors.right: parent.right
                            anchors.rightMargin:  parent.width * 0.11
                            anchors.horizontalCenter: parent.horizontalCenter
                            smooth: true
                            fillMode: Image.PreserveAspectFit
                        }

                        MouseArea{
                            id: projectMenuMouseArea
                            height: projecDetailLabel.height
                            width: projecDetailLabel.width
                            onClicked: {
                                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkOnBtn") +" "+ planNameLabel.text + LocalStrings.getLocalLogsTextValue("pln") + LocalStrings.getLocalLogsTextValue("moreInfoBtn"))
                                listView.currentIndex = i
                                listView.focus = listView.currentItem
                                var pos
                                pos = mapToItem(listView, 0, height)
                                if(SelectPlanBackend.dataList[listView.currentIndex].name === LocalStrings.getLocalTextValue("manualPlan"))
                                {
                                    contextMenu.contextMenuHeight = listView.height * 0.089
                                    contextMenu.contextMenuItemHeight = contextMenu.contextMenuHeight / 1
                                    contextMenu.menuItems = [LocalStrings.getLocalTextValue("viewLogs")]
                                }
                                else{
                                    contextMenu.contextMenuHeight = listView.height * 0.089
                                    contextMenu.contextMenuItemHeight = contextMenu.contextMenuHeight / 3
                                    contextMenu.menuItems = [LocalStrings.getLocalTextValue("delPlan"), LocalStrings.getLocalTextValue("exportkml"), LocalStrings.getLocalTextValue("viewLogs")]
                                }
                                if(listView.currentIndex === listView.count-1 && listView.currentIndex !== 0){
                                    contextMenu.open( pos.x - projectListRect.width*-0.08, pos.y - contextMenu.height*0.75)
                                }
                                else{
                                    contextMenu.open( pos.x - projectListRect.width*-0.08, pos.y - contextMenu.height*1)
                                }

                            }
                        }
                    }
                }
         }
                ListView{
                    id: listView
                    width: projectListRect.width
                    anchors.top: listHeaderRect.bottom
                    anchors.bottom: parent.bottom
                    model: SelectPlanBackend.dataList
                    delegate: planDelegComp
                    clip: true
                    Rectangle{
                        id:noplanimagerec
                        visible: true
                        width:myFirstProjectWindow.width*0.09
                        height:myFirstProjectWindow.height*0.136
                        color: StyleGlobalConsts.getTransparentColor()
                        anchors.top: parent.top
                        anchors.topMargin: parent.height*0.3
                        anchors.horizontalCenter: parent.horizontalCenter
                        Image{
                            id:noplanimage
                            width:myFirstProjectWindow.width*0.09
                            height:myFirstProjectWindow.height*0.136
                            source:StyleGlobalConsts.getThemeAssetPath("asset") + "noProject.png"
                        }
                        Label {
                            id: noplantext
                            text: LocalStrings.getLocalTextValue("noPlans")
                            anchors.top: parent.bottom
                            anchors.topMargin: parent.height*0.123
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()*1.7
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                    }
                    ContextMenu{
                        id : contextMenu
                        visible: false
                        contextMenuWidth: parent.width*0.08
                        contextMenuHeight: parent.height * 0.15
                        contextMenuItemHeight :contextMenuHeight / 3
                        menuItems: [LocalStrings.getLocalTextValue("delPlan"), LocalStrings.getLocalTextValue("exportkml"),LocalStrings.getLocalTextValue("viewLogs")]
                        contextMenuBorder: 0
                        contextMenuRadius : 0
                        leftMargin: parent.width*0.02
                        onItemOpened: {
                            condition()
                            if(menuItem===menuItems[0]){
                                contextMenu.close()
                                condition()
                                if(SelectPlanBackend.dataList[listView.currentIndex].name === LocalStrings.getLocalTextValue("manualPlan"))
                                {
                                    ProjectStructure.setFlightId(ProjectStructure.getFlightIdForExistingPlan())
                                    SelectPlanBackend.setPlanName(SelectPlanBackend.dataList[listView.currentIndex].filePath)
                                    SelectPlanBackend.setPlan(SelectPlanBackend.dataList[listView.currentIndex].name)
                                    contextMenu.close()
                                    planDetailsComp.close()
                                    mainStackView.push(mainStackView.flightLogs)
                                    mainWindowWithStackView.navBar.onUpdateNavBar(LocalStrings.getLocalTextValue("flightLogs"), LocalStrings.getLocalTextValue("flightLogs"))
                                }
                                else{
                                    if(listView.currentIndex >= 0){
                                        SelectPlanBackend.setPlanName(SelectPlanBackend.dataList[listView.currentIndex].filePath)
                                        SelectPlanBackend.setPlan(SelectPlanBackend.dataList[listView.currentIndex].name)
                                        GCSLogs.i(t,planNameLabel.text + LocalStrings.getLocalLogsTextValue("clkdlteBtn"))
                                        deletePlanMessage.messageDetails =  LocalStrings.getLocalTextValue("yes")
                                        deletePlanMessage.messageDescription =  LocalStrings.getLocalTextValue("deletePlan")
                                        deletePlanMessage.show()
                                    }
                                    else{
                                        emptyPlanMessage.show()
                                    }
                                }
                            }
                            else if (menuItem === menuItems[1]) {
                                GCSLogs.i(t,planNameLabel.text + LocalStrings.getLocalLogsTextValue("clkKMLBtn"))
                                contextMenu.close();
                                if (listView.currentIndex >= 0) {
                                    fileDialog.open();
                                } else {
                                    emptyPlanMessage.show();
                                }
                            }

                            else if(menuItem===menuItems[2]){
                                FlightLogs.setFlightLogsByPlanName(true);
                                ProjectStructure.setFlightId(ProjectStructure.getFlightIdForExistingPlan())
                                SelectPlanBackend.setPlanName(SelectPlanBackend.dataList[listView.currentIndex].filePath)
                                SelectPlanBackend.setPlan(SelectPlanBackend.dataList[listView.currentIndex].name)
                                contextMenu.close()
                                planDetailsComp.close()
                                GCSLogs.i(t,planNameLabel.text + LocalStrings.getLocalLogsTextValue("clkViewLogBtn"))
                                mainStackView.push(mainStackView.flightLogs)
                                mainWindowWithStackView.navBar.onUpdateNavBar(LocalStrings.getLocalTextValue("flightLogs"), LocalStrings.getLocalTextValue("flightLogs"))
                            }
                        }
                    }

                    FileDialog {
                        id: fileDialog
                        title: LocalStrings.getLocalTextValue("selectExportLocation")
                        selectFolder: true
                        onAccepted: {
                            SelectPlanBackend.setPlanName(SelectPlanBackend.dataList[listView.currentIndex].filePath);
                            SelectPlanBackend.setPlan(SelectPlanBackend.dataList[listView.currentIndex].name);
                            ProjectStructure.saveKMLFileIntoProject(SelectPlanBackend.dataList[listView.currentIndex].name , Lists.getJSONFile(fileDialog.folder))
                            kmlSaveMessage.messageDescription = LocalStrings.getLocalTextValue("kmlFiSaLoc") + ProjectStructure.getKMLFilePath();
                            kmlSaveMessage.show();
                        }
                    }
                }

                Rectangle{
                    id : listHeaderRect
                    visible: true
                    height:myFirstProjectWindow.height*0.05
                    width: myFirstProjectWindow.width
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: projectListRect.top
                    anchors.leftMargin: parent.width * 0.04
                    color:StyleGlobalConsts.getGenericComponentColor()
                    GCSSeperator {
                        id:listHeaderSepartor
                        width: parent.width
                        anchors.top: planNameLabelRect.bottom
                        opacity:0.05
                       color:StyleGlobalConsts.getTabbarSelectionColor()
                    }

                    Rectangle{
                        id : planNameLabelRect
                        width: listHeaderRect.width * 0.2
                        height: listHeaderRect.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: listHeaderRect.left
                        anchors.leftMargin: listHeaderRect.width * 0.03
                        color:StyleGlobalConsts.getTransparentColor()
                        Label{
                            id: planNameLabel
                            height: parent.height
                            width: parent.width
                            anchors.left: parent.left
                            anchors.leftMargin: parent.height * 0.4
                            text:LocalStrings.getLocalTextValue("names")
                            verticalAlignment: Text.AlignVCenter
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                            color:StyleGlobalConsts.getTabbarSelectionColor()
                        }
                    }

                    Rectangle{
                        id :planTypeLabelRect
                        width: listHeaderRect.width * 0.18
                        height: listHeaderRect.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: planNameLabelRect.right
                        color: StyleGlobalConsts.getTransparentColor()
                        Label{
                            id: noOfPlanCountLabel
                            height: parent.height
                            width: parent.width
                            anchors.left: parent.left
                            anchors.top: parent.top
                            text: LocalStrings.getLocalTextValue("missionType")
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                        }
                    }

                    Rectangle{
                        id : totalDistanceLabelRect
                        width: listHeaderRect.width * 0.185
                        height: listHeaderRect.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: planTypeLabelRect.right
                        color: StyleGlobalConsts.getTransparentColor()
                        Label{
                            id: totalDistanceNameLabel
                            height: parent.height
                            width: parent.width
                            anchors.left: parent.left
                            anchors.top: parent.top
                            text: LocalStrings.getLocalTextValue("vehicleType")
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                        }
                    }
                    Rectangle{
                        id : flightTimeLabelRect
                        width: listHeaderRect.width * 0.18
                        height: listHeaderRect.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: totalDistanceLabelRect.right
                        color: StyleGlobalConsts.getTransparentColor()
                        Label{
                            id: flightTimeNameLabel
                            height: parent.height
                            width: parent.width
                            anchors.left: parent.left
                            anchors.top: parent.top
                            text:LocalStrings.getLocalTextValue("flighttm")
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                        }
                    }
                    Rectangle{
                        id : dateCreatedLabelRect
                        width: listHeaderRect.width * 0.18
                        height: listHeaderRect.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: flightTimeLabelRect.right
                        color: StyleGlobalConsts.getTransparentColor()
                        Label{
                            id: dateCreatedNameLabel
                            height: parent.height
                            width: parent.width
                            anchors.left: parent.left
                            anchors.top: parent.top
                            text:LocalStrings.getLocalTextValue("createdt")
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                        }
                    }

                    Rectangle{
                        id : remarkStatusLabelRect
                        width: listHeaderRect.width * 0.15
                        height: listHeaderRect.height
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: dateCreatedLabelRect.right
                        color: StyleGlobalConsts.getTransparentColor()
                        visible:  false
                        Label{
                            id: remarkStatusNameLabel
                            height: parent.height
                            width: parent.width
                            anchors.left: parent.left
                            anchors.top: parent.top
                            text:LocalStrings.getLocalTextValue("resumark")
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                            color: StyleGlobalConsts.getThemeColor()
                        }
                    }
                }
            }
        }
    }
