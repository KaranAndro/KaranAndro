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
import "../../../GenericComp"
import "../../../"

Rectangle{
    id: batteryFailsafeItem
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 0.96
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    enabled: false

    ReadDatabase
    {
        id: readdata
    }

    SafetyController{
        id: safetyController
    }

    property double  lowVtgThreshold;
    property double criticalVtgThreshold;
    property int lowMAHThreshold;
    property int criticalMAHThreshold;

    /*Failsafe Trigger property  */

    property int pwmThresholdVal;
    property int groundStationFailsafeIndex;
    property int throttleFailsafeIndex;
    property int rCMAP_THROTTLE
    property int lowVoltageTimer

    property int rcOffPwmValue
    property int rcOnPwmValue

    Timer{
        id: pwmUpdateTimer
        interval: 1000
        running: false
        repeat: true
        property int count: 0
        onTriggered: {
            rcOnPwmValue = UIUpdater.getRCPWMChannelValue(rCMAP_THROTTLE)
            setPwmthreshold. messageDescriptionPWM = rcOnPwmValue
        }
    }

    SetPWMTrimValue{
        id : setPwmthreshold
        messageDescription : rcOffPwmValue
        messageDescriptionPWM : rcOnPwmValue
        onOkButtonClickSignal: {
            if((rcOnPwmValue - rcOffPwmValue) >= 100){
                rcOffPwmValue = rcOffPwmValue + 10
                readdata.updateValueInDatabase("FS_THR_VALUE",rcOffPwmValue)
                pwmThresholdRect.textBoxText = rcOffPwmValue
                setPwmthreshold.hide()
            }
            else {
                pwmtrimmessage.messageDescription = LocalStrings.getLocalTextValue("setRcPwmValue")
                pwmtrimmessage.show()
            }
        }
        onCancelButtonClickSignal:{
            setPwmthreshold.hide()
            pwmtrimmessage.hide()
        }
    }

    function refresh() {
        readdata.readFromDatabase("BATT_FS_LOW_ACT");
        var batLAIndex=readdata.getParamValue();
        lowActionComboBox.currentIndex  = batLAIndex

        readdata.readFromDatabase("BATT_FS_CRT_ACT");
        var batCAIndex = readdata.getParamValue();
        criticalActionComboBox.currentIndex= batCAIndex

        readdata.readFromDatabase("BATT_LOW_VOLT");
        lowVtgThreshold = readdata.getParamValue()
        lowVtgThresholdRect.textBoxText = Math.round(lowVtgThreshold * 100) / 100;
        readdata.readFromDatabase("BATT_CRT_VOLT");
        criticalVtgThreshold = readdata.getParamValue()
        criticalVtgThresholdRect.textBoxText = Math.round(criticalVtgThreshold * 100) / 100;
        readdata.readFromDatabase("BATT_LOW_MAH");
        lowMAHThreshold = readdata.getParamValue();
        lowmAHThresholdRect.textBoxText = Math.round(lowMAHThreshold * 100) / 100;
        readdata.readFromDatabase("BATT_CRT_MAH");
        criticalMAHThreshold = readdata.getParamValue();
        criticalmAHThresholdRect.textBoxText = Math.round(criticalMAHThreshold * 100) / 100;

        /* Failsafe Trigger */
        readdata.readFromDatabase("FS_THR_VALUE");
        pwmThresholdVal = readdata.getParamValue().toFixed(2);
        pwmThresholdRect.textBoxText = pwmThresholdVal;

        readdata.readFromDatabase("RCMAP_THROTTLE")
        rCMAP_THROTTLE = readdata.getParamValue()

        readdata.readFromDatabase("FS_GCS_ENABLE");
        groundStationFailsafeIndex = readdata.getParamValue();
        groundStationFailsafeCombobox.currentIndex = groundStationFailsafeIndex;

        readdata.readFromDatabase("FS_THR_ENABLE");
        throttleFailsafeIndex = readdata.getParamValue();
        throttleFailsafeCombobox.currentIndex = throttleFailsafeIndex;

        readdata.readFromDatabase("BATT_LOW_TIMER");
        lowVoltageTimer = readdata.getParamValue().toFixed(4);
        lowVtgTimerRect.textBoxText = lowVoltageTimer;
    }

    MessageBox{
        id : pwmtrimmessage
        messageDescription: LocalStrings.getLocalTextValue("setPwmThresholdMessage")+' "'+LocalStrings.getLocalTextValue("ok")+'"'
        onOkButtonClickSignal: {
            rcOnPwmValue = UIUpdater.getRCPWMChannelValue(rCMAP_THROTTLE)
            pwmtrimmessage.hide()
            setPwmthreshold.messageDescription = rcOffPwmValue
            setPwmthreshold.show()
            pwmUpdateTimer.start()
        }
    }

    MessageBox{
        id : rcFailsafeMessage
        messageDescription: LocalStrings.getLocalTextValue("setPwmThresholdMessage")+' "'+LocalStrings.getLocalTextValue("ok")+'"'
        onOkButtonClickSignal: {
            rcOffPwmValue = UIUpdater.getRCPWMChannelValue(rCMAP_THROTTLE)
            pwmtrimmessage.messageDescription = LocalStrings.getLocalTextValue("rCTurnOffPWM") +  rcOffPwmValue + LocalStrings.getLocalTextValue("rcToTrimOnOffRangeMsg")
            rcFailsafeMessage.hide()
            pwmtrimmessage.show()
        }
    }

    MessageBox{
        id: lowVoltageTimerMsg
        messageDescription: LocalStrings.getLocalTextValue("lowVoltageTimerMsg")
        onOkButtonClickSignal: {
            lowVoltageTimerMsg.hide()
        }
    }

    function batteryFailsafeupdateParam() {
        if (MySerialPort.isSerialPortOpen()) {
            if (lowVtgThresholdRect.textBoxText && criticalVtgThresholdRect.textBoxText && lowmAHThresholdRect.textBoxText && lowVtgTimerRect.textBoxText) {
                if (pwmThresholdRect.textBoxText >= 925 && pwmThresholdRect.textBoxText <= 1100) {
                    /*battery Failsafe*/
                    lowVtgThreshold = lowVtgThresholdRect.textBoxText
                    lowVtgThresholdRect.textBoxText = lowVtgThreshold.toFixed(1)
                    criticalVtgThreshold = criticalVtgThresholdRect.textBoxText
                    criticalVtgThresholdRect.textBoxText = criticalVtgThreshold.toFixed(1)
                    lowMAHThreshold = lowmAHThresholdRect.textBoxText
                    criticalMAHThreshold = criticalmAHThresholdRect.textBoxText

                    safetyController.battery1FailSafeTriggers(lowActionComboBox.currentIndex,
                                                              criticalActionComboBox.currentIndex,
                                                              lowVtgThreshold,
                                                              criticalVtgThreshold,
                                                              lowMAHThreshold,
                                                              criticalMAHThreshold);

                    /* Failsafe Trigger */
                    pwmThresholdVal = pwmThresholdRect.textBoxText;
                    groundStationFailsafeIndex = groundStationFailsafeCombobox.currentIndex;
                    throttleFailsafeIndex = throttleFailsafeCombobox.currentIndex;

                    safetyController.generalFailsafeTrigger(groundStationFailsafeIndex,
                                                            throttleFailsafeIndex,
                                                            pwmThresholdVal)

                    if(lowVtgTimerRect.textBoxText >= 0 && lowVtgTimerRect.textBoxText <= 120)
                    {
                        safetyController.battLowTimer(lowVtgTimerRect.textBoxText)
                    }
                    else{
                        lowVoltageTimerMsg.open();
                        lowVtgTimerRect.textBoxText= ""
                        return
                    }

                    batteryFailsafeMessage.show()
                } else {
                    pwmThresholdMessage.show()
                }
            } else {
                serialPortNotConnectedMessage.messageDescription = LocalStrings.getLocalTextValue("enterInput")
                serialPortNotConnectedMessage.open();
            }
        } else {
            serialPortNotConnectedMessage.open();
        }
    }

    Rectangle{
        id: batteryFailsafeRect
        visible: true
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height:StyleGlobalConsts.getRectHeight() * 0.96
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1

        MessageBox{
            id: batteryFailsafeMessage
            messageDescription:LocalStrings.getLocalTextValue("parameterMessage")
            onOkButtonClickSignal: {
                batteryFailsafeMessage.hide()
            }
        }
        /* trigger */
        MessageBox{
            id: failsafeMessage
            messageDescription: LocalStrings.getLocalTextValue("parameterMessage")
            onOkButtonClickSignal: {
                failsafeMessage.hide()
            }
        }
        /* trigger */
        MessageBox{
            id: pwmThresholdMessage
            messageTitle: LocalStrings.getLocalTextValue("gcs_title")
            messageDescription: LocalStrings.getLocalTextValue("pwmThresholdIncorrectMsg")
            onOkButtonClickSignal: {
                pwmThresholdMessage.hide()
            }
        }
        MessageBox{
            id: serialPortNotConnectedMessage
            messageDescription: LocalStrings.getLocalTextValue("serialPortNotConnect")
            onOkButtonClickSignal: {
                serialPortNotConnectedMessage.hide()
            }
        }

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

        Label{
            id: batteryNoteLabel
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            anchors.top: parametersEnableNote.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.025
            text: LocalStrings.getLocalTextValue("batteryFailsafe")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GenericComboBox{
            id: lowActionComboBox
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            anchors.top: batteryNoteLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.05
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            titleText: LocalStrings.getLocalTextValue("lowAction")
            model: [  LocalStrings.getLocalTextValue("none"),
                LocalStrings.getLocalTextValue("land"),
                LocalStrings.getLocalTextValue("rtl") ,
                LocalStrings.getLocalTextValue("smartRtlOrRtl"),
                LocalStrings.getLocalTextValue("smartRtlOrLand"),
                LocalStrings.getLocalTextValue("terminate") ]
        }

        GenericComboBox{
            id: criticalActionComboBox
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            anchors.top: lowActionComboBox.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.056
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            titleText: LocalStrings.getLocalTextValue("critAction")
            model: [  LocalStrings.getLocalTextValue("none"),
                LocalStrings.getLocalTextValue("land"),
                LocalStrings.getLocalTextValue("rtl") ,
                LocalStrings.getLocalTextValue("smartRtlOrRtl"),
                LocalStrings.getLocalTextValue("smartRtlOrLand"),
                LocalStrings.getLocalTextValue("terminate")]
        }

        GenericRectangle{
            id: lowVtgTimerRect
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            anchors.top: criticalActionComboBox.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.056
            textBoxTitle: LocalStrings.getLocalTextValue("lowVTTimer")
            textBoxUnit: LocalStrings.getLocalTextValue("second")
            textBoxRange:LocalStrings.getLocalTextValue("min0-120")
            validator: IntValidator{bottom: 0;top: 120;}
        }

        GenericRectangle{
            id: lowVtgThresholdRect
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: batteryNoteLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.05
            textBoxTitle: LocalStrings.getLocalTextValue("lowVThreshold")
            textBoxUnit: LocalStrings.getLocalTextValue("volt")
        }

        GenericRectangle{
            id: criticalVtgThresholdRect
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top:lowVtgThresholdRect.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.056
            textBoxTitle: LocalStrings.getLocalTextValue("critVThreshold")
            textBoxUnit: LocalStrings.getLocalTextValue("volt")
        }

        GenericRectangle{
            id: lowmAHThresholdRect
            anchors.right: parent.right
            anchors.rightMargin:parent.width*0.062
            anchors.top: batteryNoteLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.05
            textBoxTitle: LocalStrings.getLocalTextValue("lowMahThreshold")
            textBoxUnit: LocalStrings.getLocalTextValue("current")
        }

        GenericRectangle{
            id: criticalmAHThresholdRect
            anchors.right: parent.right
            anchors.rightMargin:parent.width*0.062
            anchors.top:lowmAHThresholdRect.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.056
            textBoxTitle: LocalStrings.getLocalTextValue("critMahThreshold")
            textBoxUnit: LocalStrings.getLocalTextValue("current")
        }

        GCSSeperator{
            id: batteryParamSep
            width: parent.width
            height: 1
            anchors.top: lowVtgTimerRect.bottom
            anchors.topMargin: parent.width * 0.05
        }

        /*  Trigger Failsafe UI  */

        Label{
            id: failsafeTriggerLabel
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            anchors.top: batteryParamSep.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.04
            text: LocalStrings.getLocalTextValue("failsafeTrig")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GenericComboBox{
            id: groundStationFailsafeCombobox
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            anchors.top: failsafeTriggerLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() *  0.05
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            titleText:LocalStrings.getLocalTextValue("groundStationLabel")
            model:[  LocalStrings.getLocalTextValue("disable"),
                LocalStrings.getLocalTextValue("enableRtl"),
                LocalStrings.getLocalTextValue("enablemissmode"),
                LocalStrings.getLocalTextValue("enableSmartRtl"),
                LocalStrings.getLocalTextValue("enableSmartrtlland")]
        }

        GenericComboBox{
            id: throttleFailsafeCombobox
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: failsafeTriggerLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.05
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            titleText:LocalStrings.getLocalTextValue("throttle_failsafe")
            model:[ LocalStrings.getLocalTextValue("disable"),
                LocalStrings.getLocalTextValue("alwaysRtl"),
                LocalStrings.getLocalTextValue("continueautomode"),
                LocalStrings.getLocalTextValue("alwaysLand")]
        }

        GenericRectangle{
            id: pwmThresholdRect
            anchors.right: parent.right
            anchors.rightMargin:parent.width*0.062
            anchors.top: failsafeTriggerLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.05
            textBoxTitle:LocalStrings.getLocalTextValue("PWM_threshold")
            textBoxUnit:LocalStrings.getLocalTextValue("amp")
            textBoxRange: LocalStrings.getLocalTextValue("pwmMinMaxValue")
            validator: IntValidator{bottom: 925;top: 1100;}
        }

        //  Failsafe trigger update button
        GenericRoundButton{
            id: updateButton1
            visible: false
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.068
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.075
            isActive:true
            textBtn: LocalStrings.getLocalTextValue("update")
            onClicked: {
                batteryFailsafeupdateParam()
            }
        }

        Label{
            id: rcLabel
            visible: false
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.063
            anchors.left: parent.left
            anchors.leftMargin:parent.width*0.062
            width: parent.width * 0.085
            height: parent.height * 0.05
            text: LocalStrings.getLocalTextValue("RCThreshold")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GenericRoundButton{
            id: setPwmThresholdButton
            visible: false
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.068
            anchors.left: rcLabel.right
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.001
            isActive:true
            textBtn: LocalStrings.getLocalTextValue("set")
            onClicked: {
                rcFailsafeMessage.show()
            }
        }
    }
}
