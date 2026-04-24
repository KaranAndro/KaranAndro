import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import QtQuick.Dialogs 1.1

import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import MainWindowGlobalContextLib 1.0
import SerialPortLib 1.0
import "GenericComp"

Dialog{
    id: root
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    width: Qt.platform.os === "android" ? StyleGlobalConsts.windowWidth() * 0.6 : StyleGlobalConsts.windowWidth() * 0.1979
    height: Qt.platform.os === "android" ? StyleGlobalConsts.windowHeight() * 0.55 : StyleGlobalConsts.windowHeight() * 0.4046
    property string messageDetails
    property string messageTitle: LocalStrings.getLocalTextValue("gcsTitle")
    property string messageDescription: ''

    property string intallationId: ""
    property string licenseId: "NA"
    property string licenseEmail: "NA"
    property string codeChecksumText: ""
    property string dataChecksumText: ""
    signal okButtonClickSignal();
    signal cancelButtonClickSignal();
    anchors.centerIn: parent
    onFocusChanged: {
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
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        Image {
            id: pdelLogoImage
            width: Qt.platform.os === "android" ? messageBoxRectangle.width * 0.425 : messageBoxRectangle.width * 0.51
            height: Qt.platform.os === "android" ? messageBoxRectangle.height * 0.3 : messageBoxRectangle.height * 0.49
            anchors.top: messageBoxRectangle.top
            anchors.topMargin: -(messageBoxRectangle.height * 0.13)
            anchors.horizontalCenter: parent.horizontalCenter
            antialiasing: true
            fillMode: Image.PreserveAspectFit
            mipmap: true
            smooth: true
            source: StyleGlobalConsts.getThemeAssetPath("asset") +"gcs_logo.png"
            visible: true
        }
        GCSSeperator{
            id : seperator
            width: parent.width
            anchors.top: parent.bottom
            anchors.topMargin: messageBoxRectangle.width * 0.27
            color: StyleGlobalConsts.getThemeColor()
            visible:false
        }
        Label {
            id: aeroGCSTitleLabel
            text: {
                LocalStrings.getLocalTextValue("gcs_title")
            }

            height: messageBoxRectangle.height * 0.1
            width: parent.width * 0.8
            anchors.top: parent.top
            anchors.topMargin:  messageBoxRectangle.height * 0.3
            anchors.horizontalCenter: parent.horizontalCenter
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getAboutTextPixelSize()
            wrapMode: Text.WordWrap
            color: StyleGlobalConsts.getTabbarSelectedTxtColor()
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
                anchors.topMargin: messageBoxRectangle.height * 0.015
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment:  Text.AlignVCenter
                font.letterSpacing: 1
                font.weight: "Normal"
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                wrapMode: Text.Wrap
                color: StyleGlobalConsts.getMsgBoxColor()
                background: Rectangle{
                    height: parent.height
                    width: parent.width
                    color: StyleGlobalConsts.getTransparentColor()
                }
            }
            Label{
                id: buildNumLabel
                text: LocalStrings.getLocalTextValue("build")+" "+ LocalStrings.getLocalTextValue("buildNumber")
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment:  Text.AlignVCenter
                width: contentWidth
                height: contentHeight
                anchors.top: versionLabel.bottom
                anchors.topMargin: versionLabel.height * 0.43
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.letterSpacing: 1
                font.weight: "Normal"
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                wrapMode: Text.Wrap
                color: StyleGlobalConsts.getMsgBoxColor()
                background: Rectangle{
                    height: parent.height
                    width: parent.width
                    color: StyleGlobalConsts.getTransparentColor()
                }
            }

            Label {
                id: copyRightLabel
                width: contentWidth
                height: contentHeight
                text: LocalStrings.getLocalTextValue("copryt")+"-"+LocalStrings.getLocalTextValue("cpyrytTxt")
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: buildNumLabel.bottom
                anchors.topMargin: buildNumLabel.height * 0.43
                color: StyleGlobalConsts.getMsgBoxColor()
                font.weight: "Normal"
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            }

            Text {
                id: companyLinkText
                width: contentWidth
                height: contentHeight
                text: LocalStrings.getLocalTextValue("website")
                color:StyleGlobalConsts.getTabbarSelectionColor()
                anchors.top: copyRightLabel.bottom
                anchors.topMargin: copyRightLabel.height * 0.9
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: StyleGlobalConsts.getAboutTextPixelSize()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        Qt.openUrlExternally("https://aerogcs.com")
                    }
                }
            }

            Text {
                id: termsAndConditionsText
                width: contentWidth
                height: contentHeight
                text: LocalStrings.getLocalTextValue("t&c")
                color:StyleGlobalConsts.getTabbarSelectionColor()
                anchors.top: companyLinkText.bottom
                anchors.topMargin: copyRightLabel.height * 0.5
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        Qt.openUrlExternally("https://aerogcs.com/aerogcs-software-license-terms/")
                      }
                }
            }
        }

        GenericRoundButton{
            id: okButton
            anchors.right: parent.right
            anchors.rightMargin: /*transferLicButton.visible ? parent.width *0.05 :*/ ( (parent.width/2) - (width/2) )
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Qt.platform.os == "android" ? messageBoxRectangle.height * 0.05 : messageBoxRectangle.height * 0.09
            isActive: true
            textBtn: LocalStrings.getLocalTextValue("ok")
            onClicked: {
                root.okButtonClickSignal()
            }
        }
    }
    function hide()
    {
        root.visible = false
    }

    function show()
    {
        codeChecksumText = MySerialPort.getFirmwareCodeChecksum()
        dataChecksumText=MySerialPort.getFirmwareDataChecksum()
        open()
    }

}
