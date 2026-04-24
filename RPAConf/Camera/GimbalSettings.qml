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
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height:StyleGlobalConsts.getRectHeight() *1.15*0.9
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property int valtiltGimbleOutChannel;
    property int valtiltGimbleRCChannel;
    property int valtiltGimbleAngleMin;
    property int valtiltGimbleAngleMax;
    property int valtiltServoPWMMin;
    property int valtiltServoPWMMax;
    property int valtiltGimbleServoReverse;

    property int valrollGimbleOutChannel;
    property int valrollGimbleRCChannel;
    property int valrollGimbleAngleMin;
    property int valrollGimbleAngleMax;
    property int valrollServoPWMMin;
    property int valrollServoPWMMax;
    property int valrollGimbleServoReverse;

    property int valpanGimbleOutChannel;
    property int valpanGimbleRCChannel;
    property int valpanGimbleAngleMin;
    property int valpanGimbleAngleMax;
    property int valpanServoPWMMin;
    property int valpanServoPWMMax;
    property int valpanGimbleServoReverse;

    property int valgimbalType;
    property int valdefaultMode;

    property bool camParamCheck: true




    function refresh() {
        camSettingParamtr()
    }
    function camSettingParamtr(){
        var camParamCheck = true
        CameraGimbleController.getAllUpdateValueFromDatabase()

        valtiltGimbleOutChannel = CameraGimbleController.getTiltOutChannel()
        tiltOutputChannelCombobox.currentIndex = valtiltGimbleOutChannel

        valtiltGimbleRCChannel = CameraGimbleController.getTiltRcChannel()
        tiltRCChannelCombobox.currentIndex = valtiltGimbleRCChannel

        valtiltGimbleServoReverse = CameraGimbleController.getTiltServoReverse()
        tiltServoReverseLabelSwitch.checked = valtiltGimbleServoReverse

        valtiltGimbleAngleMin = CameraGimbleController.getTiltMinAngleLimit();
        tiltMinimumGimbalAngleLimitsTextEdit.textBoxText = valtiltGimbleAngleMin;

        valtiltGimbleAngleMax = CameraGimbleController.getTiltMaxAngleLimit();
        tiltMaximumGimbalAngleLimitsTextEdit.textBoxText = valtiltGimbleAngleMax;

        valtiltServoPWMMin = CameraGimbleController.getTiltMinServoPwmLimit()
        tiltMinimumServoPWMLimitsRectTextEdit.textBoxText = valtiltServoPWMMin;

        valtiltServoPWMMax =  CameraGimbleController.getTiltMaxServoPwmLimit()
        tiltMaximumServoPWMLimitsTextEdit.textBoxText = valtiltServoPWMMax;

        //---------------------------

        valrollGimbleOutChannel = CameraGimbleController.getRollOutChannel()
        rollOutputChannelCombobox.currentIndex = valrollGimbleOutChannel

        valrollGimbleRCChannel = CameraGimbleController.getRollRcChannel()
        rollRCChannelCombobox.currentIndex = valrollGimbleRCChannel

        valrollGimbleServoReverse = CameraGimbleController.getRollServoReverse()
        rollServoReverseLabelSwitch.checked = valrollGimbleServoReverse

        valrollGimbleAngleMin = CameraGimbleController.getRollMinAngleLimit();
        rollMinimumGimbalAngleLimitsTextEdit.textBoxText = valrollGimbleAngleMin;

        valrollGimbleAngleMax = CameraGimbleController.getRollMaxAngleLimit();
        rollMaximumGimbalAngleLimitsTextEdit.textBoxText = valrollGimbleAngleMax;

        valrollServoPWMMin = CameraGimbleController.getRollMinServoPwmLimit()
        rollMinimumServoPWMLimitsRectTextEdit.textBoxText = valrollServoPWMMin;

        valrollServoPWMMax =  CameraGimbleController.getRollMaxServoPwmLimit()
        rollMaximumServoPWMLimitsTextEdit.textBoxText = valrollServoPWMMax;

        //----------------------------------

        valpanGimbleOutChannel = CameraGimbleController.getPanOutChannel()
        panOutputChannelCombobox.currentIndex = valpanGimbleOutChannel
        valpanGimbleRCChannel = CameraGimbleController.getPanRcChannel()
        panRCChannelCombobox.currentIndex = valpanGimbleRCChannel
        valpanGimbleServoReverse = CameraGimbleController.getPanServoReverse()
        panServoReverseLabelSwitch.checked = valpanGimbleServoReverse
        valpanGimbleAngleMin = CameraGimbleController.getPanMinAngleLimit();
        panMinimumGimbalAngleLimitsTextEdit.textBoxText = valpanGimbleAngleMin;
        valpanGimbleAngleMax = CameraGimbleController.getPanMaxAngleLimit();
        panMaximumGimbalAngleLimitsTextEdit.textBoxText = valpanGimbleAngleMax;
        valpanServoPWMMin = CameraGimbleController.getPanMinServoPwmLimit()
        panMinimumServoPWMLimitsRectTextEdit.textBoxText = valpanServoPWMMin;
        valpanServoPWMMax =  CameraGimbleController.getPanMaxServoPwmLimit()
        panMaximumServoPWMLimitsTextEdit.textBoxText = valpanServoPWMMax;
        valgimbalType = CameraGimbleController.getGimbalSettingType()
        gimbalTypeCombobox.currentIndex = valgimbalType
        valdefaultMode = CameraGimbleController.getGimbalSettingDefaultMode()
        defaultModeCombobox.currentIndex = valdefaultMode

        return camParamCheck
    }

    function enableTilt(enableDisable)
    {
        if(enableDisable)
        {
            tiltRCChannelCombobox.enabled = true
            tiltServoReverseLabelSwitch.enabled = true
            tiltMinimumGimbalAngleLimitsTextEdit.enabled = true
            tiltMaximumGimbalAngleLimitsTextEdit.enabled = true
            tiltMinimumServoPWMLimitsRectTextEdit.enabled = true
            tiltMaximumServoPWMLimitsTextEdit.enabled = true
        }
        else
        {
            tiltOutputChannelCombobox.currentIndex = 0
            tiltRCChannelCombobox.enabled = false
            tiltServoReverseLabelSwitch.enabled = false
            tiltMinimumGimbalAngleLimitsTextEdit.enabled = false
            tiltMaximumGimbalAngleLimitsTextEdit.enabled = false
            tiltMinimumServoPWMLimitsRectTextEdit.enabled = false
            tiltMaximumServoPWMLimitsTextEdit.enabled = false
        }
    }

    function enableRoll(enableDisable)
    {
        if(enableDisable)
        {
            rollRCChannelCombobox.enabled = true
            rollServoReverseLabelSwitch.enabled = true
            rollMinimumGimbalAngleLimitsTextEdit.enabled = true
            rollMaximumGimbalAngleLimitsTextEdit.enabled = true
            rollMinimumServoPWMLimitsRectTextEdit.enabled = true
            rollMaximumServoPWMLimitsTextEdit.enabled = true
        }
        else
        {
            rollOutputChannelCombobox.currentIndex = 0
            rollRCChannelCombobox.enabled = false
            rollServoReverseLabelSwitch.enabled = false
            rollMinimumGimbalAngleLimitsTextEdit.enabled = false
            rollMaximumGimbalAngleLimitsTextEdit.enabled = false
            rollMinimumServoPWMLimitsRectTextEdit.enabled = false
            rollMaximumServoPWMLimitsTextEdit.enabled = false
        }
    }

    function enablePan(enableDisable)
    {
        if(enableDisable)
        {
            panRCChannelCombobox.enabled = true
            panServoReverseLabelSwitch.enabled = true
            panMinimumGimbalAngleLimitsTextEdit.enabled = true
            panMaximumGimbalAngleLimitsTextEdit.enabled = true
            panMinimumServoPWMLimitsRectTextEdit.enabled = true
            panMaximumServoPWMLimitsTextEdit.enabled = true
        }
        else
        {
            panOutputChannelCombobox.currentIndex = 0
            panRCChannelCombobox.enabled = false
            panServoReverseLabelSwitch.enabled = false
            panMinimumGimbalAngleLimitsTextEdit.enabled = false
            panMaximumGimbalAngleLimitsTextEdit.enabled = false
            panMinimumServoPWMLimitsRectTextEdit.enabled = false
            panMaximumServoPWMLimitsTextEdit.enabled = false
        }
    }


    Keys.onReleased: {
        if(event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
        {
            camParamCheck = true

            if(MySerialPort.isSerialPortOpen())
            {
                if(tiltMinimumGimbalAngleLimitsTextEdit.textBoxText >= -90 && tiltMinimumGimbalAngleLimitsTextEdit.textBoxText <= 90)
                {
                    valtiltGimbleAngleMin = tiltMinimumGimbalAngleLimitsTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    tiltGimbalAngleMinMessage.open();
                }
                if(tiltMaximumGimbalAngleLimitsTextEdit.textBoxText >= -90 && tiltMaximumGimbalAngleLimitsTextEdit.textBoxText <= 90)
                {
                    valtiltGimbleAngleMax = tiltMaximumGimbalAngleLimitsTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    tiltGimbalAngleMaxMessage.open();
                }

                if(tiltMinimumServoPWMLimitsRectTextEdit.textBoxText >= 500 && tiltMinimumServoPWMLimitsRectTextEdit.textBoxText <= 2200)
                {
                    valtiltServoPWMMin = tiltMinimumServoPWMLimitsRectTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    tiltServoPWMMinMessage.open();
                }

                if(tiltMaximumServoPWMLimitsTextEdit.textBoxText >= 800 && tiltMaximumServoPWMLimitsTextEdit.textBoxText <= 2200)
                {
                    valtiltServoPWMMax = tiltMaximumServoPWMLimitsTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    tiltServoPWMMaxMessage.open();
                }

                if(rollMinimumGimbalAngleLimitsTextEdit.textBoxText >= -180 && rollMinimumGimbalAngleLimitsTextEdit.textBoxText <= 180)
                {
                    valrollGimbleAngleMin = rollMinimumGimbalAngleLimitsTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    rollGimbalAngleMinMessage.open();
                }
                if(rollMaximumGimbalAngleLimitsTextEdit.textBoxText >= -180 && rollMaximumGimbalAngleLimitsTextEdit.textBoxText <= 180)
                {
                    valrollGimbleAngleMax = rollMaximumGimbalAngleLimitsTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    rollGimbalAngleMaxMessage.open();
                }

                if(rollMinimumServoPWMLimitsRectTextEdit.textBoxText >= 500 && rollMinimumServoPWMLimitsRectTextEdit.textBoxText <= 2200)
                {
                    valrollServoPWMMin = rollMinimumServoPWMLimitsRectTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    rollServoPWMMinMessage.open();
                }

                if(rollMaximumServoPWMLimitsTextEdit.textBoxText >= 800 && rollMaximumServoPWMLimitsTextEdit.textBoxText <= 2200)
                {
                    valrollServoPWMMax = rollMaximumServoPWMLimitsTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    rollServoPWMMaxMessage.open();
                }

                if(panMinimumGimbalAngleLimitsTextEdit.textBoxText >= -180 && panMinimumGimbalAngleLimitsTextEdit.textBoxText <= 180)
                {
                    valpanGimbleAngleMin = panMinimumGimbalAngleLimitsTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    panGimbalAngleMinMessage.open();
                }
                if(panMaximumGimbalAngleLimitsTextEdit.textBoxText >= -180 && panMaximumGimbalAngleLimitsTextEdit.textBoxText <= 180)
                {
                    valpanGimbleAngleMax = panMaximumGimbalAngleLimitsTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    panGimbalAngleMaxMessage.open();
                }

                if(panMinimumServoPWMLimitsRectTextEdit.textBoxText >= 500 && panMinimumServoPWMLimitsRectTextEdit.textBoxText <= 2200)
                {
                    valpanServoPWMMin = panMinimumServoPWMLimitsRectTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    panServoPWMMinMessage.open();
                }

                if(panMaximumServoPWMLimitsTextEdit.textBoxText >= 800 && panMaximumServoPWMLimitsTextEdit.textBoxText <= 2200)
                {
                    valpanServoPWMMax = panMaximumServoPWMLimitsTextEdit.textBoxText
                }
                else{
                    camParamCheck = false
                    panServoPWMMaxMessage.open();
                }


                /* Camera View */
                generalSettingsMessage.show()  /*camera view */

                valtiltGimbleOutChannel = tiltOutputChannelCombobox.currentIndex
                valtiltGimbleRCChannel = tiltRCChannelCombobox.currentIndex
                valtiltGimbleServoReverse = tiltServoReverseLabelSwitch.checked

                valrollGimbleOutChannel = rollOutputChannelCombobox.currentIndex
                valrollGimbleRCChannel = rollRCChannelCombobox.currentIndex
                valrollGimbleServoReverse = rollServoReverseLabelSwitch.checked

                valpanGimbleOutChannel = panOutputChannelCombobox.currentIndex
                valpanGimbleRCChannel = panRCChannelCombobox.currentIndex
                valpanGimbleServoReverse = panServoReverseLabelSwitch.checked

                valgimbalType = gimbalTypeCombobox.currentIndex
                valdefaultMode = defaultModeCombobox.currentIndex


                if(camParamCheck ===  true){
                    CameraGimbleController.setTiltMaxAngleLimit(valtiltGimbleAngleMax)
                    CameraGimbleController.setTiltMaxServoPwmLinit(valtiltServoPWMMax)
                    CameraGimbleController.setTiltMinAngleLimit(valtiltGimbleAngleMin)
                    CameraGimbleController.setTiltMinServoPwmLinit(valtiltServoPWMMin)
                    CameraGimbleController.setTiltOutChannel(valtiltGimbleOutChannel)
                    CameraGimbleController.setTiltRcChannel(valtiltGimbleRCChannel)
                    CameraGimbleController.setTiltServoReverse(valtiltGimbleServoReverse)

                    CameraGimbleController.setRollMaxAngleLimit(valrollGimbleAngleMax)
                    CameraGimbleController.setRollMaxServoPwmLinit(valrollServoPWMMax)
                    CameraGimbleController.setRollMinAngleLimit(valrollGimbleAngleMin)
                    CameraGimbleController.setRollMinServoPwmLinit(valrollServoPWMMin)
                    CameraGimbleController.setRollOutChannel(valrollGimbleOutChannel)
                    CameraGimbleController.setRollRcChannel(valrollGimbleRCChannel)
                    CameraGimbleController.setRollServoReverse(valrollGimbleServoReverse)

                    CameraGimbleController.setPanMaxAngleLimit(valpanGimbleAngleMax)
                    CameraGimbleController.setPanMaxServoPwmLinit(valpanServoPWMMax)
                    CameraGimbleController.setPanMinAngleLimit(valpanGimbleAngleMin)
                    CameraGimbleController.setPanMinServoPwmLinit(valpanServoPWMMin)
                    CameraGimbleController.setPanOutChannel(valpanGimbleOutChannel)
                    CameraGimbleController.setPanRcChannel(valpanGimbleRCChannel)
                    CameraGimbleController.setPanServoReverse(valpanGimbleServoReverse)

                    CameraGimbleController.setGimbalSettingType(valgimbalType)
                    CameraGimbleController.setGimbalSettingDefaultMode(valdefaultMode)

                    cameraSettingsMessage.open();
                }
            }
            else{
                serialPortNotConnectedMessage.open();

            }
        }
    }

    MessageBox{
        id: cameraSettingsMessage
        anchors.centerIn: parent
        messageDescription:LocalStrings.getLocalTextValue("parameterMessage")
        onOkButtonClickSignal: {
            cameraSettingsMessage.hide()
        }
    }

    MessageBox{
        id: serialPortNotConnectedMessage
        anchors.centerIn: parent
        messageDescription: LocalStrings.getLocalTextValue("conecSeriPor")
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    MessageBox{
        id: tiltGimbalAngleMinMessage
        messageTitle: LocalStrings.getLocalTextValue("gcs_title")
        anchors.centerIn: parent
        messageDescription:LocalStrings.getLocalTextValue("minAngleValueIsIncorrect")
        onOkButtonClickSignal: {
            tiltGimbalAngleMinMessage.hide()
        }
    }

    MessageBox{
        id: tiltGimbalAngleMaxMessage
        anchors.centerIn: parent
        messageDescription:LocalStrings.getLocalTextValue("maxAngleValueIsIncorrect")
        onOkButtonClickSignal: {
            tiltGimbalAngleMaxMessage.hide()
        }
    }

    MessageBox{
        id: tiltServoPWMMinMessage
        anchors.centerIn: parent
        messageDescription:LocalStrings.getLocalTextValue("minPWMValueIsIncorrect")
        onOkButtonClickSignal: {
            tiltServoPWMMinMessage.hide()
        }
    }

    MessageBox{
        id: tiltServoPWMMaxMessage
        messageDescription:LocalStrings.getLocalTextValue("maxPWMValueIsIncorrect")
        onOkButtonClickSignal: {
            tiltServoPWMMaxMessage.hide()
        }
    }

    MessageBox{
        id: rollGimbalAngleMinMessage
        messageDescription:LocalStrings.getLocalTextValue("rollMinAngleValueIsIncorrect")
        onOkButtonClickSignal: {
            rollGimbalAngleMinMessage.hide()
        }
    }

    MessageBox{
        id: rollGimbalAngleMaxMessage
        messageDescription:LocalStrings.getLocalTextValue("rollMaxAngleValueIsIncorrect")
        onOkButtonClickSignal: {
            rollGimbalAngleMaxMessage.hide()
        }
    }

    MessageBox{
        id: rollServoPWMMinMessage
        messageDescription:LocalStrings.getLocalTextValue("rollMinPWMValueIsIncorrect")
        onOkButtonClickSignal: {
            rollServoPWMMinMessage.hide()
        }
    }

    MessageBox{
        id: rollServoPWMMaxMessage
        messageDescription:LocalStrings.getLocalTextValue("rollMaxPWMValueIsIncorrect")
        onOkButtonClickSignal: {
            rollServoPWMMaxMessage.hide()
        }
    }

    MessageBox{
        id: panGimbalAngleMinMessage
        messageDescription:LocalStrings.getLocalTextValue("panMinGimbalAngle")
        onOkButtonClickSignal: {
            panGimbalAngleMinMessage.hide()
        }
    }

    MessageBox{
        id: panGimbalAngleMaxMessage
        messageDescription:LocalStrings.getLocalTextValue("panMaxGimbalAngle")
        onOkButtonClickSignal: {
            panGimbalAngleMaxMessage.hide()
        }
    }

    MessageBox{
        id: panServoPWMMinMessage
        messageDescription:LocalStrings.getLocalTextValue("panMinPWM")
        onOkButtonClickSignal: {
            panServoPWMMinMessage.hide()
        }
    }

    MessageBox{
        id: panServoPWMMaxMessage
        messageDescription:LocalStrings.getLocalTextValue("panMaxPWM")
        onOkButtonClickSignal: {
            panServoPWMMaxMessage.hide()
        }
    }

    /* CAMERA VIEW */
    MessageBox{
        id: generalSettingsMessage
        messageDescription:  LocalStrings.getLocalTextValue("paramUpdate")
        onOkButtonClickSignal: {
            generalSettingsMessage.hide()
        }
    }

    Rectangle{
        id: cameraSettingsMainRect
        width: StyleGlobalConsts.getRectWidth() * 1.4
        height: StyleGlobalConsts.getRectHeight() *1.15*0.9
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.top: cameraSettingsItem.top
        radius: 8
        property real rectWidth: (cameraSettingsMainRect.width)/3
        z:1
        ScrollView {
            id: frame
            clip: true
            anchors.fill: parent
            ScrollBar.vertical.policy: ScrollBar.AlwaysOn

            Flickable {
                contentHeight:  StyleGlobalConsts.getCameraScrollViewHeight() * 0.29
                width: parent.width

                GenericRoundButton{
                    id: updateButton
                    anchors.bottom:  parent.bottom
                    anchors.bottomMargin: cameraSettingsMainRect.height * 0.085
                    anchors.right: parent.right
                    anchors.rightMargin: parent.width*0.062
                    isActive:true
                    textBtn:"Update"
                    onClicked: {
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkUpdtBtnTigGibl"))
                        if(MySerialPort.isSerialPortOpen())
                        {
                            camParamCheck = true

                            if(tiltMinimumGimbalAngleLimitsTextEdit.textBoxText >= -90 && tiltMinimumGimbalAngleLimitsTextEdit.textBoxText <= 90)
                            {
                                valtiltGimbleAngleMin = tiltMinimumGimbalAngleLimitsTextEdit.textBoxText
                            }
                            else{
                                camParamCheck = false
                                tiltGimbalAngleMinMessage.open();
                                return
                            }
                            if(tiltMaximumGimbalAngleLimitsTextEdit.textBoxText >= -90 && tiltMaximumGimbalAngleLimitsTextEdit.textBoxText <= 90)
                            {
                                valtiltGimbleAngleMax = tiltMaximumGimbalAngleLimitsTextEdit.textBoxText
                            }
                            else{
                                camParamCheck = false
                                tiltGimbalAngleMaxMessage.open();
                                return
                            }

                            if(tiltMinimumServoPWMLimitsRectTextEdit.textBoxText >= 500 && tiltMinimumServoPWMLimitsRectTextEdit.textBoxText <= 2200)
                            {
                                valtiltServoPWMMin = tiltMinimumServoPWMLimitsRectTextEdit.textBoxText
                            }
                            else{
                                camParamCheck = false
                                tiltServoPWMMinMessage.open();
                                return
                            }

                            if(tiltMaximumServoPWMLimitsTextEdit.textBoxText >= 800 && tiltMaximumServoPWMLimitsTextEdit.textBoxText <= 2200)
                            {
                                valtiltServoPWMMax = tiltMaximumServoPWMLimitsTextEdit.textBoxText
                            }
                            else{
                                camParamCheck = false
                                tiltServoPWMMaxMessage.open();
                                return
                            }

                            if(rollMinimumGimbalAngleLimitsTextEdit.textBoxText >= -180 && rollMinimumGimbalAngleLimitsTextEdit.textBoxText <= 180)
                            {
                                valrollGimbleAngleMin = rollMinimumGimbalAngleLimitsTextEdit.textBoxText
                            }
                            else{
                                camParamCheck = false
                                rollGimbalAngleMinMessage.open();
                                return
                            }
                            if(rollMaximumGimbalAngleLimitsTextEdit.textBoxText >= -180 && rollMaximumGimbalAngleLimitsTextEdit.textBoxText <= 180)
                            {
                                valrollGimbleAngleMax = rollMaximumGimbalAngleLimitsTextEdit.textBoxText
                            }
                            else{
                                camParamCheck = false
                                rollGimbalAngleMaxMessage.open();
                                return
                            }

                            if(rollMinimumServoPWMLimitsRectTextEdit.textBoxText >= 500 && rollMinimumServoPWMLimitsRectTextEdit.textBoxText <= 2200)
                            {
                                valrollServoPWMMin = rollMinimumServoPWMLimitsRectTextEdit.textBoxText
                            }
                            else{

                                camParamCheck = false
                                rollServoPWMMinMessage.open();
                                return
                            }

                            if(rollMaximumServoPWMLimitsTextEdit.textBoxText >= 800 && rollMaximumServoPWMLimitsTextEdit.textBoxText <= 2200)
                            {
                                valrollServoPWMMax = rollMaximumServoPWMLimitsTextEdit.textBoxText

                            }
                            else{
                                camParamCheck = false
                                rollServoPWMMaxMessage.open();
                                return
                            }

                            if(panMinimumGimbalAngleLimitsTextEdit.textBoxText >= -180 && panMinimumGimbalAngleLimitsTextEdit.textBoxText <= 180)
                            {
                                valpanGimbleAngleMin = panMinimumGimbalAngleLimitsTextEdit.textBoxText
                            }
                            else{
                                camParamCheck = false
                                panGimbalAngleMinMessage.open();
                                return
                            }
                            if(panMaximumGimbalAngleLimitsTextEdit.textBoxText >= -180 && panMaximumGimbalAngleLimitsTextEdit.textBoxText <= 180)
                            {
                                valpanGimbleAngleMax = panMaximumGimbalAngleLimitsTextEdit.textBoxText
                            }
                            else{
                                camParamCheck = false
                                panGimbalAngleMaxMessage.open();
                                return
                            }

                            if(panMinimumServoPWMLimitsRectTextEdit.textBoxText >= 500 && panMinimumServoPWMLimitsRectTextEdit.textBoxText <= 2200)
                            {
                                valpanServoPWMMin = panMinimumServoPWMLimitsRectTextEdit.textBoxText
                            }
                            else{
                                camParamCheck = false
                                panServoPWMMinMessage.open();
                                return
                            }

                            if(panMaximumServoPWMLimitsTextEdit.textBoxText >= 800 && panMaximumServoPWMLimitsTextEdit.textBoxText <= 2200)
                            {
                                valpanServoPWMMax = panMaximumServoPWMLimitsTextEdit.textBoxText
                            }
                            else{
                                camParamCheck = false
                                panServoPWMMaxMessage.open();
                                return
                            }

                            valtiltGimbleOutChannel = tiltOutputChannelCombobox.currentIndex
                            valtiltGimbleRCChannel = tiltRCChannelCombobox.currentIndex
                            valtiltGimbleServoReverse = tiltServoReverseLabelSwitch.checked

                            valrollGimbleOutChannel = rollOutputChannelCombobox.currentIndex
                            valrollGimbleRCChannel = rollRCChannelCombobox.currentIndex
                            valrollGimbleServoReverse = rollServoReverseLabelSwitch.checked

                            valpanGimbleOutChannel = panOutputChannelCombobox.currentIndex
                            valpanGimbleRCChannel = panRCChannelCombobox.currentIndex
                            valpanGimbleServoReverse = panServoReverseLabelSwitch.checked

                            valgimbalType = gimbalTypeCombobox.currentIndex
                            valdefaultMode = defaultModeCombobox.currentIndex


                            if(camParamCheck === true){
                                CameraGimbleController.setTiltMaxAngleLimit(valtiltGimbleAngleMax)
                                CameraGimbleController.setTiltMaxServoPwmLinit(valtiltServoPWMMax)
                                CameraGimbleController.setTiltMinAngleLimit(valtiltGimbleAngleMin)
                                CameraGimbleController.setTiltMinServoPwmLinit(valtiltServoPWMMin)
                                CameraGimbleController.setTiltOutChannel(valtiltGimbleOutChannel)
                                CameraGimbleController.setTiltRcChannel(valtiltGimbleRCChannel)
                                CameraGimbleController.setTiltServoReverse(valtiltGimbleServoReverse)

                                CameraGimbleController.setRollMaxAngleLimit(valrollGimbleAngleMax)
                                CameraGimbleController.setRollMaxServoPwmLinit(valrollServoPWMMax)
                                CameraGimbleController.setRollMinAngleLimit(valrollGimbleAngleMin)
                                CameraGimbleController.setRollMinServoPwmLinit(valrollServoPWMMin)
                                CameraGimbleController.setRollOutChannel(valrollGimbleOutChannel)
                                CameraGimbleController.setRollRcChannel(valrollGimbleRCChannel)
                                CameraGimbleController.setRollServoReverse(valrollGimbleServoReverse)

                                CameraGimbleController.setPanMaxAngleLimit(valpanGimbleAngleMax)
                                CameraGimbleController.setPanMaxServoPwmLinit(valpanServoPWMMax)
                                CameraGimbleController.setPanMinAngleLimit(valpanGimbleAngleMin)
                                CameraGimbleController.setPanMinServoPwmLinit(valpanServoPWMMin)
                                CameraGimbleController.setPanOutChannel(valpanGimbleOutChannel)
                                CameraGimbleController.setPanRcChannel(valpanGimbleRCChannel)
                                CameraGimbleController.setPanServoReverse(valpanGimbleServoReverse)

                                CameraGimbleController.setGimbalSettingType(valgimbalType)
                                CameraGimbleController.setGimbalSettingDefaultMode(valdefaultMode)

                                cameraSettingsMessage.open();
                            }
                        }
                        else{
                            serialPortNotConnectedMessage.open();
                        }
                    }
                }




                /* ----------GIMBAL SETTING-----------*/

                Label{
                    id: gimbalTiltLabel
                    anchors.top: parent.top
                    anchors.topMargin: cameraSettingsMainRect.height * 0.084
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    text: LocalStrings.getLocalTextValue("gimbalTilt")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GenericComboBox{
                    id: tiltOutputChannelCombobox
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    anchors.top: gimbalTiltLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    titleText: LocalStrings.getLocalTextValue("outputChannel")
                    model: [LocalStrings.getLocalTextValue("disable"),
                        LocalStrings.getLocalTextValue("chan5"),
                        LocalStrings.getLocalTextValue("chan6"),
                        LocalStrings.getLocalTextValue("chan7"),
                        LocalStrings.getLocalTextValue("chan8"),
                        LocalStrings.getLocalTextValue("chan9"),
                        LocalStrings.getLocalTextValue("chan10"),
                        LocalStrings.getLocalTextValue("chan11"),
                        LocalStrings.getLocalTextValue("chan12")]
                    onCurrentIndexChanged: {
                        enableTilt(tiltOutputChannelCombobox.currentIndex)
                        if(tiltOutputChannelCombobox.currentIndex === rollOutputChannelCombobox.currentIndex)
                            enableRoll(0)
                        if(tiltOutputChannelCombobox.currentIndex === panOutputChannelCombobox.currentIndex)
                            enablePan(0)
                    }
                }

                GenericComboBox{
                    id: tiltRCChannelCombobox
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    anchors.top: tiltOutputChannelCombobox.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.078
                    titleText: LocalStrings.getLocalTextValue("inputChannel")
                    model: [LocalStrings.getLocalTextValue("disable"),
                        LocalStrings.getLocalTextValue("rc5"),
                        LocalStrings.getLocalTextValue("rc6"),
                        LocalStrings.getLocalTextValue("rc7"),
                        LocalStrings.getLocalTextValue("rc8"),
                        LocalStrings.getLocalTextValue("rc9"),
                        LocalStrings.getLocalTextValue("rc10"),
                        LocalStrings.getLocalTextValue("rc11"),
                        LocalStrings.getLocalTextValue("rc12")]
                }

                /*************Gimbal Angle Limits******************/

                Label{
                    id: tiltGimbalAngleLimitsLabel
                    anchors.left: tiltMinimumGimbalAngleLimitsTextEdit.left
                    anchors.top: parent.top
                    anchors.topMargin: cameraSettingsMainRect.height * 0.084
                    text: LocalStrings.getLocalTextValue("gimbalAngleLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GenericRectangle{
                    id:tiltMinimumGimbalAngleLimitsTextEdit
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: gimbalTiltLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    textBoxText: ""
                    textBoxTitle:  LocalStrings.getLocalTextValue("min")
                    textBoxRange: LocalStrings.getLocalTextValue("gimbalAngTilt")
                    textBoxUnit: LocalStrings.getLocalTextValue("deg")
                    maximumLength: 6
                    validator: IntValidator{
                        bottom: -90
                        top: 90
                    }
                }

                GenericRectangle{
                    id:tiltMaximumGimbalAngleLimitsTextEdit
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: tiltOutputChannelCombobox.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.078
                    textBoxText: ""
                    textBoxTitle:  LocalStrings.getLocalTextValue("max")
                    textBoxRange:  LocalStrings.getLocalTextValue("gimbalAngTilt")
                    textBoxUnit: LocalStrings.getLocalTextValue("deg")
                    maximumLength: 6
                    validator: IntValidator{
                        bottom: -90
                        top: 90
                    }
                }

                /*************Servo PWM Limits******************/


                Label{
                    id: tiltServoPWMLimitsLabel
                    anchors.left: tiltMinimumServoPWMLimitsRectTextEdit.left
                    anchors.top: parent.top
                    anchors.topMargin: cameraSettingsMainRect.height * 0.084
                    text: LocalStrings.getLocalTextValue("servoPWM")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GenericRectangle{
                    id:tiltMinimumServoPWMLimitsRectTextEdit
                    anchors.right: parent.right
                    anchors.rightMargin: parent.width*0.062
                    anchors.top: gimbalTiltLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    textBoxText: ""
                    textBoxTitle:  LocalStrings.getLocalTextValue("min")
                    textBoxRange: LocalStrings.getLocalTextValue("minPWMLimits")
                    textBoxUnit: LocalStrings.getLocalTextValue("pwm")
                    maximumLength: 6
                    validator: IntValidator{
                        bottom: 500
                        top: 2200
                    }
                }

                GenericRectangle{
                    id:tiltMaximumServoPWMLimitsTextEdit
                    anchors.right: parent.right
                    anchors.rightMargin: parent.width*0.062
                    anchors.top: tiltOutputChannelCombobox.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.078
                    textBoxText: ""
                    textBoxTitle:  LocalStrings.getLocalTextValue("max")
                    textBoxRange: LocalStrings.getLocalTextValue("maxPWMLimits")
                    textBoxUnit: LocalStrings.getLocalTextValue("pwm")
                    maximumLength: 4
                    validator: IntValidator{
                        bottom: 800
                        top: 2200
                    }
                }

                /**************Servo Switch***************/

                Label{
                    id: tiltservoReverseLabel
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    anchors.top: tiltRCChannelCombobox.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.035
                    text:  LocalStrings.getLocalTextValue("servo")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GCSSwitch{
                    id: tiltServoReverseLabelSwitch
                    anchors.left: tiltservoReverseLabel.right
                    anchors.leftMargin: tiltservoReverseLabel.width*0.25
                    anchors.verticalCenter: tiltservoReverseLabel.verticalCenter
                }

                /*********** Loader ***********/

                Loader {
                    id:loader1
                    sourceComponent: listSeperator
                    anchors.top: tiltservoReverseLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.053
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                /*************Gimbal Roll*****************/

                Label{
                    id: gimbalRollLabel
                    anchors.top: loader1.top
                    anchors.topMargin: cameraSettingsMainRect.height * 0.05
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    text: LocalStrings.getLocalTextValue("gimbalRoll")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GenericComboBox{
                    id: rollOutputChannelCombobox
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    anchors.top: gimbalRollLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    titleText:LocalStrings.getLocalTextValue("outputChannel")
                    model: [LocalStrings.getLocalTextValue("disable"),
                        LocalStrings.getLocalTextValue("chan5"),
                        LocalStrings.getLocalTextValue("chan6"),
                        LocalStrings.getLocalTextValue("chan7"),
                        LocalStrings.getLocalTextValue("chan8"),
                        LocalStrings.getLocalTextValue("chan9"),
                        LocalStrings.getLocalTextValue("chan10"),
                        LocalStrings.getLocalTextValue("chan11"),
                        LocalStrings.getLocalTextValue("chan12")]
                    onCurrentIndexChanged: {
                        enableRoll(rollOutputChannelCombobox.currentIndex)
                        if(rollOutputChannelCombobox.currentIndex === tiltOutputChannelCombobox.currentIndex)
                            enableTilt(0)
                        if(rollOutputChannelCombobox.currentIndex === panOutputChannelCombobox.currentIndex)
                            enablePan(0)
                    }
                }

                GenericComboBox{
                    id: rollRCChannelCombobox
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    anchors.top: rollOutputChannelCombobox.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.078
                    titleText:LocalStrings.getLocalTextValue("inputChannel")
                    model: [LocalStrings.getLocalTextValue("disable"),
                        LocalStrings.getLocalTextValue("rc5"),
                        LocalStrings.getLocalTextValue("rc6"),
                        LocalStrings.getLocalTextValue("rc7"),
                        LocalStrings.getLocalTextValue("rc8"),
                        LocalStrings.getLocalTextValue("rc9"),
                        LocalStrings.getLocalTextValue("rc10"),
                        LocalStrings.getLocalTextValue("rc11"),
                        LocalStrings.getLocalTextValue("rc12")]
                }

                /*************Gimbal Angle Limits******************/

                Label{
                    id: rollGimbalAngleLimitsLabel
                    anchors.left: rollMinimumGimbalAngleLimitsTextEdit.left
                    anchors.top: loader1.top
                    anchors.topMargin: cameraSettingsMainRect.height * 0.05
                    text: LocalStrings.getLocalTextValue("gimbalAngleLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GenericRectangle{
                    id:rollMinimumGimbalAngleLimitsTextEdit
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: gimbalRollLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    textBoxText: ""
                    textBoxTitle:  LocalStrings.getLocalTextValue("min")
                    textBoxRange:LocalStrings.getLocalTextValue("gimbalAng")
                    textBoxUnit: LocalStrings.getLocalTextValue("deg")
                    maximumLength: 6
                    validator: IntValidator{
                        bottom: -180
                        top: 180
                    }
                }

                GenericRectangle{
                    id:rollMaximumGimbalAngleLimitsTextEdit
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: rollOutputChannelCombobox.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.078
                    textBoxText: ""
                    textBoxTitle:  LocalStrings.getLocalTextValue("max")
                    textBoxRange:  LocalStrings.getLocalTextValue("gimbalAng")
                    textBoxUnit: LocalStrings.getLocalTextValue("deg")
                    maximumLength: 6
                    validator: IntValidator{
                        bottom: -180
                        top: 180
                    }
                }

                /*************Servo PWM Limits******************/

                Label{
                    id: rollServoPWMLimitsLabel
                    anchors.left: rollMinimumServoPWMLimitsRectTextEdit.left
                    anchors.top: loader1.top
                    anchors.topMargin: cameraSettingsMainRect.height * 0.05
                    text:LocalStrings.getLocalTextValue("servoPWM")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }


                GenericRectangle{
                    id:rollMinimumServoPWMLimitsRectTextEdit
                    anchors.right: parent.right
                    anchors.rightMargin: parent.width*0.062
                    anchors.top: gimbalRollLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    textBoxText: ""
                    textBoxTitle: LocalStrings.getLocalTextValue("min")
                    textBoxRange: LocalStrings.getLocalTextValue("minPWMLimits")
                    textBoxUnit:LocalStrings.getLocalTextValue("pwm")
                    maximumLength: 6
                    validator: IntValidator{
                        bottom: 500
                        top: 2200
                    }
                }


                GenericRectangle{
                    id:rollMaximumServoPWMLimitsTextEdit
                    anchors.right: parent.right
                    anchors.rightMargin: parent.width*0.062
                    anchors.top: rollMinimumServoPWMLimitsRectTextEdit.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.078
                    textBoxText: ""
                    textBoxTitle:  LocalStrings.getLocalTextValue("max")
                    textBoxRange: LocalStrings.getLocalTextValue("maxPWMLimits")
                    textBoxUnit: LocalStrings.getLocalTextValue("pwm")
                    maximumLength: 4
                    validator: IntValidator{
                        bottom: 800
                        top: 2200
                    }
                }

                /**************Servo Switch***************/

                Label{
                    id: rollservoReverseLabel
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    anchors.top: rollRCChannelCombobox.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.035
                    text:  LocalStrings.getLocalTextValue("servo")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GCSSwitch{
                    id: rollServoReverseLabelSwitch
                    anchors.left: rollservoReverseLabel.right
                    anchors.leftMargin: tiltservoReverseLabel.width*0.25
                    anchors.verticalCenter: rollservoReverseLabel.verticalCenter
                }

                /*********** Loader ***********/

                Loader {
                    id:loader2
                    sourceComponent: listSeperator
                    anchors.top: rollservoReverseLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.053
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                /*************Gimbal Pan*****************/

                Label{
                    id: gimbalPanLabel
                    anchors.top: loader2.top
                    anchors.topMargin: cameraSettingsMainRect.height * 0.05
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    text: LocalStrings.getLocalTextValue("gimbalpan")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GenericComboBox{
                    id: panOutputChannelCombobox
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    anchors.top: gimbalPanLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    titleText: LocalStrings.getLocalTextValue("outputChannel")
                    model: [LocalStrings.getLocalTextValue("disable"),
                        LocalStrings.getLocalTextValue("chan5"),
                        LocalStrings.getLocalTextValue("chan6"),
                        LocalStrings.getLocalTextValue("chan7"),
                        LocalStrings.getLocalTextValue("chan8"),
                        LocalStrings.getLocalTextValue("chan9"),
                        LocalStrings.getLocalTextValue("chan10"),
                        LocalStrings.getLocalTextValue("chan11"),
                        LocalStrings.getLocalTextValue("chan12")]
                    onCurrentIndexChanged: {
                        enablePan(panOutputChannelCombobox.currentIndex)
                        if(panOutputChannelCombobox.currentIndex === tiltOutputChannelCombobox.currentIndex)
                            enableTilt(0)
                        if(panOutputChannelCombobox.currentIndex === rollOutputChannelCombobox.currentIndex)
                            enableRoll(0)
                    }
                }


                GenericComboBox{
                    id: panRCChannelCombobox
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    anchors.top: panOutputChannelCombobox.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.078
                    titleText: LocalStrings.getLocalTextValue("inputChannel")
                    model: [LocalStrings.getLocalTextValue("disable"),
                        LocalStrings.getLocalTextValue("rc5"),
                        LocalStrings.getLocalTextValue("rc6"),
                        LocalStrings.getLocalTextValue("rc7"),
                        LocalStrings.getLocalTextValue("rc8"),
                        LocalStrings.getLocalTextValue("rc9"),
                        LocalStrings.getLocalTextValue("rc10"),
                        LocalStrings.getLocalTextValue("rc11"),
                        LocalStrings.getLocalTextValue("rc12")]
                }

                /*************Pan Gimbal Angle Limits******************/

                Label{
                    id: panGimbalAngleLimitsLabel
                    anchors.left: panMinimumGimbalAngleLimitsTextEdit.left
                    anchors.top: loader2.top
                    anchors.topMargin: cameraSettingsMainRect.height * 0.05
                    text: LocalStrings.getLocalTextValue("gimbalAngleLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GenericRectangle{
                    id:panMinimumGimbalAngleLimitsTextEdit
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: gimbalPanLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    textBoxText: ""
                    textBoxTitle:LocalStrings.getLocalTextValue("min")
                    textBoxRange:LocalStrings.getLocalTextValue("gimbalAng")
                    textBoxUnit:LocalStrings.getLocalTextValue("deg")
                    maximumLength: 6
                    validator: IntValidator{
                        bottom: -180
                        top: 180
                    }
                }

                GenericRectangle{
                    id:panMaximumGimbalAngleLimitsTextEdit
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: panOutputChannelCombobox.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.078
                    textBoxText: ""
                    textBoxTitle: LocalStrings.getLocalTextValue("max")
                    textBoxRange: LocalStrings.getLocalTextValue("gimbalAng")
                    textBoxUnit: LocalStrings.getLocalTextValue("deg")
                    maximumLength: 6
                    validator: IntValidator{
                        bottom: -180
                        top: 180
                    }
                }

                /************* Pan Servo PWM Limits******************/


                Label{
                    id: panServoPWMLimitsLabel
                    anchors.left: panMinimumServoPWMLimitsRectTextEdit.left
                    anchors.top: loader2.top
                    anchors.topMargin: cameraSettingsMainRect.height * 0.05
                    text:LocalStrings.getLocalTextValue("servoPWM")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GenericRectangle{
                    id:panMinimumServoPWMLimitsRectTextEdit
                    anchors.right: parent.right
                    anchors.rightMargin: parent.width*0.062
                    anchors.top: gimbalPanLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    textBoxText: ""
                    textBoxTitle:LocalStrings.getLocalTextValue("min")
                    textBoxRange:LocalStrings.getLocalTextValue("minPWMLimits")
                    textBoxUnit:LocalStrings.getLocalTextValue("pwm")
                    maximumLength: 4
                    validator: IntValidator{
                        bottom: 500
                        top: 2200
                    }
                }


                GenericRectangle{
                    id:panMaximumServoPWMLimitsTextEdit
                    anchors.right: parent.right
                    anchors.rightMargin: parent.width*0.062
                    anchors.top: panMinimumGimbalAngleLimitsTextEdit.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.078
                    textBoxText: ""
                    textBoxTitle:  LocalStrings.getLocalTextValue("max")
                    textBoxRange: LocalStrings.getLocalTextValue("maxPWMLimits")
                    textBoxUnit: LocalStrings.getLocalTextValue("pwm")
                    maximumLength: 4
                    validator: IntValidator{
                        bottom: 800
                        top: 2200
                    }
                }

                /**************Servo Switch***************/

                Label{
                    id: panServoReverseLabel
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    anchors.top: panRCChannelCombobox.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.035
                    text:  LocalStrings.getLocalTextValue("servo")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GCSSwitch{
                    id: panServoReverseLabelSwitch
                    anchors.left: panServoReverseLabel.right
                    anchors.leftMargin: tiltservoReverseLabel.width*0.25
                    anchors.verticalCenter: panServoReverseLabel.verticalCenter
                }


                /*********** Loader 3 ***********/

                Loader {
                    id:loader3
                    sourceComponent: listSeperator
                    anchors.top: panServoReverseLabel.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.053
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                /*************Gimbal settings ****************/

                Label{
                    id: gimbalSettings1Label
                    anchors.top: loader3.top
                    anchors.topMargin: cameraSettingsMainRect.height * 0.05
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    text: LocalStrings.getLocalTextValue("gimbalSettings")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

                GenericComboBox{
                    id: gimbalTypeCombobox
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width*0.062
                    anchors.top: gimbalSettings1Label.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText:  LocalStrings.getLocalTextValue("gimbalType")
                    model: [ LocalStrings.getLocalTextValue("none"),
                        LocalStrings.getLocalTextValue("serv"),
                        LocalStrings.getLocalTextValue("3dr"),
                        LocalStrings.getLocalTextValue("alexGimbal"),
                        LocalStrings.getLocalTextValue("storm32mavlink"),
                        LocalStrings.getLocalTextValue("storm32Gimbal"),
                        LocalStrings.getLocalTextValue("gremsy"),
                        LocalStrings.getLocalTextValue("brushlessPWM"),
                        LocalStrings.getLocalTextValue("siyi")]
                }


                Label{
                    id: gimbalTypeComboboxLabel
                    anchors.left: gimbalTypeCombobox.left
                    anchors.top: gimbalTypeCombobox.bottom
                    anchors.topMargin: gimbalTypeCombobox.height * 0.06
                    text:  LocalStrings.getLocalTextValue("rebootReq")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                    color: StyleGlobalConsts.redColor()
                }


                GenericComboBox{
                    id: defaultModeCombobox
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: gimbalSettings1Label.bottom
                    anchors.topMargin: cameraSettingsMainRect.height * 0.07
                    titleText: LocalStrings.getLocalTextValue("defaultMode")
                    model: [LocalStrings.getLocalTextValue("retract"),
                        LocalStrings.getLocalTextValue("neutral"),
                        LocalStrings.getLocalTextValue("mavlinktarget"),
                        LocalStrings.getLocalTextValue("rctarget"),
                        LocalStrings.getLocalTextValue("gpspt")]
                }

                Label{
                    id: defaultModeComboboxLabel
                    anchors.left: defaultModeCombobox.left
                    anchors.top: defaultModeCombobox.bottom
                    anchors.topMargin: defaultModeCombobox.height * 0.06
                    text: LocalStrings.getLocalTextValue("rebootReq")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                    color: StyleGlobalConsts.redColor()
                }
            }
        }
    }

    Component {
        id: listSeperator
        GCSSeperator {
            width: cameraSettingsMainRect.width
        }
    }
}
