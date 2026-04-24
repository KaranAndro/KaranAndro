import QtQuick 2.0
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import NPNT_Data_helperLib 1.0
import QtQuick.Dialogs 1.2
import GeneraldatabaseUser 1.0
import GeneralCalculation 1.0
import SettingsHandlerLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import QtQuick 2.0
import QtMultimedia 5.4
import CameraGimbleControllerLib 1.0
import StyleGlobalConstsLib 1.0
import RestApiHelperLib 1.0
import VideoManagerLib 1.0

Rectangle {
    id: cameraConfigurationWndw
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property double _ar:                VideoManager.aspectRatio
    property var    _videoSettings:     VideoManager.videoSettings
    property var    _videoReceiver:     VideoManager.videoReceiver
    property var    _dynamicCameras:    true //_activeVehicle ? _activeVehicle.dynamicCameras : null
    property bool   _connected:         true
    property int    _curCameraIndex:    0//_dynamicCameras ? _dynamicCameras.currentCamera : 0
    property bool   _isCamera:          true //_dynamicCameras ? _dynamicCameras.cameras.count > 0 : false
    property bool   _hasZoom:           false //_camera && _camera.hasZoom
    onFocusChanged: {
        if(focus)
        {
            generalSettingsMessage.messageDescription = "Please wait while getting camera information."
            generalSettingsMessage.show()
            cameraSelector.currentIndex = CameraGimbleController.getCameraCurretIndex();
            var isVid1On = (_videoSettings.cameraId === 0)
            stream1RadioButton.checked  = isVid1On
            var isVid2on = (_videoSettings.cameraId === 1)
            stream2RadioButton.checked =  isVid2on
            var vidResol = (_videoSettings.videoResolution === 2)
            videoQalitySwitch.checked = vidResol
            //            resolutionSelector.model = CameraGimbleController.getAvailableCameraRes(cameraSelector.currentIndex);
            cameraUriTextEdit.text = _videoSettings.rtspUrl
            //            resolutionSelector.model = CameraGimbleController.getAvailableCameraRes(cameraSelector.currentIndex);
        }
    }

    KeyNavigation.tab: cameraSelector

//    Keys.onReleased: {
//        if(event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
//        {
//            CameraGimbleController.setCameraId(QtMultimedia.availableCameras[cameraSelector.currentIndex].deviceId,cameraSelector.currentIndex)
//            generalSettingsMessage.messageDescription = "Parameters are updated successfully."
//            generalSettingsMessage.show()
//        }
//    }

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
        id: generalSettingsMessage
        messageDescription: "Parameters are updated successfully."
        onOkButtonClickSignal: {
            generalSettingsMessage.hide()
        }
    }

    Rectangle{
        id: cameraConfigRect
        width: StyleGlobalConsts.getRectWidth()
        height: StyleGlobalConsts.getRectHeight()
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        //border.width: 1
        anchors.top: cameraConfigurationWndw.top
        anchors.horizontalCenter: cameraConfigurationWndw.horizontalCenter


        Label{
            id: cameraConfigLabel
            height: cameraConfigRect.height * 0.05
            width: cameraConfigRect.width * 0.5
            anchors.left: cameraConfigRect.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
            anchors.top: parent.top
            anchors.topMargin: cameraConfigRect.height * 0.05

            Text{
                id: cameraConfigLabelText
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: "CAMERA VIEW SETTINGS"
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "DemiBold"
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                font.letterSpacing: 2.77
                color: StyleGlobalConsts.getTextSecondaryColor()//"#040404"
            }
        }

        AeroGCSComboBox {
            id : cameraSelector
            width: StyleGlobalConsts.rpaSettingsTextEditWidth()
            height: StyleGlobalConsts.rpaSettingsTextEditHeight()
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
            anchors.top: cameraSelectorTopLabel.bottom
//            anchors.topMargin: cameraConfigRect.height * 0.1
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            model: QtMultimedia.availableCameras
            textRole:"displayName"
            focus: true
            ismodelData: false
        }

        Label{
            id: cameraSelectorTopLabel
            anchors.top: cameraConfigLabel.bottom
            anchors.topMargin: cameraConfigRect.height * 0.02
            anchors.left: cameraSelector.left
            width: cameraSelectorTopLabelText.contentWidth + 10
            height: cameraSelector.height * 0.3
            Text{
                id: cameraSelectorTopLabelText
                anchors.centerIn: parent
                text: "Camera"
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                font.weight: "DemiBold"
                color: StyleGlobalConsts.getTextSecondaryColor()//"#9696A0"
            }

        }

    GenericRectangle{
        id: cameraUriTextEdit
        anchors.left: cameraSelector.left
        anchors.top:cameraSelector.bottom
        anchors.topMargin:StyleGlobalConsts.windowHeight() * 0.08
        textBoxTitle:   "RTSP Camera Stream URL"
        text: qsTr("rtsp ://127.0.0.1:8554/fpv_stream")
        maximumLength:500
        placeHolder : "Default URL"
    }

        RadioButton{
            id: stream1RadioButton
            anchors.top: cameraUriTextEdit.bottom
            anchors.topMargin: cameraConfigRect.height * 0.03
            anchors.left: cameraUriTextEdit.left
            checked:        _videoSettings.cameraId === 0
            enabled:        !VideoManager.videoStreamControl.settingInProgress
            onClicked:      {
                _videoSettings.cameraId = 0
                VideoManager.videoStreamControl.currentCameraID = 0
                generalSettingsMessage.messageDescription = "Please wait 15 sec while changing settings"
                generalSettingsMessage.show()
            }
       }

        Label{
            id: stream1Label
            anchors.verticalCenter: stream1RadioButton.verticalCenter
            anchors.left: stream1RadioButton.right
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.03
            height: stream1LabelText.contentHeight
            width: stream1LabelText.contentWidth
            Text{
                id: stream1LabelText
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Stream1")
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                color: StyleGlobalConsts.getTextSecondaryColor()
            }

        }

        RadioButton{
            id: stream2RadioButton
            anchors.top: cameraUriTextEdit.bottom
            anchors.topMargin: cameraConfigRect.height *  0.03
            anchors.left: stream1Label.right
            anchors.leftMargin: stream1Label.width * 0.3
            checked:        _videoSettings.cameraId === 1
            enabled:        !VideoManager.videoStreamControl.settingInProgress
            onClicked:      {
                _videoSettings.cameraId = 1
                VideoManager.videoStreamControl.currentCameraID = 1
                generalSettingsMessage.messageDescription = "Please wait 15 sec while changing settings"
                generalSettingsMessage.show()
            }
        }

        Label{
            id: stream2Label
            anchors.verticalCenter: stream2RadioButton.verticalCenter
            anchors.left: stream2RadioButton.right
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.05
            Text{
                id: stream2LabelText
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Stream2")
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                color: StyleGlobalConsts.getTextSecondaryColor()
            }

        }

        Label{
            id: enableStreamingLabel
            anchors.top: stream1RadioButton.bottom
            anchors.topMargin: cameraConfigRect.height * 0.03
            anchors.left: cameraSelector.left
            Text{
                id: enableStreamingLabelText
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Enable Stream")
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                color: StyleGlobalConsts.getTextSecondaryColor()
            }

        }

        GCSSwitch{
            id: enableStreamSwitch
            anchors.verticalCenter: enableStreamingLabel.verticalCenter
            anchors.left: stream2Label.left
            checked:        _videoSettings.streamEnabled
            onCheckedChanged: {
                if(checked) {
                    _videoSettings.streamEnabled = 1
                    _videoReceiver.start()
                } else {
                    _videoSettings.streamEnabled = 0
                    _videoReceiver.stop()
                }
                generalSettingsMessage.messageDescription = "Please wait 15 sec while changing settings"
                generalSettingsMessage.show()
            }

        }

        Label{
            id: videoQualityLabel
            anchors.top: enableStreamingLabel.bottom
            anchors.topMargin: cameraConfigRect.height * 0.03
            anchors.left: cameraSelector.left
            Text{
                id: videoQualityLabelText
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("1080 Video")
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                color: StyleGlobalConsts.getTextSecondaryColor()
            }

        }

        GCSSwitch{
            id: videoQalitySwitch
            anchors.verticalCenter: videoQualityLabel.verticalCenter
            anchors.left: enableStreamSwitch.left
            enabled:        !VideoManager.videoStreamControl.settingInProgress
            checked:        (_videoSettings.videoResolution === 2)
                            || ((_videoSettings.videoResolution === 0)
                                &&(VideoManager.videoStreamControl.videoResolution === "1920x1080"))
            onCheckedChanged: {
                VideoManager.videoStreamControl.fhdEnabledChanged(checked)
                generalSettingsMessage.messageDescription = "Please wait while changing settings"
                generalSettingsMessage.show()
            }
        }

        RoundButton{
            id: updateButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.05
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.07
            width: StyleGlobalConsts.defaultButtonWidth()
            height: StyleGlobalConsts.defaultButtonHeight()
            radius: StyleGlobalConsts.defaultButtonRadius()
            palette {
                button: StyleGlobalConsts.getThemeColor()
            }
            Text{
                id: updateButtonText
                anchors.centerIn: updateButton
                text: LocalStrings.getLocalTextValue("update")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
                color: StyleGlobalConsts.getSolidButtonTextColor()
                font.letterSpacing: 0.5
            }
            onClicked: {
                generalSettingsMessage.messageDescription = "Parameters are updated successfully."
                generalSettingsMessage.show()
                console.log("Update Camera Config Clicked")
                if(cameraUriTextEdit.text.indexOf("rtsp://") != -1)
                {
                    console.log("New camera uri")
//                    _videoSettings.setRtspUrl(cameraUriTextEdit.text)
                    VideoManager._rtspUrlChanged(cameraUriTextEdit.text)
                }
                else
                {                    
                    VideoManager._rtspUrlChanged("")
                    cameraUriTextEdit.text = _videoSettings.rtspUrl
                }
                if((cameraSelector.count > 0) && (cameraSelector.currentIndex > -1))
                    CameraGimbleController.setCameraId(QtMultimedia.availableCameras[cameraSelector.currentIndex].deviceId,cameraSelector.currentIndex)
            }
        }
    }


    /*-------------------------------- Vehicle Details -------------------------------*/
    VehicleDetailsComponent{
        id: vehicleDetailsComponent
        anchors.verticalCenter: cameraConfigRect.verticalCenter
        anchors.left: cameraConfigRect.right
    }

    DropShadow {
        id: dropShadowReactangleVehicle
        anchors.fill: vehicleDetailsComponent
        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
        radius: StyleGlobalConsts.getDropshadowRadius()
        samples: StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getDropshadowColor()
        source: vehicleDetailsComponent
    }

    DropShadow {
        id: dropshadowGeneralSettings
        anchors.fill: cameraConfigRect
        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
        radius: StyleGlobalConsts.getDropshadowRadius()
        samples: StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getDropshadowColor()
        source: cameraConfigRect
    }

}
