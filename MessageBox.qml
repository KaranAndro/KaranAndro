import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import QtQuick.Dialogs 1.1

import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import "GenericComp"

Dialog{
    id: root
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    width: StyleGlobalConsts.getPt_Custome(0.54, 0.31)
    height: StyleGlobalConsts.getPt_Custome(0.20, 0.1)
    property alias text: messageDescText
    property alias textE: messageDescTextE
    property string messageDetails
    property string messageTitle: LocalStrings.getLocalTextValue("gcs_title")
    property string messageDescription: ''
    property double okButtonWidth
    property double okButtonHeight
    property bool msgSelectByMouse: false
    property double titleLeftMargin:messageTitleRect.height * 0.3
    signal okButtonClickSignal();
    signal cancelButtonClickSignal();
    signal onCancelButtonClickSignal();
    anchors.centerIn: ApplicationWindow.overlay

    onFocusChanged: {
        if(focus)
        {
            okButton.setActive(true)
            cancelButton.setActive(false)
            okButton.focus = true
        }
    }

    background: Rectangle
    {
        color : StyleGlobalConsts.getTransparentColor()
        radius: 7
    }

    property string wrap: Text.WordWrap
    property alias okButtonWidth: okButton.width
    property alias okButtonHeight: okButton.height

    Rectangle {
        id: messageBoxRectangle
        width: root.width
        height: root.height
        radius: 7
        color : StyleGlobalConsts.getBackgroundPrimaryColor()
        Rectangle{
            id: messageTitleRect
            height: messageBoxRectangle.width * 0.06
            width: parent.width * 0.95
            anchors.top: parent.top
            anchors.topMargin: 5
            anchors.horizontalCenter: parent.horizontalCenter
            color : StyleGlobalConsts.getTransparentColor()

            Text {
                id: messageTitleText
                text: messageTitle
                width: messageTitleRect.width
                height: messageTitleRect.height
                verticalAlignment: Text.AlignVCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                anchors.left: messageTitleRect.left
                anchors.leftMargin: titleLeftMargin
                wrapMode: Text.WordWrap
                font.weight: "DemiBold"
                color: StyleGlobalConsts.getTabbarSelectedTxtColor()
            }
        }

        GCSSeperator{
            id : dividerLineRectangle
            width: parent.width
            anchors.top: messageTitleRect.bottom
            anchors.topMargin:  messageTitleRect.height * 0.1
        }

        Rectangle{
            id: messageDescLabel
            width: parent.width * 0.9
            height: parent.height * 0.45
            anchors.top: dividerLineRectangle.bottom
            anchors.topMargin: messageTitleText.height * 0.2
            anchors.horizontalCenter: parent.horizontalCenter
            color : StyleGlobalConsts.getTransparentColor()
            TextEdit{
                id: messageDescTextE
                text: messageDescription
                width: messageDescLabel.width
                height: messageDescLabel.height
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.letterSpacing: 1
                font.weight: "Normal"
                anchors.left: messageDescLabel.left
                anchors.top: messageDescLabel.top
                anchors.topMargin: parent.height * 0.1
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                wrapMode: TextEdit.Wrap
                color: StyleGlobalConsts.getMsgBoxColor()
                selectByMouse:msgSelectByMouse
                visible: msgSelectByMouse
                enabled: msgSelectByMouse
                readOnly: msgSelectByMouse
            }
            Text{
                id: messageDescText
                text: messageDescription
                width: messageDescLabel.width
                height: messageDescLabel.height
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                anchors.left: messageDescLabel.left
                anchors.top: messageDescLabel.top
                anchors.topMargin: parent.height * 0.1
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                wrapMode: Text.WordWrap
                color: StyleGlobalConsts.getMsgBoxColor()
                visible: !msgSelectByMouse
                enabled: !msgSelectByMouse
            }
        }

        GenericRoundButton{
            id: okButton
            anchors.right: parent.right
            anchors.rightMargin: messageBoxRectangle.width * 0.05
            anchors.bottom: parent.bottom
            anchors.bottomMargin: messageBoxRectangle.height * 0.1
            isActive: true
            textBtn: LocalStrings.getLocalTextValue("ok")
            onClicked: {
                okButton.setActive(true)
                cancelButton.setActive(false)
                root.okButtonClickSignal()
            }
            Keys.onReleased: {
                if(event.key === Qt.Key_Return ||event.key === Qt.Key_Enter )
                {
                    root.okButtonClickSignal()
                }
            }
        }

        GenericRoundButton{
            id: cancelButton
            visible: false
            anchors.right: okButton.left
            anchors.rightMargin: okButton.height * 0.7
            anchors.bottom: parent.bottom
            anchors.bottomMargin: messageBoxRectangle.height * 0.1
            textBtn: LocalStrings.getLocalTextValue("cancel")
            onClicked: {
                okButton.setActive(false)
                cancelButton.setActive(true)
                root.cancelButtonClickSignal()

            }
        }
    }

    function hide()
    {
        root.visible = false
    }

    function show()
    {
        if(messageDetails === LocalStrings.getLocalTextValue("yes"))
        {
            root.visible = true
            okButton.textBtn = LocalStrings.getLocalTextValue("yes")
            okButton.visible = true
            cancelButton.textBtn = LocalStrings.getLocalTextValue("no")
            cancelButton.visible = true
            okButton.setActive(true)
            cancelButton.setActive(false)
        }
        else
        {
            okButton.textBtn = LocalStrings.getLocalTextValue("ok")
            cancelButton.visible = false
        }
        if(getCurrentViewName()=== LocalStrings.getLocalTextValue("navbarFLyViewTitle"))
        {
            root.visible = false
        }

        root.visible = true
        if(messageDetails === LocalStrings.getLocalTextValue("checksum"))
        {
            messageDescText.wrapMode = TextEdit.Wrap
        }
        if(messageDetails === LocalStrings.getLocalTextValue("planuploading")){
            root.visible = true
            okButton.textBtn = LocalStrings.getLocalTextValue("yes")
            cancelButton.textBtn = LocalStrings.getLocalTextValue("no")
            cancelButton.visible = true
            okButton.setActive(true)
            cancelButton.setActive(false)
        }
        if(messageDetails === LocalStrings.getLocalTextValue("selectLocation1"))
        {
            okButton.textBtn = LocalStrings.getLocalTextValue("cancel")
        }
        if((messageDetails === LocalStrings.getLocalTextValue("licenseIdFailed")) || (messageDetails === LocalStrings.getLocalTextValue("restartApplication")) || (messageDetails ===LocalStrings.getLocalTextValue("unSupportedVehicle1")))
        {
            root.closePolicy = Dialog.NoAutoClose
        }

        if(messageDetails === LocalStrings.getLocalTextValue("waitForAssets"))
        {
            okButton.visible = false
        }
    }
}
