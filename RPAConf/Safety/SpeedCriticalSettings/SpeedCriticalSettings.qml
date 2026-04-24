import QtQuick 2.0
import QtQuick.Controls 2.5
import QtQuick.Dialogs 1.2
import safetyLib 1.0
import ReadDatabaseLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import UIUpdaterLib 1.0
import QtGraphicalEffects 1.12
import MainWindowGlobalContextLib 1.0
import SetFlightParametersLib 1.0
import "../../../GenericComp"
import "../../../"
Rectangle{
    id: speedCriticalItem
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 0.5
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    enabled: false

    property bool loiterSpeedBool: false;
    property int loiterSpeed;
    property int wpNavSpeedUP;
    property int wpNavSpeedDN;
    property int rtlSpeed;
    property int pilotSpeedUP;
    property int pilotSpeedDN;

    ReadDatabase
    {
        id: readdata
    }
    SafetyController{
        id: safetyController
    }
    SetFlightParameters
    {
        id : serialParamSettings
    }
    Connections{
        target: MySerialPort
        onParamDownloadSuccessfully:{
            readSpeedParam()
        }
    }


    function refresh(){
        readSpeedParam()
    }

    function readSpeedParam(){
        readdata.readFromDatabase("LOIT_SPEED");
        loiterSpeed = readdata.getParamValue()
        loitSpeedRect.textBoxText = loiterSpeed

        readdata.readFromDatabase("WPNAV_SPEED_UP");
        wpNavSpeedUP = readdata.getParamValue()
        wpNavSpeedUpRect.textBoxText = wpNavSpeedUP

        readdata.readFromDatabase("WPNAV_SPEED_DN");
        wpNavSpeedDN = readdata.getParamValue()
        wpNavSpeedDnRect.textBoxText = wpNavSpeedDN

        readdata.readFromDatabase("RTL_SPEED");
        rtlSpeed = readdata.getParamValue()
        rtlSpeedRect.textBoxText = rtlSpeed

        readdata.readFromDatabase("PILOT_SPEED_UP");
        pilotSpeedUP = readdata.getParamValue()
        pilotSpeedUPRect.textBoxText = pilotSpeedUP

        readdata.readFromDatabase("PILOT_SPEED_DN");
        pilotSpeedDN = readdata.getParamValue()
        pilotSpeedDNRect.textBoxText = pilotSpeedDN
    }

    MessageBox{
        id: floitSpeedMessage
        messageDescription: LocalStrings.getLocalTextValue("loiterSpeedMsg")
        onOkButtonClickSignal: {
            floitSpeedMessage.hide()
        }
    }
    MessageBox{
        id: wpSpeedupSpeedMessage
        messageDescription: LocalStrings.getLocalTextValue("wpSpeedupSpeed")
        onOkButtonClickSignal: {
            wpSpeedupSpeedMessage.hide()
        }
    }

    MessageBox{
        id: wpSpeedDnSpeedMessage
        messageDescription: LocalStrings.getLocalTextValue("wpSpeedDnSpeed")
        onOkButtonClickSignal: {
            wpSpeedDnSpeedMessage.hide()
        }
    }
    MessageBox{
        id: rtlSpeedMessage
        messageDescription: LocalStrings.getLocalTextValue("rtlSpeeds")
        onOkButtonClickSignal: {
            rtlSpeedMessage.hide()
        }
    }
    MessageBox{
        id: pilotUpSpeedMessage
        messageDescription: LocalStrings.getLocalTextValue("pilotSpeedsUp")
        onOkButtonClickSignal: {
            pilotUpSpeedMessage.hide()
        }
    }
    MessageBox{
        id: pilotDnSpeedMessage
        messageDescription: LocalStrings.getLocalTextValue("pilotSpeedsDn")
        onOkButtonClickSignal: {
            pilotDnSpeedMessage.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDescription: LocalStrings.getLocalTextValue("serialPortNotConnect")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    MessageBox{
        id: paramSentMessage
        messageDescription:LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            paramSentMessage.hide()
        }
    }

    function criticalSpeedUpdateParam(){
        if (MySerialPort.isSerialPortOpen()) {
            if(loitSpeedRect.textBoxText >= 20 && loitSpeedRect.textBoxText <= 3500)
            {
                loiterSpeedBool = true;
                safetyController.loiterSpeed(loitSpeedRect.textBoxText)
            }
            else{
                floitSpeedMessage.open();
                loitSpeedRect.textBoxText= ""
                return
            }

            if(wpNavSpeedUpRect.textBoxText >= 10 && wpNavSpeedUpRect.textBoxText <= 1000)
            {
                serialParamSettings.wpSpeedUp(wpNavSpeedUpRect.textBoxText)
            }
            else{
                wpSpeedupSpeedMessage.open();
                wpNavSpeedUpRect.textBoxText= ""
                return
            }


            if(wpNavSpeedDnRect.textBoxText >= 10 && wpNavSpeedDnRect.textBoxText <= 500)
            {
                serialParamSettings.wpSpeedDwn(wpNavSpeedDnRect.textBoxText)
            }
            else{
                wpSpeedDnSpeedMessage.open();
                wpNavSpeedDnRect.textBoxText= ""
                return
            }

            if(rtlSpeedRect.textBoxText >= 0 && rtlSpeedRect.textBoxText <= 2000 && rtlSpeedRect.textBoxText != "")
            {
                serialParamSettings.rtlSpeed(rtlSpeedRect.textBoxText)
            }
            else{
                rtlSpeedMessage.open();
                rtlSpeedRect.textBoxText= ""
                return
            }

            if(pilotSpeedUPRect.textBoxText >= 50 && pilotSpeedUPRect.textBoxText <= 500)
            {
                serialParamSettings.pilotSpeedUP(pilotSpeedUPRect.textBoxText)
            }
            else{
                pilotUpSpeedMessage.open();
                pilotSpeedUPRect.textBoxText= ""
                return
            }

            if(pilotSpeedDNRect.textBoxText >= 50 && pilotSpeedDNRect.textBoxText <= 500)
            {
                serialParamSettings.pilotSpeedDwn(pilotSpeedDNRect.textBoxText)
            }
            else{
                pilotDnSpeedMessage.open();
                pilotSpeedDNRect.textBoxText= ""
                return
            }
            paramSentMessage.open()
        }
        else{
            serialPortNotConnectedMessage.open();
        }
    }

    Rectangle{
        id: speedCritRect
        visible: true
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height:StyleGlobalConsts.getRectHeight() * 0.5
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
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color: StyleGlobalConsts.redColor()
        }

        GenericRectangle{
            id: loitSpeedRect
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            anchors.top: parametersEnableNote.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.06
            textBoxTitle:LocalStrings.getLocalTextValue("loitSpeed")
            textBoxRange:LocalStrings.getLocalTextValue("min20-3500")
            textBoxUnit: LocalStrings.getLocalTextValue("cmpersec")
            validator: IntValidator{bottom: 20;top: 3500;}
        }

        GenericRectangle{
            id: wpNavSpeedUpRect
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: loitSpeedRect.verticalCenter
            textBoxTitle:LocalStrings.getLocalTextValue("wpNavspeedUp")
            textBoxRange:LocalStrings.getLocalTextValue("min10_1000")
            textBoxUnit: LocalStrings.getLocalTextValue("cmpersec")
            validator: IntValidator{bottom: 10;top: 1000;}
        }

        GenericRectangle{
            id: wpNavSpeedDnRect
            anchors.right: parent.right
            anchors.rightMargin:parent.width*0.062
            anchors.verticalCenter: wpNavSpeedUpRect.verticalCenter
            textBoxTitle:LocalStrings.getLocalTextValue("wpNavspeedDn")
            textBoxRange:LocalStrings.getLocalTextValue("min10-500")
            textBoxUnit: LocalStrings.getLocalTextValue("cmpersec")
            validator: IntValidator{bottom: 10;top: 500;}
        }

        GenericRectangle{
            id: rtlSpeedRect
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            anchors.top: loitSpeedRect.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.08
            textBoxTitle:LocalStrings.getLocalTextValue("rtlSPeed")
            textBoxRange:LocalStrings.getLocalTextValue("min0-2000")
            textBoxUnit: LocalStrings.getLocalTextValue("cmpersec")
            validator: IntValidator{bottom: 0;top: 2000;}
        }

        GenericRectangle{
            id: pilotSpeedUPRect
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: rtlSpeedRect.verticalCenter
            textBoxTitle:LocalStrings.getLocalTextValue("pilotSpeedUp")
            textBoxRange:LocalStrings.getLocalTextValue("min50-500")
            textBoxUnit: LocalStrings.getLocalTextValue("cmpersec")
            validator: IntValidator{bottom: 50;top: 500;}
        }

        GenericRectangle{
            id: pilotSpeedDNRect
            anchors.right: parent.right
            anchors.rightMargin:parent.width*0.062
            anchors.verticalCenter: pilotSpeedUPRect.verticalCenter
            textBoxTitle:LocalStrings.getLocalTextValue("pilotSpeedDn")
            textBoxRange:LocalStrings.getLocalTextValue("min50-500")
            textBoxUnit: LocalStrings.getLocalTextValue("cmpersec")
            validator: IntValidator{bottom: 50;top: 500;}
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
            onClicked: {
                criticalSpeedUpdateParam()
            }
        }
    }
}
