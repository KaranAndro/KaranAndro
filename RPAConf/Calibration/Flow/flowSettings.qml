import QtQuick 2.0
import QtQuick.Controls 2.5
import QtQuick.Dialogs 1.2
import QtGraphicalEffects 1.12
import SetFlightParametersLib 1.0
import ReadDatabaseLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import "../../../GenericComp"
import "../../../"
import GCSLogsLib 1.0

Rectangle {
    id: flowSettingsItem
    objectName: LocalStrings.getLocalTextValue("flowSettings")
    height: StyleGlobalConsts.getRectHeight() *0.49
    width: StyleGlobalConsts.getRectWidth() * 1.4
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    property bool opticalFlowXBool: false;
    property bool opticalFlowYBool: false;
    property bool yawAlignmentBool: false;
    property string t:objectName
    property int opticalFlowXVal;
    property int opticalFlowYVal;
    property int yawAlignmentVal;

    SetFlightParameters{
        id: test1
    }
    ReadDatabase
    {
        id: readdata
    }

    function refresh() {
        readdata.readFromDatabase("FLOW_ENABLE");
        flowEnableComboBox.currentIndex = readdata.getParamValue();
        readdata.readFromDatabase("FLOW_FXSCALER");
        opticalFlowXVal = readdata.getParamValue();
        opticalFlowXRect.textBoxText = opticalFlowXVal;
        readdata.readFromDatabase("FLOW_FYSCALER");
        opticalFlowYVal = readdata.getParamValue();
        opticalFlowYRect.textBoxText = opticalFlowYVal;
        readdata.readFromDatabase("FLOW_ORIENT_YAW");
        yawAlignmentRect.textBoxText = readdata.getParamValue()
    }

    MessageBox{
        id: flowSettingsMessage
        messageDescription:LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            flowSettingsMessage.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDescription: LocalStrings.getLocalTextValue("conecSeriPor")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    MessageBox{
        id: opticalFlowXValueMessage
        messageDescription:LocalStrings.getLocalTextValue("xValueisincorrect")
        onOkButtonClickSignal: {
            opticalFlowXValueMessage.hide()
        }
    }

    MessageBox{
        id: opticalFlowYValueMessage
        messageDescription: LocalStrings.getLocalTextValue("yValueisincorrect")
        onOkButtonClickSignal: {
            opticalFlowYValueMessage.hide()
        }
    }

    MessageBox{
        id: yawAlignmentValueMessage
        messageDescription: LocalStrings.getLocalTextValue("yawValueisincorrect")
        onOkButtonClickSignal: {
            yawAlignmentValueMessage.hide()
        }
    }

    function updateParam()
    {
        opticalFlowXBool = false;
        opticalFlowYBool = false;
        yawAlignmentBool = false;

        if(MySerialPort.isSerialPortOpen())
        {
            test1.setFlowEnable(flowEnableComboBox.currentIndex);
            if(opticalFlowXRect.textBoxText >= -200 && opticalFlowXRect.textBoxText <= 200 && opticalFlowXRect.textBoxText.trim().length !== 0)
            {
                opticalFlowXBool = true;
                test1.setFlowXscaler(opticalFlowXRect.textBoxText);
            }
            else{
                opticalFlowXRect.textBoxText= ""
                opticalFlowXValueMessage.open();
                GCSLogs.w(t, LocalStrings.getLocalTextValue("xValueisincorrect"));
            }

            if(opticalFlowYRect.textBoxText >= -200 && opticalFlowYRect.textBoxText <= 200 && opticalFlowYRect.textBoxText.trim().length !== 0)
            {
                opticalFlowYBool = true;
                test1.setFlowYscaler(opticalFlowYRect.textBoxText);

            }
            else{
                opticalFlowYRect.textBoxText= ""
                opticalFlowYValueMessage.open();
                GCSLogs.w(t, LocalStrings.getLocalTextValue("yValueisincorrect"));
            }

            if(yawAlignmentRect.textBoxText >= -18000 && yawAlignmentRect.textBoxText <= 18000 && yawAlignmentRect.textBoxText.trim().length !== 0)
            {
                yawAlignmentBool = true;
                test1.setFlowOrientedYaw(yawAlignmentRect.textBoxText);

            }
            else{
                yawAlignmentRect.textBoxText= ""
                yawAlignmentValueMessage.open();
                GCSLogs.w(t, LocalStrings.getLocalTextValue("yawValueisincorrect"));
            }

            if(opticalFlowXBool == true && opticalFlowYBool == true && yawAlignmentBool == true)
            {
                flowSettingsMessage.open()
                GCSLogs.i(t, LocalStrings.getLocalTextValue("parameterMessage"));
            }
        }
        else{
            serialPortNotConnectedMessage.open();
            GCSLogs.e(t, LocalStrings.getLocalTextValue("conecSeriPor"));
        }

    }


    Rectangle
    {
        id: flowSettingsRect
        height: StyleGlobalConsts.getRectHeight() *0.49
        width: StyleGlobalConsts.getRectWidth() * 1.4
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1

        GenericComboBox{
            id: flowEnableComboBox
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.062
            anchors.top: parent.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.087
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            titleText: LocalStrings.getLocalTextValue("enable")
            model: [  LocalStrings.getLocalTextValue("enable"),
                LocalStrings.getLocalTextValue("disable")]
        }

        GenericRectangle{
            id: opticalFlowXRect
            anchors.horizontalCenter:parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() *  0.087
            textBoxTitle: LocalStrings.getLocalTextValue("xAxisFactor")
            textBoxRange:LocalStrings.getLocalTextValue("min-200_200")
            validator: IntValidator{bottom: -200;top: 200;}
        }

        GenericRectangle{
            id: opticalFlowYRect
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.062
            anchors.top: opticalFlowXRect.bottom
            anchors.topMargin: flowSettingsRect.height * 0.2
            textBoxTitle: LocalStrings.getLocalTextValue("yAxisFactor")
            textBoxRange:LocalStrings.getLocalTextValue("min-200_200")
            validator: IntValidator{bottom: -200;top: 200;}
        }

        GenericRectangle{
            id: yawAlignmentRect
            anchors.right: parent.right
            anchors.rightMargin: parent.width * 0.062
            anchors.top: parent.top
            anchors.topMargin: StyleGlobalConsts.windowHeight() *  0.087
            textBoxTitle: LocalStrings.getLocalTextValue("flowSensor")
            textBoxRange:LocalStrings.getLocalTextValue("min18000_18000")
            validator: IntValidator{bottom: -18000;top: 18000;}
        }

        GenericRoundButton{
            id: updateButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.068
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.075
            isActive:true
            textBtn: LocalStrings.getLocalTextValue("update")
            onClicked: {
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkUpdtBtnFlw"))
                GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("updtParmFlw")+" "+LocalStrings.getLocalTextValue("xAxisFactor")+" "+opticalFlowXRect.textBoxText+" "
                          +LocalStrings.getLocalTextValue("yAxisFactor")+" "+opticalFlowYRect.textBoxText+" "
                          +LocalStrings.getLocalTextValue("flowSensor")+" "+yawAlignmentRect.textBoxText)
                updateParam()
            }
        }

    }

}
