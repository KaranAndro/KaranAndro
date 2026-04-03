import QtQuick 2.12
import QtQuick 2.0
import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.1
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.12
import ReadDatabaseLib 1.0
import QtQuick.Controls 2.12
import QtQuick.Controls.Styles 1.4
import QtQuick.Controls.Material 2.2
import StyleGlobalConstsLib 1.0
import QtQuick.Dialogs 1.2
import QtQuick.Layouts 1.3
import MavlinkAdapterLib 1.0
import LocalStringsLib 1.0
import "../../../GenericComp"
import "../../../"
import GCSLogsLib 1.0
import CompassSensorParametersLib 1.0
import SerialPortLib 1.0

Rectangle {
    id : compassWindow
    objectName: LocalStrings.getLocalTextValue("compassSelectionWindow")
    visible: true
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 1
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    property string t: LocalStrings.getLocalTextValue("compassSelection")
    property var compassDevId;
    property var compassUse;
    property var compassDevId2;
    property var compassUse2;
    property var compassDevId3;
    property var compassUse3;
    property var busType;
    property var busType2;
    property var busType3;
    property string calibrateAll: LocalStrings.getLocalTextValue("calibrate")

    property bool isCompass1Calibrated : false;
    property bool isCompass2Calibrated : false;
    property bool isCompass3Calibrated : false;

    property int useCompass1 : 1
    property int useCompass2 : 1
    property int useCompass3 : 1

    /*Compass Configuration*/
    property double compassDeclinationAngle
    property int compassFitnessIndex

    property var busTypes: [
        LocalStrings.getLocalTextValue("unknown"),
        LocalStrings.getLocalTextValue("i2C"),
        LocalStrings.getLocalTextValue("sPI"),
        LocalStrings.getLocalTextValue("uAVCAN"),
        LocalStrings.getLocalTextValue("sITL"),
        LocalStrings.getLocalTextValue("mSP"),
        LocalStrings.getLocalTextValue("sERIAL")
    ]

    ReadDatabase{
        id: m_readParameter
    }

    CompassCalibrationWindow{
        id: compassObj
    }

    MessageBox{
        id: compassConfMessage
        messageDescription:LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            compassConfMessage.hide()
        }
    }

    MessageBox{
        id: compassDecValueMessage
        messageDescription: LocalStrings.getLocalTextValue("compassDeclanation")
        onOkButtonClickSignal: {
            compassDeclinationRect.textBoxText = ""
            compassDecValueMessage.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDetails:  LocalStrings.getLocalTextValue("ok")
        messageDescription:LocalStrings.getLocalTextValue("deviceNotConnectedMsg")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
            serialPortDialog.showSerialPort()

        }
        onCancelButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    onFocusChanged: {
        if(focus)
        {
            currentCompassString = LocalStrings.getLocalTextValue("availableCompass")
            listView.model = compassWindowModel

            /*Compass Configuration*/
            CompassSensorParameters.getUpdatedCompassSensorParameters()
            compassDeclinationAngle = CompassSensorParameters.getCompassDeclinationAngle().toFixed(2)
            compassDeclinationRect.textBoxText = compassDeclinationAngle
            compassFitnessIndex = CompassSensorParameters.getCompassFitnessIndex()
            compassHealthCombobox.currentIndex = compassFitnessIndex
        }
    }

    function getparameters(){
        currentCompassString = LocalStrings.getLocalTextValue("availableCompass")
        listView.model = compassWindowModel

        /*Compass Configuration*/
        CompassSensorParameters.getUpdatedCompassSensorParameters()
        compassDeclinationAngle = CompassSensorParameters.getCompassDeclinationAngle().toFixed(2)
        compassDeclinationRect.textBoxText = compassDeclinationAngle
        compassFitnessIndex = CompassSensorParameters.getCompassFitnessIndex()
        compassHealthCombobox.currentIndex = compassFitnessIndex
    }

    // ListView {
    //     id: listView
    //     anchors.fill: parent
    //     model: compassWindowModel
    //     delegate: compassComp
    //     clip: true;
    //     interactive: Qt.platform.os === "android" ? false : false
    // }

    ListModel {
        id: compassWindowModel
        Component.onCompleted: {

            m_readParameter.readFromDatabase("COMPASS_DEV_ID");
            compassDevId = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_USE");
            useCompass1 = compassUse = m_readParameter.getParamValue();

            m_readParameter.readFromDatabase("COMPASS_DEV_ID2");
            compassDevId2 = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_USE2");
            useCompass2 = compassUse2 = m_readParameter.getParamValue();

            m_readParameter.readFromDatabase("COMPASS_DEV_ID3");
            compassDevId3 = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_USE3");
            useCompass3 = compassUse3 = m_readParameter.getParamValue();


            var compassOfs1X;
            var compassOfs1Y;
            var compassOfs1Z;
            var compassOfs2X;
            var compassOfs2Y;
            var compassOfs2Z;
            var compassOfs3X;
            var compassOfs3Y;
            var compassOfs3Z;

            isCompass1Calibrated = false;
            isCompass2Calibrated = false;
            isCompass3Calibrated = false;

            m_readParameter.readFromDatabase("COMPASS_OFS_X");
            compassOfs1X = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_OFS_Y");
            compassOfs1Y = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_OFS_Z");
            compassOfs1Z = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_OFS2_X");
            compassOfs2X = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_OFS2_Y");
            compassOfs2Y = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_OFS2_Z");
            compassOfs2Z = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_OFS3_X");
            compassOfs3X = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_OFS3_Y");
            compassOfs3Y = m_readParameter.getParamValue();
            m_readParameter.readFromDatabase("COMPASS_OFS3_Z");
            compassOfs3Z = m_readParameter.getParamValue();

            if((compassDevId !== 0) && (compassUse !== 0))
            {
                if((compassOfs1X !== 0.0) && (compassOfs1Y !== 0.0) && (compassOfs1Z !== 0.0))
                {
                    isCompass1Calibrated = true;
                }
                else{
                    isCompass1Calibrated = false;
                }
            }

            if((compassDevId2 !== 0) && (compassUse2 !== 0))
            {
                if((compassOfs2X !== 0.0) && (compassOfs2Y !== 0.0) && (compassOfs2Z !== 0.0))
                {
                    isCompass2Calibrated = true;
                }
                else{
                    isCompass2Calibrated = false;
                }
            }

            if((compassDevId3 !== 0) && (compassUse3 !== 0))
            {
                if((compassOfs3X !== 0.0) && (compassOfs3Y !== 0.0) && (compassOfs3Z !== 0.0))
                {
                    isCompass3Calibrated = true;
                }
                else{
                    isCompass3Calibrated = false;
                }
            }


            busType = busTypes[compassDevId & 0x7];
            busType2 = busTypes[compassDevId2 & 0x7];
            busType3 = busTypes[compassDevId3 & 0x7];

            if(compassDevId !== 0)
                append({"CompassName": "Compass 1",
                           "ID": compassDevId,
                           "Bus": busType,
                           "Status": isCompass1Calibrated,
                           "BtnName" : "Calibrate",
                           "checks" : compassUse === 1 ? true : false
                       });

            if(compassDevId2 !== 0)
                append({"CompassName": "Compass 2",
                           "ID": compassDevId2,
                           "Bus": busType2,
                           "Status": isCompass2Calibrated,
                           "BtnName" : "Calibrate",
                           "checks" : compassUse2 === 1 ? true : false
                       });

            if(compassDevId3 !== 0)
                append({"CompassName": "Compass 3",
                           "ID": compassDevId3,
                           "Bus": busType3,
                           "Status": isCompass3Calibrated,
                           "BtnName" : "Calibrate",
                           "checks" : compassUse3 === 1 ? true : false
                       });
        }
    }
    Rectangle{
        id: compassSettRect
        visible: true
        width: parent.width
        height:parent.height * 0.37
        anchors.top: parent.top
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        z:1

        GenericRectangle{
            id: compassDeclinationRect
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.066
            anchors.top: compassSettRect.top
            anchors.topMargin:StyleGlobalConsts.windowHeight() * 0.086
            textBoxTitle: LocalStrings.getLocalTextValue("compassDecl")
            textBoxUnit: LocalStrings.getLocalTextValue("rad")
            textBoxRange: LocalStrings.getLocalTextValue("m-3.14_3.14")
            validator: DoubleValidator{bottom: -3.14;top: 3.14;}
        }

        GenericComboBox{
            id: compassHealthCombobox
            anchors.left: compassDeclinationRect.left
            anchors.leftMargin: Qt.platform.os === "android" ? StyleGlobalConsts.windowHeight() * 0.4 : StyleGlobalConsts.windowHeight() * 0.492
            anchors.verticalCenter: compassDeclinationRect.verticalCenter
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
            font.weight: "Normal"
            titleText: LocalStrings.getLocalTextValue("compassFitness")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            model:[  LocalStrings.getLocalTextValue("compassVeryStrict"),
                LocalStrings.getLocalTextValue("compassStrict"),
                LocalStrings.getLocalTextValue("compassDefault"),
                LocalStrings.getLocalTextValue("compassRalaxed")
            ]
            // background: Rectangle {
            //     radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
            //     color: StyleGlobalConsts.getTransparentColor()
            //     border.color: StyleGlobalConsts.getGenericBorderColor()
            // }
        }

        Label{
            id: compassHealthInstructLabel
            height: compassHealthCombobox.height * 0.3
            anchors.left: compassHealthCombobox.left
            anchors.top: compassHealthCombobox.bottom
            anchors.topMargin: compassHealthCombobox.height * 0.2
            text: LocalStrings.getLocalTextValue("compassFitnessLabel")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.weight: "DemiBold"
            font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
            color: StyleGlobalConsts.redColor()
        }

        GenericRoundButton{
            id: updateButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.06
            anchors.right:parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() *  0.075
            isActive:true
            textBtn: LocalStrings.getLocalTextValue("update")
            onClicked: {
                if(MySerialPort.isSerialPortOpen() === true)
                {
                    if(compassDeclinationRect.textBoxText){
                        if(compassDeclinationRect.textBoxText >= -3.14 && compassDeclinationRect.textBoxText <= 3.14)
                        {
                            compassDeclinationAngle = compassDeclinationRect.textBoxText;
                            CompassSensorParameters.setCompassDeclinationAngle(compassDeclinationAngle)
                            compassFitnessIndex = compassHealthCombobox.currentIndex
                            CompassSensorParameters.setCompassFitnessIndex(compassFitnessIndex)
                            compassConfMessage.messageDescription = LocalStrings.getLocalTextValue("parameterMessage")
                            compassConfMessage.show()
                        }
                        else{
                            compassDecValueMessage.show();
                        }
                    }
                    else{
                        compassConfMessage.messageDescription = LocalStrings.getLocalTextValue("emptyParameters")
                        compassConfMessage.show()
                    }
                }
                else{
                    serialPortNotConnectedMessage.show()
                }
            }
        }
    }

    GCSSeperator{
        id: compassparametersSep
        width: parent.width
        height: 1.8
        anchors.top: compassSettRect.bottom
    }

    Label{
        id: availableCompassLabels
        anchors.top: compassparametersSep.bottom
        anchors.topMargin: parent.width * 0.0225
        anchors.left : parent.left
        anchors.leftMargin : parent.width * 0.0697
        text: LocalStrings.getLocalTextValue("availableCompass")
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize:  StyleGlobalConsts.getSmallLabelPixelSize()
        color: StyleGlobalConsts.getTabbarSelectionColor()
    }
    Rectangle{
        id: availabelCompassRec
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() * 0.545
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.top: availableCompassLabels.bottom
        anchors.topMargin: parent.width * 0.008
        z:1
        radius: 8
        ListView {
            id: listView
            anchors.fill: parent
            model: compassWindowModel
            delegate: compassComp
            clip: true;
            interactive: Qt.platform.os === "android" ? false : false
        }

        Component{
            id: compassComp
            Rectangle{
                id: compassRect
                height: Qt.platform.os === "android" ? availabelCompassRec.height * 0.25 : availabelCompassRec.height * 0.21
                width:listView.width
                color: StyleGlobalConsts.getTransparentColor()
                Rectangle{
                    id: compassvalueRect
                    width: parent.width //compassWindow.width
                    height: parent.height //compassWindow.height * 0.2
                    color: StyleGlobalConsts.getTransparentColor()

                    Label{
                        id: compassSettingsLabel
                        anchors.left: parent.left
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.085
                        anchors.top: parent.top
                        anchors.topMargin: compassRect.height * 0.19
                        text: model.CompassName
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                        color: StyleGlobalConsts.getTabbarSelectedTxtColor()
                    }

                    Rectangle{
                        id: compassTextRect
                        width: compassvalueRect.width
                        height:  compassvalueRect.height * 0.3
                        anchors.top:  compassSettingsLabel.bottom
                        anchors.left: parent.left
                        color:StyleGlobalConsts.getTransparentColor()

                        Text{
                            id: compassidText
                            height: compassRect.height * 0.2
                            width: compassRect.width * 0.2
                            anchors.left: parent.left
                            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.085
                            anchors.top: parent.top
                            anchors.topMargin: compassRect.height * 0.06
                            text: LocalStrings.getLocalTextValue("iD")
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Text{
                            id: compassIdText
                            height: compassRect.height * 0.2
                            width: compassRect.width * 0.2
                            anchors.left: compassidText.left
                            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.028
                            anchors.top: parent.top
                            anchors.topMargin: compassRect.height * 0.08
                            text: model.ID
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Text{
                            id: compassBUSText
                            height: compassRect.height * 0.2
                            width: compassRect.width * 0.2
                            anchors.left: compassidText.right
                            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.025
                            anchors.top: parent.top
                            anchors.topMargin: compassRect.height * 0.08
                            text: LocalStrings.getLocalTextValue("bUS")
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Text{
                            id: compassbusText
                            height: compassRect.height * 0.2
                            width: compassRect.width * 0.2
                            anchors.left: compassBUSText.left
                            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.042
                            anchors.top: parent.top
                            anchors.topMargin: compassRect.height * 0.08
                            text:  model.Bus
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                            color:StyleGlobalConsts.getTextPrimaryColor()
                        }

                        Text{
                            id: compassPriorityText
                            height: compassRect.height * 0.2
                            width: compassRect.width * 0.2
                            anchors.left: compassBUSText.right
                            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.067
                            anchors.top: parent.top
                            anchors.topMargin: compassRect.height * 0.08
                            text: LocalStrings.getLocalTextValue("stat")
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }

                        Text{
                            id: compasspriorityText
                            height: compassRect.height * 0.2
                            width: compassRect.width * 0.18
                            anchors.left: compassPriorityText.left
                            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.058
                            anchors.top: parent.top
                            anchors.topMargin: compassRect.height * 0.08
                            text:  model.Status ? LocalStrings.getLocalTextValue("calibratedLabel") : LocalStrings.getLocalTextValue("calibrationRequire")
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }

                        Text{
                            id: compass1CheckboxText
                            height: compassRect.height * 0.2
                            width: compassRect.width * 0.1
                            anchors.left: compasspriorityText.right
                            anchors.top: parent.top
                            anchors.topMargin: compassRect.height * 0.082
                            text: LocalStrings.getLocalTextValue("useCompass")
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                            color:StyleGlobalConsts.getTextPrimaryColor()
                        }

                        GCSCheckbox{
                            id: compass1Checkbox
                            checked: model.checks
                            anchors.left: compass1CheckboxText.right
                            anchors.leftMargin: parent.height* 0.3
                            anchors.top: parent.top
                            anchors.topMargin: compassRect.height * 0.022
                            onCheckedChanged: {
                                if(index === 0)
                                    useCompass1 = checked ? 1 : 0
                                if(index === 1)
                                    useCompass2 = checked ? 1 : 0
                                if(index === 2)
                                    useCompass3 = checked ? 1 : 0
                            }
                        }
                        GCSSeperator {
                            id: compassSeperator
                            width: Qt.platform.os === "android" ? compassvalueRect.width * 0.87 : compassvalueRect.width// * 0.85
                            anchors.left: parent.left
                            anchors.top: compassidText.bottom
                            anchors.topMargin: Qt.platform.os === "android" ? compassvalueRect.height * 0.42 : compassvalueRect.height * 0.34
                            opacity: 0.5
                        }
                        GenericRoundButton{
                            id: calibrateAllButton
                            visible: index === listView.count - 1 ? true : false
                            enabled: (useCompass1 && compassDevId) || (useCompass2 && compassDevId2) || (useCompass3 && compassDevId3) === 1 ? true : false
                            anchors.right:parent.right
                            anchors.rightMargin: StyleGlobalConsts.windowHeight() *  0.075
                            anchors.top: compass1Checkbox.bottom
                            anchors.topMargin: compassRect.height * 1.1
                            textBtn:calibrateAll
                            isActive: true
                            onClicked: {
                                currentCompassString = ""

                                if(useCompass1 === 1 && compassDevId !== 0)
                                    currentCompassString = "Compass1"
                                if(useCompass2 === 1 && compassDevId2 !== 0)
                                    currentCompassString = currentCompassString+"   "+"Compass2"
                                if(useCompass3 === 1 && compassDevId3 !== 0 )
                                    currentCompassString = currentCompassString+"   "+"Compass3"

                                if(useCompass1 === 1 && useCompass2 === 1 && useCompass3 === 1)
                                {
                                    currentCompassString = "All compasses"
                                }

                                MavlinkAdapter.sendMavlinkMessage("COMPASS_USE",  useCompass1);
                                m_readParameter.updateValueInDatabase("COMPASS_USE", useCompass1);

                                MavlinkAdapter.sendMavlinkMessage("COMPASS_USE2",useCompass2);
                                m_readParameter.updateValueInDatabase("COMPASS_USE2",useCompass2);

                                MavlinkAdapter.sendMavlinkMessage("COMPASS_USE3",useCompass3);
                                m_readParameter.updateValueInDatabase("COMPASS_USE3",useCompass3);

                                compassObj.show()
                            }
                        }
                    }
                }
            }
        }
    }
}
