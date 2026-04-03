import QtQuick 2.0
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import LocalStringsLib 1.0
import SerialPortLib 1.0
import CameraGimbleControllerLib 1.0
import StyleGlobalConstsLib 1.0
import QtQuick.Dialogs 1.2
import QtMultimedia 5.4
import VideoManagerLib 1.0
import ReadDatabaseLib 1.0
import MavlinkAdapterLib 1.0
import SettingsHandlerLib 1.0
import MissionHelperLib 1.0
import "../../GenericComp"
import "../../"
import GCSLogsLib 1.0

Rectangle {
    id: cameraSettingsItem
    visible: true
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height:StyleGlobalConsts.getRectHeight() *0.73*0.9
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property int valcameraRelay;
    property int valcameraTriggerType;
    property int valcameraServoOff;
    property int valcameraServoOn;
    property int valcameraTriggerDistance;
    property int valcameraTriggerDuration;
    property int cameraRelayPinNumber;
    property bool camParamCheck: true
    property int rcCamTrigger
    property int auxCamTrigger



    ReadDatabase
    {
        id: readdata
    }

    function camSettingParamtr(){

        generalSettingsMessage.messageDescription = LocalStrings.getLocalTextValue("cameraInformationMsg")
        generalSettingsMessage.show()
        var camParamCheck = true
        valcameraRelay = CameraGimbleController.getCameraRelay()
        cameraRelayCombobox.currentIndex = valcameraRelay

        valcameraTriggerType= CameraGimbleController.getCameraTriggerType()
        cameraTriggerTypeCombobox.currentIndex = valcameraTriggerType

        servoAuxCombobox.currentIndex = CameraGimbleController.getAuxPinFunction() - 9
        rcChannelCombobox.currentIndex =  CameraGimbleController.getCamTriggRcChannel() - 5

        valcameraServoOn = CameraGimbleController.getCameraServoOn()
        cameraServoOnTextEdit.textBoxText = valcameraServoOn;

        valcameraServoOff = CameraGimbleController.getCameraServoOff()
        cameraServoOffTextEdit.textBoxText = valcameraServoOff;

        valcameraTriggerDistance = CameraGimbleController.getCameratriggerDistance()
        cameraTriggerDistanceTextEdit.textBoxText = valcameraTriggerDistance;

        valcameraTriggerDuration = CameraGimbleController.getCameratriggerDuration()
        cameraDurationTextEdit.textBoxText = valcameraTriggerDuration;

        cameraRelayPinNumber = CameraGimbleController.getCamRelayPin()
        cameraRelayPinText.textBoxText = cameraRelayPinNumber

        return camParamCheck
    }

    function refresh(){
        camSettingParamtr()

    }

    function updateData(){
        if(MySerialPort.isSerialPortOpen())
        {
            camParamCheck = true

            if(cameraServoOffTextEdit.textBoxText >= 1000 && cameraServoOffTextEdit.textBoxText <= 2000)
            {
                valcameraServoOff = cameraServoOffTextEdit.textBoxText
            }
            else{
                camParamCheck = false
                cameraServoOffMessage.open();
                return
            }

            if(cameraServoOnTextEdit.textBoxText >= 1000 && cameraServoOnTextEdit.textBoxText <= 2000)
            {
                valcameraServoOn = cameraServoOnTextEdit.textBoxText
            }
            else{
                camParamCheck = false
                cameraServoOnMessage.open();
                return
            }

            if(cameraTriggerDistanceTextEdit.textBoxText >= 0 && cameraTriggerDistanceTextEdit.textBoxText <= 1000)
            {
                valcameraTriggerDistance = cameraTriggerDistanceTextEdit.textBoxText
            }
            else{
                camParamCheck = false
                cameraTriggerDistanceMessage.open();
                return
            }

            if(cameraDurationTextEdit.textBoxText >= 0 && cameraDurationTextEdit.textBoxText <= 50)
            {
                valcameraTriggerDuration = cameraDurationTextEdit.textBoxText
            }
            else{
                camParamCheck = false
                cameraDurationMessage.open();
                return
            }

            if(cameraRelayPinText.textBoxText >= 0 && cameraRelayPinText.textBoxText <= 50)
            {
                valcameraRelay = cameraRelayPinText.textBoxText
            }
            else{
                camParamCheck = false
                cameraRelatPinMessage.open();
                return
            }

            valcameraRelay = cameraRelayCombobox.currentIndex
            valcameraTriggerType = cameraTriggerTypeCombobox.currentIndex

            if(camParamCheck === true){

                valcameraRelay = cameraRelayCombobox.currentIndex
                valcameraTriggerType = cameraTriggerTypeCombobox.currentIndex
                CameraGimbleController.setCameraRelay(valcameraRelay)
                CameraGimbleController.setCameraTriggerType(valcameraTriggerType)
                CameraGimbleController.setCameraServoOff(valcameraServoOff)
                CameraGimbleController.setCameraServoOn(valcameraServoOn)
                CameraGimbleController.setCameratriggerDistance(valcameraTriggerDistance)
                CameraGimbleController.setCameratriggerDuration(valcameraTriggerDuration)
                cameraRelayPinNumber =  cameraRelayPinText.textBoxText
                CameraGimbleController.setCamRelayPin(cameraRelayPinNumber)
                CameraGimbleController.sendRCchannForCameraTrigg(rcCamTrigger)
                CameraGimbleController.sendAuxPinForCameraTrigg(auxCamTrigger)
                cameraSettingsMessage.open();
            }
        }
        else{
            serialPortNotConnectedMessage.open();
        }
    }

    MessageBox{
        id: cameraSettingsMessage
        anchors.centerIn: parent
        messageDescription:LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            cameraSettingsMessage.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        anchors.centerIn: parent
        messageDescription: LocalStrings.getLocalTextValue("conecSeriPor")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }


    MessageBox{
        id: cameraServoOffMessage
        messageDescription: LocalStrings.getLocalTextValue("cameraServoOff")
        onOkButtonClickSignal: {
            cameraServoOffMessage.hide()
        }
    }

    MessageBox{
        id: cameraServoOnMessage
        messageDescription:LocalStrings.getLocalTextValue("cameraServoOn")
        onOkButtonClickSignal: {
            cameraServoOnMessage.hide()
        }
    }

    MessageBox{
        id: cameraTriggerDistanceMessage
        messageDescription: LocalStrings.getLocalTextValue("cameraTriggerDistance")
        onOkButtonClickSignal: {
            cameraTriggerDistanceMessage.hide()
        }
    }

    MessageBox{
        id: cameraDurationMessage
        messageDescription: LocalStrings.getLocalTextValue("cameraTriggerDuration")
        onOkButtonClickSignal: {
            cameraDurationMessage.hide()
        }
    }

    MessageBox{
        id: cameraRelatPinMessage
        messageDescription: LocalStrings.getLocalTextValue("cameraRelay")
        onOkButtonClickSignal: {
            cameraRelatPinMessage.hide()
        }
    }

    MessageBox{
        id: generalSettingsMessage
        messageDescription: LocalStrings.getLocalTextValue("paramUpdate")
        onOkButtonClickSignal: {
            generalSettingsMessage.hide()
        }
    }

    Rectangle{
        id: cameraSettingsMainRect
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height:StyleGlobalConsts.getRectHeight() *0.73*0.9
        color:StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.top: cameraSettingsItem.top
        property real rectWidth: (cameraSettingsMainRect.width)/3
        z:1
        radius:8


        GenericComboBox{
            id: cameraRelayCombobox
            anchors.left: parent.left
            anchors.leftMargin: cameraSettingsMainRect.width*0.062
            anchors.top: cameraSettingsMainRect.top
            anchors.topMargin: cameraSettingsMainRect.height*0.17
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            titleText: LocalStrings.getLocalTextValue("camRelay")
            model: [LocalStrings.getLocalTextValue("low"),
                LocalStrings.getLocalTextValue("high")]
        }

        Label{
            id:rebootLabel
            anchors.left: cameraRelayCombobox.left
            anchors.top: cameraRelayCombobox.bottom
            anchors.topMargin: cameraRelayCombobox.height * 0.1
            text: LocalStrings.getLocalTextValue("rebootReq")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
            color: StyleGlobalConsts.redColor()
        }

        GenericRectangle{
            id:cameraServoOnTextEdit
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: cameraSettingsMainRect.top
            anchors.topMargin: cameraSettingsMainRect.height*0.17
            textBoxText: ""
            textBoxTitle: LocalStrings.getLocalTextValue("camServoOn")
            textBoxUnit: LocalStrings.getLocalTextValue("pwm")
            textBoxRange:  LocalStrings.getLocalTextValue("minPWMrange")
        }


        GenericRectangle{
            id:cameraServoOffTextEdit
            anchors.right: parent.right
            anchors.rightMargin: cameraSettingsMainRect.width*0.062
            anchors.top: cameraSettingsMainRect.top
            anchors.topMargin: cameraSettingsMainRect.height*0.17
            textBoxText: ""
            textBoxTitle: LocalStrings.getLocalTextValue("camServoOff")
            textBoxUnit: LocalStrings.getLocalTextValue("pwm")
            textBoxRange: LocalStrings.getLocalTextValue("minPWMrange")
        }

        GenericComboBox{
            id: cameraTriggerTypeCombobox
            anchors.left: parent.left
            anchors.leftMargin: cameraSettingsMainRect.width*0.062
            anchors.top: cameraRelayCombobox.bottom
            anchors.topMargin: cameraSettingsMainRect.height*0.165
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            titleText:  LocalStrings.getLocalTextValue("camTrig")
            model: [LocalStrings.getLocalTextValue("serv"),
                LocalStrings.getLocalTextValue("relay")]
        }

        Label{
            id:rebootLabel1
            anchors.left: cameraTriggerTypeCombobox.left
            anchors.top: cameraTriggerTypeCombobox.bottom
            anchors.topMargin: cameraTriggerTypeCombobox.height * 0.1
            text: LocalStrings.getLocalTextValue("rebootReq")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
            color: StyleGlobalConsts.redColor()
        }

        GenericRectangle{
            id:cameraTriggerDistanceTextEdit
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: cameraRelayCombobox.bottom
            anchors.topMargin: cameraSettingsMainRect.height*0.165
            textBoxText: ""
            textBoxTitle: LocalStrings.getLocalTextValue("camTrigDist")
            textBoxUnit: LocalStrings.getLocalTextValue("meter")
            textBoxRange: LocalStrings.getLocalTextValue("maxPWMrange")
        }

        GenericRectangle{
            id:cameraDurationTextEdit
            anchors.right: parent.right
            anchors.rightMargin: cameraSettingsMainRect.width*0.062
            anchors.top: cameraRelayCombobox.bottom
            anchors.topMargin: cameraSettingsMainRect.height*0.165
            textBoxText: ""
            textBoxTitle: LocalStrings.getLocalTextValue("camTrigDur")
            textBoxUnit: LocalStrings.getLocalTextValue("decisec")
            textBoxRange: LocalStrings.getLocalTextValue("min0to50")
        }

        GenericRectangle{
            id:cameraRelayPinText
            anchors.left: parent.left
            anchors.leftMargin: cameraSettingsMainRect.width*0.062
            anchors.top: cameraTriggerTypeCombobox.bottom
            anchors.topMargin:cameraSettingsMainRect.height*0.165
            textBoxText: ""
            textBoxTitle: LocalStrings.getLocalTextValue("camRelayPin")
            textBoxRange: LocalStrings.getLocalTextValue("min0to50")
        }

        GenericComboBox {
            id : rcChannelCombobox
            model: [LocalStrings.getLocalTextValue("chan5"),
                LocalStrings.getLocalTextValue("chan6"),
                LocalStrings.getLocalTextValue("chan7"),
                LocalStrings.getLocalTextValue("chan8"),
                LocalStrings.getLocalTextValue("chan9"),
                LocalStrings.getLocalTextValue("chan10"),
                LocalStrings.getLocalTextValue("chan11"),
                LocalStrings.getLocalTextValue("chan12"),
                LocalStrings.getLocalTextValue("chan13"),
                LocalStrings.getLocalTextValue("chan14"),
                LocalStrings.getLocalTextValue("chan15"),
                LocalStrings.getLocalTextValue("chan16")]
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: cameraTriggerDistanceTextEdit.bottom
            anchors.topMargin: cameraSettingsMainRect.height*0.165
            titleText: LocalStrings.getLocalTextValue("rcChannel")
            onCurrentIndexChanged: {
                rcCamTrigger = rcChannelCombobox.currentIndex + 5
            }
        }

        GenericComboBox {
            id : servoAuxCombobox
            model: [LocalStrings.getLocalTextValue("aux1"),
                LocalStrings.getLocalTextValue("aux2"),
                LocalStrings.getLocalTextValue("aux3"),
                LocalStrings.getLocalTextValue("aux4"),
                LocalStrings.getLocalTextValue("aux5"),
                LocalStrings.getLocalTextValue("aux6")]
            anchors.right: parent.right
            anchors.rightMargin: cameraSettingsMainRect.width*0.062
            anchors.top: cameraDurationTextEdit.bottom
            anchors.topMargin: cameraSettingsMainRect.height*0.165
            titleText: LocalStrings.getLocalTextValue("auxilaryPin")
            onCurrentIndexChanged: {
                auxCamTrigger = servoAuxCombobox.currentIndex + 9;
            }
        }

        GenericRoundButton{
            id: updateButton
            anchors.bottom:  parent.bottom
            anchors.bottomMargin: cameraSettingsMainRect.height * 0.17
            anchors.right: parent.right
            anchors.rightMargin: cameraSettingsMainRect.width*0.062
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("update")
            onClicked: {
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkUpdtBtnTigGibl"))
                updateData()
            }
        }
    }
}
