import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import MainWindowGlobalContextLib 1.0
import StyleGlobalConstsLib 1.0
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick.Dialogs 1.1
import SettingsHandlerLib 1.0
import VehicleTypeManagerLib 1.0
import UserManagementHandlerLib 1.0
import GCSLogsLib 1.0
import FileEncryptorLib 1.0
import MissionStatisticsLib 1.0
import NoflyZoneDatabaseLib 1.0
import "../GenericComp"
import "../"

Rectangle {
    id: loginComp
    objectName: LocalStrings.getLocalTextValue("userLogin")
    visible: false
    focus: true
    anchors.centerIn: ApplicationWindow.overlay
    width: StyleGlobalConsts.windowWidth()
    height: StyleGlobalConsts.windowHeight()
    property string t: objectName
    property string  altUnit: SettingsHandler.currentAltUnit

    MessageBox{
        id: incorrectCustomerLoginMessage
        messageDescription: LocalStrings.getLocalTextValue("incorrectLogin");
        onOkButtonClickSignal: {
            incorrectCustomerLoginMessage.hide()
        }
    }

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

    Gradient {
        id: loginRectGrad
        GradientStop { position: 0.0; color: StyleGlobalConsts.getBackgroundNavbarColor() }
        GradientStop { position: 1.0; color: "#161A16" }
    }

    Rectangle{
        id: loginDetailsRect
        width: Qt.platform.os == "android" ? (StyleGlobalConsts.windowWidth() * 0.425) : (StyleGlobalConsts.windowWidth() * 0.427)
        height: Qt.platform.os == "android" ? (StyleGlobalConsts.windowHeight() * 0.8)    : StyleGlobalConsts.windowHeight()
        anchors.left: parent.left
        gradient: loginRectGrad
        z:1

        Label{
            id: loginDetailsTitle
            width: contentWidth
            height: contentHeight
            anchors.horizontalCenter: loginDetailsRect.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: loginDetailsRect.height * 0.26
            text: LocalStrings.getLocalTextValue("gcsLogin")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getThemeColor()
            font.weight:  "Bold"
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 1.925
        }

        Label{
            id: loginLabel
            width: contentWidth
            height: contentHeight
            anchors.horizontalCenter: loginDetailsRect.horizontalCenter
            anchors.bottom: userIdRect.top
            anchors.bottomMargin: loginDetailsRect.height * 0.018
            text: LocalStrings.getLocalTextValue("login")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.whiteColor()
            font.weight:  "Bold"
            font.pixelSize: StyleGlobalConsts.getAboutTextPixelSize() * 1.1
        }

        Rectangle{
            id: userIdRect
            width: loginDetailsRect.width * 0.562
            height: loginDetailsRect.height * 0.0533
            anchors.horizontalCenter: loginDetailsRect.horizontalCenter
            anchors.top: loginDetailsTitle.bottom
            anchors.topMargin: loginDetailsRect.height * 0.11
            border.color: StyleGlobalConsts.getThemeColor()
            border.width: 1.5
            radius: StyleGlobalConsts.defaultButtonRadius() * 1.8
            color: StyleGlobalConsts.getTransparentColor()
            Image {
                id: emailImage
                height: parent.height * 0.5
                width:  parent.height * 0.5
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.04
                anchors.verticalCenter: parent.verticalCenter
                mipmap: true
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "userID.png"
            }
            TextInput{
                id: userIdTextEdit
                width: userIdRect.width
                height: userIdRect.height
                verticalAlignment: Text.AlignVCenter
                anchors.horizontalCenter: userIdRect.horizontalCenter
                anchors.verticalCenter: userIdRect.verticalCenter
                anchors.left: emailImage.right
                anchors.leftMargin: parent.width * 0.04
                maximumLength: 30
                clip: true
                focus: true
                color: StyleGlobalConsts.whiteColor()
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                validator: RegExpValidator { regExp: /[0-9A-Za-z_' ']+/ }
                onTextChanged:text = text.replace(/\s+/g,'')
                property string placeholderText: LocalStrings.getLocalTextValue("enterUserId")
                Text {
                    id : userName
                    width: userIdTextEdit.width
                    height: userIdTextEdit.height
                    text: userIdTextEdit.placeholderText
                    verticalAlignment: Text.AlignVCenter
                    color: StyleGlobalConsts.getLockedParamIDColor()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                    visible: !userIdTextEdit.text && !userIdTextEdit.activeFocus
                    anchors.left: userIdTextEdit.left
                    anchors.top: userIdTextEdit.top
                }
                Keys.onTabPressed: {
                    passwordTextEdit.forceActiveFocus()
                }
            }
        }

        Rectangle{
            id: passwordRect
            width: loginDetailsRect.width * 0.562
            height: loginDetailsRect.height * 0.0533
            anchors.horizontalCenter: loginDetailsRect.horizontalCenter
            anchors.top: userIdRect.bottom
            anchors.topMargin: loginDetailsRect.height * 0.065
            border.color: StyleGlobalConsts.getThemeColor()
            border.width: 1.5
            radius: StyleGlobalConsts.defaultButtonRadius() * 1.8
            color: StyleGlobalConsts.getTransparentColor()
            Image {
                id: passwordImage
                height: parent.height * 0.5
                width:  parent.height * 0.5
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.04
                anchors.verticalCenter: parent.verticalCenter
                mipmap: true
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "lock.png"
            }
            TextInput{
                id: passwordTextEdit
                width: passwordRect.width
                height: passwordRect.height
                verticalAlignment: Text.AlignVCenter
                anchors.horizontalCenter: passwordRect.horizontalCenter
                anchors.verticalCenter: passwordRect.verticalCenter
                anchors.left: passwordImage.right
                anchors.leftMargin: parent.width * 0.04
                maximumLength: 30
                clip: true
                echoMode: TextInput.Password
                color: StyleGlobalConsts.whiteColor()
                font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                validator: RegExpValidator { regExp: /[\x20-\x7E]+/ }
                onTextChanged:text = text.replace(/\s+/g,'')
                property string placeholderText: LocalStrings.getLocalTextValue("enterPass")
                Text {
                    id  : password
                    width: passwordTextEdit.width
                    height: passwordTextEdit.height
                    text: passwordTextEdit.placeholderText
                    verticalAlignment: Text.AlignVCenter
                    color: StyleGlobalConsts.getLockedParamIDColor()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getNavbarHeadingPixelSize()
                    visible: !passwordTextEdit.text && !passwordTextEdit.activeFocus
                    anchors.left: passwordTextEdit.left
                    anchors.top: passwordTextEdit.top
                }
                Shortcut {
                    sequence: StandardKey.Copy
                    onActivated: {
                        password.selectAll()
                        password.copy()
                    }
                }
                Keys.onTabPressed: {
                    userIdTextEdit.forceActiveFocus()
                }
            }
        }

        GenericRoundButton{
            id: saveButton
            width: passwordRect.width
            height: passwordRect.height * 0.9
            anchors.top: passwordRect.bottom
            anchors.right: passwordRect.right
            anchors.topMargin: passwordRect.width * 0.23
            btnFontWeight: "Bold"
            btnTextSize: StyleGlobalConsts.getNavbarHeadingPixelSize() * 1.1
            textBtn: LocalStrings.getLocalTextValue("login")

            onClicked: {
                SettingsHandler.setFlightSpeed(4)
                updateFlightAltitude()
                if(userIdTextEdit.text && passwordTextEdit.text){
                    var decryptedDbKey = FileEncryptor.decryptUserKey(userIdTextEdit.text,passwordTextEdit.text)
                    if (!decryptedDbKey || decryptedDbKey.length === 0) {
                        GCSLogs.e(t, LocalStrings.getLocalLogsTextValue("byrIncrctLgn"))
                        incorrectCustomerLoginMessage.messageDescription = LocalStrings.getLocalLogsTextValue("byrIncrctLgn")
                        incorrectCustomerLoginMessage.show()
                        return
                    }
                    UserManagementHandler.callDB()
                    UserManagementHandler.noFlyDB()
                    var valid = UserManagementHandler.validateUserPass(userIdTextEdit.text,
                                                                       passwordTextEdit.text)
                    console.log("valid............",valid)
                    if(valid === true){
                        loginUserId = userIdTextEdit.text
                        UserManagementHandler.setLoginUser(userIdTextEdit.text)
                        if(UserManagementHandler.isAdmin(userIdTextEdit.text)){
                            FileEncryptor.decryptEncryptedKey(userIdTextEdit.text,passwordTextEdit.text)
                            UserManagementHandler.setLoginUserRole(LocalStrings.getLocalTextValue("admin"))
                            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("admLgnMsg"))
                            if(UserManagementHandler.getUserListCount() === 0){
                                mainStackView.push(mainStackView.mainInitialView)
                                // addNewUser.loadNewUser()
                            }
                            loginComp.visible = false
                            if(UserManagementHandler.getUserListCount() > 0){
                                mainStackView.push(mainStackView.mainWaypointsStackView)

                            }
                            pathController.generateFenceForMission(1000)
                            mainStackView.mainWaypointsStackView.clearExistingMission()
                            mainStackView.mainWaypointsStackView.waypointFlyViewFocus()
                            mainStackView.mainWaypointsStackView.wpSwitchoff()
                            isPlanSaved = false
                            rallySwitchStatus = false
                            MissionStatistics.setEditPlanFlag(0)
                            setProjectFlag = true
                        }
                        else{
                            FileEncryptor.decryptEncryptedKey(userIdTextEdit.text,passwordTextEdit.text)
                            UserManagementHandler.setLoginUserRole(LocalStrings.getLocalTextValue("user"))
                            loginComp.visible = false
                            GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("usrLgnMsg"))

                            if(UserManagementHandler.getUserListCount() > 0){
                                mainStackView.push(mainStackView.mainWaypointsStackView)
                                pathController.generateFenceForMission(1000)
                                mainStackView.mainWaypointsStackView.clearExistingMission()
                                mainStackView.mainWaypointsStackView.waypointFlyViewFocus()
                                mainStackView.mainWaypointsStackView.wpSwitchoff()
                                isPlanSaved = false
                                rallySwitchStatus = false
                                MissionStatistics.setEditPlanFlag(0)
                                setProjectFlag = true
                            }
                        }
                    }
                    else{
                        GCSLogs.e(t,LocalStrings.getLocalLogsTextValue("byrIncrctLgn"))
                        incorrectCustomerLoginMessage.messageDescription =  LocalStrings.getLocalLogsTextValue("byrIncrctLgn")
                        incorrectCustomerLoginMessage.show()
                    }
                }
                else{
                    GCSLogs.w(t,LocalStrings.getLocalLogsTextValue("byrLgnCrdntal"))
                    incorrectCustomerLoginMessage.messageDescription = LocalStrings.getLocalLogsTextValue("byrLgnCrdntal")
                    incorrectCustomerLoginMessage.show()
                }
            }
        }
    }

    Rectangle {
        id: loginImgRec
        height: parent.height
        anchors.left: loginDetailsRect.right
        anchors.right: parent.right
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        Image {
            id: mapImage
            width: StyleGlobalConsts.windowWidth() * 0.95
            height: StyleGlobalConsts.windowHeight() * 0.91
            x: 0 // Ensure the initial position is set to 0
            scale: 1.0 // Initial scale
            source: StyleGlobalConsts.getThemeAssetPath("asset") + "mapImg.png"

            states: [
                State {
                    name: "mouseIn"
                    PropertyChanges { target: mapImage; x: -parent.width * 1.08 }
                    PropertyChanges { target: mapImage; scale: 1.9 }
                },
                State {
                    name: "mouseOut"
                    PropertyChanges { target: mapImage; x: 0 }
                    PropertyChanges { target: mapImage; scale: 1.0 }
                }
            ]

            transitions: [
                Transition {
                    from: "mouseOut"
                    to: "mouseIn"
                    ParallelAnimation {
                        NumberAnimation {
                            target: mapImage
                            properties: "x"
                            duration: 1100
                        }
                        NumberAnimation {
                            target: mapImage
                            properties: "scale"
                            duration: 1100
                        }
                    }
                },
                Transition {
                    from: "mouseIn"
                    to: "mouseOut"
                    ParallelAnimation {
                        NumberAnimation {
                            target: mapImage
                            properties: "x"
                            duration: 1200
                        }
                        NumberAnimation {
                            target: mapImage
                            properties: "scale"
                            duration: 1200
                        }
                    }
                }
            ]
        }

        MouseArea {
            id: im1MouseArea
            hoverEnabled: true
            anchors.fill: parent

            onContainsMouseChanged: {
                // Trigger the state change based on the mouse hover
                mapImage.state = containsMouse ? "mouseIn" : "mouseOut";
            }

            Component.onCompleted: {
                // Force the initial state to "mouseOut" to ensure it's set correctly
                mapImage.state = "mouseOut";
            }
        }
    }
    Image {
        id: droneImage
        width: parent.width * 0.62
        height: parent.height * 0.855
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        source: StyleGlobalConsts.getThemeAssetPath("asset") + "droneImg.png"
        z:1
    }
}
