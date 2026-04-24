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
import SelectPlanBackendLib 1.0
import LocalStringsLib 1.0
import FlightNotificationsLib 1.0
import StyleGlobalConstsLib 1.0
import SettingsHandlerLib 1.0
import VerticalPlanGenerationLib 1.0
import MainWindowGlobalContextLib 1.0
import UIUpdaterLib 1.0
import WeatherForcastLib 1.0
import WeatherDBLib 1.0
import MissionStatisticsLib 1.0
import HandleMavlinkResponseLib 1.0
import VehicleTypeManagerLib 1.0
import UserManagementHandlerLib 1.0
import GCSLogsLib 1.0
import FileEncryptorLib 1.0
import QtQuick.Particles 2.0

import "../GenericComp"
import "../"
import "../FlightLogs/Logs"
import "../ProjectModule/PlanModule"


Dialog{
    id: userListDia
    visible:false
    modal:  true
    closePolicy: Popup.NoAutoClose
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    objectName:LocalStrings.getLocalTextValue("userList")
    property int indexNew: 0
    property string pname: ""
    property int projectIndex : 0
    property string currentUser: ""
    property bool isAdmin: false
    property string t:LocalStrings.getLocalTextValue("userDeatils")
    property string a:LocalStrings.getLocalTextValue("newUserDetails")
    property int fc;
    background:Rectangle {
        color: StyleGlobalConsts.getTransparentColor()
    }

    UserLogin{
        id: userLogin
    }

    AddNewUser{
        id: addNewUser
    }

    function close(){
        userListDia.visible =false
    }
    function loadUsers(){
        userListDia.visible = true
        closeButtons.setActive(false)
        systemLogsButton.setActive(true)
        UserManagementHandler.getAllUsers()
        fc=UserManagementHandler.getUserListCount()
        loadAdmin()
    }

    function loadAdmin(){
        adminId.text =  UserManagementHandler.getAdmin()
        adminName.text = UserManagementHandler.getAdminFullName()
        isAdmin = false
    }

    Rectangle {
        id:mainWnd
        visible:true
        width: parent.width*0.87
        height:parent.height*0.90
        anchors.horizontalCenter:   parent.horizontalCenter
        anchors.bottom: parent.bottom
        radius: StyleGlobalConsts.getSwitchRadius() * 0.20
        color: StyleGlobalConsts.getBackgroundPrimaryColor()


        Rectangle{
            id: projectControlsRect
            height: StyleGlobalConsts.windowHeight() * 0.070
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.09 : StyleGlobalConsts.windowHeight() * 0.025
            anchors.rightMargin: mainWnd.width * 0.015
            color: StyleGlobalConsts.getTransparentColor()

            Label {
                id: userDetails
                text: LocalStrings.getLocalTextValue("userMang")
                height: contentHeight
                width: contentWidth
                anchors.left: projectControlsRect.left
                anchors.leftMargin: parent.width * 0.05
                anchors.verticalCenter: parent.verticalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
                font.weight: "Bold"
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            Image {
                id: addUserBtn
                height: parent.height * 0.40
                width:  parent.height * 0.40
                anchors.left: userDetails.right
                anchors.leftMargin: parent.width * 0.01
                anchors.verticalCenter: parent.verticalCenter
                fillMode: Image.PreserveAspectFit
                source: "qrc:/Assets/addIcon.png"
                antialiasing: true
                MouseArea {
                    id: addUserBtnMouseArea
                    anchors.fill:parent
                    onClicked: {
                        mainWindowWithStackView.isUserEdit = false
                        isAdmin = false
                        addNewUser.loadNewUser()
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clcAdNwUsr"))

                    }
                }
            }
            Rectangle{
                id: planSearchRect
                height: StyleGlobalConsts.windowHeight() * 0.04 * StyleGlobalConsts.getRatio()//Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.07 * StyleGlobalConsts.getRatio() : StyleGlobalConsts.windowHeight() * 0.04 * StyleGlobalConsts.getRatio()
                width: userListRect.width * 0.266
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: addUserBtn.right
                anchors.leftMargin: parent.width * 0.043
                color: StyleGlobalConsts.getGenericComponentColor()
                radius: 5
                Image {
                    id: searchIconImage
                    height: parent.height * 0.38
                    width:  parent.height * 0.36
                    anchors.right: parent.right
                    anchors.rightMargin: parent.width * 0.04
                    anchors.verticalCenter: parent.verticalCenter
                    mipmap: true
                    fillMode: Image.PreserveAspectFit
                    source: StyleGlobalConsts.getThemeAssetPath("asset") + "searchIcon.png"
                }
                TextInput {
                    id: userSearchText
                    height: parent.height
                    width: parent.width * 0.75
                    color: StyleGlobalConsts.getSystLogtxtInptColor()
                    anchors.verticalCenter: parent.verticalCenter
                    verticalAlignment: Text.AlignVCenter
                    anchors.left: parent.left
                    clip: true
                    focus: true
                    text : ""
                    anchors.leftMargin: parent.width * 0.03
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                    property string placeholderText: LocalStrings.getLocalLogsTextValue("srchUsr")
                    onCursorVisibleChanged: {
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("srchUsr"))
                    }

                    onCursorPositionChanged: {
                        UserManagementHandler.loadSearchedUser(userSearchText.text)
                        if(userSearchText.text.length === 0){
                            UserManagementHandler.getAllUsers();
                        }
                    }
                    Text {
                        text: userSearchText.placeholderText
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width*0.03
                        verticalAlignment: Text.AlignVCenter
                        anchors.verticalCenter: parent.verticalCenter
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        visible: !userSearchText.text && !userSearchText.activeFocus
                        anchors.top: userSearchText.top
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
                anchors.rightMargin: parent.width*0.03
                textBtn: LocalStrings.getLocalTextValue("close")
                onClicked: {
                    userListDia.close()
                }
            }

            GenericRoundButton{
                id: systemLogsButton
                isActive: true
                visible: true
                anchors.verticalCenter: parent.verticalCenter
                anchors.right :parent.right
                anchors.rightMargin: parent.width * 0.1
                textBtn: LocalStrings.getLocalTextValue("systemLogs")
                onClicked: {
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkSystBtn"))
                    systemLogs.show()
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("sysLgsLod"))
                    userListDia.close()
                }
            }
            GCSSeperator {
                id:headerSeparator
                width: mainWnd.width
                anchors.bottom: projectControlsRect.bottom
                anchors.topMargin: planSearchRect.height * 0.45
                color: StyleGlobalConsts.getThemeColor()
            }
            Rectangle{
                id: totalUserRect
                height: projectControlsRect.height * 0.97
                width:  projectControlsRect.width * 0.5
                anchors.top: headerSeparator.bottom
                border.color: StyleGlobalConsts.getTransparentColor()
                color: StyleGlobalConsts.getBackgroundPrimaryColor()
                Label{
                    id: totalUserLabelCount
                    anchors.left: parent.left
                    anchors.leftMargin: totalUserRect.width * 0.093
                    text: LocalStrings.getLocalTextValue("totalUsers")
                    verticalAlignment: Text.AlignVCenter
                    anchors.verticalCenter:  totalUserRect.verticalCenter
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    font.weight: "Bold"
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
                Text {
                    id:totalUserText
                    text:fc
                    anchors.left: totalUserLabelCount.right
                    anchors.leftMargin: parent.width*0.009
                    anchors.verticalCenter:  totalUserRect.verticalCenter
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                    clip: true
                }
            }


        }
        Rectangle{
            id: userListRect
            height: parent.height * 1.01
            width: parent.width
            anchors.top:projectControlsRect.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.07
            color: StyleGlobalConsts.getBackgroundPrimaryColor()

            Component{
                id: userDelegate
                Rectangle{
                    id: listViewRect
                    height: mainWnd.height*0.05
                    width: mainWnd.width
                    anchors.leftMargin: userListRect.width * 0.04
                    property int i: index
                    property bool current: ListView.isCurrentItem
                    property bool focused: ListView.view.activeFocus
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            userListview.currentIndex = i
                            userListview.focus = userListview.currentItem                        }
                    }


                    GCSSeperator {
                        id:listViewSeparator
                        width: listViewRect.width *100
                        anchors.bottom: userNameRect.bottom
                        anchors.topMargin: listViewRect.height * 0.07
                        opacity:0.05
                        color:StyleGlobalConsts.getTabbarSelectionColor()
                    }

                    Rectangle {
                        id: userNameRect
                        width: listViewRect.width * 0.3
                        height:mainWnd.height*0.05
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: listViewRect.left
                        color:StyleGlobalConsts.getTransparentColor()
                        MouseArea{
                            onClicked: {

                            }
                        }
                        Label{
                            id: userNameLabel
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width * 0.17
                            anchors.top: parent.top
                            anchors.topMargin: parent.height *0.023
                            text: model.modelData.fullname
                            anchors.verticalCenter: parent.verticalCenter
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()//getTextEditLabelPixelSize()*1.03
                            color: StyleGlobalConsts.getMsgBoxColor()
                        }
                    }

                    Label{
                        id: userIdlabel
                        width: listViewRect.width * 0.1
                        height: listViewRect.height * 0.6
                        anchors.top: parent.top
                        anchors.topMargin: parent.height *0.18
                        anchors.left: userNameRect.right
                        anchors.leftMargin: userIdlabel.width * 0.99
                        anchors.verticalCenter: parent.verticalCenter
                        verticalAlignment: Text.AlignVCenter
                        text:model.modelData.name
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }
                    Label{
                        id: userRole
                        width: listViewRect.width * 0.12
                        height: listViewRect.height * 0.6
                        anchors.top: parent.top
                        anchors.topMargin: parent.height *0.18
                        anchors.left: userIdlabel.right
                        anchors.leftMargin: userRole.width * 1.93
                        text: model.modelData.role
                        anchors.verticalCenter: parent.verticalCenter
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }
                    Rectangle{
                        id: projecDetailLabel
                        width: listViewRect.width * 0.105
                        height: listViewRect.height * 0.25
                        anchors.top: parent.top
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.topMargin: parent.height *0.15
                        anchors.right: parent.right
                        color: StyleGlobalConsts.getTransparentColor()
                        Image {
                            id: projectMenuIcon
                            source: StyleGlobalConsts.getThemeAssetPath("asset") + "more-vertical.png"
                            height: parent.height * 0.6
                            width: parent.width * 0.7
                            anchors.right: parent.right
                            anchors.rightMargin:  parent.width * 0.48
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.horizontalCenter: parent.horizontalCenter
                            smooth: true
                            fillMode: Image.PreserveAspectFit
                        }
                        MouseArea{
                            id: projectMenuMouseArea
                            height: projecDetailLabel.height
                            width: projecDetailLabel.width
                            onClicked: {
                                isAdmin = false
                                contextMenu.menuItems = [LocalStrings.getLocalTextValue("editUser"), LocalStrings.getLocalTextValue("deleteUser")]
                                contextMenu.contextMenuHeight = userListview.height*0.1
                                contextMenu.contextMenuItemHeight = contextMenu.contextMenuHeight *0.5
                                var pos = mapToItem(userListview, 0, height)
                                userListview.currentIndex = i
                                userListview.focus = userListview.currentItem
                                contextMenu.open(pos.x - projecDetailLabel.height * 1.8  , pos.y - contextMenu.height * 1.5)
                                currentUser =  UserManagementHandler.allUserList[userListview.currentIndex].name

                            }
                        }
                    }
                }
            }

            ListView{
                id: userListview
                anchors.top: adminRect.bottom
                width: userListRect.width
                anchors.bottom: parent.bottom
                model: UserManagementHandler.allUserList
                delegate: userDelegate
                clip: true

                Rectangle{
                    id:noprojectimagerec
                    visible: false
                    width:mainWnd.width*0.09
                    height:mainWnd.height*0.136
                    color:StyleGlobalConsts.getTransparentColor()
                    anchors.top: parent.top
                    anchors.topMargin: parent.height*0.3
                    anchors.horizontalCenter: parent.horizontalCenter
                    Image{
                        id:noprojectimage
                        width:mainWnd.width*0.09
                        height:mainWnd.height*0.136
                        source:StyleGlobalConsts.getThemeAssetPath("asset") + "noProject.png"
                    }
                    Label {
                        id: noprojtext
                        text: LocalStrings.getLocalTextValue("noUser")
                        anchors.top: parent.bottom
                        anchors.topMargin: parent.height*0.123
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()*1.7
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }

                ContextMenu {
                    id: contextMenu
                    visible: false
                    contextMenuWidth  : parent.width*0.105
                    contextMenuHeight : Qt.platform.os == "android" ?parent.height*0.28 : parent.height*0.1
                    contextMenuItemHeight : contextMenuHeight*0.5
                    contextMenuBorder: 0
                    contextMenuRadius : 0
                    leftMargin: parent.width*0.014
                    onItemOpened: {
                        if (menuItem === menuItems[0]) {
                            if(isAdmin === false){
                                UserManagementHandler.setCurrentUser(UserManagementHandler.allUserList[userListview.currentIndex].name)
                                UserManagementHandler.setCurrentRole(UserManagementHandler.allUserList[userListview.currentIndex].role)
                                UserManagementHandler.getUserByUserName(UserManagementHandler.allUserList[userListview.currentIndex].name)
                                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clsEdtAdmn"))
                            }
                            else{
                                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clsEdtUsr"))
                            }
                            mainWindowWithStackView.isUserEdit = true
                            addNewUser.loadNewUser()
                            contextMenu.close()
                        }
                        else if (menuItem === menuItems[1]) {
                            if(UserManagementHandler.getUserListCount() > 1){
                                aeroGCSProjectDeletMessage.messageDescription = LocalStrings.getLocalLogsTextValue("dltUsrMsg")
                                aeroGCSProjectDeletMessage.messageDetails = LocalStrings.getLocalTextValue("yes")
                                aeroGCSProjectDeletMessage.show()
                            }else{
                                aeroGCSProjectDeletMessage.messageDetails = LocalStrings.getLocalTextValue("no")
                                aeroGCSProjectDeletMessage.messageDescription = LocalStrings.getLocalTextValue("oneUsrMsg")
                                aeroGCSProjectDeletMessage.show()
                            }
                            contextMenu.close()
                            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clsDlttUsr"))
                        }
                    }
                }

                MessageBox{
                    id: aeroGCSProjectDeletMessage
                    messageDetails : LocalStrings.getLocalTextValue("yes")
                    messageDescription:  LocalStrings.getLocalLogsTextValue("dltUsrMsg")
                    onOkButtonClickSignal: {
                        if(aeroGCSProjectDeletMessage.messageDescription === LocalStrings.getLocalLogsTextValue("dltUsrMsg"))
                        {
                            FileEncryptor.deleteFile(UserManagementHandler.allUserList[userListview.currentIndex].name)
                            UserManagementHandler.deleteByUserName(UserManagementHandler.allUserList[userListview.currentIndex].name)
                            GCSLogs.i(a,LocalStrings.getLocalLogsTextValue("dltUsrMsg"))
                        }
                        aeroGCSProjectDeletMessage.hide()
                        contextMenu.close()
                    }

                    onCancelButtonClickSignal: {
                        contextMenu.close()
                        aeroGCSProjectDeletMessage.hide()
                    }
                }
            }
            Rectangle{
                id : listHeaderRect
                height: mainWnd.height*0.05
                width: mainWnd.width
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: userListRect.top
                anchors.leftMargin: parent.width * 0.04
                color:StyleGlobalConsts.getGenericComponentColor()
                GCSSeperator {
                    width: listHeaderRect.width
                    anchors.top: userNameLabelRect.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    opacity:0.05
                    color:StyleGlobalConsts.getTabbarSelectionColor()
                }

                Rectangle{
                    id : userNameLabelRect
                    width: listHeaderRect.width * 0.34
                    height: listHeaderRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: listHeaderRect.left
                    anchors.leftMargin: listHeaderRect.width * 0.03
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: userNameLabel
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.leftMargin: listHeaderRect.width * 0.020
                        text: LocalStrings.getLocalTextValue("userName")
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()//getSmallLabelPixelSize()
                        color:StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }

                Rectangle{
                    id :userIdlabelRect
                    width: listHeaderRect.width * 0.08
                    height: listHeaderRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: userNameLabelRect.right
                    anchors.leftMargin: userIdlabel.width * 0.38
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: userIdlabel
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.top: parent.top
                        text: LocalStrings.getLocalTextValue("userId")
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()//getSmallLabelPixelSize()
                        color:StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }

                Rectangle{
                    id : userRoleRect
                    width: listHeaderRect.width * 0.12
                    height: listHeaderRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: userIdlabelRect.right
                    anchors.leftMargin: userRole.width * 2.1
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: userRole
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.top: parent.top
                        text:LocalStrings.getLocalTextValue("role")
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()//getSmallLabelPixelSize()
                        color:StyleGlobalConsts.getTabbarSelectionColor()
                    }
                }
            }


            Rectangle{
                id : adminRect
                height: mainWnd.height*0.05
                width: mainWnd.width
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: listHeaderRect.bottom
                color:StyleGlobalConsts.getTransparentColor()
                GCSSeperator {
                    width: adminRect.width
                    anchors.top: adminNameRect.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    opacity:0.05
                    color:StyleGlobalConsts.getTabbarSelectionColor()
                }

                Rectangle{
                    id : adminNameRect
                    width: adminRect.width * 0.34
                    height: adminRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: adminRect.left
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: adminName
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width * 0.15
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize:StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }
                }

                Rectangle{
                    id :adminIdRect
                    width: adminRect.width * 0.18
                    height: adminRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: adminNameRect.right
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: adminId
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.leftMargin:parent.width * 0.33
                        anchors.top: parent.top
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }
                }

                Rectangle{
                    id : adminRoleRect
                    width: adminRect.width * 0.20
                    height: adminRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: adminIdRect.right
                    anchors.leftMargin: parent.width  * 0.1
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: adminRole
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        anchors.leftMargin:parent.width * 0.55
                        anchors.top: parent.top
                        text: LocalStrings.getLocalTextValue("admin")
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }
                }

                Rectangle{
                    id : editAdmin
                    width: adminRect.height * 0.90
                    height: adminRect.height * 0.54
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin:parent.width* 0.04
                    color:StyleGlobalConsts.getTransparentColor()
                    Image {
                        id: projectMenuIcon
                        source: StyleGlobalConsts.getThemeAssetPath("asset") + "more-vertical.png"
                        height: parent.height * 0.8
                        width: parent.width * 0.65
                        anchors.rightMargin:  parent.width * 0.04
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        smooth: true
                        fillMode: Image.PreserveAspectFit
                    }
                    MouseArea{
                        id: projectMenuMouseArea
                        height: editAdmin.height
                        width: editAdmin.width
                        anchors.centerIn: parent
                        onClicked: {
                            isAdmin = true
                            mainWindowWithStackView.isUserEdit = false
                            contextMenu.open(editAdmin.x * 0.94  , editAdmin.y-46)
                            contextMenu.menuItems =  [LocalStrings.getLocalTextValue("editAdmin")]
                            contextMenu.contextMenuHeight = userListview.height*0.05
                            contextMenu.contextMenuItemHeight = contextMenu.contextMenuHeight
                            UserManagementHandler.setCurrentUser(adminId.text)
                            UserManagementHandler.setCurrentRole(LocalStrings.getLocalTextValue("admin"))
                            UserManagementHandler.getUserByUserName(adminId.text)
                        }
                    }
                }
            }
        }
    }
}
