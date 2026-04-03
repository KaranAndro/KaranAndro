import QtQuick 2.12
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.1
import QtQuick 2.9
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Controls.Styles 1.4
import QtQuick.Controls.Material 2.2

import StyleGlobalConstsLib 1.0
import SerialPortLib 1.0
import LocalStringsLib 1.0
import CameraGimbalSettingsLib 1.0
import CameraGimbleControllerLib 1.0
import "../../../GenericComp"

Rectangle{
    id : gimbalWidgetRec
    width: StyleGlobalConsts.windowWidth()* 0.18
    height:StyleGlobalConsts.windowHeight() *0.121
    z: 10
    color: StyleGlobalConsts.getTransparentColor()

    property bool gimbalSettingsSwitch : false


    function camGimbalSliderValue()
    {
        CameraGimbleController.getAllUpdateValueFromDatabase()
        gcsYawSlider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalYawPWM()
        gcsPitchSlider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalPitchPWM()
        gcsRollslider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalRollPWM()

    }
    function gimbalSwitchValue()
    {
        if(gimbalSettingsSwitch === true){
            CameraGimbalSettings.setCameraGimbalRollPitchYawValue(gcsPitchSlider.value, gcsYawSlider.value)
        }
        else{
            gcsYawSlider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalYawPWM()
            gcsPitchSlider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalPitchPWM()
            gcsRollslider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalRollPWM()
        }

    }

    Rectangle{
        id:gimbalSettingsRectangle
        state: "ON"
        width: StyleGlobalConsts.windowWidth() * 0.18
        height: StyleGlobalConsts.windowHeight()  *0.121
        anchors.top: parent.top
        radius: width * 0.02
        color: StyleGlobalConsts.getGenericComponentColor()
        states: [
            State {
                name: "ON"
                PropertyChanges { target: gimbalSettingsRectangle; width : StyleGlobalConsts.windowWidth() * 0.277 }
                PropertyChanges { target:  gimballLabel ; opacity :1.0}
                PropertyChanges { target:  gimbalRClLabel; opacity : 1.0}
                PropertyChanges { target:  gimbalGCSlLabel ; opacity : 1.0}
                PropertyChanges { target:  rcButton ; opacity : 1.0}
                PropertyChanges { target:  gcsButton ; opacity:1.0}
                PropertyChanges { target:  gcsYawSlider ; visible:true}
                PropertyChanges { target:  gcsPitchSlider ; visible:true}
                PropertyChanges { target:  rcYawLabel ; visible:true}
                PropertyChanges { target:  rcPitchLabel ; visible:true}

            },
            State {
                name: "OFF"
                PropertyChanges { target: gimbalSettingsRectangle; width:0}
                PropertyChanges { target:  gimballLabel ; opacity:0}
                PropertyChanges { target:  gimbalRClLabel; opacity:0}
                PropertyChanges { target:  gimbalGCSlLabel ; opacity:0}
                PropertyChanges { target:  rcButton ; opacity:0}
                PropertyChanges { target:  gcsButton ; opacity:0}
                PropertyChanges { target:  gcsYawSlider ; visible:false}
                PropertyChanges { target:  gcsPitchSlider ; visible:false}
                PropertyChanges { target:  rcYawLabel ; visible:false}
                PropertyChanges { target:  rcPitchLabel ; visible:false}
            }
        ]
        transitions: [
            Transition {
                from: "ON"
                to: "OFF"
                NumberAnimation {
                    target: gimbalSettingsRectangle;
                    easing.type: Easing.Linear;
                    properties: "width";
                    duration: 250;
                }
            },
            Transition {
                from: "OFF"
                to: "ON"
                NumberAnimation{
                    target: gimbalSettingsRectangle
                    easing.type: Easing.Linear;
                    properties: "width";
                    duration: 250;

                }
            }
        ]

        Label {
            id : gimballLabel
            anchors.left: gimbalSettingsRectangle.left
            anchors.leftMargin:Qt.platform.os == "android" ? gimbalSettingsRectangle.width*0.06 : gimbalSettingsRectangle.width * 0.06
            anchors.top: gimbalSettingsRectangle.top
            anchors.topMargin:gimbalSettingsRectangle.height*0.14
            text: LocalStrings.getLocalTextValue("gimbalLabel")
            font.pixelSize:StyleGlobalConsts.getRPASettingsLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTabbarSelectionColor()
        }

        Label {
            id : gimbalRClLabel
            anchors.left: gimballLabel.right
            anchors.leftMargin: Qt.platform.os == "android" ? StyleGlobalConsts.getButtonPixelSize() *0.1 : StyleGlobalConsts.getButtonPixelSize() * 3
            anchors.verticalCenter: gimballLabel.verticalCenter
            text: LocalStrings.getLocalTextValue("rc")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getMsgBoxColor()
        }

        GenericRadioButton {
           id: rcButton
           anchors.left: gimbalRClLabel.right
           anchors.leftMargin: parent.width * 0.03
           anchors.verticalCenter: gimbalRClLabel.verticalCenter
           radioButtonColorChange : StyleGlobalConsts.getThemeColor()
           checked: true
           onCheckedChanged: {
               if (checked) {
                   gimbalSettingsSwitch = false
                   gcsYawSlider.enabled = false
                   gcsPitchSlider.enabled = false
               }
           }
        }

        Label {
            id : gimbalGCSlLabel
            anchors.left: rcButton.right
            anchors.leftMargin: Qt.platform.os == "android" ? gimbalSettingsRectangle.width * 0.05 : gimbalSettingsRectangle.width*0.08
            anchors.verticalCenter: rcButton.verticalCenter
            text: LocalStrings.getLocalTextValue("gcs")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getMsgBoxColor()
        }

        GenericRadioButton {
            id: gcsButton
            anchors.left: gimbalGCSlLabel.right
            anchors.leftMargin: parent.width * 0.03
            anchors.verticalCenter: gimbalGCSlLabel.verticalCenter
            radioButtonColorChange : StyleGlobalConsts.getThemeColor()
            onCheckedChanged: {
                if (checked) {
                    gimbalSettingsSwitch = true
                    gcsYawSlider.enabled = true
                    gcsPitchSlider.enabled = true
                }
            }
        }

        Label{
            id : rcRollLabel
            visible: false //to hide roll
            anchors.verticalCenter: gcsRollslider.verticalCenter
            anchors.left: gimbalSettingsRectangle.left
            anchors.leftMargin: gimbalSettingsRectangle.width*0.08
            text: LocalStrings.getLocalTextValue("roll")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextPrimaryColor()
        }

        GCSSlider{
            id:gcsRollslider
            visible: false
            from: CameraGimbleController.getRollMinServoPwmLimit()
            to: CameraGimbleController.getRollMaxServoPwmLimit()
            width: gimbalSettingsRectangle.width*0.6
            anchors.right:  gimbalSettingsRectangle.right
            anchors.rightMargin: gimbalSettingsRectangle.width*0.10
            anchors.top: gimbalSettingsRectangle.top
            anchors.topMargin: gimbalSettingsRectangle.height*0.3
            gcsSliderHeight: StyleGlobalConsts.getRectHeight() * 0.015
            gcsSliderHandleWidth : gimbalSettingsRectangle.width*0.01
            gcsSliderHandleHeight : gimbalSettingsRectangle.height*0.01
        }

        Label{
            id : rcPitchLabel
            text: LocalStrings.getLocalTextValue("pitch")
            anchors.left: gimbalSettingsRectangle.left
            anchors.leftMargin: gimbalSettingsRectangle.width * 0.06
            anchors.verticalCenter: gcsPitchSlider.verticalCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color: StyleGlobalConsts.getTabbarSelectionColor()
        }

        GCSSlider{
            id: gcsPitchSlider
            from: CameraGimbleController.getTiltMinServoPwmLimit()
            to: CameraGimbleController.getTiltMaxServoPwmLimit()
            anchors.right:  gimbalSettingsRectangle.right
            anchors.rightMargin: gimbalSettingsRectangle.width * 0.32
            anchors.top: gimbalSettingsRectangle.top
            anchors.topMargin: gimbalSettingsRectangle.height*0.4
            width: gimbalSettingsRectangle.width * 0.5
            gcsSliderHeight: StyleGlobalConsts.getRectHeight() * 0.015
            gcsSliderHandleWidth : gimbalSettingsRectangle.width*0.01
            gcsSliderHandleHeight : gimbalSettingsRectangle.height*0.01
            onValueChanged: {
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle"))
                {
                    if(MySerialPort.isSerialPortOpen() === true && gimbalSettingsSwitch === true)
                    {
                        if(CameraGimbalSettings.getCameraGimbalYawPWM() >= 800 && CameraGimbalSettings.getCameraGimbalPitchPWM() >= 800){
                            if(CameraGimbalSettings.getCameraGimbalYawPWM() <= 2500 && CameraGimbalSettings.getCameraGimbalPitchPWM() <= 2500){
                                CameraGimbalSettings.setCameraGimbalRollPitchYawValue(gcsPitchSlider.value, gcsYawSlider.value)
                            }
                        }
                    }
                }
            }
        }

        Label{
            id : rcYawLabel
            text: LocalStrings.getLocalTextValue("yaw")
            width: contentWidth + 10
            anchors.verticalCenter: gcsYawSlider.verticalCenter
            anchors.left: gimbalSettingsRectangle.left
            anchors.leftMargin: gimbalSettingsRectangle.width * 0.06
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color: StyleGlobalConsts.getTabbarSelectionColor()
        }

        GCSSlider{
            id: gcsYawSlider
            from: CameraGimbleController.getPanMinServoPwmLimit()
            to: CameraGimbleController.getPanMaxServoPwmLimit()-0.1
            gcsSliderHeight: StyleGlobalConsts.getRectHeight() * 0.015
            gcsSliderHandleWidth : gimbalSettingsRectangle.width*0.01
            gcsSliderHandleHeight : gimbalSettingsRectangle.height*0.01
            anchors.right:  gimbalSettingsRectangle.right
            anchors.rightMargin: gimbalSettingsRectangle.width * 0.32
            anchors.top: gimbalSettingsRectangle.top
            anchors.topMargin: gimbalSettingsRectangle.height*0.68
            width: gimbalSettingsRectangle.width * 0.5
            onValueChanged: {
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle"))
                {
                    if(MySerialPort.isSerialPortOpen() === true && gimbalSettingsSwitch === true)
                    {
                        if(CameraGimbalSettings.getCameraGimbalYawPWM() >= 800 && CameraGimbalSettings.getCameraGimbalPitchPWM() >= 800){
                            if(CameraGimbalSettings.getCameraGimbalYawPWM() <= 2500 && CameraGimbalSettings.getCameraGimbalPitchPWM() <= 2500){
                                CameraGimbalSettings.setCameraGimbalRollPitchYawValue(gcsPitchSlider.value, gcsYawSlider.value)
                            }
                        }
                    }
                }
            }
        }
    }
}
