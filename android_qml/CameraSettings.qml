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
import "GenericComp"


Rectangle {
    id: cameraSettingsItem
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
    property int valtiltGimbleOutChannel;
    property int valtiltGimbleRCChannel;
    property int valtiltGimbleAngleMin;
    property int valtiltGimbleAngleMax;
    property int valtiltServoPWMMin;
    property int valtiltServoPWMMax;
    property int valtiltGimbleSabilize;
    property int valtiltGimbleServoReverse;

    property int valrollGimbleOutChannel;
    property int valrollGimbleRCChannel;
    property int valrollGimbleAngleMin;
    property int valrollGimbleAngleMax;
    property int valrollServoPWMMin;
    property int valrollServoPWMMax;
    property int valrollGimbleSabilize;
    property int valrollGimbleServoReverse;

    property int valpanGimbleOutChannel;
    property int valpanGimbleRCChannel;
    property int valpanGimbleAngleMin;
    property int valpanGimbleAngleMax;
    property int valpanServoPWMMin;
    property int valpanServoPWMMax;
    property int valpanGimbleSabilize;
    property int valpanGimbleServoReverse;

    property int valgimbalType;
    property int valdefaultMode;

    property int valcameraRelay;
    property int valcameraTriggerType;
    property int valcameraServoOff;
    property int valcameraServoOn;
    property int valcameraTriggerDistance;
    property int valcameraTriggerDuration;

    property int cameraRelayPinNumber;

    property bool camParamCheck: true




    onFocusChanged: {
        if(focus)
        {
            console.log("Focus changed-------------------------")
            CameraGimbleController.getAllUpdateValueFromDatabase()

            valtiltGimbleOutChannel = CameraGimbleController.getTiltOutChannel()
            tiltOutputChannelCombobox.currentIndex = valtiltGimbleOutChannel

            valtiltGimbleRCChannel = CameraGimbleController.getTiltRcChannel()
            tiltRCChannelCombobox.currentIndex = valtiltGimbleRCChannel

            valtiltGimbleSabilize = CameraGimbleController.getTiltStabilize()
            tiltStabilizeLabelSwitch.checked = valtiltGimbleSabilize

            valtiltGimbleServoReverse = CameraGimbleController.getTiltServoReverse()
            tiltServoReverseLabelSwitch.checked = valtiltGimbleServoReverse

            valtiltGimbleAngleMin = CameraGimbleController.getTiltMinAngleLimit();
            tiltMinimumGimbalAngleLimitsTextEdit.text = valtiltGimbleAngleMin;

            valtiltGimbleAngleMax = CameraGimbleController.getTiltMaxAngleLimit();
            tiltMaximumGimbalAngleLimitsTextEdit.text = valtiltGimbleAngleMax;

            valtiltServoPWMMin = CameraGimbleController.getTiltMinServoPwmLimit()
            tiltMinimumServoPWMLimitsRectTextEdit.text = valtiltServoPWMMin;

            valtiltServoPWMMax =  CameraGimbleController.getTiltMaxServoPwmLimit()
            tiltMaximumServoPWMLimitsTextEdit.text = valtiltServoPWMMax;

            //---------------------------

            valrollGimbleOutChannel = CameraGimbleController.getRollOutChannel()
            rollOutputChannelCombobox.currentIndex = valrollGimbleOutChannel

            valrollGimbleRCChannel = CameraGimbleController.getRollRcChannel()
            rollRCChannelCombobox.currentIndex = valrollGimbleRCChannel

            valrollGimbleSabilize = CameraGimbleController.getRollStabilize()
            rollStabilizeLabelSwitch.checked = valrollGimbleSabilize

            valrollGimbleServoReverse = CameraGimbleController.getRollServoReverse()
            rollServoReverseLabelSwitch.checked = valrollGimbleServoReverse

            valrollGimbleAngleMin = CameraGimbleController.getRollMinAngleLimit();
            rollMinimumGimbalAngleLimitsTextEdit.text = valrollGimbleAngleMin;

            valrollGimbleAngleMax = CameraGimbleController.getRollMaxAngleLimit();
            rollMaximumGimbalAngleLimitsTextEdit.text = valrollGimbleAngleMax;

            valrollServoPWMMin = CameraGimbleController.getRollMinServoPwmLimit()
            rollMinimumServoPWMLimitsRectTextEdit.text = valrollServoPWMMin;

            valrollServoPWMMax =  CameraGimbleController.getRollMaxServoPwmLimit()
            rollMaximumServoPWMLimitsTextEdit.text = valrollServoPWMMax;
            //----------------------------------

            valpanGimbleOutChannel = CameraGimbleController.getPanOutChannel()
            panOutputChannelCombobox.currentIndex = valpanGimbleOutChannel

            valpanGimbleRCChannel = CameraGimbleController.getPanRcChannel()
            panRCChannelCombobox.currentIndex = valpanGimbleRCChannel

            valpanGimbleSabilize = CameraGimbleController.getPanStabilize()
            panStabilizeLabelSwitch.checked = valpanGimbleSabilize

            valpanGimbleServoReverse = CameraGimbleController.getPanServoReverse()
            panServoReverseLabelSwitch.checked = valpanGimbleServoReverse

            valpanGimbleAngleMin = CameraGimbleController.getPanMinAngleLimit();
            panMinimumGimbalAngleLimitsTextEdit.text = valpanGimbleAngleMin;

            valpanGimbleAngleMax = CameraGimbleController.getPanMaxAngleLimit();
            panMaximumGimbalAngleLimitsTextEdit.text = valpanGimbleAngleMax;

            valpanServoPWMMin = CameraGimbleController.getPanMinServoPwmLimit()
            panMinimumServoPWMLimitsRectTextEdit.text = valpanServoPWMMin;

            valpanServoPWMMax =  CameraGimbleController.getPanMaxServoPwmLimit()
            panMaximumServoPWMLimitsTextEdit.text = valpanServoPWMMax;

            valgimbalType = CameraGimbleController.getGimbalSettingType()
            gimbalTypeCombobox.currentIndex = valgimbalType

            valdefaultMode = CameraGimbleController.getGimbalSettingDefaultMode()
            defaultModeCombobox.currentIndex = valdefaultMode


            valcameraRelay = CameraGimbleController.getCameraRelay()
            cameraRelayCombobox.currentIndex = valcameraRelay

            valcameraTriggerType= CameraGimbleController.getCameraTriggerType()
            cameraTriggerTypeCombobox.currentIndex = valcameraTriggerType

            valcameraServoOff = CameraGimbleController.getCameraServoOff()
            cameraServoOffTextEdit.text = valcameraServoOff;

            valcameraServoOn = CameraGimbleController.getCameraServoOn()
            cameraServoOnTextEdit.text = valcameraServoOn;

            valcameraTriggerDistance = CameraGimbleController.getCameratriggerDistance()
            cameraTriggerDistanceTextEdit.text = valcameraTriggerDistance;

            valcameraTriggerDuration = CameraGimbleController.getCameratriggerDuration()
            cameraDurationTextEdit.text = valcameraTriggerDuration;

            cameraRelayPinNumber = CameraGimbleController.getCamRelayPin()
            cameraRelayPinText.text = cameraRelayPinNumber
            /* camera view */
            cameraSelector.currentIndex = CameraGimbleController.getCameraCurretIndex();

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

        }
    }

    KeyNavigation.tab: tiltMinimumGimbalAngleLimitsTextEdit

    function enableTilt(enableDisable)
    {
        if(enableDisable)
        {
            tiltRCChannelCombobox.enabled = true
            tiltStabilizeLabelSwitch.enabled = true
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
            tiltStabilizeLabelSwitch.enabled = false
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
            rollStabilizeLabelSwitch.enabled = true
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
            rollStabilizeLabelSwitch.enabled = false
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
            panStabilizeLabelSwitch.enabled = true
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
            panStabilizeLabelSwitch.enabled = false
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
                if(tiltMinimumGimbalAngleLimitsTextEdit.text >= -18000 && tiltMinimumGimbalAngleLimitsTextEdit.text <= 17999)
                {
                    valtiltGimbleAngleMin = tiltMinimumGimbalAngleLimitsTextEdit.text
                }
                else{
                    camParamCheck = false
                    tiltGimbalAngleMinMessage.open();
                }
                if(tiltMaximumGimbalAngleLimitsTextEdit.text >= -18000 && tiltMaximumGimbalAngleLimitsTextEdit.text <= 17999)
                {
                    valtiltGimbleAngleMax = tiltMaximumGimbalAngleLimitsTextEdit.text
                }
                else{
                    camParamCheck = false
                    tiltGimbalAngleMaxMessage.open();
                }

                if(tiltMinimumServoPWMLimitsRectTextEdit.text >= 500 && tiltMinimumServoPWMLimitsRectTextEdit.text <= 2200)
                {
                    valtiltServoPWMMin = tiltMinimumServoPWMLimitsRectTextEdit.text
                }
                else{
                    camParamCheck = false
                    tiltServoPWMMinMessage.open();
                }

                if(tiltMaximumServoPWMLimitsTextEdit.text >= 800 && tiltMaximumServoPWMLimitsTextEdit.text <= 2200)
                {
                    valtiltServoPWMMax = tiltMaximumServoPWMLimitsTextEdit.text
                }
                else{
                    camParamCheck = false
                    tiltServoPWMMaxMessage.open();
                }

                if(rollMinimumGimbalAngleLimitsTextEdit.text >= -18000 && rollMinimumGimbalAngleLimitsTextEdit.text <= 17999)
                {
                    valrollGimbleAngleMin = rollMinimumGimbalAngleLimitsTextEdit.text
                }
                else{
                    camParamCheck = false
                    rollGimbalAngleMinMessage.open();
                }
                if(rollMaximumGimbalAngleLimitsTextEdit.text >= -18000 && rollMaximumGimbalAngleLimitsTextEdit.text <= 17999)
                {
                    valrollGimbleAngleMax = rollMaximumGimbalAngleLimitsTextEdit.text
                }
                else{
                    camParamCheck = false
                    rollGimbalAngleMaxMessage.open();
                }

                if(rollMinimumServoPWMLimitsRectTextEdit.text >= 500 && rollMinimumServoPWMLimitsRectTextEdit.text <= 2200)
                {
                    valrollServoPWMMin = rollMinimumServoPWMLimitsRectTextEdit.text
                }
                else{
                    camParamCheck = false
                    rollServoPWMMinMessage.open();
                }

                if(rollMaximumServoPWMLimitsTextEdit.text >= 800 && rollMaximumServoPWMLimitsTextEdit.text <= 2200)
                {
                    valrollServoPWMMax = rollMaximumServoPWMLimitsTextEdit.text
                }
                else{
                    camParamCheck = false
                    rollServoPWMMaxMessage.open();
                }

                if(panMinimumGimbalAngleLimitsTextEdit.text >= -18000 && panMinimumGimbalAngleLimitsTextEdit.text <= 17999)
                {
                    valpanGimbleAngleMin = panMinimumGimbalAngleLimitsTextEdit.text
                }
                else{
                    camParamCheck = false
                    panGimbalAngleMinMessage.open();
                }
                if(panMaximumGimbalAngleLimitsTextEdit.text >= -18000 && panMaximumGimbalAngleLimitsTextEdit.text <= 17999)
                {
                    valpanGimbleAngleMax = panMaximumGimbalAngleLimitsTextEdit.text
                }
                else{
                    camParamCheck = false
                    panGimbalAngleMaxMessage.open();
                }

                if(panMinimumServoPWMLimitsRectTextEdit.text >= 500 && panMinimumServoPWMLimitsRectTextEdit.text <= 2200)
                {
                    valpanServoPWMMin = panMinimumServoPWMLimitsRectTextEdit.text
                }
                else{
                    camParamCheck = false
                    panServoPWMMinMessage.open();
                }

                if(panMaximumServoPWMLimitsTextEdit.text >= 800 && panMaximumServoPWMLimitsTextEdit.text <= 2200)
                {
                    valpanServoPWMMax = panMaximumServoPWMLimitsTextEdit.text
                }
                else{
                    camParamCheck = false
                    panServoPWMMaxMessage.open();
                }

                if(cameraServoOffTextEdit.text >= 1000 && cameraServoOffTextEdit.text <= 2000)
                {
                    valcameraServoOff = cameraServoOffTextEdit.text
                }
                else{
                    camParamCheck = false
                    cameraServoOffMessage.open();
                }

                if(cameraServoOnTextEdit.text >= 1000 && cameraServoOnTextEdit.text <= 2000)
                {
                    valcameraServoOn = cameraServoO
                    nTextEdit.text
                }
                else{
                    camParamCheck = false
                    cameraServoOnMessage.open();
                }

                if(cameraTriggerDistanceTextEdit.text >= 0 && cameraTriggerDistanceTextEdit.text <= 1000)
                {
                    valcameraTriggerDistance = cameraTriggerDistanceTextEdit.text
                }
                else{
                    camParamCheck = false
                    cameraTriggerDistanceMessage.open();
                }

                if(cameraDurationTextEdit.text >= 0 && cameraDurationTextEdit.text <= 50)
                {
                    valcameraTriggerDuration = cameraDurationTextEdit.text
                }
                else{
                    camParamCheck = false
                    cameraDurationMessage.open();
                }


                /* Camera View */
                CameraGimbleController.setCameraId(QtMultimedia.availableCameras[cameraSelector.currentIndex].deviceId,cameraSelector.currentIndex)
                generalSettingsMessage.show()

                valtiltGimbleOutChannel = tiltOutputChannelCombobox.currentIndex
                valtiltGimbleRCChannel = tiltRCChannelCombobox.currentIndex
                valtiltGimbleSabilize = tiltStabilizeLabelSwitch.checked
                valtiltGimbleServoReverse = tiltServoReverseLabelSwitch.checked

                valrollGimbleOutChannel = rollOutputChannelCombobox.currentIndex
                valrollGimbleRCChannel = rollRCChannelCombobox.currentIndex
                valrollGimbleSabilize = rollStabilizeLabelSwitch.checked
                valrollGimbleServoReverse = rollServoReverseLabelSwitch.checked

                valpanGimbleOutChannel = panOutputChannelCombobox.currentIndex
                valpanGimbleRCChannel = panRCChannelCombobox.currentIndex
                valpanGimbleSabilize = panStabilizeLabelSwitch.checked
                valpanGimbleServoReverse = panServoReverseLabelSwitch.checked

                valgimbalType = gimbalTypeCombobox.currentIndex
                valdefaultMode = defaultModeCombobox.currentIndex

                valcameraRelay = cameraRelayCombobox.currentIndex
                valcameraTriggerType = cameraTriggerTypeCombobox.currentIndex

                if(camParamCheck ===  true){
                    CameraGimbleController.setTiltMaxAngleLimit(valtiltGimbleAngleMax)
                    CameraGimbleController.setTiltMaxServoPwmLinit(valtiltServoPWMMax)
                    CameraGimbleController.setTiltMinAngleLimit(valtiltGimbleAngleMin)
                    CameraGimbleController.setTiltMinServoPwmLinit(valtiltServoPWMMin)
                    CameraGimbleController.setTiltOutChannel(valtiltGimbleOutChannel)
                    CameraGimbleController.setTiltRcChannel(valtiltGimbleRCChannel)
                    CameraGimbleController.setTiltServoReverse(valtiltGimbleServoReverse)
                    CameraGimbleController.setTiltStabilize(valtiltGimbleSabilize)

                    CameraGimbleController.setRollMaxAngleLimit(valrollGimbleAngleMax)
                    CameraGimbleController.setRollMaxServoPwmLinit(valrollServoPWMMax)
                    CameraGimbleController.setRollMinAngleLimit(valrollGimbleAngleMin)
                    CameraGimbleController.setRollMinServoPwmLinit(valrollServoPWMMin)
                    CameraGimbleController.setRollOutChannel(valrollGimbleOutChannel)
                    CameraGimbleController.setRollRcChannel(valrollGimbleRCChannel)
                    CameraGimbleController.setRollServoReverse(valrollGimbleServoReverse)
                    CameraGimbleController.setRollStabilize(valrollGimbleSabilize)

                    CameraGimbleController.setPanMaxAngleLimit(valpanGimbleAngleMax)
                    CameraGimbleController.setPanMaxServoPwmLinit(valpanServoPWMMax)
                    CameraGimbleController.setPanMinAngleLimit(valpanGimbleAngleMin)
                    CameraGimbleController.setPanMinServoPwmLinit(valpanServoPWMMin)
                    CameraGimbleController.setPanOutChannel(valpanGimbleOutChannel)
                    CameraGimbleController.setPanRcChannel(valpanGimbleRCChannel)
                    CameraGimbleController.setPanServoReverse(valpanGimbleServoReverse)
                    CameraGimbleController.setPanStabilize(valpanGimbleSabilize)

                    CameraGimbleController.setGimbalSettingType(valgimbalType)
                    CameraGimbleController.setGimbalSettingDefaultMode(valdefaultMode)

                    valcameraRelay = cameraRelayCombobox.currentIndex
                    valcameraTriggerType = cameraTriggerTypeCombobox.currentIndex
                    CameraGimbleController.setCameraRelay(valcameraRelay)
                    CameraGimbleController.setCameraTriggerType(valcameraTriggerType)
                    CameraGimbleController.setCameraServoOff(valcameraServoOff)
                    CameraGimbleController.setCameraServoOn(valcameraServoOn)
                    CameraGimbleController.setCameratriggerDistance(valcameraTriggerDistance)
                    CameraGimbleController.setCameratriggerDuration(valcameraTriggerDuration)
                    console.log("cameraRelayPinNumber ", cameraRelayPinNumber)
                    cameraRelayPinNumber =  cameraRelayPinText.text
                    CameraGimbleController.setCamRelayPin(cameraRelayPinNumber)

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
        messageDescription: "Serial Port is Not Connected. Please Connect Serial port."
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    MessageBox{
        id: tiltGimbalAngleMinMessage
        messageTitle: "AeroGCS"
        anchors.centerIn: parent
        messageDescription:"Tilt Minimum Gimbal angle value is incorrect. Please enter value between -18000 to 17999."
        onOkButtonClickSignal: {
            tiltGimbalAngleMinMessage.hide()
        }
    }

    MessageBox{
        id: tiltGimbalAngleMaxMessage
        anchors.centerIn: parent
        messageDescription:"Tilt Maximum Gimbal angle value is incorrect. Please enter value between -18000 to 17999."
        onOkButtonClickSignal: {
            tiltGimbalAngleMaxMessage.hide()
        }
    }

    MessageBox{
        id: tiltServoPWMMinMessage
        anchors.centerIn: parent
        messageDescription:"Tilt Mimimum Servo PWM value is incorrect. Please enter value between 500 to 2200."
        onOkButtonClickSignal: {
            tiltServoPWMMinMessage.hide()
        }
    }

    MessageBox{
        id: tiltServoPWMMaxMessage
        messageDescription:"Tilt Maximum Servo PWM value is incorrect. Please enter value between 800 to 2200."
        onOkButtonClickSignal: {
            tiltServoPWMMaxMessage.hide()
        }
    }

    MessageBox{
        id: rollGimbalAngleMinMessage
        messageDescription:"Roll Minimum Gimbal angle value is incorrect. Please enter value between -18000 to 17999."
        onOkButtonClickSignal: {
            rollGimbalAngleMinMessage.hide()
        }
    }

    MessageBox{
        id: rollGimbalAngleMaxMessage
        messageDescription:"Roll Maximum Gimbal angle value is incorrect. Please enter value between -18000 to 17999."
        onOkButtonClickSignal: {
            rollGimbalAngleMaxMessage.hide()
        }
    }

    MessageBox{
        id: rollServoPWMMinMessage
        messageDescription:"Roll Mimimum Servo PWM value is incorrect. Please enter value between 500 to 2200."
        onOkButtonClickSignal: {
            rollServoPWMMinMessage.hide()
        }
    }

    MessageBox{
        id: rollServoPWMMaxMessage
        messageDescription:"Roll Maximum Servo PWM value is incorrect. Please enter value between 800 to 2200."
        onOkButtonClickSignal: {
            rollServoPWMMaxMessage.hide()
        }
    }

    MessageBox{
        id: panGimbalAngleMinMessage
        messageDescription:"Pan Minimum Gimbal angle value is incorrect. Please enter value between -18000 to 17999."
        onOkButtonClickSignal: {
            panGimbalAngleMinMessage.hide()
        }
    }

    MessageBox{
        id: panGimbalAngleMaxMessage
        messageDescription:"Pan Maximum Gimbal angle value is incorrect. Please enter value between -18000 to 17999."
        onOkButtonClickSignal: {
            panGimbalAngleMaxMessage.hide()
        }
    }

    MessageBox{
        id: panServoPWMMinMessage
        messageDescription:"Pan Mimimum Servo PWM value is incorrect. Please enter value between 500 to 2200."
        onOkButtonClickSignal: {
            panServoPWMMinMessage.hide()
        }
    }

    MessageBox{
        id: panServoPWMMaxMessage
        messageDescription:"Pan Maximum Servo PWM value is incorrect. Please enter value between 800 to 2200."
        onOkButtonClickSignal: {
            panServoPWMMaxMessage.hide()
        }
    }

    MessageBox{
        id: cameraServoOffMessage
        messageDescription:"Camera Servo Off Value is Incorrect. Please enter value between 1000 to 2000."
        onOkButtonClickSignal: {
            cameraServoOffMessage.hide()
        }
    }

    MessageBox{
        id: cameraServoOnMessage
        messageDescription:"Camera Servo On Value is Incorrect. Please enter value between 1000 to 2000."
        onOkButtonClickSignal: {
            cameraServoOnMessage.hide()
        }
    }

    MessageBox{
        id: cameraTriggerDistanceMessage
        messageDescription:"Camera Trigger Distance value is incorrect. Please enter value between 0 to 1000."
        onOkButtonClickSignal: {
            cameraTriggerDistanceMessage.hide()
        }
    }

    MessageBox{
        id: cameraDurationMessage
        messageDescription:"Camera Trigger Duration value is incorrect. Please enter value between 0 to 50."
        onOkButtonClickSignal: {
            cameraDurationMessage.hide()
        }
    }

    MessageBox{
        id: cameraRelatPinMessage
        messageDescription:"Camera relay pin value is incorrect. Please enter value between 0 to 50."
        onOkButtonClickSignal: {
            cameraRelatPinMessage.hide()
        }
    }
    /* CAMERA VIEW */
    MessageBox{
        id: generalSettingsMessage
        messageDescription: "Parameters are updated successfully."
        onOkButtonClickSignal: {
            generalSettingsMessage.hide()
        }
    }

    Rectangle{
        id: cameraSettingsMainRect
        width: StyleGlobalConsts.getRectWidth() * 1.5
        height: StyleGlobalConsts.getRectHeight()
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        anchors.top: cameraSettingsItem.top
        anchors.left: parent.left
        anchors.leftMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.2 : StyleGlobalConsts.windowHeight() * 0.35
        property real rectWidth: (cameraSettingsMainRect.width)/3
        ScrollView {
            id: frame
            clip: true
            anchors.fill: parent
            ScrollBar.vertical.policy: ScrollBar.AlwaysOn
            Flickable {
                contentHeight: Qt.platform.os == "android" ? StyleGlobalConsts.getCameraScrollViewHeight() * 1.1 : StyleGlobalConsts.getCameraScrollViewHeight() * 0.75 //0.97
                width: parent.width
                Label{
                    id: cameraConfigLabel
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                    anchors.top: parent.top
                    anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.05
                    Text{
                        text: "CAMERA VIEW SETTINGS"
                        id: cameraConfigLabelText
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter

                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                        color: StyleGlobalConsts.getThemeColor()//"#040404"
                    }
                }

                AeroGCSComboBox {
                    id : cameraSelector
                    width: StyleGlobalConsts.rpaSettingsTextEditWidth()*0.6
                    height: StyleGlobalConsts.rpaSettingsTextEditHeight()
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                    anchors.top: cameraSelectorTopLabel.bottom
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
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        font.weight: "DemiBold"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }

                }

                GenericRectangle{
                    id: cameraUriTextEdit
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                    anchors.top:cameraSelector.bottom
                    anchors.topMargin:StyleGlobalConsts.windowHeight() * 0.08
                    textBoxTitle:   "RTSP Camera Stream URL"
                    text: qsTr("rtsp ://127.0.0.1:8554/fpv_stream")
                    allowValidation :false
                    maximumLength:500
                    placeHolder : "rtsp ://127.0.0.1:8554/fpv_stream"
                    inputType : Qt.ImhUrlCharactersOnly
                }

                RadioButton{
                    id: stream1RadioButton
                    anchors.top: cameraUriTextEdit.bottom
                    anchors.topMargin: cameraConfigRect.height * 0.04
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1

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
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Normal"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }

                }

                RadioButton{
                    id: stream2RadioButton
                    anchors.top: cameraUriTextEdit.bottom
                    anchors.topMargin: cameraConfigRect.height *  0.04
                    anchors.left: stream1Label.right
                    anchors.leftMargin: stream1Label.width * 0.5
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
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.03
                    Text{
                        id: stream2LabelText
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Stream2")
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "Normal"
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }

                }

                Label{
                    id: enableStreamingLabel
                    anchors.top: stream1RadioButton.bottom
                    anchors.topMargin: parent.height * 0.01
                    anchors.left: cameraSelector.left

                    Text{
                        id: enableStreamingLabelText
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Enable Stream")
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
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
                    anchors.topMargin: parent.height * 0.02
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                    Text{
                        id: videoQualityLabelText
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("1080 Video")
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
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

                GenericRoundButton{
                    id: newupdateButton
                    anchors.top: videoQalitySwitch.bottom
                    anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.08
                    anchors.right: parent.right
                    anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.07
                    textBtn: LocalStrings.getLocalTextValue("update")
                    isActive: true
                    onClicked: {
                        generalSettingsMessage.messageDescription = "Parameters are updated successfully."
                        generalSettingsMessage.show()
                        console.log("Update Camera Config Clicked")
                        if(cameraUriTextEdit.text.indexOf("rtsp://") != -1)
                        {
                            console.log("New camera uri")
                            //                    _videoSettings.setRtspUrl(cameraUriTextEdit.text)
                            //                            VideoManager._rtspUrlChanged(cameraUriTextEdit.text)
                            _videoSettings.rtspUrl = cameraUriTextEdit.text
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
                RoundButton{
                    visible: false
                    id: updateButton1
                    anchors.top:  cameraSelector.bottom
                    anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.01
                    anchors.right: parent.right
                    anchors.rightMargin: StyleGlobalConsts.windowWidth() * 0.06
                    width: StyleGlobalConsts.defaultButtonWidth()
                    height: StyleGlobalConsts.defaultButtonHeight()
                    radius: StyleGlobalConsts.defaultButtonRadius()
                    palette {
                        button: StyleGlobalConsts.getThemeColor()
                    }
                    Text{
                        id: updateButtonText1
                        anchors.centerIn: updateButton1
                        text: LocalStrings.getLocalTextValue("update")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
                        font.weight: "DemiBold"
                        color: StyleGlobalConsts.whiteColor()
                        font.letterSpacing: 0.5
                    }
                    onClicked: {
                        if((cameraSelector.count > 0) && (cameraSelector.currentIndex > -1))
                        {
                            CameraGimbleController.setCameraId(QtMultimedia.availableCameras[cameraSelector.currentIndex].deviceId,cameraSelector.currentIndex)
                            generalSettingsMessage.messageDescription = "Parameters are updated successfully."
                        }
                        else
                            generalSettingsMessage.messageDescription = "Camera not selected. Please select camera"
                        generalSettingsMessage.show()
                        console.log("Update Camera Config Clicked")
                    }
                }
                /* ------- Camera Setting----*/
                Label{
                    id: cameraSettingsLabel
                    height: cameraSettingsMainRect.height * 0.05
                    width: parent.width * 0.5
                    anchors.top: sep2.bottom
                    anchors.topMargin: Qt.platform.os == "android" ? StyleGlobalConsts.getCameraScrollViewHeight() * 0.02 : StyleGlobalConsts.getCameraScrollViewHeight() *  0.01
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1

                    Text{
                        id: cameraSettingsLabelText
                        text:  LocalStrings.getLocalTextValue("camSetting")
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                        color: StyleGlobalConsts.getThemeColor()
                    }
                }

                GenericComboBox{
                    id: cameraRelayCombobox
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                    anchors.top: cameraSettingsLabel.bottom
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText: LocalStrings.getLocalTextValue("camRelay")
                    model: ["LOW",
                        "HIGH"]
                }


                GenericComboBox{
                    id: cameraTriggerTypeCombobox
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                    anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.08
                    anchors.top: cameraRelayCombobox.bottom
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    titleText:  LocalStrings.getLocalTextValue("camTrig")
                    model: ["Servo",
                        "Relay"]
                }

                Rectangle{
                    id: cameraServoOffRect
                    width:StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                    height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                    anchors.left: cameraServoOnRect.right
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                    anchors.top: cameraSettingsLabel.bottom
                    anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.07
                    border.width: 1
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    color: StyleGlobalConsts.getTransparentColor()
                    border.color: StyleGlobalConsts.getTextSecondaryColor()
                    TextInput{
                        id: cameraServoOffTextEdit
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 20
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        maximumLength: 4
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        clip: true
                        focus: true
                        inputMethodHints: Qt.ImhDigitsOnly
                        KeyNavigation.tab: cameraServoOnTextEdit
                        validator: IntValidator{
                            bottom: 1000
                            top: 2000
                        }
                        Text {
                            id: cameraServoOffText
                            width: parent.width
                            height: parent.height
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            visible: !cameraServoOffTextEdit.text
                            anchors.left: parent.left
                            anchors.top: parent.top
                        }
                    }
                }

                Label{
                    id: cameraServoOffLabel
                    anchors.top: cameraServoOffRect.top
                    anchors.topMargin: -(cameraServoOffRect.width * 0.09)
                    anchors.left: cameraServoOffRect.left
                    width: cameraServoOffLabelText.contentWidth + 10
                    height: cameraServoOffRect.height * 0.3

                    Text{
                        id: cameraServoOffLabelText
                        anchors.centerIn: parent
                        text:  LocalStrings.getLocalTextValue("camServoOff")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        font.weight: "DemiBold"
                        font.letterSpacing: 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }
                }

                Label{
                    id: cameraServoOffUnitLabel
                    anchors.verticalCenter: cameraServoOffRect.verticalCenter
                    anchors.right:  cameraServoOffRect.right
                    width: cameraServoOffRect.width * 0.3
                    height: cameraServoOffRect.height * 0.3
                    anchors.rightMargin: 30
                    Text{
                        id: cameraServoOffUnitLabelText
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text:LocalStrings.getLocalTextValue("pwm")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.letterSpacing: 1
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()

                    }
                }

                Label{
                    id: cameraServoOffMinLabel
                    width: cameraServoOffRect.width * 0.30
                    height: cameraServoOffRect.height * 0.3
                    anchors.right: cameraServoOffRect.right
                    anchors.top: cameraServoOffRect.bottom
                    anchors.topMargin: cameraServoOffRect.height * 0.05

                    Text{
                        id: cameraServoOffMinLabelText
                        anchors.right: parent.right
                        text:  LocalStrings.getLocalTextValue("minPWMrange")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.letterSpacing: 1
                        font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()

                    }
                }

                Rectangle{
                    id: cameraServoOnRect
                    width:  StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                    height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                    anchors.left: cameraRelayCombobox.right
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                    anchors.top: cameraSettingsLabel.bottom
                    anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.07
                    border.width: 1
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    color: StyleGlobalConsts.getTransparentColor()
                    border.color: StyleGlobalConsts.getTextSecondaryColor()
                    TextInput{
                        id: cameraServoOnTextEdit
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 20
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        maximumLength: 4
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        clip: true
                        focus: true
                        inputMethodHints: Qt.ImhDigitsOnly
                        KeyNavigation.tab: cameraTriggerDistanceTextEdit
                        validator: IntValidator{
                            bottom: 1000
                            top: 2000
                        }
                        Text {
                            id: cameraServoOnText
                            width: parent.width
                            height: parent.height
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                            visible: !cameraServoOnTextEdit.text
                            anchors.left: parent.left
                            anchors.top: parent.top
                        }
                    }
                }

                Label{
                    id: cameraServoOnLabel
                    anchors.top: cameraServoOnRect.top
                    anchors.topMargin: -(cameraServoOnRect.width * 0.09)
                    anchors.left: cameraServoOnRect.left
                    width: cameraServoOnLabelText.contentWidth + 10
                    height: cameraServoOnRect.height * 0.3

                    Text{
                        id: cameraServoOnLabelText
                        anchors.centerIn: parent
                        text:  LocalStrings.getLocalTextValue("camServoOn")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        font.weight: "DemiBold"
                        font.letterSpacing: 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }
                }

                Label{
                    id: cameraServoOnUnitLabel
                    anchors.verticalCenter: cameraServoOnRect.verticalCenter
                    anchors.right:  cameraServoOnRect.right
                    anchors.leftMargin: cameraServoOnRect.width * 0.05
                    anchors.rightMargin: 30
                    width: cameraServoOnRect.width * 0.3
                    height: cameraServoOnRect.height * 0.3
                    Text{
                        id: cameraServoOnUnitLabelText
                        anchors.right: parent.right
                        text:  LocalStrings.getLocalTextValue("pwm")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.letterSpacing: 1
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()

                    }
                }

                Label{
                    id: cameraServoOnMinLabel
                    width: cameraServoOnRect.width * 0.30
                    height: cameraServoOnRect.height * 0.3
                    anchors.right: cameraServoOnRect.right
                    anchors.top: cameraServoOnRect.bottom
                    anchors.topMargin: cameraServoOnRect.height * 0.05

                    Text{
                        id: cameraServoOnMinLabelText
                        anchors.right: parent.right
                        text: "[Min 1000 - Max 2000]"
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.letterSpacing: 1
                        font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()

                    }
                }

                Rectangle{
                    id: cameraTriggerDistanceRect
                    width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                    height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                    anchors.left: cameraTriggerTypeCombobox.right
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                    anchors.top: cameraServoOnRect.bottom
                    anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.08
                    border.width: 1
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    color: StyleGlobalConsts.getTransparentColor()
                    border.color: StyleGlobalConsts.getTextSecondaryColor()
                    TextInput{
                        id: cameraTriggerDistanceTextEdit
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 20
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        maximumLength: 6
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        clip: true
                        focus: true
                        inputMethodHints: Qt.ImhDigitsOnly
                        KeyNavigation.tab: cameraDurationTextEdit
                        validator: IntValidator{
                            bottom: 0
                            top: 1000
                        }
                        Text {
                            id: cameraTriggerDistanceText
                            width: parent.width
                            height: parent.height
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            visible: !cameraTriggerDistanceTextEdit.text
                            anchors.left: parent.left
                            anchors.top: parent.top
                        }
                    }
                }

                Label{
                    id: cameraTriggerDistanceLabel
                    anchors.top: cameraTriggerDistanceRect.top
                    anchors.topMargin: -(cameraTriggerDistanceRect.width * 0.09)
                    anchors.left: cameraTriggerDistanceRect.left
                    width: cameraTriggerDistanceLabelText.contentWidth + 10
                    height: cameraTriggerDistanceRect.height * 0.3

                    Text{
                        id: cameraTriggerDistanceLabelText
                        anchors.centerIn: parent
                        text: LocalStrings.getLocalTextValue("camTrigDist")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        font.weight: "DemiBold"
                        font.letterSpacing: 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }
                }

                Label{
                    id: cameraTriggerDistanceUnitLabel
                    anchors.verticalCenter: cameraTriggerDistanceRect.verticalCenter
                    anchors.right:  cameraTriggerDistanceRect.right
                    anchors.leftMargin: cameraTriggerDistanceRect.width * 0.05
                    anchors.rightMargin: 30
                    width: cameraTriggerDistanceRect.width * 0.3
                    height: cameraTriggerDistanceRect.height * 0.3
                    Text{
                        id: cameraTriggerDistanceUnitLabelText
                        anchors.right: parent.right
                        text:   LocalStrings.getLocalTextValue("meter")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.letterSpacing: 1
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()

                    }
                }

                Label{
                    id: cameraTriggerDistanceMinLabel
                    width: cameraTriggerDistanceRect.width * 0.30
                    height: cameraTriggerDistanceRect.height * 0.3
                    anchors.right: cameraTriggerDistanceRect.right
                    anchors.top: cameraTriggerDistanceRect.bottom
                    anchors.topMargin: cameraTriggerDistanceRect.height * 0.05

                    Text{
                        id: cameraTriggerDistanceMinLabelText
                        anchors.right: parent.right
                        text:    LocalStrings.getLocalTextValue("maxPWMrange")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.letterSpacing: 1
                        font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()

                    }
                }

                Rectangle{
                    id: cameraDuration
                    width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                    height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                    anchors.left: cameraTriggerDistanceRect.right
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                    anchors.top: cameraServoOnRect.bottom
                    anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.08
                    border.width: 1
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    color: StyleGlobalConsts.getTransparentColor()
                    border.color: StyleGlobalConsts.getTextSecondaryColor()
                    TextInput{
                        id: cameraDurationTextEdit
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 20
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        maximumLength: 4
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        clip: true
                        focus: true
                        inputMethodHints: Qt.ImhDigitsOnly
                        KeyNavigation.tab: updateButton
                        validator: IntValidator{
                            bottom: 0
                            top: 999
                        }
                        Text {
                            id: cameraDurationDistanceText
                            width: parent.width
                            height: parent.height
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            visible: !cameraTriggerDistanceTextEdit.text
                            anchors.left: parent.left
                            anchors.top: parent.top
                        }
                    }
                }

                Label{
                    id: cameraDurationDistanceLabel
                    anchors.top: cameraDuration.top
                    anchors.topMargin: -(cameraDuration.width * 0.09)
                    anchors.left: cameraDuration.left
                    width: cameraDurationDistanceLabelText.contentWidth + 10
                    height: cameraDuration.height * 0.3

                    Text{
                        id: cameraDurationDistanceLabelText
                        anchors.centerIn: parent
                        text:  LocalStrings.getLocalTextValue("camTrigDur")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        font.weight: "DemiBold"
                        font.letterSpacing: 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }
                }

                Label{
                    id: cameraDurationUnitLabel
                    anchors.verticalCenter: cameraDuration.verticalCenter
                    anchors.right:  cameraDuration.right
                    anchors.leftMargin: cameraDuration.width * 0.05
                    anchors.topMargin: -(cameraTriggerDistanceRect.width * 0.09)
                    anchors.rightMargin: 30
                    width: cameraDuration.width * 0.3
                    height: cameraDuration.height * 0.3
                    Text{
                        id: cameraDurationUnitLabelText
                        anchors.right: parent.right
                        text:   LocalStrings.getLocalTextValue("decisec")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.letterSpacing: 1
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()

                    }
                }

                Label{
                    id: cameraDurationMinLabel
                    width: cameraDuration.width * 0.30
                    height: cameraDuration.height * 0.3
                    anchors.right: cameraDuration.right
                    anchors.top: cameraDuration.bottom
                    anchors.topMargin: cameraDuration.height * 0.05

                    Text{
                        id: cameraDurationMinLabelText
                        anchors.right: parent.right
                        text:   LocalStrings.getLocalTextValue("min0to50")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.letterSpacing: 1
                        font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()

                    }
                }

                Rectangle{
                    id: cameraRelayPin

                    width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                    height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                    anchors.left: parent.left
                    anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                    anchors.top: cameraDuration.bottom
                    anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.08
                    border.width: 1
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    color: StyleGlobalConsts.getTransparentColor()
                    border.color: StyleGlobalConsts.getTextSecondaryColor()
                    TextInput{
                        id: cameraRelayPinText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 20
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        maximumLength: 4
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        clip: true
                        focus: true
                        KeyNavigation.tab: updateButton
                        validator: IntValidator{
                            bottom: 0
                            top: 999
                        }
                        Text {
                            id: cameraRelayPinNoText
                            width: parent.width
                            height: parent.height
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            visible: !cameraRelayPinText.text
                            anchors.left: parent.left
                            anchors.top: parent.top
                        }
                    }
                }

                Label{
                    id: cameraRelayPinLabel
                    anchors.top: cameraRelayPin.top
                    anchors.topMargin: -(cameraRelayPin.width * 0.09)
                    anchors.left: cameraRelayPin.left
                    width: cameraRelayPin.width * 0.4
                    height: cameraRelayPin.height * 0.3

                    Text{
                        id: cameraRelayPinLabelText
                        height: contentHeight
                        width: contentWidth
                        text:  LocalStrings.getLocalTextValue("camRelayPin")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        font.weight: "DemiBold"
                        font.letterSpacing: 0.1
                        color: StyleGlobalConsts.getTextSecondaryColor()
                    }
                }

                Label{
                    id: cameraRelayPinNoLabel
                    width: cameraRelayPin.width * 0.30
                    height: cameraRelayPin.height * 0.3
                    anchors.right: cameraRelayPin.right
                    anchors.top: cameraRelayPin.bottom
                    anchors.topMargin: cameraRelayPin.height * 0.05

                    Text{
                        id: cameraRelayPinNoLabelText
                        anchors.right: parent.right
                        text:   LocalStrings.getLocalTextValue("min0to50")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.weight: "DemiBold"
                        font.letterSpacing: 1
                        font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                        color: StyleGlobalConsts.getTextSecondaryColor()

                    }
                }

                GenericRoundButton{
                    id: updateButton
                    anchors.top:  defaultModeCombobox.bottom
                    anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.03
                    anchors.right: parent.right
                    anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.1
                    textBtn: LocalStrings.getLocalTextValue("update")
                    isActive: true

                    onClicked: {
                        if(MySerialPort.isSerialPortOpen())
                        {
                            camParamCheck = true

                            if(tiltMinimumGimbalAngleLimitsTextEdit.text >= -18000 && tiltMinimumGimbalAngleLimitsTextEdit.text <= 17999)
                            {
                                valtiltGimbleAngleMin = tiltMinimumGimbalAngleLimitsTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                tiltGimbalAngleMinMessage.open();
                            }
                            if(tiltMaximumGimbalAngleLimitsTextEdit.text >= -18000 && tiltMaximumGimbalAngleLimitsTextEdit.text <= 17999)
                            {
                                valtiltGimbleAngleMax = tiltMaximumGimbalAngleLimitsTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                tiltGimbalAngleMaxMessage.open();
                            }

                            if(tiltMinimumServoPWMLimitsRectTextEdit.text >= 500 && tiltMinimumServoPWMLimitsRectTextEdit.text <= 2200)
                            {
                                valtiltServoPWMMin = tiltMinimumServoPWMLimitsRectTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                tiltServoPWMMinMessage.open();
                            }

                            if(tiltMaximumServoPWMLimitsTextEdit.text >= 800 && tiltMaximumServoPWMLimitsTextEdit.text <= 2200)
                            {
                                valtiltServoPWMMax = tiltMaximumServoPWMLimitsTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                tiltServoPWMMaxMessage.open();
                            }

                            if(rollMinimumGimbalAngleLimitsTextEdit.text >= -18000 && rollMinimumGimbalAngleLimitsTextEdit.text <= 17999)
                            {
                                valrollGimbleAngleMin = rollMinimumGimbalAngleLimitsTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                rollGimbalAngleMinMessage.open();
                            }
                            if(rollMaximumGimbalAngleLimitsTextEdit.text >= -18000 && rollMaximumGimbalAngleLimitsTextEdit.text <= 17999)
                            {
                                valrollGimbleAngleMax = rollMaximumGimbalAngleLimitsTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                rollGimbalAngleMaxMessage.open();
                            }

                            if(rollMinimumServoPWMLimitsRectTextEdit.text >= 500 && rollMinimumServoPWMLimitsRectTextEdit.text <= 2200)
                            {
                                valrollServoPWMMin = rollMinimumServoPWMLimitsRectTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                rollServoPWMMinMessage.open();
                            }

                            if(rollMaximumServoPWMLimitsTextEdit.text >= 800 && rollMaximumServoPWMLimitsTextEdit.text <= 2200)
                            {
                                valrollServoPWMMax = rollMaximumServoPWMLimitsTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                rollServoPWMMaxMessage.open();
                            }

                            if(panMinimumGimbalAngleLimitsTextEdit.text >= -18000 && panMinimumGimbalAngleLimitsTextEdit.text <= 17999)
                            {
                                valpanGimbleAngleMin = panMinimumGimbalAngleLimitsTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                panGimbalAngleMinMessage.open();
                            }
                            if(panMaximumGimbalAngleLimitsTextEdit.text >= -18000 && panMaximumGimbalAngleLimitsTextEdit.text <= 17999)
                            {
                                valpanGimbleAngleMax = panMaximumGimbalAngleLimitsTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                panGimbalAngleMaxMessage.open();
                            }

                            if(panMinimumServoPWMLimitsRectTextEdit.text >= 500 && panMinimumServoPWMLimitsRectTextEdit.text <= 2200)
                            {
                                valpanServoPWMMin = panMinimumServoPWMLimitsRectTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                panServoPWMMinMessage.open();
                            }

                            if(panMaximumServoPWMLimitsTextEdit.text >= 800 && panMaximumServoPWMLimitsTextEdit.text <= 2200)
                            {
                                valpanServoPWMMax = panMaximumServoPWMLimitsTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                panServoPWMMaxMessage.open();
                            }

                            if(cameraServoOffTextEdit.text >= 1000 && cameraServoOffTextEdit.text <= 2000)
                            {
                                valcameraServoOff = cameraServoOffTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                cameraServoOffMessage.open();
                            }

                            if(cameraServoOnTextEdit.text >= 1000 && cameraServoOnTextEdit.text <= 2000)
                            {
                                valcameraServoOn = cameraServoOnTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                cameraServoOnMessage.open();
                            }

                            if(cameraTriggerDistanceTextEdit.text >= 0 && cameraTriggerDistanceTextEdit.text <= 1000)
                            {
                                valcameraTriggerDistance = cameraTriggerDistanceTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                cameraTriggerDistanceMessage.open();
                            }

                            if(cameraDurationTextEdit.text >= 0 && cameraDurationTextEdit.text <= 50)
                            {
                                valcameraTriggerDuration = cameraDurationTextEdit.text
                            }
                            else{
                                camParamCheck = false
                                cameraDurationMessage.open();
                            }

                            if(cameraRelayPinText.text >= 0 && cameraRelayPinText.text <= 50)
                            {
                                valcameraRelay = cameraRelayPinText.text
                            }
                            else{
                                camParamCheck = false
                                cameraRelatPinMessage.open();
                            }

                            valtiltGimbleOutChannel = tiltOutputChannelCombobox.currentIndex
                            valtiltGimbleRCChannel = tiltRCChannelCombobox.currentIndex
                            valtiltGimbleSabilize = tiltStabilizeLabelSwitch.checked
                            valtiltGimbleServoReverse = tiltServoReverseLabelSwitch.checked

                            valrollGimbleOutChannel = rollOutputChannelCombobox.currentIndex
                            valrollGimbleRCChannel = rollRCChannelCombobox.currentIndex
                            valrollGimbleSabilize = rollStabilizeLabelSwitch.checked
                            valrollGimbleServoReverse = rollServoReverseLabelSwitch.checked

                            valpanGimbleOutChannel = panOutputChannelCombobox.currentIndex
                            valpanGimbleRCChannel = panRCChannelCombobox.currentIndex
                            valpanGimbleSabilize = panStabilizeLabelSwitch.checked
                            valpanGimbleServoReverse = panServoReverseLabelSwitch.checked

                            valgimbalType = gimbalTypeCombobox.currentIndex
                            valdefaultMode = defaultModeCombobox.currentIndex

                            valcameraRelay = cameraRelayCombobox.currentIndex
                            valcameraTriggerType = cameraTriggerTypeCombobox.currentIndex

                            if(camParamCheck === true){
                                CameraGimbleController.setTiltMaxAngleLimit(valtiltGimbleAngleMax)
                                CameraGimbleController.setTiltMaxServoPwmLinit(valtiltServoPWMMax)
                                CameraGimbleController.setTiltMinAngleLimit(valtiltGimbleAngleMin)
                                CameraGimbleController.setTiltMinServoPwmLinit(valtiltServoPWMMin)
                                CameraGimbleController.setTiltOutChannel(valtiltGimbleOutChannel)
                                CameraGimbleController.setTiltRcChannel(valtiltGimbleRCChannel)
                                CameraGimbleController.setTiltServoReverse(valtiltGimbleServoReverse)
                                CameraGimbleController.setTiltStabilize(valtiltGimbleSabilize)

                                CameraGimbleController.setRollMaxAngleLimit(valrollGimbleAngleMax)
                                CameraGimbleController.setRollMaxServoPwmLinit(valrollServoPWMMax)
                                CameraGimbleController.setRollMinAngleLimit(valrollGimbleAngleMin)
                                CameraGimbleController.setRollMinServoPwmLinit(valrollServoPWMMin)
                                CameraGimbleController.setRollOutChannel(valrollGimbleOutChannel)
                                CameraGimbleController.setRollRcChannel(valrollGimbleRCChannel)
                                CameraGimbleController.setRollServoReverse(valrollGimbleServoReverse)
                                CameraGimbleController.setRollStabilize(valrollGimbleSabilize)

                                CameraGimbleController.setPanMaxAngleLimit(valpanGimbleAngleMax)
                                CameraGimbleController.setPanMaxServoPwmLinit(valpanServoPWMMax)
                                CameraGimbleController.setPanMinAngleLimit(valpanGimbleAngleMin)
                                CameraGimbleController.setPanMinServoPwmLinit(valpanServoPWMMin)
                                CameraGimbleController.setPanOutChannel(valpanGimbleOutChannel)
                                CameraGimbleController.setPanRcChannel(valpanGimbleRCChannel)
                                CameraGimbleController.setPanServoReverse(valpanGimbleServoReverse)
                                CameraGimbleController.setPanStabilize(valpanGimbleSabilize)

                                CameraGimbleController.setGimbalSettingType(valgimbalType)
                                CameraGimbleController.setGimbalSettingDefaultMode(valdefaultMode)

                                valcameraRelay = cameraRelayCombobox.currentIndex
                                valcameraTriggerType = cameraTriggerTypeCombobox.currentIndex
                                CameraGimbleController.setCameraRelay(valcameraRelay)
                                CameraGimbleController.setCameraTriggerType(valcameraTriggerType)
                                CameraGimbleController.setCameraServoOff(valcameraServoOff)
                                CameraGimbleController.setCameraServoOn(valcameraServoOn)
                                CameraGimbleController.setCameratriggerDistance(valcameraTriggerDistance)
                                CameraGimbleController.setCameratriggerDuration(valcameraTriggerDuration)
                                console.log("cameraRelayPinNumber ", cameraRelayPinNumber)
                                cameraRelayPinNumber =  cameraRelayPinText.text
                                CameraGimbleController.setCamRelayPin(cameraRelayPinNumber)

                                cameraSettingsMessage.open();
                            }
                        }
                        else{
                            serialPortNotConnectedMessage.open();
                        }
                    }
                }

                MenuSeparator {
                    id:sep1
                    anchors.top:cameraRelayPin.bottom
                    anchors.topMargin: updateButton.width * 0.35
                    contentItem: Rectangle {
                        implicitWidth:cameraSettingsMainRect.width * 0.84
                        anchors.left: parent.left
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.10
                        implicitHeight: 4
                        color: "#CECECE"
                    }
                }

                /* -------- Add seprator .......*/
                MenuSeparator {
                    id :sep2
                    anchors.top:  newupdateButton.bottom
                    anchors.topMargin: updateButton.width * 0.2
                    contentItem: Rectangle {
                        implicitWidth:cameraSettingsMainRect.width * 0.84
                        anchors.left: parent.left
                        anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.10
                        implicitHeight: 4
                        color: "#CECECE"
                    }
                }
            }


            /* ----------GIMBAL SETTING-----------*/

            Label{
                id: gimbalSettingsLabel
                anchors.left: tiltOutputChannelCombobox.left
                anchors.top: sep1.bottom
                anchors.topMargin: Qt.platform.os == "android" ? StyleGlobalConsts.getCameraScrollViewHeight() * 0.01 : StyleGlobalConsts.getCameraScrollViewHeight() *  0.01

                Text{
                    id: gimbalSettingsLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("gimbalSettings")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    color: StyleGlobalConsts.getThemeColor()
                }
            }

            Label{
                id: gimbalTiltLabel
                anchors.top: gimbalSettingsLabel.bottom
                anchors.topMargin: cameraSettingsMainRect.height * 0.08
                anchors.left: tiltOutputChannelCombobox.left


                Text{
                    id: gimbalTiltLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("gimbalTilt")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Bold"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()

                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            GenericComboBox{
                id: tiltOutputChannelCombobox
                anchors.left: parent.left
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                anchors.top: gimbalTiltLabel.bottom
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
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
                    console.log("Tilt Data changed-------------------------"+tiltOutputChannelCombobox.currentIndex)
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
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                anchors.top: tiltOutputChannelCombobox.bottom
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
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

            Label{
                id: tiltStabalizeLabel
                anchors.left: tiltRCChannelCombobox.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.04
                anchors.verticalCenter: tiltStabilizeLabelSwitch.verticalCenter
                width: StyleGlobalConsts.windowWidth() * 0.07
                height: StyleGlobalConsts.windowHeight() * 0.03

                Text{
                    id: tiltStabalizeLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("stabilise")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    font.letterSpacing: 0.15

                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            GCSSwitch{
                id: tiltStabilizeLabelSwitch
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.55: StyleGlobalConsts.windowHeight() * 0.63 //0.97
                anchors.verticalCenter: tiltOutputChannelCombobox.verticalCenter
            }

            Label{
                id: tiltservoReverseLabel
                anchors.left: tiltOutputChannelCombobox.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.045
                anchors.verticalCenter: tiltServoReverseLabelSwitch.verticalCenter
                width: StyleGlobalConsts.windowWidth() * 0.07
                height: StyleGlobalConsts.windowHeight() * 0.03

                Text{
                    id: tiltservoReverseLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:  LocalStrings.getLocalTextValue("servo")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    font.letterSpacing: 0.15
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            GCSSwitch{
                id: tiltServoReverseLabelSwitch
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.55: StyleGlobalConsts.windowHeight() * 0.63 //0.97
                anchors.verticalCenter: tiltRCChannelCombobox.verticalCenter
            }

            Label{
                id: tiltGimbalAngleLimitsLabel
                anchors.left: parent.left
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                anchors.top: tiltRCChannelCombobox.bottom
                anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.08
                width: tiltGimbalAngleLimitsLabelText.width
                height: tiltGimbalAngleLimitsLabelText.height

                Text{
                    id: tiltGimbalAngleLimitsLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("gimbalAngleLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    height: contentHeight
                    width:contentWidth
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Rectangle{
                id: tiltMinimumGimbalAngleLimitsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left: tiltServoPWMLimitsLabel.right
                anchors.leftMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.19 : StyleGlobalConsts.windowHeight() * 0.35 //0.97
                anchors.top: tiltRCChannelCombobox.bottom
                anchors.topMargin:StyleGlobalConsts.windowHeight() * 0.07
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()

                TextInput{
                    id: tiltMinimumGimbalAngleLimitsTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    maximumLength: 6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    clip: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    focus: true
                    KeyNavigation.tab: tiltMaximumGimbalAngleLimitsTextEdit
                    validator: IntValidator{
                        bottom: -18000
                        top: 17999
                    }
                    Text {
                        id: tiltMinimumGimbalAngleLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        visible: !tiltMinimumGimbalAngleLimitsText.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: tiltMinimumGimbalAngleLimitsLabel
                anchors.top: tiltMinimumGimbalAngleLimitsRect.top
                anchors.topMargin: -(tiltMinimumGimbalAngleLimitsRect.width * 0.1)
                anchors.left: tiltMinimumGimbalAngleLimitsRect.left
                width: tiltMinimumGimbalAngleLimitsLabelText.contentWidth + 10
                height: tiltMinimumGimbalAngleLimitsRect.height * 0.3
                Text{
                    id: tiltMinimumGimbalAngleLimitsLabelText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("min")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: tiltMinimumGimbalAngleLimitsUnitLabel
                anchors.verticalCenter: tiltMinimumGimbalAngleLimitsRect.verticalCenter
                anchors.right: tiltMinimumGimbalAngleLimitsRect.right
                anchors.leftMargin: tiltMinimumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMinimumGimbalAngleLimitsUnitLabelText.width
                height: tiltMinimumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id: tiltMinimumGimbalAngleLimitsUnitLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:LocalStrings.getLocalTextValue("cdeg")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    height: contentHeight
                    width: contentWidth
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()

                }
            }

            Label{
                id: tiltMinimumGimbalAngleLimitsMinLabel
                width: tiltMinimumGimbalAngleLimitsMinLabelText.width
                height: tiltMinimumGimbalAngleLimitsMinLabelText.height
                anchors.right: tiltMinimumGimbalAngleLimitsRect.right
                anchors.top: tiltMinimumGimbalAngleLimitsRect.bottom
                anchors.topMargin: tiltMinimumGimbalAngleLimitsRect.height * 0.05
                Text{
                    id: tiltMinimumGimbalAngleLimitsMinLabelText
                    anchors.right: parent.right
                    text: LocalStrings.getLocalTextValue("gimbalAng")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    height: contentHeight
                    width: contentWidth
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }

            Rectangle{
                id: tiltMaximumGimbalAngleLimitsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left: tiltMinimumGimbalAngleLimitsRect.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                anchors.verticalCenter: tiltMinimumGimbalAngleLimitsRect.verticalCenter
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                TextInput{
                    id: tiltMaximumGimbalAngleLimitsTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    maximumLength: 6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    inputMethodHints: Qt.ImhDigitsOnly
                    clip: true
                    focus: true
                    KeyNavigation.tab: tiltMinimumServoPWMLimitsRectTextEdit
                    validator: IntValidator{
                        bottom: -18000
                        top: 17999
                    }
                    Text {
                        id: tiltMaximumGimbalAngleLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize:StyleGlobalConsts.getTextEditPixelSize()
                        visible: !tiltMaximumGimbalAngleLimitsTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: tiltMaximumGimbalAngleLimitsLabel
                anchors.top: tiltMaximumGimbalAngleLimitsRect.top
                anchors.topMargin: -(tiltMaximumGimbalAngleLimitsRect.width * 0.1)
                anchors.left: tiltMaximumGimbalAngleLimitsRect.left
                width: tiltMaximumGimbalAngleLimitsLabelText.contentWidth + 10
                height: tiltMaximumGimbalAngleLimitsRect.height * 0.3

                Text{
                    id: tiltMaximumGimbalAngleLimitsLabelText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("max")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: tiltMaximumGimbalAngleLimitsUnitLabel
                anchors.verticalCenter: tiltMaximumGimbalAngleLimitsRect.verticalCenter
                anchors.right:  tiltMaximumGimbalAngleLimitsRect.right
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id: tiltMaximumGimbalAngleLimitsUnitLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: "cdeg"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    height: contentHeight
                    width: contentWidth
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }

            Label{
                id: tiltMaximumGimbalAngleLimitsMinLabel
                width: tiltMaximumGimbalAngleLimitsRect.width * 0.30
                height: tiltMaximumGimbalAngleLimitsRect.height * 0.3
                anchors.right: tiltMaximumGimbalAngleLimitsRect.right
                anchors.top: tiltMaximumGimbalAngleLimitsRect.bottom
                anchors.topMargin: tiltMaximumGimbalAngleLimitsRect.height * 0.05

                Text{
                    id: tiltMaximumGimbalAngleLimitsMinLabelText
                    anchors.right: parent.right
                    text: LocalStrings.getLocalTextValue("gimbalAng")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()

                }
            }

            Label{
                id: tiltServoPWMLimitsLabel
                anchors.top: tiltMinimumGimbalAngleLimitsRect.bottom
                anchors.topMargin: cameraSettingsMainRect.height * 0.13
                anchors.left: tiltOutputChannelCombobox.left
                Text{
                    id: tiltServoPWMLimitsLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("servoPWM")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()

                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Rectangle{
                id: tiltMinimumServoPWMLimitsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left: tiltServoPWMLimitsLabel.right
                anchors.leftMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.19: StyleGlobalConsts.windowHeight() * 0.35 //0.97
                anchors.top: tiltMinimumGimbalAngleLimitsRect.bottom
                anchors.topMargin: tiltMinimumGimbalAngleLimitsRect.height * 1.4
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                TextInput{
                    id: tiltMinimumServoPWMLimitsRectTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    maximumLength: 4
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    clip: true
                    focus: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    KeyNavigation.tab: tiltMaximumServoPWMLimitsTextEdit
                    validator: IntValidator{
                        bottom: 500
                        top: 2200
                    }
                    Text {
                        id: tiltMinimumServoPWMLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                        visible: !tiltMinimumServoPWMLimitsRectTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: tiltMinimumServoPWMLimitsLabel
                anchors.top: tiltMinimumServoPWMLimitsRect.top
                anchors.topMargin: -(tiltMinimumServoPWMLimitsRect.width * 0.1)
                anchors.left: tiltMinimumServoPWMLimitsRect.left
                width: tiltMinimumServoPWMLimitsLabelText.contentWidth + 10
                height: tiltMinimumServoPWMLimitsRect.height * 0.3

                Text{
                    id: tiltMinimumServoPWMLimitsLabelText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("min")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: tiltMinimumServoPWMLimitsUnitLabel
                anchors.right:  tiltMinimumServoPWMLimitsRect.right
                anchors.verticalCenter: tiltMinimumServoPWMLimitsRect.verticalCenter
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id:minimumServoPWMLimitsUnitLabelText
                    text: LocalStrings.getLocalTextValue("pwm")
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    height: contentHeight
                    width: contentWidth
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }

            Label{
                id: tiltMinimumServoPWMLimitsMinLabel
                width: tiltMinimumServoPWMLimitsRect.width * 0.30
                height: tiltMinimumServoPWMLimitsRect.height * 0.3
                anchors.right: tiltMinimumServoPWMLimitsRect.right
                anchors.top: tiltMinimumServoPWMLimitsRect.bottom
                anchors.topMargin: tiltMinimumServoPWMLimitsRect.height * 0.05

                Text{
                    id: tiltMinimumServoPWMLimitsMinLabelText
                    anchors.right: parent.right
                    text: LocalStrings.getLocalTextValue("minPWMLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()

                }
            }

            Rectangle{
                id: tiltMaximumServoPWMLimitsRect
                width:  StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left:tiltMinimumServoPWMLimitsRect .right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                anchors.verticalCenter: tiltMinimumServoPWMLimitsRect .verticalCenter
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                anchors.topMargin: tiltMinimumGimbalAngleLimitsRect.height * 1.3
                TextInput{
                    id: tiltMaximumServoPWMLimitsTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                    maximumLength: 4
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    clip: true
                    focus: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    KeyNavigation.tab: rollMinimumGimbalAngleLimitsTextEdit
                    validator: IntValidator{
                        bottom: 800
                        top: 2200
                    }
                    Text {
                        id: tiltMaximumServoPWMLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        visible: !tiltMaximumServoPWMLimitsTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: tiltMaximumServoPWMLimitsLabel
                anchors.top: tiltMaximumServoPWMLimitsRect.top
                anchors.topMargin: -(tiltMaximumServoPWMLimitsRect.width * 0.1)
                anchors.left: tiltMaximumServoPWMLimitsRect.left
                width: tiltMaximumServoPWMLimitsLabelText.contentWidth + 10
                height: tiltMaximumServoPWMLimitsRect.height * 0.3
                Text{
                    id: tiltMaximumServoPWMLimitsLabelText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("max")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: tiltMaximumServoPWMLimitsUnitLabel
                anchors.right:  tiltMaximumServoPWMLimitsRect.right
                anchors.verticalCenter: tiltMinimumServoPWMLimitsRect.verticalCenter
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id: tiltMaximumServoPWMLimitsUnitLabelText
                    anchors.right: parent.right
                    text:LocalStrings.getLocalTextValue("pwm")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()

                }
            }

            Label{
                id: tiltMaximumServoPWMLimitsMinLabel
                width: tiltMaximumServoPWMLimitsRect.width * 0.30
                height: tiltMaximumServoPWMLimitsRect.height * 0.3
                anchors.right: tiltMaximumServoPWMLimitsRect.right
                anchors.top: tiltMaximumServoPWMLimitsRect.bottom
                anchors.topMargin: tiltMaximumServoPWMLimitsRect.height * 0.05

                Text{
                    id:tiltMaximumServoPWMLimitsMinLabelText
                    anchors.right: parent.right
                    text: LocalStrings.getLocalTextValue("maxPWMLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }

            Loader {
                visible: false
                sourceComponent: listSeperator
                anchors.top: tiltMaximumServoPWMLimitsMinLabel.bottom
                anchors.topMargin: parent.height * 0.01
                anchors.horizontalCenter: parent.horizontalCenter
            }


            Label{
                id: gimbalRollLabel
                anchors.top: tiltMaximumServoPWMLimitsMinLabel.bottom
                anchors.topMargin:  StyleGlobalConsts.windowHeight() * 0.08
                anchors.left: gimbalTiltLabel.left

                Text{
                    id: gimbalRollLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:  LocalStrings.getLocalTextValue("gimbalRoll")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Bold"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    opacity: 0.6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            GenericComboBox{
                id: rollOutputChannelCombobox
                anchors.left: parent.left
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                anchors.top: gimbalRollLabel.bottom
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                titleText:"Output Channel"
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
                    console.log("Data changed-------------------------"+rollOutputChannelCombobox.currentIndex)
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
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                anchors.top: rollOutputChannelCombobox.bottom
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                titleText:qsTr("Input Channel")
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
            Label{
                id: rollStabalizeLabel
                anchors.left: rollOutputChannelCombobox.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.05
                anchors.verticalCenter: rollStabilizeLabelSwitch.verticalCenter
                width: StyleGlobalConsts.windowWidth() * 0.07
                height: StyleGlobalConsts.windowHeight() * 0.03
                Text{
                    id: rollStabalizeLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:LocalStrings.getLocalTextValue("stabilise")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    font.letterSpacing: 0.15
                    opacity: 0.6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            GCSSwitch{
                id: rollStabilizeLabelSwitch
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.55: StyleGlobalConsts.windowHeight() * 0.63 //0.97
                anchors.verticalCenter: rollOutputChannelCombobox.verticalCenter
            }

            Label{
                id: rollservoReverseLabel
                anchors.left: rollRCChannelCombobox.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.04
                anchors.verticalCenter: rollServoReverseLabelSwitch.verticalCenter
                width: StyleGlobalConsts.windowWidth() * 0.07
                height: StyleGlobalConsts.windowHeight() * 0.03

                Text{
                    id: rollservoReverseLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Servo reverse"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    font.letterSpacing: 0.15
                    opacity: 0.6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            GCSSwitch{
                id: rollServoReverseLabelSwitch
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.55: StyleGlobalConsts.windowHeight() * 0.63 //0.97
                anchors.verticalCenter: rollRCChannelCombobox.verticalCenter

            }
            Label{
                id: rollGimbalAngleLimitsLabel
                anchors.top: rollRCChannelCombobox.bottom

                anchors.topMargin:  StyleGlobalConsts.windowHeight() * 0.12
                anchors.left: rollOutputChannelCombobox.left
                Text{
                    id: rollGimbalAngleLimitsLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:  LocalStrings.getLocalTextValue("gimbalAngleLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    opacity: 0.6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Rectangle{
                id: rollMinimumGimbalAngleLimitsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left: rollGimbalAngleLimitsLabel.right
                anchors.leftMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.19: StyleGlobalConsts.windowHeight() * 0.35
                anchors.topMargin:  StyleGlobalConsts.windowHeight() * 0.1
                anchors.top: rollRCChannelCombobox.bottom
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                TextInput{
                    id: rollMinimumGimbalAngleLimitsTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 17
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                    maximumLength: 6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    clip: true
                    focus: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    KeyNavigation.tab: rollMaximumGimbalAngleLimitsTextEdit
                    validator: IntValidator{
                        bottom: -18000
                        top: 17999
                    }
                    Text {
                        id: rollMinimumGimbalAngleLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                        visible: !rollMinimumGimbalAngleLimitsTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: rollMinimumGimbalAngleLimitsLabel
                anchors.top: rollMinimumGimbalAngleLimitsRect.top
                anchors.topMargin: -(rollMinimumGimbalAngleLimitsRect.width * 0.1)
                anchors.left: rollMinimumGimbalAngleLimitsRect.left
                width: rollMinimumGimbalAngleLimitsLabelText.contentWidth + 10
                height: rollMinimumGimbalAngleLimitsRect.height * 0.3

                Text{
                    id: rollMinimumGimbalAngleLimitsLabelText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("min")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: rollMinimumGimbalAngleLimitsUnitLabel
                anchors.verticalCenter: rollMinimumGimbalAngleLimitsRect.verticalCenter
                anchors.right:  rollMinimumGimbalAngleLimitsRect.right
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id:minimumGimbalAngleLimitsUnitLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: "cdeg"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()

                }
            }

            Label{
                id: rollMinimumGimbalAngleLimitsMinLabel
                width: rollMinimumGimbalAngleLimitsRect.width * 0.30
                height: rollMinimumGimbalAngleLimitsRect.height * 0.3
                anchors.right: rollMinimumGimbalAngleLimitsRect.right
                anchors.top: rollMinimumGimbalAngleLimitsRect.bottom
                anchors.topMargin: rollMinimumGimbalAngleLimitsRect.height * 0.05

                Text{
                    id:rollMinimumGimbalAngleLimitsMinLabelText
                    anchors.right: parent.right
                    text: "[Min -18000 - Max 17999]"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()

                }
            }

            Rectangle{
                id: rollMaximumGimbalAngleLimitsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left: rollMinimumGimbalAngleLimitsRect.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                anchors.verticalCenter: rollMinimumGimbalAngleLimitsRect.verticalCenter
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                TextInput{
                    id: rollMaximumGimbalAngleLimitsTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 17
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                    maximumLength: 6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    clip: true
                    focus: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    KeyNavigation.tab: rollMinimumServoPWMLimitsRectTextEdit
                    validator: IntValidator{
                        bottom: -18000
                        top: 17999
                    }

                    Text {
                        id: rollMaximumGimbalAngleLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                        visible: !rollMaximumGimbalAngleLimitsTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: rollMaximumGimbalAngleLimitsLabel
                anchors.top: rollMaximumGimbalAngleLimitsRect.top
                anchors.topMargin: -(rollMaximumGimbalAngleLimitsRect.width * 0.1)
                anchors.left: rollMaximumGimbalAngleLimitsRect.left
                width: rollMaximumGimbalAngleLimitsLabelText.contentWidth + 10
                height: rollMaximumGimbalAngleLimitsRect.height * 0.3
                Text{
                    id: rollMaximumGimbalAngleLimitsLabelText
                    anchors.centerIn: parent
                    text:  LocalStrings.getLocalTextValue("max")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }

            }

            Label{
                id: rollMaximumGimbalAngleLimitsUnitLabel
                anchors.verticalCenter: rollMaximumGimbalAngleLimitsRect.verticalCenter
                anchors.right:  rollMaximumGimbalAngleLimitsRect.right
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id: rollMaximumGimbalAngleLimitsUnitLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:  LocalStrings.getLocalTextValue("cdeg")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    color: StyleGlobalConsts.getTextSecondaryColor()

                }
            }

            Label{
                id: rollMaximumGimbalAngleLimitsMinLabel
                width: rollMaximumGimbalAngleLimitsRect.width * 0.30
                height: rollMaximumGimbalAngleLimitsRect.height * 0.3
                anchors.right: rollMaximumGimbalAngleLimitsRect.right
                anchors.top: rollMaximumGimbalAngleLimitsRect.bottom
                anchors.topMargin: rollMaximumGimbalAngleLimitsRect.height * 0.05
                Text{
                    id: rollMaximumGimbalAngleLimitsMinLabelText
                    anchors.right: parent.right
                    text: LocalStrings.getLocalTextValue("gimbalAng")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()//11
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }
            Label{
                id: rollServoPWMLimitsLabel
                anchors.top: rollMinimumGimbalAngleLimitsRect.bottom
                anchors.topMargin:  StyleGlobalConsts.windowHeight() * 0.12
                anchors.left: rollOutputChannelCombobox.left
                Text{
                    id: servoPWMLimitsLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:LocalStrings.getLocalTextValue("servoPWM")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Rectangle{
                id: rollMinimumServoPWMLimitsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left: rollServoPWMLimitsLabel.right
                anchors.leftMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.19: StyleGlobalConsts.windowHeight() * 0.35
                anchors.top: rollMinimumGimbalAngleLimitsRect.bottom
                anchors.topMargin:  StyleGlobalConsts.windowHeight() * 0.09
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                TextInput{
                    id: rollMinimumServoPWMLimitsRectTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                    maximumLength: 4
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    clip: true
                    focus: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    KeyNavigation.tab: rollMaximumServoPWMLimitsTextEdit
                    validator: IntValidator{
                        bottom: 500
                        top: 2200
                    }
                    Text {
                        id: rollMinimumServoPWMLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        visible: !rollMinimumServoPWMLimitsRectTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: rollMinimumServoPWMLimitsLabel
                anchors.top: rollMinimumServoPWMLimitsRect.top
                anchors.topMargin: -(rollMinimumServoPWMLimitsRect.width * 0.1)
                anchors.left: rollMinimumServoPWMLimitsRect.left
                width: rollMinimumServoPWMLimitsLabelText.contentWidth + 10
                height: rollMinimumServoPWMLimitsRect.height * 0.3

                Text{
                    id: rollMinimumServoPWMLimitsLabelText
                    anchors.centerIn: parent
                    text:  LocalStrings.getLocalTextValue("min")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: rollMinimumServoPWMLimitsUnitLabel
                anchors.verticalCenter: rollMinimumServoPWMLimitsRect.verticalCenter
                anchors.right:  rollMinimumServoPWMLimitsRect.right
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id: rollMinimumServoPWMLimitsUnitLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:  LocalStrings.getLocalTextValue("pwm")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }

            Label{
                id: rollMinimumServoPWMLimitsMinLabel
                width: rollMinimumServoPWMLimitsRect.width * 0.30
                height: rollMinimumServoPWMLimitsRect.height * 0.3
                anchors.right: rollMinimumServoPWMLimitsRect.right
                anchors.top: rollMinimumServoPWMLimitsRect.bottom
                anchors.topMargin: rollMinimumServoPWMLimitsRect.height * 0.05

                Text{
                    id: rollMinimumServoPWMLimitsMinLabelText
                    anchors.right: parent.right
                    text:  LocalStrings.getLocalTextValue("minPWMLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }

            Rectangle{
                id: rollMaximumServoPWMLimitsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left: rollMinimumServoPWMLimitsRect.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                anchors.verticalCenter: rollMinimumServoPWMLimitsRect .verticalCenter
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                anchors.topMargin: tiltMinimumGimbalAngleLimitsRect.height * 1.3
                TextInput{
                    id: rollMaximumServoPWMLimitsTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                    maximumLength: 4
                    clip: true
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    focus: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    KeyNavigation.tab: panMinimumGimbalAngleLimitsTextEdit
                    validator: IntValidator{
                        bottom: 800
                        top: 2200
                    }

                    Text {
                        id: rollMaximumServoPWMLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                        visible: !rollMaximumServoPWMLimitsTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: rollMaximumServoPWMLimitsLabel
                anchors.top: rollMaximumServoPWMLimitsRect.top
                anchors.topMargin: -(rollMaximumServoPWMLimitsRect.width * 0.1)
                anchors.left: rollMaximumServoPWMLimitsRect.left
                width: rollMaximumServoPWMLimitsLabelText.contentWidth + 10
                height: rollMaximumServoPWMLimitsRect.height * 0.3

                Text{
                    id: rollMaximumServoPWMLimitsLabelText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("max")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: rollMaximumServoPWMLimitsUnitLabel
                anchors.verticalCenter: rollMaximumServoPWMLimitsRect.verticalCenter
                anchors.right:  rollMaximumServoPWMLimitsRect.right
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id:maximumServoPWMLimitsUnitLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("pwm")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }

            Label{
                id: rollMaximumServoPWMLimitsMinLabel
                width: rollMaximumServoPWMLimitsRect.width * 0.30
                height: rollMaximumServoPWMLimitsRect.height * 0.3
                anchors.right: rollMaximumServoPWMLimitsRect.right
                anchors.top: rollMaximumServoPWMLimitsRect.bottom
                anchors.topMargin: rollMaximumServoPWMLimitsRect.height * 0.05

                Text{
                    id:maximumServoPWMLimitsMinLabelText
                    anchors.right: parent.right
                    text:  LocalStrings.getLocalTextValue("maxPWMLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()//11
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }

            Loader {
                visible: false
                sourceComponent: listSeperator
                anchors.top: rollMaximumServoPWMLimitsMinLabel.bottom
                anchors.topMargin: parent.height * 0.01
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Label{
                id: gimbalPanLabel
                anchors.top: rollMaximumServoPWMLimitsMinLabel.bottom
                anchors.topMargin: parent.height * 0.02
                anchors.left: parent.left
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1

                Text{
                    id: gimbalPanLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:LocalStrings.getLocalTextValue("gimbalpan")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Bold"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    opacity: 0.6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            GenericComboBox{
                id: panOutputChannelCombobox
                anchors.left: parent.left
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                anchors.top: gimbalPanLabel.bottom
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                titleText:  qsTr("Output Channel")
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
                    console.log("Data changed-------------------------"+panOutputChannelCombobox.currentIndex)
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
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                anchors.top: panOutputChannelCombobox.bottom
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                titleText: qsTr("Input Channel")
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

            Label{
                id: panStabalizeLabel
                anchors.left: panOutputChannelCombobox.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.05
                anchors.verticalCenter: panStabilizeLabelSwitch.verticalCenter
                width: StyleGlobalConsts.windowWidth() * 0.07
                height: StyleGlobalConsts.windowHeight() * 0.03

                Text{
                    id: panStabalizeLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Stabilize"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    font.letterSpacing: 0.15
                    opacity: 0.6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            GCSSwitch{
                id: panStabilizeLabelSwitch
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.55: StyleGlobalConsts.windowHeight() * 0.63 //0.97
                anchors.verticalCenter: panOutputChannelCombobox.verticalCenter
            }

            Label{
                id: panServoReverseLabel
                anchors.left: panRCChannelCombobox.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.04
                anchors.verticalCenter: panServoReverseLabelSwitch.verticalCenter
                width: StyleGlobalConsts.windowWidth() * 0.07
                height: StyleGlobalConsts.windowHeight() * 0.03

                Text{
                    id: panServoReverseLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Servo reverse"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    font.letterSpacing: 0.15
                    opacity: 0.6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            GCSSwitch{
                id: panServoReverseLabelSwitch
                anchors.right: parent.right
                anchors.rightMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.55: StyleGlobalConsts.windowHeight() * 0.63 //0.97
                anchors.verticalCenter: panRCChannelCombobox.verticalCenter
            }

            Label{
                id: panGimbalAngleLimitsLabel
                anchors.top: panRCChannelCombobox.bottom
                anchors.topMargin:  StyleGlobalConsts.windowHeight() * 0.09
                anchors.left: panOutputChannelCombobox.left
                Text{
                    id: panGimbalAngleLimitsLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: LocalStrings.getLocalTextValue("gimbalAngleLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Rectangle{
                id: panMinimumGimbalAngleLimitsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                anchors.left: panGimbalAngleLimitsLabel.right
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.top: panRCChannelCombobox.bottom
                anchors.leftMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.19: StyleGlobalConsts.windowHeight() * 0.35
                anchors.topMargin:  StyleGlobalConsts.windowHeight() * 0.07
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                TextInput{
                    id: panMinimumGimbalAngleLimitsTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                    maximumLength: 6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    clip: true
                    focus: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    KeyNavigation.tab: panMaximumGimbalAngleLimitsTextEdit
                    validator: IntValidator{
                        bottom: -18000
                        top: 17999
                    }
                    //property string returnSpecificAlt: '0'
                    Text {
                        id: panMinimumGimbalAngleLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                        visible: !panMinimumGimbalAngleLimitsTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: panMinimumGimbalAngleLimitsLabel
                anchors.top: panMinimumGimbalAngleLimitsRect.top
                anchors.topMargin: -(panMinimumGimbalAngleLimitsRect.width * 0.1)
                anchors.left: panMinimumGimbalAngleLimitsRect.left
                width: panMinimumGimbalAngleLimitsLabelText.contentWidth + 10
                height: panMinimumGimbalAngleLimitsRect.height * 0.3

                Text{
                    id: panMinimumGimbalAngleLimitsLabelText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("min")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: panMinimumGimbalAngleLimitsUnitLabel
                anchors.verticalCenter: panMinimumGimbalAngleLimitsRect.verticalCenter
                anchors.right:  panMinimumGimbalAngleLimitsRect.right
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id: panMinimumGimbalAngleLimitsUnitLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:  LocalStrings.getLocalTextValue("cdeg")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    color: StyleGlobalConsts.getTextPrimaryColor()//"#040404"
                    opacity: 0.6
                }
            }

            Label{
                id: panMinimumGimbalAngleLimitsMinLabel
                width: panMinimumGimbalAngleLimitsRect.width * 0.30
                height: panMinimumGimbalAngleLimitsRect.height * 0.3
                anchors.right: panMinimumGimbalAngleLimitsRect.right
                anchors.top: panMinimumGimbalAngleLimitsRect.bottom
                anchors.topMargin: panMinimumGimbalAngleLimitsRect.height * 0.05

                Text{
                    id: panMinimumGimbalAngleLimitsMinLabelText
                    anchors.right: parent.right
                    text:  LocalStrings.getLocalTextValue("gimbalAng")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()//11
                    color: StyleGlobalConsts.getTextSecondaryColor()

                }
            }

            Rectangle{
                id: panMaximumGimbalAngleLimitsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left: panMinimumGimbalAngleLimitsRect.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                anchors.verticalCenter: panMinimumGimbalAngleLimitsRect.verticalCenter
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                TextInput{
                    id: panMaximumGimbalAngleLimitsTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                    maximumLength: 6
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    clip: true
                    focus: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    KeyNavigation.tab: panMinimumServoPWMLimitsRectTextEdit
                    validator: IntValidator{
                        bottom: -18000
                        top: 17999
                    }
                    Text {
                        id: panMaximumGimbalAngleLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                        visible: !rollMaximumGimbalAngleLimitsTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: panMaximumGimbalAngleLimitsLabel
                anchors.top: panMaximumGimbalAngleLimitsRect.top
                anchors.topMargin: -(panMaximumGimbalAngleLimitsRect.width * 0.1)
                anchors.left: panMaximumGimbalAngleLimitsRect.left
                width: panMaximumGimbalAngleLimitsLabelText.contentWidth + 10
                height: panMaximumGimbalAngleLimitsRect.height * 0.3

                Text{
                    id: panMaximumGimbalAngleLimitsLabelText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("max")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: panMaximumGimbalAngleLimitsUnitLabel
                anchors.verticalCenter: panMaximumGimbalAngleLimitsRect.verticalCenter
                anchors.right:  panMaximumGimbalAngleLimitsRect.right
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id: panMaximumGimbalAngleLimitsUnitLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text: "cdeg"
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }

            Label{
                id: panMaximumGimbalAngleLimitsMinLabel
                width: panMaximumGimbalAngleLimitsRect.width * 0.30
                height: panMaximumGimbalAngleLimitsRect.height * 0.3
                anchors.right: panMaximumGimbalAngleLimitsRect.right
                anchors.top: panMaximumGimbalAngleLimitsRect.bottom
                anchors.topMargin: panMaximumGimbalAngleLimitsRect.height * 0.05

                Text{
                    id: panMaximumGimbalAngleLimitsMinLabelText
                    anchors.right: parent.right
                    text: LocalStrings.getLocalTextValue("gimbalAng")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()//11
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    opacity: 0.6
                }
            }

            Label{
                id: panServoPWMLimitsLabel
                anchors.top: panMinimumGimbalAngleLimitsRect.bottom
                anchors.topMargin:  StyleGlobalConsts.windowHeight() * 0.12
                anchors.left: panOutputChannelCombobox.left
                Text{
                    id: panServoPWMLimitsLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:  LocalStrings.getLocalTextValue("servoPWM")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Normal"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Rectangle{
                id: panMinimumServoPWMLimitsRect
                anchors.top: panMinimumGimbalAngleLimitsRect.bottom
                width:StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left: panServoPWMLimitsLabel.right
                anchors.leftMargin: Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.19: StyleGlobalConsts.windowHeight() * 0.35
                anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.09
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                TextInput{
                    id: panMinimumServoPWMLimitsRectTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                    maximumLength: 4
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    clip: true
                    focus: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    KeyNavigation.tab: panMaximumServoPWMLimitsTextEdit
                    validator: IntValidator{
                        bottom: 500
                        top: 2200
                    }
                    Text {
                        id: panlMinimumServoPWMLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        visible: !panMinimumServoPWMLimitsRectTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: panMinimumServoPWMLimitsLabel
                anchors.top: panMinimumServoPWMLimitsRect.top
                anchors.topMargin: -(panMinimumServoPWMLimitsRect.width * 0.1)
                anchors.left: panMinimumServoPWMLimitsRect.left
                width: panMinimumServoPWMLimitsLabelText.contentWidth + 10
                height: panMinimumServoPWMLimitsRect.height * 0.3

                Text{
                    id: panMinimumServoPWMLimitsLabelText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("min")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: panMinimumServoPWMLimitsUnitLabel
                anchors.verticalCenter: panMinimumServoPWMLimitsRect.verticalCenter
                anchors.right:  panMinimumServoPWMLimitsRect.right
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id: panMinimumServoPWMLimitsUnitLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:LocalStrings.getLocalTextValue("pwm")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    color: StyleGlobalConsts.getTextSecondaryColor()

                }
            }

            Label{
                id: panMinimumServoPWMLimitsMinLabel
                width: panMinimumServoPWMLimitsRect.width * 0.30
                height: panMinimumServoPWMLimitsRect.height * 0.3
                anchors.right: panMinimumServoPWMLimitsRect.right
                anchors.top: panMinimumServoPWMLimitsRect.bottom
                anchors.topMargin: panMinimumServoPWMLimitsRect.height * 0.05

                Text{
                    id: panMinimumServoPWMLimitsMinLabelText
                    anchors.right: parent.right
                    text:  LocalStrings.getLocalTextValue("minPWMLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()//11
                    color: StyleGlobalConsts.getTextSecondaryColor()

                }
            }

            Rectangle{
                id: panMaximumServoPWMLimitsRect
                width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.6
                height: StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.8
                anchors.left: panMinimumServoPWMLimitsRect.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                anchors.verticalCenter: panMinimumServoPWMLimitsRect .verticalCenter
                border.width: 1
                radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                color: StyleGlobalConsts.getTransparentColor()
                border.color: StyleGlobalConsts.getTextSecondaryColor()
                TextInput{
                    id: panMaximumServoPWMLimitsTextEdit
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                    maximumLength: 4
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    clip: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    focus: true
                    KeyNavigation.tab: cameraServoOffTextEdit
                    validator: IntValidator{
                        bottom: 800
                        top: 2200
                    }
                    Text {
                        id: panMaximumServoPWMLimitsText
                        width: parent.width
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                        visible: !rollMaximumServoPWMLimitsTextEdit.text
                        anchors.left: parent.left
                        anchors.top: parent.top
                    }
                }
            }

            Label{
                id: panMaximumServoPWMLimitsLabel
                anchors.top: panMaximumServoPWMLimitsRect.top
                anchors.topMargin: -(panMaximumServoPWMLimitsRect.width * 0.1)
                anchors.left: panMaximumServoPWMLimitsRect.left
                width: panMaximumServoPWMLimitsLabelText.contentWidth + 10
                height: panMaximumServoPWMLimitsRect.height * 0.3

                Text{
                    id: panMaximumServoPWMLimitsLabelText
                    anchors.centerIn: parent
                    text: LocalStrings.getLocalTextValue("max")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    font.weight: "DemiBold"
                    font.letterSpacing: 0.1
                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            Label{
                id: panMaximumServoPWMLimitsUnitLabel
                anchors.verticalCenter: panMaximumServoPWMLimitsRect.verticalCenter
                anchors.right:  panMaximumServoPWMLimitsRect.right
                anchors.leftMargin: tiltMaximumGimbalAngleLimitsRect.width * 0.05
                anchors.rightMargin: 20
                width: tiltMaximumGimbalAngleLimitsUnitLabelText.width
                height: tiltMaximumGimbalAngleLimitsUnitLabelText.height
                Text{
                    id: pamMaximumServoPWMLimitsUnitLabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:LocalStrings.getLocalTextValue("pwm")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()//14
                    color: StyleGlobalConsts.getTextSecondaryColor()//"#040404"

                }
            }

            Label{
                id: panMaximumServoPWMLimitsMinLabel
                width: panMaximumServoPWMLimitsRect.width * 0.30
                height: panMaximumServoPWMLimitsRect.height * 0.3
                anchors.right: panMaximumServoPWMLimitsRect.right
                anchors.top: panMaximumServoPWMLimitsRect.bottom
                anchors.topMargin: panMaximumServoPWMLimitsRect.height * 0.05

                Text{
                    id: panMaximumServoPWMLimitsMinLabelText
                    anchors.right: parent.right
                    text:  LocalStrings.getLocalTextValue("maxPWMLimits")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "DemiBold"
                    font.letterSpacing: 1
                    font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()//11
                    color: StyleGlobalConsts.getTextSecondaryColor()//"#040404"

                }
            }

            Loader {
                visible: false
                id: listSeperatorLoader
                sourceComponent: listSeperator
                anchors.top: panMaximumServoPWMLimitsRect.bottom
                anchors.topMargin:  StyleGlobalConsts.windowHeight() * 0.08
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Label{
                id: gimbalSettings1Label
                anchors.top: listSeperatorLoader.bottom
                anchors.topMargin:   StyleGlobalConsts.windowHeight() * 0.06
                anchors.left: parent.left
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1


                Text{
                    id: gimbalSettings1LabelText
                    anchors.verticalCenter: parent.verticalCenter
                    text:LocalStrings.getLocalTextValue("gimbalSettings")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.weight: "Bold"
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()//16

                    color: StyleGlobalConsts.getTextSecondaryColor()
                }
            }

            GenericComboBox{
                id: gimbalTypeCombobox
                anchors.left: parent.left
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.1
                anchors.top: gimbalSettings1Label.bottom
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                titleText:  LocalStrings.getLocalTextValue("gimbalType")
                model: [ LocalStrings.getLocalTextValue("none"),
                    LocalStrings.getLocalTextValue("serv"),
                    LocalStrings.getLocalTextValue("3dr"),
                    LocalStrings.getLocalTextValue("alexGimbal"),
                    LocalStrings.getLocalTextValue("storm32mavlink"),
                    LocalStrings.getLocalTextValue("storm32Gimbal")]
            }

            GenericComboBox{
                id: defaultModeCombobox
                anchors.top: gimbalSettings1Label.bottom
                anchors.left: gimbalTypeCombobox.right
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.09
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()//17
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                titleText: LocalStrings.getLocalTextValue("defaultMode")
                model: [LocalStrings.getLocalTextValue("retract"),
                    LocalStrings.getLocalTextValue("neutral"),
                    LocalStrings.getLocalTextValue("mavlinktarget"),
                    LocalStrings.getLocalTextValue("rctarget"),
                    LocalStrings.getLocalTextValue("gpspt")]
            }

            Loader {
                visible: false
                id : cameraSettingsSeperator
                sourceComponent: listSeperator
                anchors.top: defaultModeCombobox.bottom
                anchors.topMargin:  StyleGlobalConsts.windowHeight() * 0.06
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }



    Component {
        id: listSeperator
        GCSSeperator {
            width: StyleGlobalConsts.getRectWidth() * 0.78
        }
    }
}
