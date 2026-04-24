import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick.Dialogs 1.1
import SettingsHandlerLib 1.0
import UserManagementHandlerLib 1.0
import GCSLogsLib 1.0
import MissionStatisticsLib 1.0
import FileEncryptorLib 1.0
import "../GenericComp"
import "../"

Dialog{
    id: addNewUserComp
    objectName: LocalStrings.getLocalTextValue("addNewUser")
    visible: false
    modal: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    parent: ApplicationWindow.overlay
    anchors.centerIn: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    property string t: LocalStrings.getLocalTextValue("newUserDetails")
    background: Rectangle
    {
        id:bckRect
        color : StyleGlobalConsts.getTransparentColor()
        radius: 10
    }

    MessageBox{
        id: invalidUser
        messageDescription: LocalStrings.getLocalTextValue("incorrectLogin");
        onOkButtonClickSignal: {
            if(invalidUser.messageDescription === LocalStrings.getLocalLogsTextValue("nwUsrAdMsg")){
                addNewUserComp.visible = false
                mainStackView.push(mainStackView.mainWaypointsStackView)
                Geofence.clearGeoFenceData()
                pathController.clearGeofenceGeoPath();
                pathController.generateFenceForMission(1000)
                MissionStatistics.setEditPlanFlag(0)
                setProjectFlag = true


            }
            else if(invalidUser.messageDescription === LocalStrings.getLocalLogsTextValue("usrUpdtMsg")){
                addNewUserComp.visible = false
                userListDia.loadUsers()
            }
            else if(invalidUser.messageDescription === LocalStrings.getLocalTextValue("adminUpdtMsg")){
                addNewUserComp.visible = false
            }
            invalidUser.hide()
        }
    }


    function loadNewUser(){
        addNewUserComp.visible = true
        saveButton.setActive(true)
        cancelButton.setActive(false)
        if(UserManagementHandler.getUserListCount() > 0){
            cancelButton.visible = true
            if(mainWindowWithStackView.isUserEdit){
                if(isAdmin){
                    userDetailsLabel.text = LocalStrings.getLocalTextValue("editAdmin")
                    userIdTextEdit.text = UserManagementHandler.getAdmin()
                    userNameTextEdit.text = UserManagementHandler.getAdminFullName()  }
                else{
                    userDetailsLabel.text = LocalStrings.getLocalTextValue("editUser")
                    userIdTextEdit.text = UserManagementHandler.getUserName()
                    userNameTextEdit.text = UserManagementHandler.getFullName()
                }
                saveButton.textBtn = LocalStrings.getLocalTextValue("update")
                passwordTextEdit.placeholderText = LocalStrings.getLocalTextValue("nochangePass")

                reEnterPassTextEdit.placeholderText = LocalStrings.getLocalTextValue("reEnterPass")
                passwordTextEdit.text = ""
                reEnterPassTextEdit.text = ""
            }
            else{
                saveButton.textBtn = LocalStrings.getLocalTextValue("addUser")
                passwordTextEdit.placeholderText = LocalStrings.getLocalTextValue("enterPass")
                userDetailsLabel.text = LocalStrings.getLocalTextValue("addNewUser")
                userIdTextEdit.text = ""
                userNameTextEdit.text = ""
                passwordTextEdit.text = ""
                reEnterPassTextEdit.text = ""
            }
        }
        else{
            cancelButton.visible = false
        }
    }

    Connections{
        target: UserManagementHandler
        onClickedOnEditUser:{
            userIdTextEdit.text = UserManagementHandler.getUserName()
            userNameTextEdit.text = UserManagementHandler.getFullName()
        }
    }

    Rectangle{
        id: userDetailsRect
        height:parent.height*0.4
        width:parent.width*0.45
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        radius: userDetailsRect.height * 0.01
        anchors.centerIn: parent
        GCSSeperator {
            width: userDetailsRect.width
            height: userDetailsLabel.height * 0.1
            anchors.top: userDetailsLabel.bottom
            anchors.topMargin: userDetailsLabel.height * 0.7
            color: StyleGlobalConsts.getThemeColor()
        }

        Label{
            id: userDetailsLabel
            height: contentHeight
            width: contentWidth
            anchors.left: userDetailsRect.left
            anchors.leftMargin: userDetailsRect.height * 0.08
            anchors.top: parent.top
            anchors.topMargin: userDetailsRect.height * 0.03
            text: LocalStrings.getLocalTextValue("addNewUser")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextPrimaryColor()
            font.weight:  "DemiBold"
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.71
        }

        Rectangle{
            id: userIdRect
            width: parent.width * 0.37
            height: parent.width * 0.04
            anchors.left: userDetailsRect.left
            anchors.leftMargin: userDetailsRect.height * 0.09
            anchors.top: userDetailsRect.top
            anchors.topMargin: userDetailsRect.height * 0.25
            border.color: StyleGlobalConsts.getRectThemeColor()
            border.width: 1
            radius: 4
            color: StyleGlobalConsts.getTransparentColor()
            Image {
                id: emailImage
                visible: false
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
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.04
                maximumLength: 30
                clip: true
                focus: true
                color: StyleGlobalConsts.getTextSecondaryColor()
               validator: RegExpValidator { regExp: /[\x20-\x7E]+/ }
                onTextChanged:text = text.replace(/\s+/g,'')
                property string placeholderText: LocalStrings.getLocalTextValue("enterUserId")
                Text {
                    id : prjName
                    width: userIdTextEdit.width
                    height: userIdTextEdit.height
                    text: userIdTextEdit.placeholderText
                    opacity: 0.6
                    verticalAlignment: Text.AlignVCenter
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize() * 0.73
                    visible: !userIdTextEdit.text && !userIdTextEdit.activeFocus
                    anchors.left: userIdTextEdit.left
                    anchors.top: userIdTextEdit.top
                }
                Keys.onTabPressed: {
                    userNameTextEdit.forceActiveFocus();
                }
            }
        }
        Label {
            id: userIdLabel
            anchors.bottom: userIdRect.top
            anchors.bottomMargin: (userIdRect.height * 0.4)
            anchors.left: userIdRect.left
            width: contentWidth + 10
            height: userIdRect.height * 0.3
            text: LocalStrings.getLocalTextValue("userId")
            color: StyleGlobalConsts.getThemeColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.65
            background: Rectangle{
                color: StyleGlobalConsts.getTransparentColor()
            }
        }



        Rectangle{
            id: userNameRect
            width: parent.width * 0.37
            height: parent.width * 0.04
            anchors.top: parent.top
            anchors.left:userIdRect.right
            anchors.leftMargin: parent.width*0.17
            anchors.topMargin: parent.height * 0.25
            border.color:StyleGlobalConsts.getRectThemeColor()
            border.width: 1
            radius: 4
            color: StyleGlobalConsts.getTransparentColor()
            Image {
                id: userNameImage
                visible: false
                height: parent.height * 0.5
                width:  parent.height * 0.5
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.04
                anchors.verticalCenter: parent.verticalCenter
                mipmap: true
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "userName.png"
            }
            TextInput{
                id: userNameTextEdit
                width: userNameRect.width
                height: userNameRect.height
                verticalAlignment: Text.AlignVCenter
                anchors.horizontalCenter: userNameRect.horizontalCenter
                anchors.verticalCenter: userNameRect.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.04
                maximumLength: 40
                clip: true
                color: StyleGlobalConsts.getTextSecondaryColor()
                validator: RegExpValidator { regExp: /[0-9A-Za-z_' ']+/ }
                onTextChanged:text =text.replace(/ {2,}/g, ' ');
                property string placeholderText: LocalStrings.getLocalTextValue("enterUserName")
                Text {
                    id  : userName
                    width: userNameTextEdit.width
                    height: userNameTextEdit.height
                    text: userNameTextEdit.placeholderText
                    verticalAlignment: Text.AlignVCenter
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    opacity: 0.6
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize() * 0.73
                    visible: !userNameTextEdit.text && !userNameTextEdit.activeFocus
                    anchors.left: userNameTextEdit.left
                    anchors.top: userNameTextEdit.top
                }
                Shortcut {
                    sequence: StandardKey.Copy
                    onActivated: {
                        userName.selectAll()
                        userName.copy()
                    }
                }
                Keys.onTabPressed: {
                    passwordTextEdit.forceActiveFocus()
                }
            }
        }

        Label {
            id: userNameLabel
            anchors.bottom: userNameRect.top
            anchors.bottomMargin: (userNameRect.height * 0.4)
            anchors.left: userNameRect.left
            width: contentWidth + 10
            height: userNameRect.height * 0.3
            text: LocalStrings.getLocalTextValue("userName")
            color: StyleGlobalConsts.getThemeColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.65
            background: Rectangle{
                color: StyleGlobalConsts.getTransparentColor()
            }
        }

        Rectangle{
            id: passwordRect
            width: parent.width * 0.37
            height: parent.width * 0.04
            anchors.top: userIdRect.bottom
            anchors.topMargin: userDetailsRect.height * 0.15
            anchors.left: userDetailsRect.left
            anchors.leftMargin: userDetailsRect.height * 0.09
            border.color:StyleGlobalConsts.getRectThemeColor()
            border.width: 1
            radius: 4
            color: StyleGlobalConsts.getTransparentColor()
            Image {
                id: passwordImage
                visible: false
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
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.04
                maximumLength: 30
                clip: true
                echoMode: TextInput.Password
                color: StyleGlobalConsts.getTextSecondaryColor()
                validator: RegExpValidator { regExp: /^\S+$/ }
               // onTextChanged:text = text.replace(/\s+/g,'')
                property string placeholderText: LocalStrings.getLocalTextValue("enterPass")
                Text {
                    id  : password
                    width: passwordTextEdit.width
                    height: passwordTextEdit.height
                    text: passwordTextEdit.placeholderText
                    opacity: 0.6
                    verticalAlignment: Text.AlignVCenter
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize() * 0.73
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
                    reEnterPassTextEdit.forceActiveFocus();
                }
            }
        }
        Label {
            id: passwordLabel
            anchors.bottom: passwordRect.top
            anchors.bottomMargin: (passwordRect.height * 0.4)
            anchors.left: passwordRect.left
            width: contentWidth + 10
            height: passwordRect.height * 0.3
            text: LocalStrings.getLocalTextValue("password")
            color: StyleGlobalConsts.getThemeColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.65
            background: Rectangle{
                color: StyleGlobalConsts.getTransparentColor()
            }
        }

        Rectangle{
            id: reEnterPassRect
            width: parent.width * 0.37
            height: parent.width * 0.04
            anchors.top: userNameRect.bottom
            anchors.topMargin: parent.height * 0.15
            anchors.left:passwordRect.right
            anchors.leftMargin: parent.width*0.17
            border.color:StyleGlobalConsts.getRectThemeColor()
            border.width: 1
            radius: 4
            color: StyleGlobalConsts.getTransparentColor()
            Image {
                id: passwordImage1
                visible: false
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
                id: reEnterPassTextEdit
                width: reEnterPassRect.width
                height: reEnterPassRect.height
                verticalAlignment: Text.AlignVCenter
                anchors.horizontalCenter: reEnterPassRect.horizontalCenter
                anchors.verticalCenter: reEnterPassRect.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.04
                maximumLength: 30
                echoMode: TextInput.Password
                clip: true
                color: StyleGlobalConsts.getTextSecondaryColor()
                validator: RegExpValidator { regExp: /^\S+$/ }
                //onTextChanged:text = text.replace(/\s+/g,'')
                property string placeholderText: LocalStrings.getLocalTextValue("reEnterPass")
                Text {
                    id  : reEnterPass
                    width: reEnterPassTextEdit.width
                    height: reEnterPassTextEdit.height
                    text: reEnterPassTextEdit.placeholderText
                    opacity: 0.6
                    verticalAlignment: Text.AlignVCenter
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize() * 0.73
                    visible: !reEnterPassTextEdit.text && !reEnterPassTextEdit.activeFocus
                    anchors.left: reEnterPassTextEdit.left
                    anchors.top: reEnterPassTextEdit.top
                }
                Shortcut {
                    sequence: StandardKey.Copy
                    onActivated: {
                        reEnterPass.selectAll()
                        reEnterPass.copy()
                    }
                }
                Keys.onTabPressed: {
                    userIdTextEdit.forceActiveFocus();
                }
            }
        }
        Label {
            id: reEnterPassLabel
            anchors.bottom: reEnterPassRect.top
            anchors.bottomMargin: (reEnterPassRect.height * 0.4)
            anchors.left: reEnterPassRect.left
            width: contentWidth + 10
            height: reEnterPassRect.height * 0.3
            text: LocalStrings.getLocalTextValue("reEnterPass")
            color: StyleGlobalConsts.getThemeColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.65
            background: Rectangle{
                color: StyleGlobalConsts.getTransparentColor()
            }
        }

        GenericRoundButton{
            id: cancelButton
            anchors.top: reEnterPassRect.bottom
            anchors.right: saveButton.right
            anchors.rightMargin: parent.width * 0.15
            isActive: true
            anchors.topMargin: reEnterPass.width * 0.25
            textBtn: LocalStrings.getLocalTextValue("cancel")
            onClicked:{
                addNewUserComp.visible = false
                isAdmin = false
                isUserEdit = false
                saveButton.setActive(false)
                cancelButton.setActive(true)
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clcCnclUsr"))
            }
        }

        GenericRoundButton{
            id: saveButton
            anchors.top: reEnterPassRect.bottom
            anchors.right: reEnterPassRect.right
            anchors.topMargin: reEnterPass.width * 0.25
            isActive: true
            textBtn: LocalStrings.getLocalTextValue("addUser")
            onClicked:{
                // edit existing user
                saveButton.setActive(true)
                cancelButton.setActive(false)
                if(mainWindowWithStackView.isUserEdit){
                    if(userIdTextEdit.text && userNameTextEdit.text){

                        if(passwordTextEdit.text === reEnterPassTextEdit.text)
                        {
                            mainWindowWithStackView.isUserEdit = false

                            if (userIdTextEdit.text === userNameTextEdit.text) {
                                invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("smIdFulNmMsg")
                                invalidUser.show()
                                GCSLogs.e(t, LocalStrings.getLocalLogsTextValue("smIdFulNmMsg"))
                                return;
                            }
                            if (passwordTextEdit.text === userIdTextEdit.text || passwordTextEdit.text === userNameTextEdit.text) {
                                invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("pssNSmIdOrNm")
                                invalidUser.show()
                                GCSLogs.e(t, LocalStrings.getLocalLogsTextValue("pssNSmIdOrNm"))
                                return;
                            }

                            if(isAdmin){
                                var adminIDText = UserManagementHandler.getAdmin()
                                UserManagementHandler.updateAdminDetails(userIdTextEdit.text,
                                                                         userNameTextEdit.text,
                                                                         "ADMIN",
                                                                         passwordTextEdit.text)

                                if(adminIDText === userIdTextEdit.text ){
                                    FileEncryptor.encryptKeyWithNewDetails(adminIDText,passwordTextEdit.text)
                                }
                                else if(passwordTextEdit.text === ""){
                                    FileEncryptor.renameFile(adminIDText,userIdTextEdit.text)
                                }
                                else{
                                    FileEncryptor.getUserDetails(userIdTextEdit.text, passwordTextEdit.text)
                                    FileEncryptor.deleteFile(adminIDText)
                                }
                                invalidUser.messageDescription = LocalStrings.getLocalTextValue("adminUpdtMsg")
                                invalidUser.show()
                                loadAdmin()
                                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("admLgnMsg"))
                            }
                            else{
                                var userIDText = UserManagementHandler.getUserName()

                                UserManagementHandler.updateUserDetails(userIdTextEdit.text,
                                                                        userNameTextEdit.text,
                                                                        "USER",
                                                                        passwordTextEdit.text)

                                if(userIDText === userIdTextEdit.text ){
                                    FileEncryptor.encryptKeyWithNewDetails(userIDText,passwordTextEdit.text)
                                }
                                else if(passwordTextEdit.text === ""){
                                    FileEncryptor.renameFile(userIDText,userIdTextEdit.text)
                                }
                                else{
                                    FileEncryptor.getUserDetails(userIdTextEdit.text, passwordTextEdit.text)
                                    FileEncryptor.deleteFile(userIDText)
                                }

                                invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("usrUpdtMsg")
                                invalidUser.show()
                                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("usrUpdtMsg"))
                            }
                        }
                        else{
                            invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("pasMsmtch")
                            invalidUser.show()
                            GCSLogs.w(t, LocalStrings.getLocalLogsTextValue("pasMsmtch"))
                        }
                    }
                    else{
                        invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("nwUsrInvldMsg")
                        invalidUser.show()
                        GCSLogs.e(t, LocalStrings.getLocalLogsTextValue("nwUsrInvldMsg"))
                    }
                }
                else{

                    // new user add flow

                    if(userIdTextEdit.text && userNameTextEdit.text && passwordTextEdit.text && reEnterPassTextEdit.text)
                    {
                        if (userIdTextEdit.text === userNameTextEdit.text) {
                            invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("smIdFulNmMsg")
                            invalidUser.show()
                            GCSLogs.e(t, LocalStrings.getLocalLogsTextValue("smIdFulNmMsg"))
                            return;
                        }
                        if (passwordTextEdit.text === userIdTextEdit.text || passwordTextEdit.text === userNameTextEdit.text) {
                            invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("pssNSmIdOrNm")
                            invalidUser.show()
                            GCSLogs.e(t, LocalStrings.getLocalLogsTextValue("pssNSmIdOrNm"))
                            return;
                        }

                        if(UserManagementHandler.isUserExists(userIdTextEdit.text) === false)
                        {
                            var pwd = passwordTextEdit.text
                            var strongPwd = pwd.length >= 12
                                         && /[A-Z]/.test(pwd)
                                         && /[a-z]/.test(pwd)
                                         && /[0-9]/.test(pwd)
                                         && /[^A-Za-z0-9]/.test(pwd)

                        if (!strongPwd) {
                           invalidUser.messageDescription = "Password must be 12+ chars with upper/lower/digit/special."
                           invalidUser.show()
                           return
                        }
                            if(passwordTextEdit.text === reEnterPassTextEdit.text){
                                UserManagementHandler.addNewUser(userIdTextEdit.text,
                                                                 userNameTextEdit.text,
                                                                 passwordTextEdit.text,
                                                                 "USER",
                                                                 "","","","owner")
                                FileEncryptor.getUserDetails(userIdTextEdit.text, passwordTextEdit.text)
                                invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("nwUsrAdMsg")
                                invalidUser.show()
                                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("nwUsrAdMsg"))
                            }
                            else{
                                invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("pasMsmtch")
                                invalidUser.show()
                                GCSLogs.w(t, LocalStrings.getLocalLogsTextValue("pasMsmtch"))
                            }
                        }
                        else{
                            invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("usrExstMsg")
                            invalidUser.show()
                            GCSLogs.w(t, LocalStrings.getLocalLogsTextValue("usrExstMsg"))
                        }
                    }
                    else{
                        invalidUser.messageDescription = LocalStrings.getLocalLogsTextValue("nwUsrInvldMsg")
                        invalidUser.show()
                        GCSLogs.e(t, LocalStrings.getLocalLogsTextValue("nwUsrInvldMsg"))
                    }
                }
            }

        }
    }
}
