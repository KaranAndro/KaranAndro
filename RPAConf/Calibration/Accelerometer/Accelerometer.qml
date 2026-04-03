import QtQuick 2.0
import SensorComponentControllerLib 1.0
import QtQuick.Controls 2.12
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import QtQuick.Layouts 1.12
import QtQuick.Dialogs 1.2
import "./../"
import "././"
import "../../../GenericComp"
import QtQuick.Particles 2.0
import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12
import MainWindowGlobalContextLib 1.0
import QtQuick.Dialogs 1.1

Dialog{
    id: accelCalItem
    visible:false
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    objectName: qsTr("AccelCalWindow")
    anchors.centerIn: ApplicationWindow.overlay
    background:Rectangle {
        anchors.fill: parent
        color: StyleGlobalConsts.getTransparentColor()
    }

    function acceleroShow(){
        accelCalItem.visible = true
        statusColumn.visible =false
        statusLog.text = LocalStrings.getLocalTextValue("accelHelp")
        imuGraphicsImage.source = ""
        nextButton.setActive(true)
        cancelButton.setActive(false)
        refresh()
        navBarObj.enabled = false
        tabbarComponent.enabled = false
        settingsWindow.enabled = false
    }

    function accleroHide(){
        accelCalItem.visible = false
         navBarObj.enabled = true
        tabbarComponent.enabled = true
        settingsWindow.enabled = true

    }


    Rectangle {
        id: accelCalItem1
        objectName: qsTr("AccelCalWindow")
        height: StyleGlobalConsts.getRectHeight() *0.6*0.891
        width: StyleGlobalConsts.getRectWidth() * 0.8
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.left: parent.left
        anchors.leftMargin: width * 0.97
        anchors.top: parent.top
        anchors.topMargin: height*0.54
        radius: 7

        property string calibrateText: LocalStrings.getLocalTextValue("accelHelp")
        readonly property string gyroHelp: LocalStrings.getLocalTextValue("gyroHelp")
        readonly property string accelHelp: LocalStrings.getLocalTextValue("accelHelp")

        readonly property int calTypeCompass:  1   ///< Calibrate compass
        readonly property int calTypeAccel:    2   ///< Calibrate accel
        readonly property int calTypeSet:      3   ///< Set orientations only
        property int imageChanger :0

        SensorComponentController{
            id:                         controller
            statusLog:                  statusLog
            nextButton:                 nextButton
            //  cancelButton:               cancelButton

            onWaitingForCancelChanged: {
                if (controller.waitingForCancel) {
                    statusLog.text =LocalStrings.getLocalTextValue("statusLog")
                    statusImage1.source = ""
                    statusColumn.visible =false
                }
            }

            onCalibrationComplete: {
                switch (calType) {
                case SensorComponentController.CalTypeAccel:
                    statusLog.text = LocalStrings.getLocalTextValue("accelCalReady")
                    statusColumn.visible =false
                    calibrationLabelText.text = LocalStrings.getLocalTextValue("aceelCompleteMessage")
                    calibrationLabelText.color = StyleGlobalConsts.getThemeColor()
                    imuGraphicsImage.source = ""
                    nextButton.textBtn = "Ok"
                    cancelButton.textBtn = LocalStrings.getLocalTextValue("reboot")
                    break
                case SensorComponentController.CalTypeOffboardCompass:
                    statusLog.text = LocalStrings.getLocalTextValue("compassCompleteMessage")
                    calibrationLabelText.text = LocalStrings.getLocalTextValue("compassCompleteMessage")
                    calibrationLabelText.color = StyleGlobalConsts.getThemeColor()
                    break
                case SensorComponentController.CalTypeOnboardCompass:
                    statusLog.text  = LocalStrings.getLocalTextValue("calibrationCompleted")
                    calibrationLabelText.text = LocalStrings.getLocalTextValue("calibrationCompleted")
                    calibrationLabelText.color = StyleGlobalConsts.getThemeColor()
                    break
                }

            }
        }

        function refresh() {
                if (controller.accelSetupNeeded == true) {
                    calibrationLabelText.text = LocalStrings.getLocalTextValue("accelCalReq")
                    calibrationLabelText.color = StyleGlobalConsts.redColor()
                }
                else{
                    calibrationLabelText.text = LocalStrings.getLocalTextValue("accelCalReady")
                    calibrationLabelText.color = StyleGlobalConsts.getTabbarSelectionColor()

                }
        }

        function refreshText()
        {
            statusLog.text = " "
        }

        Rectangle
        {
            id: accelCalRect
            visible: true
            height: StyleGlobalConsts.getRectHeight() *0.6*0.891
            width: StyleGlobalConsts.getRectWidth() * 0.8
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            radius: 7
            Label{
                id: calibrationLabelText
                width: accelCalRect.width * 0.80
                height: accelCalRect.width * 0.03
                text: LocalStrings.getLocalTextValue("accCalibration")
                anchors.left: parent.left
                anchors.leftMargin: StyleGlobalConsts.windowWidth() * 0.02
                anchors.top: parent.top
                anchors.topMargin: accelCalRect.width * 0.018
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize:  StyleGlobalConsts.getSmallLabelPixelSize()
                color:StyleGlobalConsts.getTabbarSelectedTxtColor()
            }

            GCSSeperator {
                id:menuSeparatorscompass
                anchors.top: parent.top
                anchors.topMargin: Qt.platform.os === "android" ? parent.width * 0.1 : accelCalRect.width * 0.062
                width: parent.width
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            Rectangle
            {
                id: scrollCalRect
                visible: true
                height: StyleGlobalConsts.getRectHeight() *0.3*0.87
                width: StyleGlobalConsts.getRectWidth() * 0.8
                color: StyleGlobalConsts.getTransparentColor()
                anchors.top:menuSeparatorscompass.bottom
                ScrollView {
                    id: frame1
                    clip: true
                    visible: true
                    width: parent.width
                    height: accelCalRect.height * 0.53
                    anchors.top: parent.top
                    ScrollBar.vertical.policy: ScrollBar.AlwaysOff
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowWidth() * 0.024
                    Column {
                        id: statusColumn
                        height: StyleGlobalConsts.getRectHeight() * 0.3
                        width: frame1.width
                        spacing: statusColumn.children.length <= 11 ? StyleGlobalConsts.getSmallLabelPixelSize()*0.94 : StyleGlobalConsts.getSmallLabelPixelSize()*0.901
                        visible: false

                        function createImageFailedFromSource(source) {
                            var image = Qt.createQmlObject('import QtQuick 2.12; Image {}', statusColumn);
                            image.source = source;
                            return image;
                        }

                        function createImageFromSource(source) {
                            var image = Qt.createQmlObject('import QtQuick 2.12; Image {}', statusColumn);
                            image.source = source;
                            if (statusColumn.children.length > 2) {
                                var previousImage = statusColumn.children[statusColumn.children.length - 2];
                               if (previousImage && previousImage instanceof Image && previousImage.source !== "qrc:/assets/statusFailed.png"){
                                   previousImage.source = "qrc:/assets/statusCheck.png";
                                   previousImage.width = statusImage1.width;
                                   previousImage.height = statusImage1.height;
                               }
                            }
                            return image;
                        }
                        Image {
                            id: statusImage1
                            width: StyleGlobalConsts.windowHeight() * 0.02
                            height: width
                            source: ""
                            fillMode: Image.PreserveAspectFit
                            anchors.left: parent.left
                            anchors.leftMargin: StyleGlobalConsts.windowWidth() * 0.04
                        }
                    }

                    TextArea {
                        id: statusLog
                        enabled: false
                        height: StyleGlobalConsts.getRectHeight() * 0.32
                        width: frame1.width
                        anchors.left: parent.left
                        anchors.top: parent.top
                        wrapMode: Text.Wrap
                        text: LocalStrings.getLocalTextValue("accelHelp")
                        textMargin: StyleGlobalConsts.getSmallLabelPixelSize()* 2.12
                        color: StyleGlobalConsts.getTabbarSelectedTxtColor()
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize() * 0.94
                        font.weight: "Normal"
                        cursorPosition: length-1
                    }
                }
            }
            Rectangle
            {
                id: imuGraphicsRect
                visible: true
                height: StyleGlobalConsts.getRectHeight() *0.3*0.87
                width: StyleGlobalConsts.getRectWidth() * 0.32
                color: StyleGlobalConsts.getTransparentColor()
                anchors.top:menuSeparatorscompass.bottom
                anchors.topMargin: accelCalRect.height * 0.03
                anchors.right: parent.right
                Image {
                    id: imuGraphicsImage
                    width: StyleGlobalConsts.windowHeight() * 0.2
                    height: width
                    source: ""
                    fillMode: Image.PreserveAspectFit
                    anchors.centerIn: parent
                }
            }

        }
        GenericRoundButton{
            id: nextButton
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowWidth() * 0.023
            anchors.verticalCenter: cancelButton.verticalCenter
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("next")
            onClicked: {
                nextButton.setActive(true)
                cancelButton.setActive(false)
                if(nextButton.textBtn === LocalStrings.getLocalTextValue("next")){
                    controller.calibrateAccel()
                    controller.nextClicked()

                }
                else if(nextButton.textBtn === LocalStrings.getLocalTextValue("ok")){
                    accleroHide()
                    statusColumn.visible =false
                }

            }
        }
        GenericRoundButton{
            id: cancelButton
            visible: true
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.037
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowWidth() * 0.023
            isActive:true
            textBtn: LocalStrings.getLocalTextValue("cancel")
            onClicked: {
                nextButton.setActive(false)
                 cancelButton.setActive(true)
                if(cancelButton.textBtn === LocalStrings.getLocalTextValue("cancel"))
                {
                   accleroHide()
                    if(controller.calibrateAccel()){
                        controller.cancelCalibration()
                        calibrationLabelText.text = LocalStrings.getLocalTextValue("cancelAccCalibration")
                        calibrationLabelText.color = StyleGlobalConsts.redColor()
                    }
                }
                else if(cancelButton.textBtn === LocalStrings.getLocalTextValue("reboot")){
                    imageChanger = 0
                    controller.rebootVehicle()
                    calibrationLabelText.text = LocalStrings.getLocalTextValue("rebootVehicle")
                    calibrationLabelText.color = StyleGlobalConsts.getTextSecondaryColor()

                }
            }
        }
    }

    Connections{
        target: controller
        onAccelCalSuccessfullSignal:{
            calibrationLabelText.text = LocalStrings.getLocalTextValue("accelCalReady")
            calibrationLabelText.color = StyleGlobalConsts.getThemeColor()
        }
        onAccelCalCancelSignal:{
            calibrationLabelText.text = LocalStrings.getLocalTextValue("accCalibration")
            calibrationLabelText.color = StyleGlobalConsts.redColor()
        }
        onAccelCalFailedSignal:{
            calibrationLabelText.text = LocalStrings.getLocalTextValue("accCalibrationFail")
            calibrationLabelText.color = StyleGlobalConsts.redColor()
            statusColumn.visible =true
            var newImage = statusColumn.createImageFailedFromSource("qrc:/assets/statusFailed.png");
            newImage.width = statusImage1.width;
            newImage.height = statusImage1.height;
            newImage.fillMode = statusImage1.fillMode;
        }
        onAccelTextAppendSignal:{
            imageChanger++
        }

       onLeftStart: {
           statusColumn.visible =true
           var newImage = statusColumn.createImageFromSource("qrc:/assets/previousStaus.png");
           newImage.width = statusImage1.width;
           newImage.height = statusImage1.height;
       }
       onCalibrationFailed: {
           statusColumn.visible =true
           var newImage = statusColumn.createImageFailedFromSource("qrc:/assets/statusFailed.png");
           newImage.width = statusImage1.width;
           newImage.height = statusImage1.height;
           imuGraphicsImage.source = "qrc:/assets/HellaGCSTheme/vehicleCalibrationFailed.png"

       }
       onLevelMsgStart:{
          imuGraphicsImage.source =  "qrc:/assets/HellaGCSTheme/vehicleLevel.png"
       }
       onLeftMsgStart:{
          imuGraphicsImage.source = "qrc:/assets/HellaGCSTheme/vehicleLeft.png"
       }
       onRightMsgStart:{
          imuGraphicsImage.source = "qrc:/assets/HellaGCSTheme/vehicleRight.png"
       }
       onDownMsgStart:{
          imuGraphicsImage.source = "qrc:/assets/HellaGCSTheme/vehicleDown.png"
       }
       onUpMsgStart:{
           imuGraphicsImage.source = "qrc:/assets/HellaGCSTheme/vehicleUp.png"
       }
       onBackMsgStart:{
           imuGraphicsImage.source = "qrc:/assets/HellaGCSTheme/vehicleBack.png"
       }
       onEmptyImage:{
            imuGraphicsImage.source = ""
       }
    }
}
