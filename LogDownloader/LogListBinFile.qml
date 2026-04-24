import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import QtQuick.Dialogs 1.1

import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import LogDownloadControllerLib 1.0
import "../GenericComp"
import "../"

Dialog{
    id: root
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    width:  Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.8 :StyleGlobalConsts.windowWidth() * 0.7
    height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.7 : StyleGlobalConsts.windowHeight() * 0.6
    property string messageTitle:"Bin Files"
    property string paramId: ''
    property string paramValue: ''
    property int paramIndex: 0
    property double okButtonWidth
    property double okButtonHeight
    property double updatedVal: 0
    property real uiWidth : root.width - (root.width * 0.1)
    signal okButtonClickSignal();
    signal cancelButtonClickSignal();
    anchors.centerIn: ApplicationWindow.overlay

    onFocusChanged: {
        if(focus)
        {
            okButton.setActive(true)
            cancelButton.setActive(false)
            okButton.focus = true
            paramInput.text = "0"
            if(StyleGlobalConsts.isOem())
            {
                dwnldSig.visible
            }
        }
    }

    background: Rectangle
    {
        color : StyleGlobalConsts.getTransparentColor()
        radius: 7
    }

    MessageBox{
        id: upateValudMessage
        messageDescription: "Invalid Input <b>"+updatedVal+".</b>"+"<br>Please enter valid input."
        onOkButtonClickSignal: {
            upateValudMessage.hide()
        }

    }
    MessageBox{
        id: binDownloadMessagebox
        messageDescription:""
        onOkButtonClickSignal:  {
            binDownloadMessagebox.hide()
        }

    }

    MessageBox{
        id: signatureMessage
        height:  StyleGlobalConsts.getPt_Custome(0.20, 0.12) * 2.2
        width:  StyleGlobalConsts.getPt_Custome(0.20, 0.12) * 3.2
        property int sts: 0
        messageDescription: "Signature : Failed to Load"
        msgSelectByMouse : true
        onOkButtonClickSignal:  {
            if(sts == 1)
            {
                LogDownloadController.signature(listView.currentIndex)
                messageDescription = messageDescription+"\nPlease wait while generating log signature."
            }
            else
                signatureMessage.hide()
        }

        onCancelButtonClickSignal:
        {
            signatureMessage.hide()
        }
    }

    Connections{
        target: LogDownloadController
        onLogdownloadcomplete:{
            binDownloadMessagebox.messageDescription = "File is saved: " + LogDownloadController.logSavedDirectory() //To show File download location path
            binDownloadMessagebox.show()
        }

        onSinatureReceived:{
            signatureMessage.sts = 2
            signatureMessage.messageDetails = ""
            signatureMessage.messageDescription = "Signature : " + signature
            signatureMessage.show()
        }
    }


    Rectangle {
        id: messageBoxRectangle
        width: root.width
        height: root.height
        radius: 7
        color : StyleGlobalConsts.getBackgroundPrimaryColor()
        Rectangle{
            id: messageTitleRect
            height: messageBoxRectangle.height * 0.1
            width: parent.width * 0.95
            anchors.top: parent.top
            anchors.topMargin: height * 0.3
            anchors.horizontalCenter: parent.horizontalCenter
            color : StyleGlobalConsts.getTransparentColor()
            Text {
                id: messageTitleText
                text: messageTitle
                width: messageTitleRect.width
                height: messageTitleRect.height * 0.5
                verticalAlignment: Text.AlignVCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
                font.letterSpacing: 1
                anchors.left: messageTitleRect.left
                anchors.leftMargin: messageTitleRect.height * 0.5
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                font.weight: "DemiBold"
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
        }

        Rectangle{
            id : dividerLineRectangle
            width: root.width - (root.width * 0.1)
            height: 1
            radius: 2
            color: StyleGlobalConsts.getThemeColor()
            anchors.top: messageTitleRect.bottom
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Rectangle{
            id:listHeaderRect
            height: messageBoxRectangle.height*0.07
            width: messageBoxRectangle.width
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.top: dividerLineRectangle.bottom
            anchors.topMargin: dividerLineRectangle.height
            anchors.horizontalCenter : parent.horizontalCenter

            Row {
                spacing: 2
                width: dividerLineRectangle.width
                anchors.horizontalCenter : parent.horizontalCenter
                Rectangle{
                    id : paramIdRect
                    width: listHeaderRect.width * 0.08
                    height: listHeaderRect.height
                    anchors.verticalCenter: parent.verticalCenter

                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: paramIdLabel
                        height: parent.height
                        width: parent.width
                        anchors.left: parent.left
                        text:LocalStrings.getLocalTextValue("id")
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }
                Rectangle{
                    id : valueRect
                    width: listHeaderRect.width * 0.38
                    height: listHeaderRect.height
                    anchors.verticalCenter: parent.verticalCenter
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: minValLabel
                        height: parent.height
                        width: parent.width
                        anchors.centerIn: parent
                        text: LocalStrings.getLocalTextValue("filenm")
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }
                Rectangle{
                    id : minValRect
                    width: listHeaderRect.width * 0.25
                    height: listHeaderRect.height
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: valueLabel
                        height: parent.height
                        width: parent.width
                        anchors.right: parent.left
                        anchors.rightMargin: parent.width * -0.8
                        text:LocalStrings.getLocalTextValue("size")
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }
                Rectangle{
                    id : maxValRect
                    width: listHeaderRect.width * 0.22
                    height: listHeaderRect.height
                    color: StyleGlobalConsts.getTransparentColor()
                    Label{
                        id: maxValLabel
                        height: parent.height
                        width: parent.width
                        anchors.centerIn: parent
                        text:LocalStrings.getLocalTextValue("stat")
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }
            }
        }

        Rectangle{
            id: paramListRect
            height: messageBoxRectangle.height*0.62
            width: messageBoxRectangle.width
            anchors.top: listHeaderRect.bottom
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            Label{
                id:noDataLabel
                width: paramListRect.width * 0.1
                height: paramListRect.height * 0.1
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                text:LocalStrings.getLocalTextValue("nodata")
                verticalAlignment: Text.AlignVCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
                color: StyleGlobalConsts.getTextSecondaryColor()
                visible: false
            }
            Component{
                id: paramDelegate
                Rectangle{
                    id: listViewListRect
                    width: parent.width
                    height: idText.height*1.5
                    color: StyleGlobalConsts.getTransparentColor()
                    property bool isSelected: false
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            listView.currentIndex = index
                            if(isSelected === true)
                                isSelected = false
                            else
                                isSelected = true
                            LogDownloadController.togleSelected(index)
                        }
                    }

                    GCSSeperator {
                        width: parent.width * 0.96
                        anchors.top: parent.top
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Label  {
                        id : idText
                        anchors.verticalCenter : parent.Center
                        anchors.left: parent.left
                        width: parent.width * 0.18
                        horizontalAlignment: Text.AlignHCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        text: {
                            var o = LogDownloadController.model.get(index)
                            return o ? o.id : ""
                        }
                    }
                    Label  {
                        id : dataText
                        anchors.verticalCenter : parent.Center
                        anchors.left: idText.right
                        width: parent.width * 0.2833
                        horizontalAlignment: Text.AlignHCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        text: {
                            var o = LogDownloadController.model.get(index)
                            if (o) {
                                //-- Have we received this entry already?
                                if(LogDownloadController.model.get(index).received) {
                                    var d = LogDownloadController.model.get(index).time
                                    if(d.getUTCFullYear() < 2010)
                                        return index+"_BinFile"
                                    else
                                        return d.toLocaleString()
                                }
                            }
                            return ""
                        }
                    }
                    Label  {
                        id : sizeText
                        anchors.verticalCenter : parent.Center
                        anchors.left: dataText.right
                        width: parent.width * 0.2833
                        horizontalAlignment: Text.AlignHCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        text: {
                            var o = LogDownloadController.model.get(index)
                            return o ? o.sizeStr : ""
                        }
                    }
                    Label  {
                        id : statusText
                        anchors.verticalCenter : parent.Center
                        anchors.left: sizeText.right
                        width: parent.width * 0.2833
                        horizontalAlignment: Text.AlignHCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()
                        text: {
                            var o = LogDownloadController.model.get(index)
                            return o ? o.status : ""
                        }
                    }
                }
            }

            ListView{
                id: listView
                anchors.fill: paramListRect
                width: paramListRect.width
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                model: LogDownloadController.model
                delegate: paramDelegate
                clip: true
                highlight:
                    Rectangle {
                    width: uiWidth
                    color: StyleGlobalConsts.getThemeColor()
                    radius: 5
                }
                highlightMoveVelocity: 10000
            }
        }

        GenericRoundButton{
            id: dwnldSig
            visible: true
            anchors.right: refreshButton.left
            anchors.rightMargin: messageBoxRectangle.width * 0.05
            anchors.bottom: parent.bottom
            anchors.bottomMargin: messageBoxRectangle.height * 0.05
            textBtn:LocalStrings.getLocalTextValue("downldSigntr")

            onClicked: {
                cancelButton.setActive(false)
                okButton.setActive(false)
                refreshButton.setActive(false)
                dwnldSig.setActive(true)
                signatureMessage.sts = 1
                signatureMessage.messageDetails = "Yes"
                signatureMessage.messageDescription = LocalStrings.getLocalTextValue("logSignDwnldMsg")
                signatureMessage.show()
            }

        }

        GenericRoundButton{
            id: okButton
            anchors.right: parent.right
            anchors.rightMargin: messageBoxRectangle.width * 0.05
            anchors.bottom: parent.bottom
            anchors.bottomMargin: messageBoxRectangle.height * 0.05
            textBtn: LocalStrings.getLocalTextValue("download")
            onClicked: {
                root.okButtonClickSignal()
                okButton.setActive(true)
                cancelButton.setActive(false)
                refreshButton.setActive(false)
                dwnldSig.setActive(false)
                LogDownloadController.download()
            }

        }

        GenericRoundButton{
            id: refreshButton
            visible: true
            anchors.right: okButton.left
            anchors.rightMargin: messageBoxRectangle.width * 0.05
            anchors.bottom: parent.bottom
            anchors.bottomMargin: messageBoxRectangle.height * 0.05
            textBtn:LocalStrings.getLocalTextValue("refresh")
            onClicked: {
                cancelButton.setActive(false)
                okButton.setActive(false)
                refreshButton.setActive(true)
                dwnldSig.setActive(false)
                LogDownloadController.refresh()
            }
        }

        GenericRoundButton{
            id: cancelButton
            visible: true
            anchors.left: parent.left
            anchors.leftMargin: messageBoxRectangle.width * 0.05
            anchors.bottom: parent.bottom
            anchors.bottomMargin: messageBoxRectangle.height * 0.05
            textBtn: LocalStrings.getLocalTextValue("cancel")
            onClicked: {
                root.cancelButtonClickSignal()
                cancelButton.setActive(true)
                okButton.setActive(false)
                refreshButton.setActive(false)
                dwnldSig.setActive(false)
                LogDownloadController.cancel()

            }
        }
    }

    function hide()
    {
        root.visible = false
    }

    function show()
    {
        root.visible = true
    }
}
