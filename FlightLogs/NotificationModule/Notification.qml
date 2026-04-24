import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Dialogs 1.1
import QtQuick.Window 2.2
import QtGraphicalEffects 1.12

import FlightNotificationsLib 1.0
import FlightNotificationListLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import NotificationDownloadLib 1.0
import GCSLogsLib 1.0
import "../../GenericComp"
import "../../"

Dialog{
    id: notificDialog
    modal: true
    focus: true
    objectName: LocalStrings.getLocalTextValue("notification")
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    anchors.centerIn: ApplicationWindow.overlay
    property string t:LocalStrings.getLocalTextValue("notification")
    background: Rectangle{
        anchors.fill: parent
        color:StyleGlobalConsts.getTransparentColor()
    }
    signal okShowClickSignal()
    signal okHideClickSignal()

    function show()
    {
        notificDialog.visible = true
        if(NotificationDownload.getIsLogsPresent()){
            downloadButton.visible = true
        }
        else{
            downloadButton.visible = false
        }
        FlightNotifications.readFlightLogs()
        FlightNotifications.getLogsAsPerDroneName(droneIdCombobox.currentText)
        notificationListView.delegate = notificationDelegateRectangle
        allbackrect.color = StyleGlobalConsts.getThemeColor()
        allLogButtonText.color = StyleGlobalConsts.getButtonTextColor()
        flightbackrec.color = StyleGlobalConsts.getTransparentColor()
        warnsbackrec.color = StyleGlobalConsts.getTransparentColor()
        warnButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
        flightButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
    }

    function hide()
    {
        notificDialog.visible = false
    }

    Rectangle{
        id: notificationsWindow
        visible: true
        width: StyleGlobalConsts.windowWidth()*0.461
        height:StyleGlobalConsts.windowHeight()
        radius: StyleGlobalConsts.getSwitchRadius() * 0.27
        anchors.left: parent.left
        anchors.leftMargin:(parent.width)*0.467
        anchors.top: parent.top
        anchors.topMargin: parent.height*0.053
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        property int defCategory : 0
        property string sortLogs: LocalStrings.getLocalTextValue("all")
        property string date: ""
        property string time: ""

        GCSSeperator{
            id : newFlytTypSeprator
            visible: false
            width: parent.width
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.08
            color: StyleGlobalConsts.getThemeColor()
        }
        MessageBox{
            id: fileSavedMessage
            messageDetails:  LocalStrings.getLocalTextValue("no")
            onOkButtonClickSignal: {
                fileSavedMessage.hide()
            }
        }
        /*--------------------------- NavBar -----------------------------------*/

        Rectangle{
            id: navBar
            width: mainWindowWithStackView.navBar.width
            height: mainWindowWithStackView.navBar.height
        }

        /*------------------------------------- Notifications window -------------------------------------------*/
        Rectangle {
            id: notificationsRect
            width: notificationsWindow.width
            height: notificationsWindow.height * 0.87
            anchors.top: navBar.bottom
            anchors.topMargin: notificationsWindow.height * 0.2
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.left: parent.left
        }
        Image {
            id: polygonImage
            source: "qrc:/assets/HellaGCSTheme/Polygon.png"
            width:parent.width*0.0265
            height:parent.width*0.0265
            anchors.bottom: parent.top
            anchors.bottomMargin: -parent.width*0.003
            anchors.right: parent.right
            anchors.rightMargin: parent.width * 0.09
            smooth: true
            mipmap:  true
            fillMode: Image.PreserveAspectFit
        }
        Rectangle{
            id: closeImage
            width:parent.width*0.016
            height:parent.width*0.016
            anchors.top: parent.top
            anchors.topMargin: parent.width * 0.03
            anchors.right: parent.right
            anchors.rightMargin: parent.width * 0.03
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            Image {
                width:parent.width
                height: parent.height
                source: "qrc:/assets/HellaGCSTheme/close.png"
                smooth: true
                mipmap:  true
                fillMode: Image.PreserveAspectFit
            }
            MouseArea{
                anchors.fill:parent
                onClicked: {
                    hide()
                }
            }

        }


        Rectangle {
            id: buttonrectangle
            width: notificationsWindow.width*0.8
            height: notificationsWindow.height*0.053
            color: StyleGlobalConsts.getTransparentColor()
            anchors.top: notificationsWindow.top
            anchors.topMargin: notificationsWindow.height * 0.047
            anchors.left: notificationsWindow.left

            Button {
                id: flightlogsbutton
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.477
                width:paddings+flightButtonText.contentWidth+paddings
                anchors.top: buttonrectangle.top
                anchors.topMargin: buttonrectangle.height*0.2
                anchors.left:alllogsbutton.right
                anchors.leftMargin:alllogsbutton.width*0.2
                background: Rectangle{
                    id:flightbackrec
                    radius: StyleGlobalConsts.defaultButtonRadius()
                    color:StyleGlobalConsts.getTransparentColor()
                    border.color: StyleGlobalConsts.getThemeColor()
                    border.width: 1.2
                }
                property int paddings: flightlogsbutton.height *0.6

                Text{
                    id: flightButtonText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("flightLogs")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
                onClicked: {
                    GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("flgtLgBtnClk"))
                    flightbackrec.color=StyleGlobalConsts.getThemeColor()
                    allbackrect.color=StyleGlobalConsts.getTransparentColor()
                    warnsbackrec.color=StyleGlobalConsts.getTransparentColor()
                    allLogButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
                    warnButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
                    flightButtonText.color = StyleGlobalConsts.getButtonTextColor()
                    notificationsWindow.sortLogs = LocalStrings.getLocalTextValue("flight")
                    notificationListView.delegate = notificationDelegateLogsRect
                    FlightNotifications.getFlightTypeNotification(droneIdCombobox.currentText)
                }
            }
            Button {
                id: warnsbutton
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.477
                width:paddings+warnButtonText.contentWidth+paddings
                anchors.top: buttonrectangle.top
                anchors.topMargin: buttonrectangle.height*0.2
                anchors.left: flightlogsbutton.right
                anchors.leftMargin: alllogsbutton.width*0.2
                property int paddings: warnsbutton.height *0.6
                background: Rectangle{
                    id:warnsbackrec
                    radius: StyleGlobalConsts.defaultButtonRadius()
                    color:StyleGlobalConsts.getTransparentColor()
                    border.color: StyleGlobalConsts.getThemeColor()
                    border.width: 1.2
                }
                Text{
                    id: warnButtonText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("warn")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
                onClicked: {
                    GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("warnBtnClk"))
                    warnsbackrec.color=StyleGlobalConsts.getThemeColor()
                    allbackrect.color=StyleGlobalConsts.getTransparentColor()
                    flightbackrec.color=StyleGlobalConsts.getTransparentColor()
                    allLogButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
                    warnButtonText.color = StyleGlobalConsts.getButtonTextColor()
                    flightButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
                    notificationsWindow.sortLogs = LocalStrings.getLocalTextValue("warn")
                    notificationListView.delegate = notificationDelegateLogsRect
                    FlightNotifications.getFlightWarningsNotification(droneIdCombobox.currentText)
                }
            }
            Button {
                id: alllogsbutton
                anchors.left: buttonrectangle.left
                anchors.leftMargin: parent.width*0.085
                anchors.top: buttonrectangle.top
                anchors.topMargin: buttonrectangle.height*0.2
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.477
                width:paddings+allLogButtonText.contentWidth+paddings
                property int paddings: alllogsbutton.height *0.6
                background: Rectangle{
                    radius: StyleGlobalConsts.defaultButtonRadius()
                    color: StyleGlobalConsts.getThemeColor()
                    id:allbackrect
                    border.color: StyleGlobalConsts.getThemeColor()
                    border.width: 1.2
                }
                Text{
                    id: allLogButtonText
                    anchors.centerIn: parent
                    text:LocalStrings.getLocalTextValue("allogs")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
                onClicked: {
                    GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("alLgBtnClk"))
                    allbackrect.color=StyleGlobalConsts.getThemeColor()
                    flightbackrec.color=StyleGlobalConsts.getTransparentColor()
                    warnsbackrec.color=StyleGlobalConsts.getTransparentColor()
                    allLogButtonText.color = StyleGlobalConsts.getButtonTextColor()
                    warnButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
                    flightButtonText.color = StyleGlobalConsts.getSolidButtonTextColor()
                    notificationsWindow.sortLogs = LocalStrings.getLocalTextValue("all")
                    notificationListView.delegate = notificationDelegateRectangle
                    FlightNotifications.getLogsAsPerDroneName(droneIdCombobox.currentText)
                    notificationListView.delegate = notificationDelegateRectangle

                }
            }
        }
        Rectangle{
            id : listHeaderRect
            width: notificationsWindow.width*0.86
            height: notificationsWindow.height*0.038
            radius: StyleGlobalConsts.defaultButtonRadius()
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: buttonrectangle.bottom
            anchors.topMargin: buttonrectangle.height*0.3
            color: StyleGlobalConsts.getGenericComponentColor()

            Rectangle{
                id : statusLabelRect
                width: listHeaderRect.width * 0.54
                height: listHeaderRect.height * 0.7
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: listHeaderRect.left
                anchors.leftMargin: statusLabelRect.width * 0.08
                color: StyleGlobalConsts.getTransparentColor()
                Label{
                    id: statusLabel
                    height: parent.height
                    width: parent.width
                    anchors.left: parent.left
                    text:LocalStrings.getLocalTextValue("stat")
                    verticalAlignment: Text.AlignVCenter
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTabbarSelectionColor()
                }
            }

            Rectangle{
                id :dateLabelRect
                width: listHeaderRect.width * 0.25
                height: listHeaderRect.height * 0.6
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: statusLabelRect.right
                anchors.leftMargin:parent.width*0.09
                color: StyleGlobalConsts.getTransparentColor()
                Label{
                    id: dateLabel
                    height: parent.height
                    width: parent.width
                    anchors.right: parent.right
                    anchors.top: parent.top
                    text:LocalStrings.getLocalTextValue("date")
                    verticalAlignment: Text.AlignVCenter
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTabbarSelectionColor()
                }
            }

            Rectangle{
                id : timeLabelRect
                width: listHeaderRect.width * 0.10
                height: listHeaderRect.height * 0.6
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: parent.width *0.05
                color: StyleGlobalConsts.getTransparentColor()
                Label{
                    id: timeLabel
                    height: parent.height
                    width: parent.width
                    anchors.left: parent.left
                    anchors.top: parent.top
                    text: LocalStrings.getLocalTextValue("time")
                    verticalAlignment: Text.AlignVCenter
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTabbarSelectionColor()
                }
            }
        }

        GenericComboBox{
            id: droneIdCombobox
            visible: false
            width: StyleGlobalConsts.rpaSettingsTextEditWidth()
            height: StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.9
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
            anchors.top: notificationsWindow.top
            anchors.right: notificationsWindow.right
            anchors.rightMargin: notificationsWindow.width * 0.075
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            onCurrentTextChanged: {
                if(notificationsWindow.sortLogs === LocalStrings.getLocalTextValue("all")){
                    FlightNotifications.getLogsAsPerDroneName(droneIdCombobox.currentText)
                }
                else{
                    FlightNotifications.getLogsAsPerDroneNameAndType(droneIdCombobox.currentText, notificationsWindow.sortLogs)
                }
            }
        }

        Rectangle {
            id: listViewRect
            anchors.fill: parent
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: listHeaderRect.bottom
            anchors.topMargin: notificationsWindow.height * 0.18
            color: StyleGlobalConsts.getTransparentColor()

            Flickable {
                id: notificationFlick
                width: listViewRect.width
                height: listViewRect.height
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                maximumFlickVelocity  : 10

                ListView {
                    id: notificationListView
                    model: FlightNotificationList
                    delegate: notificationDelegateRectangle
                    width: listViewRect.width
                    height: listViewRect.height
                    anchors.top: parent.top
                    clip: true
                    ScrollView{
                        id: notificationScrollbar
                        clip: true
                        ScrollBar.vertical.policy: ScrollBar.AlwaysOn
                        anchors.right: parent.right
                    }
                }
            }

            /*------------------------------- Listview Delegate component-----------------------------------*/
            Component{
                id: notificationDelegateRectangle
                Rectangle{
                    id: notificationListRect
                    width: notificationsWindow.width*0.86
                    height:notificationListView.height * 0.07
                    anchors.horizontalCenter: parent.horizontalCenter
                    property bool current: ListView.isCurrentItem
                    property bool focused: ListView.view.activeFocus
                    color:StyleGlobalConsts.getGenericComponentColor()

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            notificationListView.currentIndex = i
                        }
                        property int i : index
                        Component.onCompleted: {
                        }
                    }

                    Rectangle {
                        id : notificationTextRect
                        width: notificationsWindow.width*0.86
                        height: notificationListView.height * 0.03
                        anchors.verticalCenter: notificationListRect.verticalCenter
                        anchors.left: notificationListRect.left
                        color: StyleGlobalConsts.getTransparentColor()
                        Rectangle{
                            id:notificTxtRec
                            width: listViewRect.width * 0.25
                            height: listViewRect.height * 0.043
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width * 0.05
                            anchors.top: parent.top
                            anchors.topMargin: parent.height* 0.01
                            color: StyleGlobalConsts.getTransparentColor()
                            Label {
                                id: notificationText
                                text: model.logText
                                color: StyleGlobalConsts.getTabbarSelectionColor()
                                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                                anchors.left: parent.left
                                anchors.top: parent.top
                            }

                            Label{
                                id: notificationFlightIdText
                                text: model.logFlightId
                                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                                color: StyleGlobalConsts.getThemeColor()
                                anchors.left: parent.left
                                anchors.bottom: parent.bottom
                            }
                        }
                        Label{
                            id: dateTimeText
                            text: model.flightDateTime.split(" ")[0]
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                            anchors.left:   notificationTextRect.left
                            anchors.leftMargin: notificationTextRect.width*0.675
                            anchors.top: notificationTextRect.top
                            anchors.topMargin:notificationTextRect.width * 0.0085
                        }
                        Label {
                            id: dateTimeText1
                            text: model.flightDateTime.split(" ")[1]
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                            anchors.left:   dateTimeText.left
                            anchors.leftMargin:notificationTextRect.width * 0.179
                            anchors.top: notificationTextRect.top
                            anchors.topMargin:notificationTextRect.width * 0.0085
                        }
                    }
                }
            }

            Component{
                id: notificationDelegateLogsRect
                Rectangle{
                    id: notificationListRect
                    width: notificationsWindow.width*0.86
                    anchors.horizontalCenter: parent.horizontalCenter
                    height:notificationListView.height * 0.08
                    property bool current: ListView.isCurrentItem
                    property bool focused: ListView.view.activeFocus
                    color: StyleGlobalConsts.getGenericComponentColor()
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            notificationListView.currentIndex = i
                        }
                        property int i : index
                        Component.onCompleted: {
                        }
                    }
                    Rectangle {
                        id : notificationTextRect
                        width: notificationsWindow.width*0.86
                        height: notificationListView.height * 0.03
                        anchors.verticalCenter: notificationListRect.verticalCenter
                        anchors.left: notificationListRect.left
                        color: StyleGlobalConsts.getTransparentColor()
                        Rectangle{
                            id:notificTxtRec
                            width: listViewRect.width * 0.25
                            height: listViewRect.height * 0.043
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width * 0.05
                            anchors.top: parent.top
                            anchors.topMargin: parent.height* 0.008
                            color: StyleGlobalConsts.getTransparentColor()
                            Label {
                                id: notificationText
                                text: model.logText
                                color: StyleGlobalConsts.getTabbarSelectionColor()
                                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                                anchors.left: parent.left
                                anchors.top: parent.top
                            }

                            Label{
                                id: flightIdText
                                text: model.logFlightId
                                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                                color: StyleGlobalConsts.getThemeColor()
                                anchors.left: parent.left
                                anchors.bottom: parent.bottom
                            }

                        }
                        Label {
                            id: dateTimeText
                            text: model.flightDateTime.split(" ")[0]
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                            anchors.left:   notificationTextRect.left
                            anchors.leftMargin: notificationTextRect.width*0.675
                            anchors.top: notificationTextRect.top
                            anchors.topMargin:notificationTextRect.width * 0.0085
                        }
                        Label {
                            id: dateTimeText1
                            text: model.flightDateTime.split(" ")[1]
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                            anchors.left: dateTimeText.left
                            anchors.leftMargin:notificationTextRect.width * 0.179
                            anchors.top: notificationTextRect.top
                            anchors.topMargin:notificationTextRect.width * 0.0085
                        }
                    }
                }
            }

        }

        GenericRoundButton{
            id: downloadButton
            visible: false
            anchors.right:notificationsWindow.right
            anchors.rightMargin:  parent.width*0.07
            anchors.top: buttonrectangle.top
            anchors.topMargin: buttonrectangle.height*0.22
            textBtn: LocalStrings.getLocalTextValue("download")
            onClicked: {
                GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("dwnldBtnClk"))
                if(MainWindowGlobalContext.getAndroidFlagStatus() === 1){
                    NotificationDownload.setFilePath("")
                    fileSavedMessage.messageDescription = LocalStrings.getLocalTextValue("fileSaveMsg")
                    fileSavedMessage.show()
                }
                else{
                    fileDialog.open()
                }
            }

            FileDialog{
                id: fileDialog
                selectFolder: true
                onAccepted: {
                    NotificationDownload.setFilePath(NotificationDownload.getJSONFile(fileDialog.folder))
                    fileSavedMessage.messageDescription = LocalStrings.getLocalTextValue("flightNotiFileDownld")
                    GCSLogs.i(t, LocalStrings.getLocalTextValue("fileDownld"))
                    fileSavedMessage.show()
                    fileDialog.close()
                }

            }
        }
    }
}
