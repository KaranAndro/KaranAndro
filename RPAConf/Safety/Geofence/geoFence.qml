import QtQuick 2.0
import QtQuick.Controls 2.5
import QtQuick.Dialogs 1.2
import safetyLib 1.0
import ReadDatabaseLib 1.0
import SerialPortLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import SetFlightParametersLib 1.0
import QtGraphicalEffects 1.12
import MainWindowGlobalContextLib 1.0
import "../../../GenericComp"
import "../../../"

Rectangle {
    id: geoFenceItem
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 0.68
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    enabled: false

    ReadDatabase{
        id: readdata
    }

    SetFlightParameters{
        id: test1
    }

    SafetyController{
        id: safetyController
    }

    property double maxRadiusVal
    property int maxAltitudeVal
    property int circleGeofenceCheckboxVal
    property int altitudeGeofenceCheckboxVal


    /* FENCE SETTINGS */
    property bool fenceMarginBool: false;
    property bool fenceTotalBool: false;
    property int fenceMaxAltitudeVal;
    property int fenceMarginVal;
    property int fenceRadiusVal;
    property int fenceTotalVal;
    property int op;

    function refresh() {
        geoFenceParCheck()
    }

    function geoFenceParCheck()
    {
        readdata.readFromDatabase("FENCE_TYPE");
        circleGeofenceCheckboxVal = readdata.getParamValue()

        if(circleGeofenceCheckboxVal === 0)
        {
            altitudeGeofenceCheckbox.checked = false
            circleGeofenceCheckbox.checked = false
        }
        else if(circleGeofenceCheckboxVal === 1)
        {
            altitudeGeofenceCheckbox.checked = true
        }

        else if(circleGeofenceCheckboxVal === 2)
        {
            circleGeofenceCheckbox.checked = true
        }

        else if(circleGeofenceCheckboxVal === 3)
        {
            altitudeGeofenceCheckbox.checked = true
            circleGeofenceCheckbox.checked = true
        }
        if(circleGeofenceCheckboxVal === 4)
        {
            polygonGeofenceCheckbox.checked = true;
        }
        if(readdata.getParamValue() === 5)
        {
            altitudeGeofenceCheckbox.checked = true;
            polygonGeofenceCheckbox.checked = true;
        }

        if(readdata.getParamValue() === 6)
        {
            circleGeofenceCheckbox.checked = true;
            polygonGeofenceCheckbox.checked = true;
        }

        if(readdata.getParamValue() === 7)
        {
            circleGeofenceCheckbox.checked = true;
            altitudeGeofenceCheckbox.checked = true;
            polygonGeofenceCheckbox.checked = true;
        }

        readdata.readFromDatabase("FENCE_ACTION");
        if(readdata.getParamValue() === 0)
        {
            reportOnlySwitch.checked = true
            rtlOrLandSwitch.checked = false
        }
        else
        {
            rtlOrLandSwitch.checked = true
            reportOnlySwitch.checked = false
        }

        readdata.readFromDatabase("FENCE_RADIUS");
        maxRadiusVal = readdata.getParamValue()
        maxRadiusRect.textBoxText = maxRadiusVal

        readdata.readFromDatabase("FENCE_ALT_MAX");
        maxAltitudeVal = readdata.getParamValue()
        maxAltitudeRect.textBoxText = maxAltitudeVal

        /* FENCE SETTING */

        readdata.readFromDatabase("FENCE_ENABLE");
        fenceEnableComboBox.currentIndex = readdata.getParamValue()

        readdata.readFromDatabase("FENCE_MARGIN");
        fenceMarginVal = readdata.getParamValue()
        fenceMarginRect.textBoxText = fenceMarginVal

        readdata.readFromDatabase("FENCE_TOTAL");
        fenceTotalVal = readdata.getParamValue()
        fencePolygonRect.textBoxText = fenceTotalVal
    }

    /*Meassage Box in Fence Settings*/
    MessageBox{
        id: fenceSettingsMessage
        messageDescription: LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            fenceSettingsMessage.hide()
        }
    }

    MessageBox{
        id: fenceMaxAltitudeValueMessage
        messageDescription: LocalStrings.getLocalTextValue("fenceMaxAltValue")
        onOkButtonClickSignal: {
            fenceMaxAltitudeValueMessage.hide()
        }
    }

    MessageBox{
        id: fenceRadiusValueMessage
        messageDescription: LocalStrings.getLocalTextValue("fenceRadiusValue")
        onOkButtonClickSignal: {
            fenceRadiusValueMessage.hide()
        }
    }

    MessageBox{
        id: fenceMarginValueMessage
        messageDescription: LocalStrings.getLocalTextValue("fenceMarginValue")
        onOkButtonClickSignal: {
            fenceMarginValueMessage.hide()
        }
    }

    MessageBox{
        id: fenceTotalValueMessage
        messageDescription: LocalStrings.getLocalTextValue("fenceTotalValueMsg")
        onOkButtonClickSignal: {
            fenceTotalValueMessage.hide()
        }
    }

    function updateParam()
    {
        fenceMarginBool =  false;
        fenceTotalBool =  false;

        if(MySerialPort.isSerialPortOpen())
        {
            test1.setFenceEnableDisable(fenceEnableComboBox.currentIndex);
            if(fenceMarginRect.textBoxText >= 1 && fenceMarginRect.textBoxText <= 10)
            {
                fenceMarginBool = true;
                test1.setFenceMargin(fenceMarginRect.textBoxText);
            }
            else{
                fenceMarginValueMessage.open();
                fenceMarginRect.textBoxText= ""
                return
            }

            if((fencePolygonRect.textBoxText >= 1) && (fencePolygonRect.textBoxText <= 20))
            {
                fenceTotalBool = true;
                test1.setFenceTotal((fencePolygonRect.textBoxText));
            }
            else{
                fenceTotalValueMessage.open();
                fencePolygonRect.textBoxText= ""
                return
            }

            if(fenceMarginBool == true && fenceTotalBool == true)
            {
                fenceSettingsMessage.open()
            }
        }
        else{
            serialPortNotConnectedMessage.open();
        }
    }

    Rectangle{
        id: geoFenceRect
        visible: true
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() * 0.72
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1

        MessageBox{
            id: geofenceMessage
            messageDescription: LocalStrings.getLocalTextValue("parameterMessage")
            onOkButtonClickSignal: {
                geofenceMessage.hide()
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
            id: maxRadiusValueMessage
            messageDescription: LocalStrings.getLocalTextValue("maxRadiusvalueMsg")
            onOkButtonClickSignal: {
                maxRadiusRect.textBoxText = ""
                maxRadiusValueMessage.hide()
            }
        }

        MessageBox{
            id: maxAltitudeValueMessage
            messageDescription: LocalStrings.getLocalTextValue("maxAltValueMsg")
            onOkButtonClickSignal: {
                maxAltitudeRect.textBoxText= ""
                maxAltitudeValueMessage.hide()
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
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
            color: StyleGlobalConsts.redColor()
        }

        GenericComboBox{
            id: fenceEnableComboBox
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.075
            anchors.top: parent.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.145
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            titleText: LocalStrings.getLocalTextValue("fenceEnable")
            model: [ LocalStrings.getLocalTextValue("disable"),
                LocalStrings.getLocalTextValue("enable")]
        }

        Label{
            id: circleGeofenceLabel
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.075
            anchors.top: fenceEnableComboBox.bottom
            anchors.topMargin: parent.height * 0.1
            text: LocalStrings.getLocalTextValue("circleGeoFenceEnable")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSCheckbox{
            id: circleGeofenceCheckbox
            anchors.left:circleGeofenceLabel.left
            anchors.leftMargin:circleGeofenceLabel.width * 1.2
            anchors.verticalCenter: circleGeofenceLabel.verticalCenter
        }

        Label{
            id: altitudeGeofenceLabel
            anchors.left: rtlOrLandLabel.left
            text: LocalStrings.getLocalTextValue("altitudeGeoFenceEnable")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
            anchors.verticalCenter: circleGeofenceLabel.verticalCenter
        }

        GCSCheckbox{
            id: altitudeGeofenceCheckbox
            anchors.left:altitudeGeofenceLabel.left
            anchors.leftMargin:altitudeGeofenceLabel.width * 1.09
            anchors.verticalCenter: altitudeGeofenceLabel.verticalCenter
        }

        Label{
            id: polygonGeofenceLabel
            anchors.left: altitudeGeofenceLabel.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.385
            text: LocalStrings.getLocalTextValue("polygonGeoFenceEnable")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
            anchors.verticalCenter: circleGeofenceLabel.verticalCenter
        }

        GCSCheckbox{
            id: polygonGeofenceCheckbox
            anchors.left:polygonGeofenceLabel.left
            anchors.leftMargin:polygonGeofenceLabel.width * 1.09
            anchors.verticalCenter: polygonGeofenceLabel.verticalCenter
        }

        GenericRectangle{
            id: maxRadiusRect
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.062
            anchors.verticalCenter: reportOnlySwitch.verticalCenter
            textBoxTitle: LocalStrings.getLocalTextValue("maxrad")
            textBoxUnit:LocalStrings.getLocalTextValue("meter")
            textBoxRange:  LocalStrings.getLocalTextValue("min30_10000")
            validator: IntValidator{bottom: 30;top: 10000;}
        }
        Label{
            id: reportOnlyLabel
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.075
            anchors.top: circleGeofenceLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.065
            text: LocalStrings.getLocalTextValue("reportOnly")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: reportOnlySwitch
            anchors.left: reportOnlyLabel.left
            anchors.leftMargin:Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.15 : StyleGlobalConsts.windowHeight() * 0.15
            anchors.verticalCenter: reportOnlyLabel.verticalCenter
            onToggled: {
                if(reportOnlySwitch.checked === true){
                    rtlOrLandSwitch.checked = false
                }
                else{
                    rtlOrLandSwitch.checked = true
                }
            }
        }

        Label{
            id: rtlOrLandLabel
            anchors.left: fencePolygonRect.left
            anchors.verticalCenter: reportOnlyLabel.verticalCenter
            text: LocalStrings.getLocalTextValue("rtlORland")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: rtlOrLandSwitch
            anchors.left: rtlOrLandLabel.left
            anchors.leftMargin: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.15 : StyleGlobalConsts.windowHeight() * 0.15
            anchors.verticalCenter: rtlOrLandLabel.verticalCenter
            onToggled: {
                if(rtlOrLandSwitch.checked === true){
                    reportOnlySwitch.checked = false
                }
                else{
                    reportOnlySwitch.checked = true
                }
            }
        }

        GenericRectangle{
            id: maxAltitudeRect
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.062
            anchors.verticalCenter: fenceMarginRect.verticalCenter
            textBoxTitle: LocalStrings.getLocalTextValue("maxalt")
            textBoxUnit: LocalStrings.getLocalTextValue("meter")
            textBoxRange: LocalStrings.getLocalTextValue("min10_1000")
            validator: IntValidator{bottom: 10;top: 1000;}
        }

        GenericRectangle{
            id: fenceMarginRect
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.075
            anchors.top: reportOnlyLabel.bottom
            anchors.topMargin: parent.width * 0.07
            textBoxTitle: LocalStrings.getLocalTextValue("fenceMargin")
            textBoxUnit: LocalStrings.getLocalTextValue("meters")
            textBoxRange: LocalStrings.getLocalTextValue("min1_10")
            validator: IntValidator{bottom: 1;top: 10;}
        }

        GenericRectangle{
            id: fencePolygonRect
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: rtlOrLandLabel.bottom
            anchors.topMargin: parent.width * 0.07
            textBoxTitle: LocalStrings.getLocalTextValue("fencePolypoint")
            textBoxRange: LocalStrings.getLocalTextValue("min1-20")
            validator: IntValidator{bottom: 1;top: 20;}
        }

        GenericRoundButton{
            id: updateButton
            visible: false
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.068
            anchors.right: parent.right
            anchors.rightMargin:StyleGlobalConsts.windowHeight() * 0.075
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("update")
            onClicked: {
                if(MySerialPort.isSerialPortOpen())
                {
                    var maxRadius = maxRadiusRect.textBoxText;
                    var maxAltitude = maxAltitudeRect.textBoxText;
                    test1.setFenceType(altitudeGeofenceCheckbox.checked,
                                       circleGeofenceCheckbox.checked,
                                       polygonGeofenceCheckbox.checked)
                    if (rtlOrLandSwitch.checked)
                    {
                        if(maxRadius >= 30.000 && maxRadius <= 10000.000)
                        {
                            if(maxAltitude >= 10 && maxAltitude <= 1000)
                            {
                                maxRadiusVal = maxRadiusRect.textBoxText
                                maxRadiusRect.textBoxText = maxRadiusVal
                                safetyController.geoFence(1,maxRadiusRect.textBoxText,maxAltitudeRect.textBoxText);
                                updateParam()
                            }
                            else{
                                maxAltitudeValueMessage.open();
                            }
                        }
                        else{
                            maxRadiusValueMessage.open();
                        }
                    }

                    if(reportOnlySwitch.checked)
                    {
                        if(maxRadius >= 30.000 && maxRadius <= 10000.000)
                        {
                            if(maxAltitude >= 10 && maxAltitude <= 1000)
                            {
                                maxRadiusVal = maxRadiusRect.textBoxText
                                maxRadiusRect.textBoxText = maxRadiusVal
                                safetyController.geoFence(0,maxRadiusRect.textBoxText,maxAltitudeRect.textBoxText);
                                updateParam()  //Fence settings
                            }
                            else{
                                maxAltitudeValueMessage.open();
                            }
                        }
                        else{
                            maxRadiusValueMessage.open();
                        }
                    }
                }
                else{
                    serialPortNotConnectedMessage.open();
                }
            }
        }
    }
}
