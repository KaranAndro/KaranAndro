import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import QtQuick.Dialogs 1.1
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import MainWindowGlobalContextLib 1.0
import OemLicenseActLib 1.0
import "GenericComp"
import "GCSLogin"
import "GCSLogin/Oemactivation"


Dialog{
    id: root
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy: Dialog.CloseOnEscape
    width: Qt.platform.os === "android" ? StyleGlobalConsts.windowHeight() * 0.6 : StyleGlobalConsts.windowHeight() * 0.42
    height: Qt.platform.os === "android" ? StyleGlobalConsts.windowHeight() * 0.55 : StyleGlobalConsts.windowHeight() * 0.48
    property string messageDetails
    property string messageTitle: LocalStrings.getLocalTextValue("gcsTitle")
    property string messageDescription: ''

    property string intallationId: ""
    property string licenseId: ""
    property string licenseEmail: ""

    signal clickedMenu();
    signal okButtonClickSignal();
    signal cancelButtonClickSignal();
    anchors.centerIn: parent

    onFocusChanged: {
        console.log("LocalStrings.getLocalTextValuebuildNo",  LocalStrings.getLocalTextValue("buildNo"))
    }
    background: Rectangle
    {
        color : StyleGlobalConsts.getTransparentColor()
        radius: 10
    }

    MessageBox{
        id: statusMessage
        messageDescription: ""
        onOkButtonClickSignal: {
            statusMessage.hide()
        }
    }

    Rectangle {
        id: messageBoxRectangle
        width: root.width
        height: root.height
        radius: 7
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        OemLogo{
            id : oemLogoImage
            rectWidth : parent.width
            rectHeight: parent.height * 0.39
            imgSource: OemLicenseAct.getOemLogoPath()
            visible: (StyleGlobalConsts.isCoBrand())
        }
        Image {
                    id: pdelLogoImage
                    width: Qt.platform.os === "android" ? messageBoxRectangle.width * 0.425 : messageBoxRectangle.width * 0.38
                    height: Qt.platform.os === "android" ? messageBoxRectangle.height * 0.3 : messageBoxRectangle.height * 0.42
                    anchors.top: messageBoxRectangle.top
                    //anchors.topMargin: -(messageBoxRectangle.height * 0.1)
                    anchors.horizontalCenter: parent.horizontalCenter
                    antialiasing: true
                    fillMode: Image.PreserveAspectFit
                    mipmap: true
                    smooth: true
                    source: StyleGlobalConsts.getThemeAssetPath("asset") +"gcs_logo.png"
                    visible: !(StyleGlobalConsts.isCoBrand())
                }
        Label {
            id: aeroGCSTitleLabel
            text: {
                if(MainWindowGlobalContext.getNPNTFlagStatus() === 1){
                    LocalStrings.getLocalTextValue("gcs_title")
                }
                else{
                    LocalStrings.getLocalTextValue("vanillaGCS")
                }
            }

            height: messageBoxRectangle.height * 0.1
            width: parent.width * 0.8
            anchors.top: parent.top
            anchors.topMargin:  messageBoxRectangle.height * 0.3
            anchors.horizontalCenter: parent.horizontalCenter
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe()
            font.letterSpacing: 1
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            font.weight: "DemiBold"
            color: StyleGlobalConsts.getTextPrimaryColor()//"Black"
            background: Rectangle{
                height: parent.height
                width: parent.width
                color: StyleGlobalConsts.getTransparentColor()
                //  border.color: "black"
            }
        }


        Rectangle{
            id: aeroGCSDetailsRect
            width: parent.width * 0.9
            height: Qt.platform.os == "android" ? parent.height * 0.28 : parent.height * 0.4
            anchors.top: aeroGCSTitleLabel.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            color: StyleGlobalConsts.getTransparentColor()

            Label{
                id: versionLabel
                text: LocalStrings.getLocalTextValue("versionNo")
                width: contentWidth
                height: contentHeight
                anchors.top: aeroGCSDetailsRect.top
                anchors.horizontalCenter: aeroGCSDetailsRect.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment:  Text.AlignVCenter
                font.letterSpacing: 1
                font.weight: "Normal"
                font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                wrapMode: Text.Wrap
                color: StyleGlobalConsts.getTextPrimaryColor()
                background: Rectangle{
                    height: parent.height
                    width: parent.width
                    color: StyleGlobalConsts.getTransparentColor()
                }
            }
            Label{
                id: buildNumLabel
                text: LocalStrings.getLocalTextValue("buildNumber")
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment:  Text.AlignVCenter
                width: contentWidth
                height: contentHeight
                anchors.top: versionLabel.bottom
                anchors.topMargin: versionLabel.height * 0.5
                anchors.horizontalCenter: aeroGCSDetailsRect.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.letterSpacing: 1
                font.weight: "Normal"
                font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                wrapMode: Text.Wrap
                color: StyleGlobalConsts.getTextPrimaryColor()
                background: Rectangle{
                    height: parent.height
                    width: parent.width
                    color: StyleGlobalConsts.getTransparentColor()
                }
            }
            Rectangle{
                id : copyRightTextRect
                width: copyRightText.contentWidth
                height: copyRightText.contentHeight
                anchors.horizontalCenter: aeroGCSDetailsRect.horizontalCenter
                anchors.top: buildNumLabel.bottom
                anchors.topMargin: buildNumLabel.height * 0.6
                color: StyleGlobalConsts.getTransparentColor()

                Text {
                    id: copyRightText
                    width: contentWidth
                    height: contentHeight
                    text: LocalStrings.getLocalTextValue("copyright")
                    anchors.top: copyRightTextRect.top
                    anchors.horizontalCenter: copyRightTextRect.horizontalCenter
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    font.weight: "Normal"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                }
                Text {
                    id: companyLinkText
                    width: contentWidth
                    height: contentHeight
                    text: LocalStrings.getLocalTextValue("website")
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.top: copyRightText.bottom
                    anchors.topMargin: copyRightText.height * 0.2
                    anchors.horizontalCenter: copyRightTextRect.horizontalCenter
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                    font.weight: "Normal"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                }
            }


            Rectangle{
                id : licenseInfoRect
                width: parent.width
                height: parent.height * 0.5
                anchors.horizontalCenter: aeroGCSDetailsRect.horizontalCenter
                anchors.top: copyRightTextRect.bottom
                anchors.topMargin: aeroGCSDetailsRect.height * 0.3
                anchors.left: parent.left
                anchors.leftMargin: parent.width *0.03
                anchors.right: parent.right
                anchors.rightMargin: parent.width *0.03
                color: StyleGlobalConsts.getTransparentColor()
                Text {
                    id: licenseIdLabel
                    width:contentWidth
                    height: contentHeight
                    text:LocalStrings.getLocalTextValue("lkey")
                    anchors.top: licenseInfoRect.top
                    anchors.left : licenseInfoRect.left
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    font.weight: "Normal"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: Qt.platform.os == "android" ? StyleGlobalConsts.getMinMaxLabelPixelSize()*1.1 : StyleGlobalConsts.getMinMaxLabelPixelSize()* 0.8
                }
                Text {
                    id: licenseIdText
                    width: licenseInfoRect/2
                    height: contentHeight
                    text: licenseId
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.verticalCenter: licenseIdLabel.verticalCenter
                    anchors.right : licenseInfoRect.right
                    font.pixelSize: Qt.platform.os == "android" ? StyleGlobalConsts.getMinMaxLabelPixelSize()*1.1 : StyleGlobalConsts.getMinMaxLabelPixelSize()* 0.8
                    font.weight: "Normal"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                }


                Text {
                    id: emailIdLabel
                    width: licenseInfoRect/2
                    height: contentHeight
                    text: LocalStrings.getLocalTextValue("email")
                    anchors.top: licenseIdLabel.bottom
                    anchors.left : licenseInfoRect.left
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    font.weight: "Normal"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: Qt.platform.os == "android" ? StyleGlobalConsts.getMinMaxLabelPixelSize()*1.1 : StyleGlobalConsts.getMinMaxLabelPixelSize()* 0.8
                }
                Text {
                    id: emailIdText
                    width: licenseInfoRect/2
                    height: contentHeight
                    text: licenseEmail
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.verticalCenter: emailIdLabel.verticalCenter
                    anchors.right : licenseInfoRect.right
                    font.pixelSize:Qt.platform.os == "android" ? StyleGlobalConsts.getMinMaxLabelPixelSize()*1.1 : StyleGlobalConsts.getMinMaxLabelPixelSize()* 0.8
                    font.weight: "Normal"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                }

            }

        }

        Keys.onReleased: {
            if(event.key === Qt.Key_Return ||event.key === Qt.Key_Enter )
            {
                root.okButtonClickSignal()
            }
        }

        GenericRoundButton{
            id: transferLicButton
            width:  StyleGlobalConsts.defaultButtonWidth()*1.3
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.05
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Qt.platform.os == "android" ? messageBoxRectangle.height * 0.05 : messageBoxRectangle.height * 0.05
            visible: (StyleGlobalConsts.isOem())
            Text{
                id: transferLicButtonText
                anchors.centerIn: transferLicButton
                text:  LocalStrings.getLocalTextValue("transLicense")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
                color: StyleGlobalConsts.getSolidButtonTextColor()
                font.letterSpacing: 0.5
            }
            onClicked: {
                 OemLicenseAct.transferActivation()
            }
        }

        GenericRoundButton{
            id: okButton
            //anchors.horizontalCenter: messageBoxRectangle.horizontalCenter
            width: Qt.platform.os === "android" ? StyleGlobalConsts.defaultButtonWidth()*0.6 : StyleGlobalConsts.defaultButtonWidth()
            anchors.right: parent.right
            anchors.rightMargin: transferLicButton.visible ? parent.width *0.05 : ( (parent.width/2) - (width/2) )
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Qt.platform.os == "android" ? messageBoxRectangle.height * 0.05 : messageBoxRectangle.height * 0.05
            isActive: true
            textBtn: LocalStrings.getLocalTextValue("ok")
            onClicked: {
                root.okButtonClickSignal()
            }
        }

        Keys.onReturnPressed: {
            root.okButtonClickSignal()
        }
    }
    function hide()
    {
        root.visible = false
    }

    function show()
    {        
        intallationId = OemLicenseAct.getInstallationId()
        licenseId = OemLicenseAct.getLicenseId()
        licenseEmail = OemLicenseAct.getLicenseEmailId()

//        root.visible = true
        open()
    }

    Connections{
        target: OemLicenseAct
        onOemLicenseActivationMsgRecv:
        {
            if(msg === "licenseTransferSuccess")
            {
                mainStackView.initialItem = mainStackView.login
                mainStackView.replace(null,mainStackView.login)
                statusMessage.messageDescription = "License transferred successfully."
                statusMessage.show()                
            }
            else if ( msg === "licenseTransferLicenseNotActivated")
            {
                mainStackView.initialItem = mainStackView.login
                mainStackView.replace(null,mainStackView.login)
                statusMessage.messageDescription = "License transfer failed. License id not activated."
                statusMessage.show()                
            }
            else if ( msg === "licenseTransferLicenseNotActivated")
            {
                mainStackView.initialItem = mainStackView.login
                mainStackView.replace(null,mainStackView.login)
                statusMessage.messageDescription = "License transfer failed. License id not activated."
                statusMessage.show()                
            }
            else if ( msg === "licenseTransferInvalidLicenseId")
            {
                mainStackView.initialItem = mainStackView.login
                mainStackView.replace(null,mainStackView.login)
                statusMessage.messageDescription = "License transfer failed. Invalid license id."
                statusMessage.show()                
            }
            else if(msg === "licenseTransferFailed")
            {
                statusMessage.messageDescription = "License transfer failed."
                statusMessage.show()
            }
            else if(msg === "licenseTransferExceed")
            {
                statusMessage.messageDescription = "License transfer failed. Exceeded maximum limit."
                statusMessage.show()
            }
            close()
        }
    }
}
