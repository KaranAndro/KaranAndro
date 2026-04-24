import QtQuick 2.0
import QtQuick.Controls 2.4
import QtQuick.Dialogs 1.2
import safetyLib 1.0
import ReadDatabaseLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import QtQuick 2.9
import VehicleTypeManagerLib 1.0
import QtGraphicalEffects 1.12
import MainWindowGlobalContextLib 1.0
import "../../../GenericComp"
import "../../../"

Rectangle {
    id: returnToLaunchItem
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 0.72
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    enabled: false

    property bool returnSpecificAltitudeBool: false;
    property bool loiterAboveHomeBool: false;
    property bool landWithDescendSpeedBool: false;
    property bool finalLoiterAltitudeBool: false;

    property int returnSpecificAltitudeVal;
    property int loiterAboveHomeVal;
    property int landWithDescendSpeedVal;
    property int finalLoiterAltitudeVal;

    ReadDatabase{
        id: readdata
    }

    SafetyController{
        id: safetyController
    }

    function refresh() {
        readdata.readFromDatabase("RTL_ALT")
        returnSpecificAltitudeVal = readdata.getParamValue()
        returnSpecificAltitudeRect.textBoxText = returnSpecificAltitudeVal

        if(readdata.getParamValue() === 0)
        {
            returnToCurrentAltitudeSwitch.checked = true;
        }
        else
        {
            returnSpecificAltitudeSwitch.checked = true;
            if(returnSpecificAltitudeSwitch.checked === true)
            {
                returnSpecificAltitudeRect.visible = true
            }
            else{
                returnSpecificAltitudeRect.visible = false
            }
        }

        readdata.readFromDatabase("RTL_LOIT_TIME")
        loiterAboveHomeVal = readdata.getParamValue()
        loiterAboveHomeRect.textBoxText = loiterAboveHomeVal

        if(readdata.getParamValue() > 0)
        {
            loiterAboveHomeSwitch.checked = true;
            if(loiterAboveHomeSwitch.checked == true)
            {
                loiterAboveHomeRect.visible = true
            }
        }
        else
        {
            loiterAboveHomeSwitch.checked = false;
            loiterAboveHomeRect.visible = false
        }

        readdata.readFromDatabase("LAND_SPEED")
        landWithDescendSpeedVal = readdata.getParamValue()
        landWithDescendSpeedRect.textBoxText = landWithDescendSpeedVal

        if(readdata.getParamValue() > 0)
        {
            landWithDecendSpeedSwitch.checked = true
            if(landWithDecendSpeedSwitch.checked == true)
            {
                landWithDescendSpeedRect.visible = true
            }
        }
        else{
            landWithDecendSpeedSwitch.checked = false;
            landWithDescendSpeedRect.visible = false
        }

        readdata.readFromDatabase("RTL_ALT_FINAL");
        finalLoiterAltitudeVal = readdata.getParamValue()
        finalLoiterAltitudeRect.textBoxText = finalLoiterAltitudeVal

        if(readdata.getParamValue() > 0)
        {
            finalLoiterAltitudeSwitch.checked = true;
            if(finalLoiterAltitudeSwitch.checked == true)
            {
                finalLoiterAltitudeRect.visible = true
            }

        }
        else{
            finalLoiterAltitudeRect.visible = false
        }

        if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadPlane") || VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("plane"))
        {
            readdata.readFromDatabase("Q_RTL_MODE");
            rtlModeRect.textBoxText = readdata.getParamValue()
            rtlModeRect.visible = true
        }
        else{
            rtlModeRect.visible = false
        }
    }

    function updateParam(){
        returnSpecificAltitudeBool = false;
        loiterAboveHomeBool = false;
        landWithDescendSpeedBool = false;
        finalLoiterAltitudeBool = false;

        if(MySerialPort.isSerialPortOpen())
        {
            if(returnToCurrentAltitudeSwitch.checked)
            {
                safetyController.returnCurrentAltitude();
            }

            if(loiterAboveHomeRect.textBoxText && returnSpecificAltitudeRect.textBoxText && landWithDescendSpeedRect.textBoxText && finalLoiterAltitudeRect.textBoxText)
            {
                if(loiterAboveHomeSwitch.checked)
                {
                    if(loiterAboveHomeRect.textBoxText >= 0 && loiterAboveHomeRect.textBoxText <= 60000)
                    {
                        loiterAboveHomeBool = true;
                        safetyController.loiterHomeAbove(loiterAboveHomeRect.textBoxText);
                    }
                    else{
                        loiterAboveHomeValueMessage.open();
                        loiterAboveHomeRect.textBoxText= ""
                        return
                    }
                }
                else{
                    loiterAboveHomeBool = true;
                }

                if(returnSpecificAltitudeSwitch.checked)
                {
                    if(returnSpecificAltitudeRect.textBoxText >= 0 && returnSpecificAltitudeRect.textBoxText <= 8000)
                    {
                        returnSpecificAltitudeBool = true;
                        safetyController.returnSpecificAltitude(returnSpecificAltitudeRect.textBoxText)
                    }
                    else{
                        returnSpecificAltitudeValueMessage.open();
                        return
                    }
                }
                else{
                    returnSpecificAltitudeBool = true;
                }

                if(landWithDecendSpeedSwitch.checked)
                {
                    if(landWithDescendSpeedRect.textBoxText >= 30 && landWithDescendSpeedRect.textBoxText <= 200)
                    {
                        landWithDescendSpeedBool = true;
                        safetyController.landWithDescend(landWithDescendSpeedRect.textBoxText)
                    }
                    else{
                        landWithDescendSpeedValueMessage.open();
                        landWithDescendSpeedRect.text= ""
                        return
                    }
                }
                else{
                    landWithDescendSpeedBool = true;
                }

                if(finalLoiterAltitudeSwitch.checked)
                {
                    if(finalLoiterAltitudeRect.textBoxText >= 0 && finalLoiterAltitudeRect.textBoxText <= 1000)
                    {
                        finalLoiterAltitudeBool = true;
                        safetyController.finalLoiterAltitude(finalLoiterAltitudeRect.textBoxText)
                    }
                    else{
                        finalLoiterAltitudeValueMessage.open();
                        finalLoiterAltitudeRect.textBoxText= ""
                        return
                    }
                }
                else{
                    finalLoiterAltitudeBool = true;
                }

                if(returnSpecificAltitudeBool == true && loiterAboveHomeBool == true && landWithDescendSpeedBool == true
                        && finalLoiterAltitudeBool == true)
                {
                    if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadPlane") || VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("plane"))
                    {
                        if(rtlModeRect.textBoxText >= 0 && rtlModeRect.textBoxText < 4){
                            VehicleTypeManager.setRTLModeValue(rtlModeRect.textBoxText)
                            returnToLaunchMessage.open();
                        }
                        else{
                            rtlModeRangeMessage.open()
                            rtlModeRect.textBoxText= ""
                            return
                        }
                    }
                    else{
                        returnToLaunchMessage.open();
                    }
                }
            }
            else{
                serialPortNotConnectedMessage.messageDescription = LocalStrings.getLocalTextValue("enterInput")
                serialPortNotConnectedMessage.open();
            }
        }
        else{
            serialPortNotConnectedMessage.messageDescription = LocalStrings.getLocalTextValue("serialPortNotConnect")
            serialPortNotConnectedMessage.open();
        }
    }

    Rectangle{
        id: returnToLaunchRectangle
        visible: true
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() *0.72
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1

        MessageBox{
            id: rtlModeRangeMessage
            messageDescription: LocalStrings.getLocalTextValue("rtlModeRngMsg")
            onOkButtonClickSignal: {
                rtlModeRangeMessage.hide()
            }
        }

        MessageBox{
            id: returnToLaunchMessage
            messageDescription: LocalStrings.getLocalTextValue("parameterMessage")
            onOkButtonClickSignal: {
                returnToLaunchMessage.hide()
            }
        }

        MessageBox{
            id: serialPortNotConnectedMessage
            onOkButtonClickSignal: {
                serialPortNotConnectedMessage.hide()
            }
        }

        MessageBox{
            id: returnSpecificAltitudeValueMessage
            messageDescription: LocalStrings.getLocalTextValue("returnSpecificAltitudeMsg")
            onOkButtonClickSignal: {
                returnSpecificAltitudeValueMessage.hide()
            }
        }

        MessageBox{
            id: loiterAboveHomeValueMessage
            messageDescription: LocalStrings.getLocalTextValue("loiterAboveHomeMsg")
            onOkButtonClickSignal: {
                loiterAboveHomeValueMessage.hide()
            }
        }

        MessageBox{
            id: landWithDescendSpeedValueMessage
            messageDescription: LocalStrings.getLocalTextValue("landWithDescendMsg")
            onOkButtonClickSignal: {
                landWithDescendSpeedValueMessage.hide()
            }
        }

        MessageBox{
            id: finalLoiterAltitudeValueMessage
            messageDescription: LocalStrings.getLocalTextValue("finalLoiterAltitudeMsg")
            onOkButtonClickSignal: {
                finalLoiterAltitudeValueMessage.hide()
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

        Label{
            id: returnToCurrentAltitudeLabel
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.075
            anchors.top: parent.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.11
            text: LocalStrings.getLocalTextValue("RTLCurrentAltitude")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: returnToCurrentAltitudeSwitch
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.228
            anchors.verticalCenter: returnToCurrentAltitudeLabel.verticalCenter
            onToggled: {
                if (returnToCurrentAltitudeSwitch.checked === true){
                    returnSpecificAltitudeSwitch.checked = false
                    returnSpecificAltitudeRect.visible = false
                }
                else{
                    returnSpecificAltitudeSwitch.checked = true
                    returnSpecificAltitudeRect.visible = true
                }
            }
        }

        Label{
            id: returnSpecificAltitudeLabel
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.075
            anchors.top: returnToCurrentAltitudeLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.064
            text: LocalStrings.getLocalTextValue("RTLSpecificAltitude")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: returnSpecificAltitudeSwitch
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.228
            anchors.verticalCenter: returnSpecificAltitudeLabel.verticalCenter
            checkable: true
            onToggled: {
                if(returnSpecificAltitudeSwitch.checked === true)
                {
                    returnToCurrentAltitudeSwitch.checked = false
                    returnSpecificAltitudeRect.visible = true
                }
                if(returnSpecificAltitudeSwitch.checked === false)
                {
                    returnSpecificAltitudeRect.visible = false
                    returnToCurrentAltitudeSwitch.checked = true
                }
            }
        }

        GenericRectangle{
            id: returnSpecificAltitudeRect
            visible: false
            anchors.left: returnSpecificAltitudeSwitch.right
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.21
            anchors.verticalCenter: returnSpecificAltitudeSwitch.verticalCenter
            textBoxTitle:   LocalStrings.getLocalTextValue("returnAltitude")
            textBoxUnit: LocalStrings.getLocalTextValue("centimeter")
            textBoxRange:  LocalStrings.getLocalTextValue("min0_8000")
            validator: IntValidator{bottom: 0;top: 8000;}
        }

        Label{
            id: loiterAboveHomeLabel
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.075
            anchors.top: returnSpecificAltitudeLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.065
            text: LocalStrings.getLocalTextValue("loiter")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//16
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color:StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: loiterAboveHomeSwitch
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.228
            anchors.verticalCenter: loiterAboveHomeLabel.verticalCenter
            checkable: true
            onToggled: {
                if(loiterAboveHomeSwitch.checked === true)
                {
                    loiterAboveHomeRect.visible = true
                }
                if(loiterAboveHomeSwitch.checked === false)
                {
                    loiterAboveHomeRect.visible = false
                }
            }
        }

        GenericRectangle{
            id: loiterAboveHomeRect
            anchors.left: loiterAboveHomeSwitch.right
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.21
            anchors.verticalCenter: loiterAboveHomeSwitch.verticalCenter
            textBoxTitle:   LocalStrings.getLocalTextValue("loiter")
            textBoxUnit: LocalStrings.getLocalTextValue("meterpersec")
            textBoxRange:  LocalStrings.getLocalTextValue("min0_60000")
            validator: IntValidator{bottom: 0;top: 60000;}
        }

        Label{
            id: landWithDecendSpeedLabel
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.075
            anchors.top: loiterAboveHomeLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.065
            text: LocalStrings.getLocalTextValue("landSpeed")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: landWithDecendSpeedSwitch
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.228
            anchors.verticalCenter: landWithDecendSpeedLabel.verticalCenter
            checkable: true
            onToggled: {
                if(landWithDecendSpeedSwitch.checked === true)
                {
                    landWithDescendSpeedRect.visible = true
                }
                if(landWithDecendSpeedSwitch.checked === false)
                {
                    landWithDescendSpeedRect.visible = false
                }
            }
        }

        GenericRectangle{
            id: landWithDescendSpeedRect
            anchors.left: landWithDecendSpeedSwitch.right
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.21
            anchors.verticalCenter: landWithDecendSpeedSwitch.verticalCenter
            textBoxTitle:  LocalStrings.getLocalTextValue("landSpeedWithDesSpd")
            textBoxUnit: LocalStrings.getLocalTextValue("cmpersec")
            textBoxRange: LocalStrings.getLocalTextValue("min0_200")
            validator: IntValidator{bottom: 30;top: 200;}
        }

        Label{
            id: finalLoiterAltitudeLabel
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.075
            anchors.top: landWithDecendSpeedLabel.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.065
            text: LocalStrings.getLocalTextValue("finalAltitudeLable")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: finalLoiterAltitudeSwitch
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.228
            anchors.verticalCenter: finalLoiterAltitudeLabel.verticalCenter
            onToggled: {
                if(finalLoiterAltitudeSwitch.checked === true)
                {
                    finalLoiterAltitudeRect.visible = true
                }
                if(finalLoiterAltitudeSwitch.checked === false)
                {
                    finalLoiterAltitudeRect.visible = false
                }
            }
        }

        GenericRectangle{
            id: finalLoiterAltitudeRect
            anchors.left: finalLoiterAltitudeSwitch.right
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.21
            anchors.verticalCenter: finalLoiterAltitudeSwitch.verticalCenter
            textBoxTitle:   LocalStrings.getLocalTextValue("finalAltitudeLable")
            textBoxUnit: LocalStrings.getLocalTextValue("centimeter")
            textBoxRange: LocalStrings.getLocalTextValue("min-1_1000")
            validator: IntValidator{bottom: 0;top: 1000;}
        }

        GenericRectangle{
            id: rtlModeRect
            visible: true
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.4
            anchors.top: finalLoiterAltitudeRect.bottom
            textBoxTitle: LocalStrings.getLocalTextValue("rtlMode")
            textBoxRange:LocalStrings.getLocalTextValue("rtlModeRng")
        }

        GenericRoundButton{
            id: updateButton
            visible: false
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.068
            anchors.right: parent.right
            anchors.rightMargin:StyleGlobalConsts.windowHeight() * 0.075
            isActive:true
            textBtn: LocalStrings.getLocalTextValue("update")
            onClicked: {
                updateParam()
            }
        }
    }
}
