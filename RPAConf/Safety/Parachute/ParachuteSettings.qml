import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.2
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.12
import ReadDatabaseLib 1.0
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import ParachuteSetupLib 1.0
import MainWindowGlobalContextLib 1.0
import "../../../GenericComp"
import "../../../"

Rectangle {
    id:parachuteSettingsWindows
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 0.525
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    enabled: false

    property int parachuteEnableVal;
    property int parachuteTypeVal;
    property bool servoOnBool: false;
    property bool servoOffBool: false;
    property bool maxAltBool: false;
    property bool paraDelayBool: false;
    property bool paraSinkRateBool: false;

    function refresh(){
        parachuteEnableVal = ParachuteSetup.getParachuteEnable()
        parachuteEnableVal === 1 ? parachuteEnableSwitch.checked = true : parachuteEnableSwitch.checked = false
        parachuteTypeVal = ParachuteSetup.getParachuteType()
        parachuteTypeVal === 10 ? parachuteTypeCombobox.currentIndex = 4 : parachuteTypeCombobox.currentIndex = parachuteTypeVal
        parachuteServoOnRect.textBoxText = ParachuteSetup.getParachuteServoPWMOn()
        parachuteServoOffRect.textBoxText = ParachuteSetup.getParachuteServoPWMOff()
        parachuteMinAltRect.textBoxText = ParachuteSetup.getParachuteMinimumAltitude()
        parachuteDelayRect.textBoxText = ParachuteSetup.getParachuteReleaseDelay()
        parachuteCrtSinkRateRect.textBoxText = ParachuteSetup.getParachuteCriticalSinkRate()
        updateButton.forceActiveFocus()
    }

    ReadDatabase{
        id: readData
    }

    MessageBox{
        id: parachuteMessage
        messageDescription: LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            parachuteMessage.hide()
        }
    }

    MessageBox{
        id: validationMessage
        onOkButtonClickSignal: {
            validationMessage.hide()
        }
    }

    MessageBox{
        id: parachuteServoOnMsg
        messageDescription: LocalStrings.getLocalTextValue("parachuteServoOnValueMsg")
        onOkButtonClickSignal: {
            parachuteServoOnMsg.hide()
        }
    }

    MessageBox{
        id: parachuteServoOffMsg
        messageDescription: LocalStrings.getLocalTextValue("parachuteServoOffValueMsg")
        onOkButtonClickSignal: {
            parachuteServoOffMsg.hide()
        }
    }

    MessageBox{
        id: parachuteMinAltMsg
        messageDescription: LocalStrings.getLocalTextValue("parachuteMinAltMsg")
        onOkButtonClickSignal: {
            parachuteMinAltMsg.hide()
        }
    }

    MessageBox{
        id: parachuteCrtSinkRateMsg
        messageDescription: LocalStrings.getLocalTextValue("parachuteCriticalSinkMsg")
        onOkButtonClickSignal: {
            parachuteCrtSinkRateMsg.hide()
        }
    }

    MessageBox{
        id: parachuteDelayMsg
        messageDescription: LocalStrings.getLocalTextValue("parachuteDelayMsg")
        onOkButtonClickSignal: {
            parachuteDelayMsg.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDetails: LocalStrings.getLocalTextValue("ok")
        messageDescription: LocalStrings.getLocalTextValue("serialPortNotConnected")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
            serialPortDialog.showSerialPort()

        }
        onCancelButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    function updateParam()
    {
        servoOnBool = false;
        servoOffBool = false;
        maxAltBool = false;
        paraDelayBool = false;
        paraSinkRateBool = false;

        if(MySerialPort.isSerialPortOpen())
        {
            if(parachuteServoOnRect.textBoxText >= 1000 && parachuteServoOnRect.textBoxText <= 2000 && parachuteServoOnRect.textBoxText.trim().length !== 0)
            {
                servoOnBool= true
            }
            else
            {
                parachuteServoOnRect.textBoxText = ""
                parachuteServoOnMsg.show()
                return
            }

            if(parachuteServoOffRect.textBoxText >= 1000 && parachuteServoOffRect.textBoxText <= 2000 && parachuteServoOffRect.textBoxText.trim().length !== 0)
            {
                servoOffBool= true
            }
            else
            {
                parachuteServoOffRect.textBoxText= ""
                parachuteServoOffMsg.show()
                return
            }

            if(parachuteMinAltRect.textBoxText >= 0 && parachuteMinAltRect.textBoxText <= 32000 && parachuteMinAltRect.textBoxText.trim().length !== 0)
            {
                maxAltBool= true
            }
            else
            {
                parachuteMinAltRect.textBoxText= ""
                parachuteMinAltMsg.show()
                return
            }

            if(parachuteDelayRect.textBoxText >= 0 && parachuteDelayRect.textBoxText <= 5000 && parachuteDelayRect.textBoxText.trim().length !== 0)
            {
                paraDelayBool= true
            }
            else
            {
                parachuteDelayRect.textBoxText= ""
                parachuteDelayMsg.show()
                return
            }

            if(parachuteCrtSinkRateRect.textBoxText >= 0 && parachuteCrtSinkRateRect.textBoxText <= 15 && parachuteCrtSinkRateRect.textBoxText.trim().length !== 0)
            {
                paraSinkRateBool= true
            }
            else
            {
                parachuteCrtSinkRateRect.textBoxText= ""
                parachuteCrtSinkRateMsg.show()
                return
            }
            if(servoOnBool && servoOffBool && maxAltBool && paraDelayBool && paraSinkRateBool)
            {
                ParachuteSetup.setParachuteEnable(parachuteEnableVal)
                parachuteTypeCombobox.currentIndex === 4 ? parachuteTypeVal = 10 : parachuteTypeVal = parachuteTypeCombobox.currentIndex
                ParachuteSetup.setParachuteType(parachuteTypeVal)
                ParachuteSetup.setParachuteServoPWMOn(parachuteServoOnRect.textBoxText)
                ParachuteSetup.setParachuteServoPWMOff(parachuteServoOffRect.textBoxText)
                ParachuteSetup.setParachuteMinimumAlitude(parachuteMinAltRect.textBoxText)
                ParachuteSetup.setParachuteReleaseDelay(parachuteDelayRect.textBoxText)
                ParachuteSetup.setParachuteCriticalSinkRate(parachuteCrtSinkRateRect.textBoxText)
                parachuteMessage.show()
            }
        }
        else{
            serialPortNotConnectedMessage.show()
        }
    }

    Rectangle{
        id: rect1
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() * 0.55
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1

        Label{
            id: parametersEnableNote
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            anchors.top: parent.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.068
            text: LocalStrings.getLocalTextValue("parametersSetByOEM")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
            color: StyleGlobalConsts.redColor()
        }

        Label{
            id: parachuteEnableLabel
            height: rect1.height * 0.05
            width: rect1.width * 0.3
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.062
            anchors.top: parent.top
            anchors.topMargin: Qt.platform.os == "android" ? rect1.height * 0.02 :  rect1.height * 0.315
            text: LocalStrings.getLocalTextValue("chuteEnabled")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: parachuteEnableSwitch
            anchors.left: parachuteEnableLabel.left
            anchors.leftMargin: Qt.platform.os == "android" ?  parachuteEnableLabel.width * 0.55 :  parachuteEnableLabel.width * 0.35
            anchors.verticalCenter: parachuteEnableLabel.verticalCenter
            onCheckedChanged: {
                if(parachuteEnableSwitch.checked === true)
                {
                    parachuteEnableVal = 1
                }
                else{
                    parachuteEnableVal = 0
                }
            }
        }

        GenericComboBox {
            id: parachuteTypeCombobox
            model: [ LocalStrings.getLocalTextValue("firstRelay"),
                LocalStrings.getLocalTextValue("secondRelay"),
                LocalStrings.getLocalTextValue("thirdRelay"),
                LocalStrings.getLocalTextValue("fourthRelay"),
                LocalStrings.getLocalTextValue("serv")]
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
            titleText:LocalStrings.getLocalTextValue("chuteType")
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.062
            anchors.top: parachuteEnableLabel.bottom
            anchors.topMargin: Qt.platform.os == "android" ? rect1.height * 0.02 :  rect1.height * 0.14
        }

        GenericRectangle{
            id: parachuteServoOnRect
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parachuteEnableLabel.bottom
            anchors.topMargin: Qt.platform.os == "android" ? rect1.height * 0.02 :  rect1.height * 0.14
            textBoxTitle: LocalStrings.getLocalTextValue("chuteServoOn")
            textBoxUnit: LocalStrings.getLocalTextValue("pwm")
            textBoxRange: LocalStrings.getLocalTextValue("minPWMrange")
            validator: IntValidator{bottom: 1000;top: 2000;}
        }

        GenericRectangle{
            id: parachuteServoOffRect
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.062
            anchors.top: parachuteEnableLabel.bottom
            anchors.topMargin: Qt.platform.os == "android" ? rect1.height * 0.02 :  rect1.height * 0.14
            textBoxTitle: LocalStrings.getLocalTextValue("chuteServoOff")
            textBoxUnit: LocalStrings.getLocalTextValue("pwm")
            textBoxRange: LocalStrings.getLocalTextValue("minPWMrange")
            validator: IntValidator{bottom: 1000;top: 2000;}
        }

        GenericRectangle{
            id: parachuteMinAltRect
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.062
            anchors.top: parachuteTypeCombobox.bottom
            anchors.topMargin: Qt.platform.os == "android" ? rect1.height * 0.02 :  rect1.height * 0.136
            textBoxTitle: LocalStrings.getLocalTextValue("chuteMinAlt")
            textBoxUnit: LocalStrings.getLocalTextValue("meters")
            textBoxRange: LocalStrings.getLocalTextValue("min0_32000")
            validator: IntValidator{bottom: 0;top: 32000;}
        }

        GenericRectangle{
            id: parachuteDelayRect
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parachuteServoOnRect.bottom
            anchors.topMargin: Qt.platform.os == "android" ? rect1.height * 0.02 :  rect1.height * 0.136
            textBoxTitle: LocalStrings.getLocalTextValue("chuteDelay")
            textBoxUnit: LocalStrings.getLocalTextValue("meterpersec")
            textBoxRange: LocalStrings.getLocalTextValue("min0_5000")
            validator: IntValidator{bottom: 0;top: 5000;}
        }

        GenericRectangle{
            id: parachuteCrtSinkRateRect
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.062
            anchors.top: parachuteServoOffRect.bottom
            anchors.topMargin: Qt.platform.os == "android" ? rect1.height * 0.02 :  rect1.height * 0.136
            textBoxTitle: LocalStrings.getLocalTextValue("chuteCrtSinkRate")
            textBoxUnit: LocalStrings.getLocalTextValue("mpersec")
            textBoxRange: LocalStrings.getLocalTextValue("min0_15")
            validator: IntValidator{bottom: 0;top: 15;}
        }

        GenericRoundButton{
            id: updateButton
            visible: false
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.068
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.075
            isActive:true
            textBtn: LocalStrings.getLocalTextValue("update")
            onClicked:
            {
                updateParam()
            }
        }
    }
}
