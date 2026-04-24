import QtQuick 2.0
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import LocalStringsLib 1.0
import SerialPortLib 1.0
import CameraGimbleControllerLib 1.0
import StyleGlobalConstsLib 1.0
import QtQuick.Dialogs 1.2
import QtMultimedia 5.4
import VideoManagerLib 1.0
import ReadDatabaseLib 1.0
import MavlinkAdapterLib 1.0
import SettingsHandlerLib 1.0
import MissionHelperLib 1.0
import "../../GenericComp"
import "../../"
import GCSLogsLib 1.0
Rectangle {
    id: cameraSettingsItem
    visible: true
    width:  StyleGlobalConsts.getRectWidth() * 1.4
    height:StyleGlobalConsts.getRectHeight() *0.43*0.9
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    property double _ar:                VideoManager.aspectRatio
    property var    _videoSettings:     VideoManager.videoSettings
    property var    _videoReceiver:     VideoManager.videoReceiver
    property var    _dynamicCameras:    true
    property bool   _connected:         true
    property int    _curCameraIndex:    0
    property bool   _isCamera:          true
    property bool   _hasZoom:           false
    property int m_camSource
    property string t:objectName

    ReadDatabase
    {
        id: readdata
    }

    function refresh(){

        CameraGimbleController.getAllUpdateValueFromDatabase()
        usbCombo.currentIndex = CameraGimbleController.getCameraCurretIndex();
        usbCombo.currentIndex = CameraGimbleController.getCameraCurretIndex();
        var isVid1On = (_videoSettings.cameraId === 0)
        var isVid2on = (_videoSettings.cameraId === 1)
        var vidResol = (_videoSettings.videoResolution === 2)
        cameraUriTextEdit.text = _videoSettings.rtspUrl

        m_camSource=CameraGimbleController.getCameraSourceValue("Value")

        cameraSource.currentIndex = m_camSource
    }

    MessageBox{
        id: generalSettingsMessage
        messageDescription: LocalStrings.getLocalTextValue("paramUpdate")
        onOkButtonClickSignal: {
            generalSettingsMessage.hide()
        }
    }

    Rectangle{
        id: cameraSettingsMainRect
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() *0.43*0.9
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.top: cameraSettingsItem.top
        property real rectWidth: (cameraSettingsMainRect.width)/3
        z:1
        radius:8

        GenericComboBox {
            id : cameraSource
            anchors.top: parent.top
            anchors.topMargin: cameraSettingsMainRect.height * 0.29
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.062
            model: [LocalStrings.getLocalTextValue("uSB"),LocalStrings.getLocalTextValue("rTSP"),LocalStrings.getLocalTextValue("disable")]
            textRole: LocalStrings.getLocalTextValue("displayName")
            titleText: LocalStrings.getLocalTextValue("camSrc")
            focus: true
            setText: m_camSource
            ismodelData: true
            onCurrentIndexChanged: {
                cameraSource.setText=cameraSource.model[currentIndex]
                if (currentIndex === 0) {
                    usbCombo.visible=true
                    cameraUriTextEdit.visible = false
                    enableStreamingLabel.visible = false
                    enableStreamSwitch.visible = false
                } else if (currentIndex === 1) {
                    usbCombo.visible=false
                    cameraUriTextEdit.visible = true
                    enableStreamingLabel.visible = true
                    enableStreamSwitch.visible = true
                } else if (currentIndex === 2) {
                    cameraUriTextEdit.visible = false
                    enableStreamingLabel.visible = false
                    enableStreamSwitch.visible = false
                    usbCombo.visible=false
                }

            }
        }

        GenericRectangle{
            id: cameraUriTextEdit
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: cameraSettingsMainRect.height * 0.29
            textBoxTitle:  LocalStrings.getLocalTextValue("rTSPCamURL")
            text: LocalStrings.getLocalTextValue("streamURL")
            allowValidation :false
            maximumLength:500
            placeHolder : LocalStrings.getLocalTextValue("streamURL")
        }

        Label{
            id: enableStreamingLabel
            anchors.top: parent.top
            anchors.topMargin: cameraSettingsMainRect.height * 0.32
            anchors.left: cameraUriTextEdit.right
            anchors.leftMargin: parent.width*0.08
            text: LocalStrings.getLocalTextValue("enableStream")
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()*1.2
            color: StyleGlobalConsts.getTextSecondaryColor()
        }

        GCSSwitch{
            id: enableStreamSwitch
            anchors.top: parent.top
            anchors.topMargin: cameraSettingsMainRect.height * 0.295
            anchors.left: enableStreamingLabel.right
            anchors.leftMargin: parent.width*0.062
            checked:        _videoSettings.streamEnabled
            onCheckedChanged: {
                if(checked) {
                    _videoSettings.streamEnabled = 1
                    _videoReceiver.start()
                } else {
                    _videoSettings.streamEnabled = 0
                    _videoReceiver.stop()
                }
                generalSettingsMessage.messageDescription = LocalStrings.getLocalTextValue("changingSettings")
                generalSettingsMessage.show()
            }
        }

        GenericComboBox {
            id : usbCombo
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: cameraSettingsMainRect.height * 0.29
            model:QtMultimedia.availableCameras
            textRole: LocalStrings.getLocalTextValue("displayName")
            titleText: LocalStrings.getLocalTextValue("uSBCamera")
            ismodelData: true
        }

        GenericRoundButton{
            id: updateButton1
            anchors.bottom: parent.bottom
            anchors.bottomMargin: cameraSettingsMainRect.height * 0.29
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.062
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("update")
            onClicked: {
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkUpdtBtnCamSor"))
                generalSettingsMessage.messageDescription = LocalStrings.getLocalTextValue("paramUpdate")
                generalSettingsMessage.show()
                GCSLogs.i(t,LocalStrings.getLocalTextValue("paramUpdate"))
                m_camSource = cameraSource.currentIndex

                CameraGimbleController.setCameraSourceValue("Value",m_camSource)

                if(cameraUriTextEdit.text.indexOf("rtsp://") != -1)
                {
                    _videoSettings.rtspUrl = cameraUriTextEdit.text
                }
                else
                {
                    VideoManager._rtspUrlChanged("")
                    cameraUriTextEdit.text = _videoSettings.rtspUrl
                }
                if((usbCombo.count > 0) && (usbCombo.currentIndex > -1)){
                    CameraGimbleController.setCameraId(QtMultimedia.availableCameras[usbCombo.currentIndex].deviceId,usbCombo.currentIndex)
                }
            }
        }

    }
}
