import QtQuick 2.0
import QtQuick.Controls 2.5
import SensorComponentControllerLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import "../../../GenericComp"
import "../../../"
import GCSLogsLib 1.0
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import MainWindowGlobalContextLib 1.0
import QtQuick 2.12
import QtQuick.Window 2.2

Dialog {
    id: pressureCalItem
    objectName: LocalStrings.getLocalTextValue("pressureCalibrationWindow")
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    width: StyleGlobalConsts.windowWidth()//*0.95
    height:StyleGlobalConsts.windowHeight()//*0.91
    closePolicy: Popup.NoAutoClose
    anchors.centerIn: ApplicationWindow.overlay
    background: Rectangle{
        anchors.fill: parent
        color: StyleGlobalConsts.getTransparentColor()
    }

    function show() {
        pressureCalItem.visible = true
        statusColumn.visible =false
    }
    function hide()
    {
        pressureCalItem.visible = false
    }

    property int imageChanger :0
    property string calibrateText: LocalStrings.getLocalTextValue("pressureCalibrate")
    property string t: objectName

    SensorComponentController{
        id:                         controller
        statusLog:                  statusLog

        onWaitingForCancelChanged: {
            if (controller.waitingForCancel) {
                statusLog.text = LocalStrings.getLocalTextValue("statusLog")
            }
        }

        onCalibrationComplete: {
            switch (calType) {
            case SensorComponentController.CalTypeAccel:
                statusLog.text = LocalStrings.getLocalTextValue("aceelCompleteMessage")
                break
            case SensorComponentController.CalTypeOffboardCompass:
                statusLog.text = LocalStrings.getLocalTextValue("compassCompleteMessage")
                break
            case SensorComponentController.CalTypeOnboardCompass:
                statusLog.text  = LocalStrings.getLocalTextValue("calibrationCompleted")
                break
            }
        }
    }

    function prssurValue(){
        controller.calibratePressure()
    }


    Rectangle
    {
        id: pressureCalRect
        visible: true
        height: StyleGlobalConsts.getRectHeight() *0.38
        width: StyleGlobalConsts.getRectWidth() * 0.854
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.left: parent.left
        anchors.leftMargin: width * 0.89
        anchors.top: parent.top
        anchors.topMargin: height*0.84
        radius:7

        Rectangle{
            id:headAccRec
            width:parent.width
            height:parent.height *0.16
            radius:7
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            Label{
                id:lbl
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: parent.width * 0.05
                text: LocalStrings.getLocalTextValue("prsrCalib")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize:  StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTabbarSelectedTxtColor()
            }
        }
        GCSSeperator{
            id:acclDivdr
            width:parent.width
            anchors.top:headAccRec.bottom
        }

        ScrollView {
            id: frame1
            clip: true
            visible: true
            width: parent.width
            height: pressureCalItem.height * 0.13
            anchors.top: acclDivdr.bottom
            ScrollBar.vertical.policy: ScrollBar.AlwaysOff
            anchors.topMargin: parent.height*0.08
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.05
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: parent.height*0.18

            Column{
                id: statusColumn
                anchors.fill: parent
                spacing: statusColumn.children.length <= 9 ? StyleGlobalConsts.getSmallLabelPixelSize()*0.94 : StyleGlobalConsts.getSmallLabelPixelSize()*0.901
                visible: false
                Image {
                    id: statusCheckImage
                    width: StyleGlobalConsts.windowHeight() * 0.02
                    height: width
                    source:""
                    opacity: 1.0
                    fillMode: Image.PreserveAspectFit
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowWidth() * 0.01
                }
                function createImageFromSource(source) {
                    var image = Qt.createQmlObject('import QtQuick 2.12; Image {}', statusColumn);
                    image.source = source;
                    return image;
                }

            }
            TextArea {
                id: statusLog
                enabled: false
                height: StyleGlobalConsts.getRectHeight() * 0.3
                anchors.left: parent.left
                anchors.leftMargin: statusColumn.visible === true ? parent.width* 0.001 : 0
                anchors.top: parent.top
                textMargin: StyleGlobalConsts.getSmallLabelPixelSize()* 2.1
                wrapMode: Text.Wrap
                text:""
                color: StyleGlobalConsts.getTabbarSelectedTxtColor()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize() * 0.94
                font.weight: "Normal"
                cursorPosition: length - 1
            }
        }

        GenericRoundButton{
            id:okButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.037
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.037
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("ok")
            onClicked:{
                pressureCalItem.hide()
            }
        }
    }

    Connections{
        target: controller
        onPressureCalCompletedSignal : {
            calibrationLabelText.text = LocalStrings.getLocalTextValue("pressureCalReady")
            calibrationLabelText.color = StyleGlobalConsts.getThemeColor()
            statusColumn.visible =true
            var path= "qrc:/assets/statusCheck.png"
            var newImage = statusColumn.createImageFromSource(path);
            newImage.width = statusCheckImage.width;
            newImage.height = statusCheckImage.height;
        }
        onUpdatePressrImage : {
            statusColumn.visible =true
            var path= "qrc:/assets/statusCheck.png"
            var newImage = statusColumn.createImageFromSource(path);
            newImage.width = statusCheckImage.width;
            newImage.height = statusCheckImage.height;
        }
    }
}

