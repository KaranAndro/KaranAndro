import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Dialogs 1.2
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import SetFlightParametersLib 1.0
import ReadDatabaseLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import CompassSensorParametersLib 1.0
import "../../../GenericComp"
import "../../../"


Rectangle {
    id: compassConfItem
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property double compassDeclinationAngle
    property int compassFitnessIndex


    SetFlightParameters
    {
        id : serialParamSettings
    }
    ReadDatabase
    {
        id: readdata

    }

    property var compassDecVal;

    onFocusChanged: {
        if(focus)
        {
            CompassSensorParameters.getUpdatedCompassSensorParameters()
            compassDeclinationAngle = CompassSensorParameters.getCompassDeclinationAngle().toFixed(2)
            compassDeclinationRect.textBoxText = compassDeclinationAngle
            compassFitnessIndex = CompassSensorParameters.getCompassFitnessIndex()
            compassHealthCombobox.currentIndex = compassFitnessIndex
        }
    }

    FontLoader {
        id:openSansRegular
        source:'/Fonts/Open_Sans_Regular.ttf'
    }

    FontLoader {
        id: montserratRegular
        source:'/Fonts/Montserrat-Regular.ttf'
    }

    FontLoader {
        id: robotoRegular
        source:'/Fonts/Roboto-Regular.ttf'
    }

    FontLoader{
        id: redHatRegular
        source: '/Fonts/RedHatDisplay-Regular.ttf'
    }



    MessageBox{
        id: compassConfMessage
        messageDescription:LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            compassConfMessage.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        messageDetails:  LocalStrings.getLocalTextValue("ok")
        messageDescription: LocalStrings.getLocalTextValue("doYuConecDev")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
        onCancelButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    MessageBox{
        id: compassDecValueMessage
        messageDescription: LocalStrings.getLocalTextValue("entVal")
        onOkButtonClickSignal: {
            compassDeclinationRect.textBoxText = ""
            compassDecValueMessage.hide()
        }
    }

    Rectangle
    {
        id: compassConfRect
        width: StyleGlobalConsts.getRectWidth()
        height: StyleGlobalConsts.getRectHeight()
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        anchors.top: compassConfItem.top

        Label{
            id: compassSettingsLabel
            height: compassConfRect.height * 0.05
            width: compassConfRect.width * 0.5
            anchors.left: compassConfRect.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
            anchors.top: parent.top
            anchors.topMargin: compassConfRect.height * 0.05

            Text{
                id: compassSettingsLabelText
                anchors.verticalCenter: parent.verticalCenter
                text:  LocalStrings.getLocalTextValue("compassSett")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "DemiBold"
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getThemeColor()
            }
        }


        GenericRectangle{
            id: compassDeclinationRect
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
            anchors.top: compassSettingsLabel.bottom
            textBoxTitle: LocalStrings.getLocalTextValue("compassDecl")
            textBoxUnit: LocalStrings.getLocalTextValue("rad")
            textBoxRange: LocalStrings.getLocalTextValue("m-3.14_3.14")
            validator: DoubleValidator{bottom: -3.14;top: 3.14;}
        }

        GenericComboBox{
            id: compassHealthCombobox
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
            anchors.top: compassDeclinationRect.bottom
            anchors.topMargin:StyleGlobalConsts.windowHeight() * 0.08
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
            font.weight: "Normal"
            titleText: LocalStrings.getLocalTextValue("compassFitness")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            model:[  LocalStrings.getLocalTextValue("compassVeryStrict"),
                LocalStrings.getLocalTextValue("compassStrict"),
                LocalStrings.getLocalTextValue("compassDefault"),
                LocalStrings.getLocalTextValue("compassRalaxed")
            ]
            background: Rectangle {
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
            }
        }


        Label{
            id: compassHealthInstructLabel
            height: compassHealthCombobox.height * 0.3
            anchors.right: compassHealthCombobox.right
            anchors.top: compassHealthCombobox.bottom
            anchors.topMargin: compassHealthCombobox.height * 0.05
            text: LocalStrings.getLocalTextValue("relaxFitness")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.weight: "DemiBold"
            font.letterSpacing: 1
            font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
            color: StyleGlobalConsts.getTextSecondaryColor()
        }



        GenericRoundButton{
            id: updateButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.05
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.06
            isActive:true
            textBtn:  LocalStrings.getLocalTextValue("update")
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



    /*-------------------------------- Vehicle Details -------------------------------*/

    VehicleDetailsComponent{
        id: vehicleDetailsComponent
        visible: false
        anchors.verticalCenter: compassConfRect.verticalCenter
        anchors.left: compassConfRect.right
    }


    DropShadow {
        id: dropShadowReactangleVehicle
        visible: false
        anchors.fill: vehicleDetailsComponent
        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
        radius: StyleGlobalConsts.getDropshadowRadius()
        samples: StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getDropshadowColor()
        source: vehicleDetailsComponent
    }

    DropShadow {
        id: dropshadow1
        anchors.fill: compassConfRect
        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
        radius: StyleGlobalConsts.getDropshadowRadius()
        samples: StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getDropshadowColor()
        source: compassConfRect
    }
}
