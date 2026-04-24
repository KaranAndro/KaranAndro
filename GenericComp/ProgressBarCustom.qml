import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import QtQuick.Dialogs 1.1

import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0

Dialog{
    id: progressbar
    modal: true
    focus: true
    width: StyleGlobalConsts.windowWidth() * 0.6
    height: StyleGlobalConsts.windowHeight() * 0.25
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    anchors.centerIn: parent
    background: Rectangle
    {
        color :StyleGlobalConsts.getBackgroundPrimaryColor()
        radius: 7
    }

    property real progress: 0
    property real progress_old: 0
    property var callAfterComplete : onCompleteProgress
    property var callAfterTimeOut : onTimeOutProcess
    property var updateProgress : onUpdate
    property var cancelButton: onCancel
    property bool show : visible
    property string description: ""
    property int updateInterval: 1000
    property string primaryButtonTextValue: LocalStrings.getLocalTextValue("cancel")

    Timer{
        id: timerUPdateProgress
        interval: updateInterval
        running: false
        repeat: true
        onTriggered: {
            progress = updateProgress()
            if(progress>100)
                progress = 100
            if(progress_old != progress)
            {
                progress_old = progress
                timerTimeOut.restart()
            }
            else
            {
                if(!timerTimeOut.running)
                    timerTimeOut.start()
            }
            if(progress >=100)
            {
                timerTimeOut.stop()
                timerUPdateProgress.stop()
                callAfterComplete()
            }
        }
    }

    Timer{
        id: timerTimeOut
        interval: 5000
        running: false
        repeat: false
        onTriggered: {
            timerTimeOut.stop()
            callAfterTimeOut()
        }
    }

    property int minimum: 0
    property int maximum: 100
    property int value: progress
    property color color: StyleGlobalConsts.getGenericProgresBarColor()

    clip: true
    Label {
        id: prgressBarDesc
        text: description
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getMessageBoxTextPixelSize()
        font.letterSpacing: 1
        anchors.top: parent.top
        anchors.topMargin: Qt.platform.os == "android" ? progerssRect.height * 0.15 : parent.height * 0.15
        anchors.horizontalCenter: parent.horizontalCenter
        Layout.fillWidth: true
        color: StyleGlobalConsts.getTextPrimaryColor()
        height: contentHeight
        width: progerssRect.width * 0.9
    }
    Rectangle {
        id: progerssRect
        x:parent.x
        y:parent.y
        anchors.bottom: primaryButton.top
        anchors.bottomMargin: Qt.platform.os == "android" ? progerssRect.height * 0.3 : progerssRect.height * 0.25
        anchors.centerIn: parent
        width: StyleGlobalConsts.windowWidth() * 0.2
        height: StyleGlobalConsts.windowHeight() * 0.02777
        clip: true
        color: StyleGlobalConsts.getPgressBarBckRecColor()

        Rectangle {
            id: highlight
            anchors.verticalCenter: parent.verticalCenter
            height: StyleGlobalConsts.windowHeight() * 0.02777
            clip: true
            Image {
                width: 130;
                height: progerssRect.height * 0.3
                fillMode: Image.Tile;
                anchors.fill: parent;
            }

            property int widthDest: ( ( progerssRect.width * ( value- minimum ) ) / ( maximum - minimum ) )
            width: highlight.widthDest
            Behavior on width {
                SmoothedAnimation {
                    velocity: 1200
                }
            }
            color: StyleGlobalConsts.getThemeColor()
        }
        Text {
            id: percentTxt
            anchors.left: progressbar.left
            anchors.right: progressbar.right
            text: Number(progress.toFixed(0))+"%"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            wrapMode: Text.WordWrap
            color: StyleGlobalConsts.getTextPrimaryColor()
        }
    }
    GenericRoundButton{
        id: primaryButton
        anchors.right: parent.right
        anchors.rightMargin: progressbar.width * 0.05
        anchors.bottom: parent.bottom
        anchors.bottomMargin: progressbar.height * 0.05
        isActive: true
        textBtn: primaryButtonTextValue
        onClicked: {
            end()
            cancelButton()
        }
    }

    function start()
    {
        timerUPdateProgress.start()
        progressbar.progress = 0
        progressbar.visible = true
    }

    function end()
    {
        timerUPdateProgress.stop()
        progressbar.progress = 0
        progressbar.visible = false
    }

    function onCompleteProgress()
    {
    }

    function onTimeOutProcess()
    {

    }

    function onUpdate()
    {

    }

    function onCancel()
    {

    }

}
