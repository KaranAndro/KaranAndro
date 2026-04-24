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
    height:StyleGlobalConsts.getRectHeight() *0.55*0.9
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    property bool camParamCheck: true

    property var cameraConfigArray: []
    property string m_surveyComboboxname :""
    property string m_cameraDimentionUnit : "mm"
    property string m_sensorHeight
    property string m_sensorWidth
    property string m_focalLength
    property int m_camSource

    ReadDatabase
    {
        id: readdata
    }

    ListModel{
        id : cameraConfigModel
    }

    function cameraConfig()
    {
        cameraConfigArray = SettingsHandler.readCameraConfigData()
        cameraConfigModel.append({"displayName":"Add Camera"})

        for(var i = 0;i<cameraConfigArray.length;i++){
            cameraConfigModel.append({"displayName":cameraConfigArray[i].name})
        }
    }

    function cameraValue(){
        if(newCamera.visible === true){
            newCamera.visible = false
            cameraSelector.visible = true
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkUpdtBtnCamSor")+" "
                      +LocalStrings.getLocalLogsTextValue("camtype")+newCameraText.text+" "
                      +LocalStrings.getLocalLogsTextValue("snH")+
                      sensorHeightRect.textBoxText+" "+LocalStrings.getLocalLogsTextValue("snW")
                      +sensorWidthRect.textBoxText+" "+LocalStrings.getLocalLogsTextValue("snFl")+cameraFocallengthRect.textBoxText)
            SettingsHandler.newCameraValues(newCameraText.text, sensorHeightRect.textBoxText, sensorWidthRect.textBoxText, cameraFocallengthRect.textBoxText, "0", "0")
            cameraConfigModel.clear()
            cameraConfigArray = SettingsHandler.readCameraConfigData()
            cameraConfig()
            cameraSelector.setText = newCameraText.text
            sensorHeightRect.enabled = false
            sensorWidthRect.enabled = false
            cameraFocallengthRect.enabled = false
            m_sensorHeight = sensorHeightRect.textBoxText
            m_sensorWidth = sensorWidthRect.textBoxText
            m_focalLength = cameraFocallengthRect.textBoxText
        }
        else{
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkUpdtBtnCamSor")+" "
                      +LocalStrings.getLocalLogsTextValue("camtype")
                      +cameraSelector.setText+" "+LocalStrings.getLocalLogsTextValue("snH")+
                      sensorHeightRect.textBoxText+" "+
                      LocalStrings.getLocalLogsTextValue("snW")+sensorWidthRect.textBoxText+" "+
                      LocalStrings.getLocalLogsTextValue("snFl")+cameraFocallengthRect.textBoxText)
            SettingsHandler.setCameraValue("name", cameraSelector.setText)
            SettingsHandler.setSHValue("sensor_height",sensorHeightRect.textBoxText)
            SettingsHandler.setSWValue("sensor_width",sensorWidthRect.textBoxText)
            SettingsHandler.setFLValue("focal_length",cameraFocallengthRect.textBoxText)
        }
    }

    function refresh(){

        cameraSelector.visible = true
        newCamera.visible = false

        cameraFocallengthRect.visible = true
        sensorHeightRect.visible = true
        sensorWidthRect.visible = true

        cameraFocallengthRect.enabled = false
        sensorHeightRect.enabled = false
        sensorWidthRect.enabled=false

        cameraConfigModel.clear()
        cameraConfigArray = SettingsHandler.readCameraConfigData()
        cameraConfig()
        var camera = SettingsHandler.getCameraValue("name");
        cameraSelector.setText = camera

        m_sensorHeight = SettingsHandler.getSHValue("sensor_height")
        sensorHeightRect.textBoxText = m_sensorHeight

        m_sensorWidth = SettingsHandler.getSWValue("sensor_width")
        sensorWidthRect.textBoxText = m_sensorWidth

        m_focalLength = SettingsHandler.getFLValue("focal_length")
        cameraFocallengthRect.textBoxText =m_focalLength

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
        width:  StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() *0.55*0.9
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.top: cameraSettingsItem.top
        property real rectWidth: (cameraSettingsMainRect.width)/3
        z:1
        radius:8

        GenericComboBox {
            id : cameraSelector
            anchors.top: parent.top
            anchors.topMargin: cameraSettingsMainRect.height * 0.23
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.062
            model:cameraConfigModel
            textRole: LocalStrings.getLocalTextValue("displayName")
            titleText: LocalStrings.getLocalTextValue("camTyp")
            ismodelData: true

            onCurrentIndexChanged: {
                if(cameraSelector.currentIndex === 0){
                    newCamera.visible = true
                    newCameraText.text = ""
                    cameraSelector.visible = false
                    sensorHeightRect.enabled = true
                    sensorWidthRect.enabled = true
                    cameraFocallengthRect.enabled = true
                    m_sensorHeight = sensorHeightRect.textBoxText
                    m_sensorWidth = sensorWidthRect.textBoxText
                    m_focalLength = cameraFocallengthRect.textBoxText
                }
                else{
                    cameraSelector.setText = cameraConfigArray[currentIndex - 1].name
                    newCamera.visible = false
                    cameraSelector.visible = true
                    sensorHeightRect.enabled = false
                    sensorWidthRect.enabled = false
                    cameraFocallengthRect.enabled = false
                    sensorHeightRect.textBoxText = cameraConfigArray[currentIndex - 1].sensor_height
                    sensorWidthRect.textBoxText = cameraConfigArray[currentIndex - 1].sensor_width
                    cameraFocallengthRect.textBoxText = cameraConfigArray[currentIndex - 1].focal_length
                    m_sensorHeight = sensorHeightRect.textBoxText
                    m_sensorWidth = sensorWidthRect.textBoxText
                    m_focalLength = cameraFocallengthRect.textBoxText
                }
            }
        }

        GenericRectangle {
            id : sensorHeightRect
            anchors.top: cameraSelector.bottom
            anchors.topMargin: cameraSettingsMainRect.height * 0.17
            anchors.left: parent.left
            anchors.leftMargin: parent.width*0.062
            textBoxText: m_sensorHeight
            textBoxTitle : LocalStrings.getLocalTextValue("sensorHeightLabel")
            textBoxUnit : m_cameraDimentionUnit

        }

        GenericRectangle {
            id : sensorWidthRect
            anchors.top: cameraSelector.bottom
            anchors.topMargin: cameraSettingsMainRect.height * 0.17
            anchors.horizontalCenter: parent.horizontalCenter
            textBoxText: m_sensorWidth
            textBoxTitle :  LocalStrings.getLocalTextValue("sensorWidthLabel")
            textBoxUnit : m_cameraDimentionUnit

        }

        GenericRectangle {
            id : cameraFocallengthRect
            anchors.top: cameraSelector.bottom
            anchors.topMargin: cameraSettingsMainRect.height * 0.17
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.062
            textBoxText: m_focalLength
            textBoxTitle : LocalStrings.getLocalTextValue("focalLengthLabel")
            textBoxUnit : m_cameraDimentionUnit

        }

        Rectangle{
            id: newCamera
            visible: false
            height: cameraSelector.height
            width:cameraSelector.width
            radius:  StyleGlobalConsts.rpaSettingsTextEditRadius() * 0.6
            anchors.left: cameraSelector.left
            anchors.top: cameraSelector.top
            border.color: StyleGlobalConsts.getGenericComponentColor()
            color: StyleGlobalConsts.getGenericComponentColor()
            TextInput{
                id: newCameraText
                width: newCamera.width * 0.8
                height: newCamera.height
                verticalAlignment: Text.AlignVCenter
                font.letterSpacing: 1
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                anchors.horizontalCenter: newCamera.horizontalCenter
                anchors.verticalCenter: newCamera.verticalCenter
                anchors.left: newCamera.left
                anchors.leftMargin: 20
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                maximumLength: 30
                clip: true
                focus: true
                text: ""
                color: StyleGlobalConsts.getTextSecondaryColor()
                validator: RegExpValidator { regExp: /[0-9A-Za-z_' ']+/ }
            }
            Label {
                id : cameraCustomLabel
                text: LocalStrings.getLocalTextValue("camTyp")
                anchors.left: newCamera.left
                anchors.top: newCameraText.top
                anchors.topMargin: newCameraText.height*(-0.65)
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                height: newCamera.height*1.5
                width: newCamera.width
            }



            Image {
                id : buttonListImage
                width: 13
                height: 13
                anchors.right: parent.right
                anchors.rightMargin: parent.width * 0.064
                anchors.verticalCenter: newCamera.verticalCenter
                fillMode: Image.PreserveAspectFit
                source:StyleGlobalConsts.getThemeAssetPath("asset") +  "rpaDropDown.png"
                MouseArea{
                    anchors.fill: parent
                    onClicked:{
                        newCamera.visible = false
                        cameraSelector.visible = true
                        cameraConfigModel.clear()
                        cameraConfigArray = SettingsHandler.readCameraConfigData()
                        cameraConfig()
                        newCameraText.text = ""
                    }
                }
            }
        }

        GenericRoundButton{
            id: camtypeUpdateBtn
            anchors.bottom: parent.bottom
            anchors.bottomMargin: cameraSettingsMainRect.height * 0.23
            anchors.right: parent.right
            anchors.rightMargin: parent.width*0.062
            isActive:true
            textBtn:LocalStrings.getLocalTextValue("update")
            onClicked: {
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkUpdtBtnCamSet"))
                cameraValue()
                generalSettingsMessage.messageDescription = LocalStrings.getLocalTextValue("paramUpdate")
                GCSLogs.i(t,LocalStrings.getLocalTextValue("paramUpdate"))
                generalSettingsMessage.show()
                //console.log("cameraSelector.currentindex",cameraSelector.currentIndex)
                SettingsHandler.setCameraValue("name", cameraSelector.setText)
                SettingsHandler.setSHValue("sensor_height",sensorHeightRect.textBoxText)
                SettingsHandler.setSWValue("sensor_width",sensorWidthRect.textBoxText)
                SettingsHandler.setFLValue("focal_length",cameraFocallengthRect.textBoxText)

            }
        }
    }
}
