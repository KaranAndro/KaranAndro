import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import TerrainSettingsLib 1.0
import CamTriggerLocationLib 1.0
import RegionOfInterestLib 1.0
import LiveTrackerLib 1.0
import EchoClientLib 1.0
import SerialPortLib 1.0
import RestApiHelperLib 1.0
import QtQuick.Controls.Styles 1.4
import QtQuick.Controls.Material 2.2
import FlightflyplanningLib 1.0
import SelectPlanBackendLib 1.0
import FlightStatesticsLib 1.0
import SettingsHandlerLib 1.0
import HandleMavlinkResponseLib 1.0
import FlightNotificationsLib 1.0
import CameraTriggerControllerLib 1.0
import StyleGlobalConstsLib 1.0
import DroneDetailsHelperLib 1.0
import LiveDroneTrackerLib 1.0
import ProjectStructureLib 1.0
import MavlinkAdapterLib 1.0
import VerticalPlanGenerationLib 1.0
import SurveyPatternCreatorLib 1.0
import DroneRequestsmodelHelperLib 1.0
import AeromeghAccountHandlerLib 1.0
import MainWindowGlobalContextLib 1.0
import safetyLib 1.0
import AudioModuleLib 1.0
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import UIUpdaterLib 1.0
import QtQuick.Layouts 1.3
import CameraGimbleControllerLib 1.0
import CameraGimbalSettingsLib 1.0
import MissionStatisticsLib 1.0
import MissionHelperLib 1.0
import VehicleTypeManagerLib 1.0
import QtCharts 2.0
import SrtFileLib 1.0
import "GenericComp"
import "Projectmodule"



Rectangle {
    id : missionFlyWindow
    objectName: LocalStrings.getLocalTextValue("navbarFLyViewTitle")
    visible:true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getTransparentColor()

    property int m_Altitude : 10;
    property int speedAngle : 20
    property string flightCoveredArea: "0"

    property double headingToHome: 0
    property string dirStr: ""
    property bool takeoff_check: false

    property var mapCentreLatitude
    property var mapCentreLongitude
    property var lastCordinate : QtPositioning.coordinate(0,0)

    property string flightTime: "00:00:00"
    property double flightCoveredDistance: 00.00
    property double total_area : 0
    property int filghtStartTimeStamp: 0
    property int  timeTakenByFlight: 0

    property int rcMapThrottle : 0
    property double batteryLowThresholdValue : 0
    property double batteryCriticalThresholdValue : 0
    property bool gcsFailsafeTrigger: false
    property int failsafeTimerCounter: 0

    property bool isNewTrackingSessionReceived: false
    property bool isliveTrackerAskForSession: false

    property real wdgetRadius : missionFlyWindow.height * 0.01
    property int  isLogFile: 1

    property bool startVideoRec: false

    property bool gimbalSettingsSwitch : false
    property double distFromHome: 0
    property double distFromCurrent: 0
    property int listIndex: 0
    property bool m_planContinuousFlag: false
    property bool vehicleArmStatus: false
    property int showCircle : 0

    property double vibrationX : UIUpdater.vibe_x
    property double vibrationY : UIUpdater.vibe_y
    property double vibrationZ : UIUpdater.vibe_z

    property double currentLatitude : UIUpdater.lat
    property double currentLongitude : UIUpdater.lon
    property double currentVelocity : UIUpdater.velocity

    property double m_roll_angle : UIUpdater.rollAngleValue
    property double m_pitch_angle : UIUpdater.pitchAngleValue
    property double m_yaw_angle : UIUpdater.yawAngleValue
    property double m_roll : UIUpdater.rollValue
    property double m_pitch : UIUpdater.pitchValue
    property double m_yaw : UIUpdater.yawValue

    property int compassHeadingAngle : UIUpdater.vfrHeading

    property int gpsSatelites : UIUpdater.satelliteVisible
    property int gpsHDOP : UIUpdater.gpsHDOP

    property double currentAltitude : FlightStatestics.currMissionAltitude

    property double m_batteryStatus : UIUpdater.sysBatteryVoltage
    property double m_currentValue : UIUpdater.batteryCurrent

    property string flightmode: UIUpdater.vehicleArmingStatus
    property string currentMode: UIUpdater.knownMode

    property string flighId : LiveTracker.getFlighId()
    property string droneId : MySerialPort.droneIdProperty

    property double battVolt : UIUpdater.batteryVoltage

    property  int currentMissionType : SettingsHandler.currentMissionType

    property string  speedUnit: SettingsHandler.currentSpeedUnit
    property string  altUnit: SettingsHandler.currentAltUnit
    property string  areaUnit: SettingsHandler.currentAreaUnit

    property double homeLatitude : SettingsHandler.homeLatitude
    property double homeLongitude : SettingsHandler.homeLongitude
    property double homeAltitude : SettingsHandler.homeAltitude

    property var homeCordinate : QtPositioning.coordinate(19.997454, 73.789803)
    property var  manualHomeCoord: QtPositioning.coordinate(0,0 )

    property  var errorMessages: HandleMavlinkResponse.errorMessagesList
    property string newErrorMessage: HandleMavlinkResponse.m_errorMessage

    signal sendPop()

    GenericMapCircle{
        id: genericMapCircle
    }

    MissionDirectionDelegateComp{
        id: missionDireComp
    }
    CameraTriggerController{
        id:cameraController
    }

    SafetyController{
        id: safetyController
    }

    ProgressBarCustom{
        id: videoUploadProgressBar
        visible: false
        anchors.centerIn: parent
        description: "Please wait while uploading video file."
        width: Qt.platform.os == "android" ?  StyleGlobalConsts.windowWidth() * 0.45 : StyleGlobalConsts.windowHeight() * 0.53
        height: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.32 : StyleGlobalConsts.windowHeight() * 0.2
        callAfterComplete:comp
        updateProgress:update
        cancelButton:cancelVid
    }

    Connections{

        target: LiveTracker
        onNoSubscription:{
            if(AeromeghAccountHandler.getAeroMeghLoginStatus() === true){
                subscriptionMsgBox.messageDescription = msg;
                subscriptionMsgBox.show();
            }
        }
        onTopicRecd:{
            console.log("topic=",LiveTracker.get_currentTopic())
            LiveTracker.startSendingLiveData()
            LiveTracker.flight_start()
        }

        onFlightIdRecd:{
            if(LiveTracker.getResCode()===400){
                projectNotSyncMessage.show()
            }
            else
            {
                LiveTracker.startSendingLiveData()
                LiveTracker.flight_start()

            }
        }
        onOfflineLog:{
            if(AeromeghAccountHandler.getAeroMeghLoginStatus() === true){
                console.log("in onOfflinelog connection...",LiveTracker.getResCode())
                if(LiveTracker.getResCode()===400){
//                    offlineLogsMessage400.show()   //To remove request missing popup
                }
                if(LiveTracker.getResCode()===403){
                    offlineLogsMessage403.show()
                }
                if(LiveTracker.getResCode()===500){
                    offlineLogsMessage500.show()
                }
            }
        }
    }

    Connections{
        target: DroneRequestsmodelHelper
        onDroneRequestsStatus:{
            console.log("---->>DroneRequestsmodelHelper msg--->",msg)
            if(AeromeghAccountHandler.getAeroMeghLoginStatus() === true){
                if(msg === "SuccessStartRequest")
                {
                    startVideoRec = true
                    liveStreamWaitMsg.messageDescription = "Use Follwing key to stream live video<br><h2><b>"+CameraGimbleController.getDroneVideoStreamKey()+"</b></h2>"
                    liveStreamWaitMsg.show()
                    mainWindowWithStackView.navBar.cameraLiveButton.state = "liveStreamOn"
                    VideoManager.videoReceiver.startStreaming()
                }
                else if(msg === "FailedToStartRequest")
                {
                    mainWindowWithStackView.navBar.cameraLiveButton.state = "liveStreamOff"
                    liveStreamWaitMsg.messageDescription = "Failed to start streaming."
                    liveStreamWaitMsg.show()
                }
                else if(msg === "SuccessStopRequest")
                {
                    mainWindowWithStackView.navBar.cameraLiveButton.state = "liveStreamOff"
                    liveStreamWaitMsg.messageDescription = "Stream saved successfully."
                    liveStreamWaitMsg.show()
                }
                else if(msg === "FailedToStopRequest")
                {
                    mainWindowWithStackView.navBar.cameraLiveButton.state = "liveStreamOff"
                    liveStreamWaitMsg.messageDescription = "Failed to save stream."
                    liveStreamWaitMsg.show()
                }
                else if(msg === "DroneHasBeenRegistered")
                {
                    DroneRequestsmodelHelper.startRequest(false,MySerialPort.droneIdProperty)
                }
                else if(msg === "DroneRegistrationError")
                {
                    liveStreamWaitMsg.messageDescription = "An internal error has occured."
                    liveStreamWaitMsg.show()
                }
                else if(msg === "DroneIsNotRegistered")
                {
                    liveStreamWaitMsg.messageDescription = "Drone ownership check failed."
                    liveStreamWaitMsg.show()
                }
                else if(msg === "DroneNotFound")
                {
                    liveStreamWaitMsg.messageDescription = "Drone not found in user's account."
                    liveStreamWaitMsg.show()
                }
                else if(msg === "DroneRegistrationMaxLimit")
                {
                    liveStreamWaitMsg.messageDescription = "You have reached max drone limits. ."
                    liveStreamWaitMsg.show()
                }
            }
        }
    }

    Connections{
        target: Lists
        onModelDataChanged:{
            indexMarker.model = 0
            indexMarker.model = Lists
            missionCircle.model = 0
            missionCircle.model = Lists
        }
    }

    Connections{
        target: RallyPoint
        onRallyPointModelDataChanged:{
            indexRPMarker.model = 0
            indexRPMarker.model = RallyPoint
        }
    }

    Connections{
        target: MavlinkAdapter
        onPlanContinuationSignal: planContinuationMessage.show()
    }

    Connections{
        target: pathController
        onGeopathChanged: polylineId.path = loadPath()
        onGeofencePathChanged: geofencePolylineId.path = loadGeofencePath()
        onCompletedPathChanged : {
            completedPathLine.path = loadCompletedPath()
            completedObsLine.path = loadFirstObstaclePath()
            completedObsLine2.path = loadSecondObstaclePath()
            completedObsLine3.path = loadThirdObstaclePath()
            completedObsLine4.path = loadFourthObstaclePath()
        }
        onCorridorPathChanged :{corridorPolyline.path = loadCorridorPath()
        }
        onDirectionArrowChanged:{
            missionDireComp
        }
    }

    Connections{
        target: HandleMavlinkResponse
        onTakeOffPropertyChanged :
        {
            if(missionFlyWindow.visible == true)
            {
                //To set home marker to vehicle Location
                homeCordinate = QtPositioning.coordinate(UIUpdater.getGPSLatitudeValue(), UIUpdater.getGPSLongitudeValue())
                homeLocMarker.coordinate =  homeCordinate

                if(HandleMavlinkResponse.getTakeOffResult() === "TakeOff command Sucess")
                {
                    var source
                    source =  QtPositioning.coordinate(homeLatitude,homeLongitude)
                    var destination
                    destination = QtPositioning.coordinate(Lists.getLatitudeFromList(0),
                                                           Lists.getLongitudeFromList(0))
                    distFromCurrent = MissionHelper.calcDistanceBetweenTwoWaypoint(source, destination)

                    if(MainWindowGlobalContext.getNPNTFlagStatus() === 1){
                        isLogFile = 0
                    }
                    Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
                    if( currentMode !== "AUTO")
                    {
                        Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
                    }
                    FlightNotifications.addFlightLogs(droneId, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), "Flight guided mode command is sent to device.")
                    FlightNotifications.addFlightLogs(droneId, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), "Flight takeoff command is sent to device.")
                }
                else{
                    Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
                    completedPathTimer.stop()
                    takeoff_check = false
                    filghtStartTimeStamp = FlightStatestics.getTimeStampSec(0)
                    LiveTracker.flight_end()
                    LiveTracker.stopSendingLiveData()
                }
            }
        }

        onLandPropertyChanged :
        {
            if(missionFlyWindow.visible == true)
            {
                if(HandleMavlinkResponse.getLandResult() === "Landing succesful")
                {
                    FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
                    TerrainSettings.setAltitudeMode("Relative")
                    landImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "land.png"
                    console.log("The Land Point is Here!!")
                    MavlinkAdapter.checkCurrentFlightModeToResumePlan()

                }
            }
        }
        onPauseResumePropertyChanged :
        {

        }
        onGetRTLStatus:{
            var source
            source =  QtPositioning.coordinate(homeLatitude,homeLongitude)
            var destination
            destination = QtPositioning.coordinate(Lists.getLatitudeFromList(listIndex),
                                                   Lists.getLongitudeFromList(listIndex))
            distFromCurrent = MissionHelper.calcDistanceBetweenTwoWaypoint(source, destination)
            console.log("last to home dist=", distFromCurrent, listIndex)
        }

        onRtlPropertyChanged:{
            if(HandleMavlinkResponse.getRTLCommandResult() === 0)
            {
                console.log("in onRtlPropertyChanged")
                TerrainSettings.setAltitudeMode("Relative")
            }
            else
            {
            }
        }

        onCamTriggeredSignal:{
            console.log("onCamTriggeredSignal...")
            if(currentMissionType === 6){
                CamTriggerLocation.setCameraTriggDistCoord()
                cameraWypnt.append({"lat" : UIUpdater.getGPSLatitudeValue(),"lng" : UIUpdater.getGPSLongitudeValue()})
                console.log("camerat",cameraWypnt.count)
            }
        }

    }

    //Emits when RSSI value
    Connections {
        target: MySerialPort
        onRssiStrength: {
            rssiValueText.text = rssi + "%";
        }
    }

    // Emits when recived RC channels pwm
    Connections{
        target: MySerialPort
        onVehicleDisArmed:{
            completedPathTimer.stop()
            takeoff_check = false
            filghtStartTimeStamp = FlightStatestics.getTimeStampSec(0)
            LiveTracker.flight_end()
            LiveTracker.stopSendingLiveData()
            CamTriggerLocation.saveCamTriggCoordInJson(SelectPlanBackend.getPlanName() + "/Location.json")
            MavlinkAdapter.saveMissionToResumeIntoFile(SelectPlanBackend.getPlanName() + "/ResumeMission.json")
            vehicleArmStatus = false
        }
        onVehicleArmed:{
            vehicleArmStatus = true
            console.log("Vehicle Armed..............")
            listIndex =0
            distFromHome=0
            distFromCurrent=0
            completedPathTimer.start()
            LiveTracker.setOfflineLogFlag(0)
            gcsFailsafeTrigger = false
            //flightTime = 0
            flightCoveredDistance = 0.0
            flightCoveredArea = 0.0
            filghtStartTimeStamp = FlightStatestics.getTimeStampSec(0)
            MavlinkAdapter.setPlanResumeFlag(0)
            MavlinkAdapter.setFlightEndFlag(0)
            MavlinkAdapter.setResumeMissionRTLCommand("ResumeMission")
            MavlinkAdapter.setInitialCommandCount()
            pathController.clearCompletedPath()
            LiveTracker.getTopicLocation(LiveTracker.get_DroneID())
            aeroGCSErrorMessage.text = HandleMavlinkResponse.getArmingResult();
        }


        onRcPWMChannelSignal: {
            if(MySerialPort.isSerialPortOpen() === true && getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                // console.log("rcPWMChannelSignal .............")
                if(CameraGimbalSettings.getCameraGimbalYawPWM() >= 800 && CameraGimbalSettings.getCameraGimbalPitchPWM() >= 800 &&  CameraGimbalSettings.getCameraGimbalRollPWM() >= 800){
                    if(CameraGimbalSettings.getCameraGimbalYawPWM() <= 2500 && CameraGimbalSettings.getCameraGimbalPitchPWM() <= 2500 &&  CameraGimbalSettings.getCameraGimbalRollPWM() <= 2500){
                        if(UIUpdater.getRCChannelCounts() > 0){
                            if(gimbalSettingsSwitch === true){
                                CameraGimbalSettings.setCameraGimbalRollPitchYawValue(gcsRollslider.value,
                                                                                      gcsPitchSlider.value,
                                                                                      gcsYawSlider.value)

                            }
                            else{
                                gcsYawSlider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalYawPWM()
                                gcsPitchSlider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalPitchPWM()
                                gcsRollslider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalRollPWM()
                            }
                        }
                    }
                }
            }
        }

        onAddCametaMarker:{
            if(currentMissionType === 5 || currentMissionType === 6){
                CamTriggerLocation.setCameraTriggDistCoord()
                cameraWypnt.append({"lat" : lat,"lng" : lng})
            }
            if(currentMissionType === 1 /*|| currentMissionType === 2*/){
                CamTriggerLocation.setCameraTriggDistCoord()
                cameraWypnt.append({"lat" : lat,"lng" : lng})
                var coordinate = QtPositioning.coordinate(currentLatitude,currentLongitude)
                flightCoveredArea = SurveyPatternCreator.calcTotalCoveredArea(lastCordinate,coordinate).toFixed(2)
                flightCoveredArea = flightCoveredArea +" " + areaUnit
            }
        }
    }
    Connections{
        target : mainWindowWithStackView
        onFlyviewPlanUpload: {
            if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                console.log("onFlyviewPlanUpload conenct on flyview----", MavlinkAdapter.getResumeMissionRTLCommand(), MavlinkAdapter.getPlanContinuationStatus())
                if(MavlinkAdapter.getResumeMissionRTLCommand() === "RTL" || MavlinkAdapter.getResumeMissionRTLCommand() === "LAND")
                {
                    console.log("MavlinkAdapter.getLatestCommandCount() ", MavlinkAdapter.getLatestCommandCount(),  MavlinkAdapter.getMissionListCount())
                    console.log("called from loop 1..........")
                    if(MavlinkAdapter.getLatestCommandCount() === MavlinkAdapter.getMissionListCount()){
                        console.log("called from loop 2..........")
                    }
                    else{
                        console.log("called from loop 3..........")
                        if(MavlinkAdapter.getLatestCommandCount() > 0){
                            flightPrecheckWndw.show()
                            console.log("called from loop 4..........")
                        }
                        else if(MavlinkAdapter.getPlanContinuationStatus() === true){
                            flightPrecheckWndw.show()
                            console.log("called from loop 5..........")
                        }
                    }
                }
                else if(MavlinkAdapter.getPlanContinuationStatus() === true){
                    flightPrecheckWndw.show()
                    MavlinkAdapter.setPlanContinuationStatus(false)
                }
            }
        }
        onLiveStreamONSignal:{
            console.log("Streaming off")
            VideoManager.videoReceiver.stopStreaming()
            startVideoRec = false
            DroneRequestsmodelHelper.stopRequest()
            SrtFile.stopTimer()
        }
        onLiveStreamOFFSignal:{
            console.log("Streaming start")
            liveStreamWaitMsg.messageDescription = "Please wait while video stream go live.<br>It will take a moment."
            liveStreamWaitMsg.show()
            DroneRequestsmodelHelper.getDroneRegistrationStatus(MySerialPort.droneIdProperty,DroneDetailsHelper.getCurrentDroneName())
            SrtFile.generateFile()
        }
    }

    MessageBox{
        id: serialPortDisconnectedMessage
        messageDescription: LocalStrings.getLocalTextValue("deviceIsDisconnected")
        onOkButtonClickSignal: {
            serialPortDisconnectedMessage.hide()
        }
    }

    MessageBox{
        id: uploadHDVideo
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: "Do you want to upload the high resolution<br>video on your account ?"
        onOkButtonClickSignal: {
            uploadHDVideo.hide()
            AeromeghAccountHandler.uploadHDVideo()
            videoUploadProgressBar.start()
        }
        onCancelButtonClickSignal: {
            uploadHDVideo.hide()
        }
    }

    MessageBox {
        id:subscriptionMsgBox
        messageDescription:"The user is not subscribed to any active plan."
        onOkButtonClickSignal: {
            subscriptionMsgBox.hide()
        }
    }
    MessageBox {
        id:offlineLogsMessage400
        messageDescription:LocalStrings.getLocalTextValue("requestMissing")
        onOkButtonClickSignal: {
            offlineLogsMessage400.hide()
        }
    }

    MessageBox{
        id: onArmedMessagebox
        messageDescription: LocalStrings.getLocalTextValue("takeoffWarning")
        onOkButtonClickSignal: {
            onArmedMessagebox.hide()
        }
    }

    MessageBox {
        id:offlineLogsMessage403
        messageDescription:LocalStrings.getLocalTextValue("invalidAccessToken")
        onOkButtonClickSignal: {
            offlineLogsMessage403.hide()
        }
    }
    MessageBox {
        id:offlineLogsMessage500
        messageDescription:LocalStrings.getLocalTextValue("internalServerError")
        onOkButtonClickSignal: {
            offlineLogsMessage500.hide()
        }
    }

    MessageBox {
        id:projectNotSyncMessage
        messageDescription: LocalStrings.getLocalTextValue("cloudNotSync")
        onOkButtonClickSignal: {
            projectNotSyncMessage.hide()
        }
    }
    MessageDialog{
        id: aeroGCSErrorMessage
        title: "Plan Notifications"
        text: ""
        onAccepted: {
            aeroGCSErrorMessage.close()
        }
    }
    MessageBox{
        id: serialPortNotConnectedMessage
        messageDetails: "Yes"
        messageDescription: "Device is not connected! Do you want to connect the device?"
        onOkButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
            mainStackView.push(mainStackView.mainMyserilPortStackView)
        }
        onCancelButtonClickSignal: {
            serialPortNotConnectedMessage.hide()
        }
    }

    MessageBox{
        id: flyviewDisconnectMessage
        onOkButtonClickSignal: flyviewDisconnectMessage.hide()
    }
    MessageBox{
        id: liveStreamWaitMsg
        messageDescription: "Please wait while video stream go live.<br>It will take a moment."
        onOkButtonClickSignal: liveStreamWaitMsg.hide()
    }

    MessageBox{
        id: planContinuationMessage
        messageDescription: LocalStrings.getLocalTextValue("planContinuMessage")
        onOkButtonClickSignal: {
            planContinuationMessage.hide()
        }
    }

    MessageBox{
        id: aeroGCSTakeoffErrorMessage
        messageDescription: ""
        onOkButtonClickSignal: {
            aeroGCSTakeoffErrorMessage.hide()
        }
    }

    StackView.onRemoved: {
        missionFlyWindow.pop()
    }

    FlightPreCheckWindow{
        id: flightPrecheckWndw
        onClickConfirm: {
            if(MySerialPort.isSerialPortOpen() === true)
            {
                if(isLogFile === 1)
                {
                    if ( currentMode === "AUTO")
                    {
                        if(UIUpdater.getSystemStatusValue() === 3)  // Disarmed
                        {
                            resetVariables()
                            Flightflyplanning.setGuidedFlightMode();
                            Flightflyplanning.setFlightArmed();
                            delayTakeoff.start()
                            FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
                        }
                        else
                        {   // Armed
                            Flightflyplanning.setGuidedFlightMode(UIUpdater.getBaseModeValue())
                            Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
                        }
                    }
                    else if ( currentMode !== "GUIDED")
                    {
                        Flightflyplanning.setGuidedFlightMode();
                        Flightflyplanning.setFlightArmed();
                        delayTakeoff.start()
                        FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
                    }
                    else if( currentMode === "GUIDED")
                    {
                        Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
                        FlightNotifications.addFlightLogs(droneId, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), "Flight guided mode command is sent to device.")
                        FlightNotifications.addFlightLogs(droneId, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), "Flight takeoff command is sent to device.")
                    }
                }
                else
                {
                    aeroGCSTakeoffErrorMessage.messageDescription = "Please download old log file first"
                    aeroGCSTakeoffErrorMessage.show()
                }
            }
            else{
                serialPortDisconnectedMessage.hide()
            }
            flightPrecheckWndw.hide()
            takeOffImage.opacity = 1.0
        }
        onClickCancel: {
            flightPrecheckWndw.hide()
            takeoffImage.opacity = 1.0
        }
    }

    /*--------------------------------- Attitude widget ------------------------------------------*/
    AttitudeWidget{
        id : attitudeWidget
        width: parent.width*0.18
        anchors.top: missonflyRect.top
        anchors.topMargin: (missionFlyWindow.height * 0.05)
        anchors.right: missonflyRect.right
        anchors.rightMargin: (missonflyRect.width * 0.01)
        radiusW: wdgetRadius
        _heading: compassHeadingAngle
        _rollAngle:m_roll_angle
        _pitchAngle:m_pitch_angle
        _dirStr:dirStr
        _headingToHome:headingToHome
    }

    ProgressBarCustom{
        id: logfileDownloadProgressBar
        visible: false
        anchors.centerIn: parent
        description: "Please wait while downloading logfile."
        width: Qt.platform.os == "android" ?  StyleGlobalConsts.windowWidth() * 0.45 : StyleGlobalConsts.windowHeight() * 0.53
        height: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.32 : StyleGlobalConsts.windowHeight() * 0.2
        callAfterComplete:compLogDwnld
        updateProgress:updateLogDwnld
        cancelButton:compLogDwnld
    }

    GCSRularScale{
        id : gcsRularScale
        z:10
        visible: false
        rularScaleValue: rularScaleCurrentValue
        anchors.right: parent.right
        anchors.leftMargin: missonflyRect.width * 0.02
        rularScaleCurrentValue : currentAltitude.toFixed(2)
    }

    onFocusChanged:{
        if(focus)
            resetVariables()
        errorMsgRect.visible = false
        buttonListImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "up.png"
        distRect.visible = false
        distbutton.visible = false
        if(getPreviousViewName() === "Dashboard"){
            flyActionRect.height = missionFlyWindow.height * 0.35
            armRect.visible = true
            disarmRect.visible = true
            takeoffRect.visible = false
            landRect.visible = false
            rtlRect.visible = false
            pauseRect.visible = false
            resumeRect.visible = false
            showDroneVideoRect.anchors.top = flyActionRect.top
            armRect.anchors.top = showDroneVideoRect.bottom
            disarmRect.anchors.top = armRect.bottom


        }
        else{
            flyActionRect.height = missionFlyWindow.height * 0.62
            armRect.visible = false
            disarmRect.visible = false
            takeoffRect.visible = true
            landRect.visible = true
            rtlRect.visible = true
            pauseRect.visible = true
            resumeRect.visible = true
            showDroneVideoRect.anchors.top = resumeRect.bottom
            armRect.anchors.top = showDroneVideoRect.bottom
            disarmRect.anchors.top = armRect.bottom

        }
        if(currentMissionType ===1||
                currentMissionType ===2||
                currentMissionType ===3||
                currentMissionType ===5||
                currentMissionType ===6 ) {
            dividerRectangle.visible = false
            wayPointRect.visible = false
            distRect.width = missionFlyWindow.width*0.12
            homePointImage1.width = distRect.width*0.3
            homePointImage1.height = distRect.height * 0.7
        }
        else{
            dividerRectangle.visible = false
            wayPointImage.visible = false
            wayPointRect.visible = false
            distRect.width = parent.width * 0.25
        }
        SurveyPatternCreator.resetArea()
        setCoveredAreaVisibility()
        videoView.visible = false
        missonflyRect.visible=true
        videoView.sizeChange = videSizeChanged
        if (focus && (getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")))
        {
            AudioModule.setOnFlyView(true);
            TerrainSettings.setAltitudeMode("Relative")
            if(RegionOfInterest.isRoiAdded() === true && currentMissionType === 0)
            {
                roiWaypoint.visible = true
                roiWaypoint.coordinate = QtPositioning.coordinate(RegionOfInterest.getROILatitude(), RegionOfInterest.getROILongitude())

            }
            else{
                roiWaypoint.visible = false
            }
            // To set area for survey plan
            if(currentMissionType === 1) //survey plan
            {
                if(getPreviousViewName() === "SelectPlanStackView" ) { //Upload View
                    coveredAreaLabel.text = SurveyPatternCreator.convertAreaAsPerUnit(MissionStatistics.getSurveyArea()).toFixed(2) + areaUnit
                }
                else {  //Edit View
                    coveredAreaLabel.text = SurveyPatternCreator.calcSurveyPolygonArea().toFixed(2) + areaUnit
                }
            }
            else { //other plans
                coveredAreaLabel.text = flightCoveredArea
            }
            gcsRularScale.rularScaleMaxValue = VerticalPlanGeneration.getMaximumScaleAltitude().toFixed(2)
            coveredFlightDistanceText.text = "00.00"

            homeMenu.visible = false

            console.log("called from onfocus...........")
            SurveyPatternCreator.resetArea()
            if(MainWindowGlobalContext.getNPNTFlagStatus() === 1)
            {
                flyActionRect.height =  missionFlyWindow.height * 0.44
                logDownldRect.visible = true
            }
            CameraGimbleController.getAllUpdateValueFromDatabase()
            gcsYawSlider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalYawPWM()
            gcsPitchSlider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalPitchPWM()
            gcsRollslider.gcsSliderValue = CameraGimbalSettings.getCameraGimbalRollPWM()

            mainWindowWithStackView.navBar.onUpdateNavBar(objectName, LocalStrings.getLocalTextValue("navbarFLyViewTitle"))
            SettingsHandler.readGeneralSettingsData();
            SettingsHandler.updateUnits()
            gcsFailsafeTrigger = false
            coveredFlightDistanceText.text = "0.0"
            aeroGCSMap.zoomLevel = SettingsHandler.getMapZoomLevel()
            aeroGCSMap.center = QtPositioning.coordinate(Lists.getLatitudeFromList(0), Lists.getLongitudeFromList(0))
            safetyController. getUpdatedSafetyController()
            coveredFlightDistanceText.text = (flightCoveredDistance).toFixed(2) + " " + flightAltitudeUnit.text
            rcMapThrottle = UIUpdater.getRCThrottlePWMValue()
            batteryLowThresholdValue =  safetyController.getLowActionThresholdValue()
            batteryCriticalThresholdValue = safetyController.getCriticalActionThresholdValue()
            uIUpdateTimer.start()
            failsafeTimer.start()

            indexMarker.model = Lists
            indexRPMarker.model = RallyPoint

            if(VehicleTypeManager.getWPRadius() === 0){
                showCircle = false
            }
            else{
                showCircle = true
                missionCircle.visible = showCircle
            }

            polylineId.path = loadPath()
            dgcalineId.path = loadGeofencePath()
            completedPathLine.path = loadCompletedPath()
            completedObsLine.path = loadFirstObstaclePath()
            completedObsLine2.path = loadSecondObstaclePath()
            completedObsLine3.path = loadThirdObstaclePath()
            completedObsLine4.path = loadFourthObstaclePath()

            if(  currentMissionType===5){
                polylineId.line.color ='#ffa500'
            }
            else{
                polylineId.line.color ='white'
            }

            mapCentreLatitude =  Lists.getLatitudeFromList(0)
            mapCentreLongitude = Lists.getLongitudeFromList(0)
            aeroGCSMap.center = QtPositioning.coordinate(mapCentreLatitude,mapCentreLongitude)
            aeroGCSMap.zoomLevel = 18

            //   To set home marker to vehicle Location
            if(MySerialPort.isSerialPortOpen() === true)
            {
                homeCordinate = QtPositioning.coordinate(SettingsHandler.getHomeLatitude(), SettingsHandler.getHomeLongitude())
                homeLocMarker.coordinate =  homeCordinate
            }

            //   To set home marker to vehicle Location
            if(UIUpdater.getGPSLatitudeValue() !== 0)
                homeCordinate = QtPositioning.coordinate(UIUpdater.getGPSLatitudeValue(), UIUpdater.getGPSLongitudeValue())


            if(getPreviousViewName() === "SelectPlanStackView")  //objectName should be object propery
            {
                aeroGCSMap.zoomLevel = 17//SettingsHandler.getMapZoomLevel()
                aeroGCSMap.center = QtPositioning.coordinate(Lists.getLatitudeFromList(0), Lists.getLongitudeFromList(0))
            }

            if(getPreviousViewName() === "Dashboard"){


                takeOffImage.opacity = 0.6
                takeOffMouseArea.enabled = false

                landImage.opacity = 0.6
                landMouseArea.enabled = false

                rtlImage.opacity = 0.6
                rtlImageMouseArea.enabled = false

                pauseTmage.opacity = 0.6
                pauseImageMouseArea.enabled = false

                resumeImage.opacity = 0.6
                resumeImageMouseArea.enabled = false

                logDownldImage.opacity = 0.6
                logDownldMouseArea.enabled = false
                aeroGCSMap.center = QtPositioning.coordinate(UIUpdater.lat,UIUpdater.lon)
                mainWindowWithStackView.navBar.currentPlanName = "" //to display plan name
            }
            else{

                takeOffImage.opacity = 1.0
                takeOffMouseArea.enabled = true

                landImage.opacity = 1.0
                landMouseArea.enabled = true

                rtlImage.opacity = 1.0
                rtlImageMouseArea.enabled = true

                pauseTmage.opacity = 1.0
                pauseImageMouseArea.enabled = true

                resumeImage.opacity = 1.0
                resumeImageMouseArea.enabled = true

                logDownldImage.opacity = 1.0
                logDownldMouseArea.enabled = true

                var planName =  SelectPlanBackend.getCurrentProjectPlanName().split('AeroGCSWorkspace/')[1] //to split plan name from complete path
                mainWindowWithStackView.navBar.currentPlanName = " -" + " " + planName //to display plan name


                if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("plane") || VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadPlane"))
                {
                    var takeOffCoord = SettingsHandler.getTakeOffCoord()
                    var takeEntryptCoord = SettingsHandler.getTakeoffEntryCoord()
                    takeOffMarker.coordinate = QtPositioning.coordinate(takeOffCoord.latitude, takeOffCoord.longitude)
                    entryPointMarker.coordinate = QtPositioning.coordinate(takeEntryptCoord.latitude, takeEntryptCoord.longitude)
                    takeOffPolyline.path = [
                                { latitude: Lists.getLatitudeFromList(0), longitude: Lists.getLongitudeFromList(0)},
                                { latitude:  takeEntryptCoord.latitude, longitude:  takeEntryptCoord.longitude},
                                { latitude: takeOffCoord.latitude, longitude: takeOffCoord.longitude}]


                    takeOffMarker.visible = true
                    entryPointMarker.visible = true
                    landAltMarker.visible = true
                    landMarker.visible = true
                    landPolyline.visible = true
                    takeOffPolyline.visible = true
                    var landAltCoord = SettingsHandler.getLandAltCoord()
                    var landCoord =SettingsHandler.getLandCoord()
                    landAltMarker.coordinate = landAltCoord
                    landMarker.coordinate = landCoord
                    if(landPolyline.pathLength() > 0){
                        for(var i =0; i<landPolyline.pathLength(); i++){
                            landPolyline.removeCoordinate(i)
                        }
                    }
                    landPolyline.path = [
                                { latitude: Lists.getLatitudeFromList(Lists.getListCount()-1), longitude: Lists.getLongitudeFromList(Lists.getListCount()-1)},
                                { latitude: landAltMarker.coordinate.latitude, longitude: landAltMarker.coordinate.longitude},
                                { latitude: landMarker.coordinate.latitude, longitude: landMarker.coordinate.longitude} ]

                }
                else {
                    landAltMarker.visible = false
                    landMarker.visible = false
                    landPolyline.visible =false
                    takeOffPolyline.visible =false
                    takeOffMarker.visible = false
                    entryPointMarker.visible = false
                }

            }
        }

        rMarker.coordinate= QtPositioning.coordinate(MavlinkAdapter.getResumeCoord().latitude, MavlinkAdapter.getResumeCoord().longitude)
        enableAeromeghServices = AeromeghAccountHandler.getAeroMeghLoginStatus()
    }

    function resetVariables()
    {
        distFromCurrent = 0.0
        distFromHome = 0.0
        //flightCoveredDistance = 0
        filghtStartTimeStamp = FlightStatestics.getTimeStampSec(0)
        flightCoveredArea = 0
        flightTime = "00:00:00"
        flightCoveredArea = 0
        cameraWypnt.clear()
        pathController.clearCompletedPath()
        HandleMavlinkResponse.clearErrorMessage()
        m_planContinuousFlag = false
    }

    function setCoveredAreaVisibility(){
        if(currentMissionType === 1 || currentMissionType === 2 ){
            coveredRect.visible = true
            if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("plane") || VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadPlane"))
            {
                landPolyline.visible = true
                takeOffPolyline.visible =true
                entryPointMarker.visible = true
                landAltMarker.visible = true
                landMarker.visible = true
                takeOffMarker.visible = true
            }

        }
        else{
            coveredRect.visible = false

            if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("plane") || VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadPlane"))
            {
                landPolyline.visible = false
                takeOffPolyline.visible = false
                entryPointMarker.visible = false
                landAltMarker.visible = false
                landMarker.visible = false
                takeOffMarker.visible = false

            }
        }
    }
    function pop()
    {
        isNewTrackingSessionReceived = false
        isliveTrackerAskForSession = false
        publishLiveLocationTimer.stop()
        uIUpdateTimer.stop()
        completedPathTimer.stop()
        EchoClient.close_socket()
        takeoff_check = false
        cameraView.pop()
        failsafeTimer.stop()
        LiveTracker.flight_end()
        LiveTracker.stopSendingLiveData()
        AudioModule.setOnFlyView(false);

        if(startVideoRec)
        {
            VideoManager.videoReceiver.stopStreaming()
            startVideoRec = false
            if(AeromeghAccountHandler.getIsSaveOfflineVideo())
                DroneRequestsmodelHelper.stopRequest()
        }
        SrtFile.stopTimer()
        sendPop()
    }

    function cancelVid()
    {
        AeromeghAccountHandler.canceluploadHDVideo()
    }

    function comp()
    {
        videoUploadProgressBar.end()
    }

    function update()
    {
        return AeromeghAccountHandler.getFileUploadProgress()
    }

    function videSizeChanged()
    {
        if(VideoManager.fullScreen === false)
        {
            missonflyRect.visible = true
            videoView.z =  100
        }
        else
        {
            missonflyRect.visible = false
            videoView.z =  0
        }
    }
    /*------------------------------------------------------------------------------------------------*/
    Rectangle {
        id : missionWaypointRect
        border.color: StyleGlobalConsts.getTextPrimaryColor()
        height: missionFlyWindow.height
        width: missionFlyWindow.width
        visible: false
    }

    Rectangle{
        id: navBar
        width: mainWindowWithStackView.navBar.width
        height: mainWindowWithStackView.navBar.height
    }

    Timer{
        id:publishLiveLocationTimer
        interval: 300
        running: false
        repeat: true
        onTriggered: {
            LiveDroneTracker.publishLocation(currentLatitude.toFixed(7),currentLongitude.toFixed(7),battVolt.toFixed(3), currentAltitude.toFixed(2),m_roll.toFixed(4),m_pitch.toFixed(4),m_yaw.toFixed(4),currentVelocity.toFixed(4),compassHeadingAngle.toFixed(4),gpsSatelites,flighId,droneId)
        }
    }

    Timer{
        id: startVideoRecording
        interval: 8000
        running: false
        repeat: false
        onTriggered: {
            if(enableAeromeghServices)
            {
                if(startVideoRec)
                    VideoManager.videoReceiver.startRecording("")
                else
                {
                    VideoManager.videoReceiver.stopRecording()
                    uploadHDVideo.show()
                }
            }
        }
    }

    Timer{
        id: failsafeTimer
        interval: 500
        running: false
        repeat: true
        onTriggered: {
            /* failsafe throttal value */                 /* Rc channel PWM*/
            if(safetyController.getRcFailsafeTrottleValue()>= UIUpdater.getRCPWMChannelValue(rcMapThrottle) && safetyController.getRcFailsafeEnableStatus() !== 0)
            {
                if(currentMode === "LAND" || currentMode === "RTL")
                {
                    failsafeTimerCounter++
                    if(failsafeTimerCounter < 4){
                        FlightNotifications.addFlightLogs(droneId, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), "No RC Receiver, RC Failsafe")
                        var timestamp = Qt.formatTime(new Date(),"hh:mm:ss:zzz")
                        HandleMavlinkResponse.errorMessageList.prepend("No RC Receiver, RC Failsafe"+ "_" +timestamp)
                    }
                }
            }         /* low action threshold */                           /* critical action threshold */
            else if(safetyController.getLowActionEnableStatus() !== 0 || safetyController.getCriticalActionEnableStatus() !== 0)
            {
                if(batteryLowThresholdValue >= m_batteryStatus || batteryCriticalThresholdValue >= m_batteryStatus)
                {
                    if(currentMode === "LAND" || currentMode === "RTL")
                    {
                        failsafeTimerCounter++
                        if(failsafeTimerCounter < 4){
                            FlightNotifications.addFlightLogs(droneId, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), "Voltage below threshold, Battery Failsafe")
                            var timestamp = Qt.formatTime(new Date(),"hh:mm:ss:zzz")
                            HandleMavlinkResponse.errorMessageList.prepend("No RC Receiver, RC Failsafe"+ "_" +timestamp)
                        }
                    }
                }
            }
        }
    }

    Timer{
        id: uIUpdateTimer
        interval: 100
        running: false
        repeat: true
        property int count: 0
        onTriggered: {
            currentFlightModeText.model = UIUpdater.getModeList()
        }
    }


    function vehicleTakeOff(){
        completedPathTimer.start()
        filghtStartTimeStamp = FlightStatestics.getTimeStampSec(0)
        MavlinkAdapter.setFlightEndFlag(0)
        MavlinkAdapter.setResumeMissionRTLCommand("ResumeMission")
        MavlinkAdapter.setInitialCommandCount()
        MavlinkAdapter.setPlanResumeFlag(0)
        flightCoveredDistance = 0.0
        resetVariables()

        if ( currentMode === "AUTO")
        {
            if(UIUpdater.getSystemStatusValue() === 3)  // Disarmed
            {
                Flightflyplanning.setGuidedFlightMode();
                Flightflyplanning.setFlightArmed();
                delayTakeoff.start()
                FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
            }
            else
            {   // Armed

                Flightflyplanning.setGuidedFlightMode(UIUpdater.getBaseModeValue())
                Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
            }
        }
        else if ( currentMode !== "GUIDED")
        {
            Flightflyplanning.setGuidedFlightMode();
            Flightflyplanning.setFlightArmed();
            delayTakeoff.start()
            FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
        }
    }

    function compLogDwnld()
    {
        logfileDownloadProgressBar.end()
    }
    function updateLogDwnld()
    {
        return RestApiHelper.getLogfiledownloadProgresss()
    }

    /*------------------------------------ Offline Mission Plan-----------------------------------*/
    Rectangle {
        id : missonflyRect
        width: missionFlyWindow.width
        height: ( missionFlyWindow.height * 0.95)
        anchors.top: parent.top
        anchors.topMargin: missionFlyWindow.height * 0.065   //0.08
        color: StyleGlobalConsts.getBackgroundPrimaryColor()


        /*-------------------------- Map ----------------------------*/

        AeroGCSMapPlugins{
            id: aeroGCSMapPlugins
        }

        AeroGCSMap {
            id: aeroGCSMap
            anchors.fill: parent
            anchors.centerIn: parent
            plugin: aeroGCSMapPlugins.googleMapPlugin
            center: QtPositioning.coordinate(Lists.getLatitudeFromList(0), Lists.getLongitudeFromList(0))
            activeMapType: supportedMapTypes[1];
            zoomLevel: 18

            MouseArea {
                id: mapAreaClick
                anchors.horizontalCenterOffset: -1
                anchors.fill: aeroGCSMap
                anchors.centerIn: aeroGCSMap
                propagateComposedEvents : true
                preventStealing : true
                hoverEnabled: true
                drag.axis: Drag.XandYAxis
                drag.target: aeroGCSMap
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                property double lastX : 0.0
                property double lastY : 0.0

                onPositionChanged: {
                    if(mapAreaClick.pressed){
                        aeroGCSMap.pan(lastX-mouse.x, lastY-mouse.y)
                        lastX = mouse.x
                        lastY = mouse.y
                    }
                }
                onPressed: {
                    lastX = mouse.x
                    lastY = mouse.y
                }
                onDoubleClicked: {
                    manualHomeCoord = aeroGCSMap.toCoordinate((Qt.point((mouse.x),(mouse.y))));
                    console.log("On click Home lat lon are" + manualHomeCoord.latitude)
                    homeMenu.x =  mapAreaClick.mouseX
                    homeMenu.y =  mapAreaClick.mouseY
                    var pos = mapToItem(homeMenu, 0, height)
                    homeMenu.open(homeMenu.x-10 , homeMenu.y-10)
                }
            }

            ContextMenu{
                id:homeMenu
                contextMenuWidth :parent.width*0.12
                contextMenuHeight :parent.height*0.05
                contextMenuRadius: 5
                contextMenuItemHeight :contextMenuHeight
                visible: false
                spacing: 0
                contextMenuHoverEnable: true
                menuItems: [LocalStrings.getLocalTextValue("manualHome")]
                onItemOpened: {
                    if(menuItem === menuItems[0]) {
                        console.log("Set here home")
                        manualHomeCoord.altitude = SettingsHandler.getFlightAltitude()
                        SettingsHandler.setHomeLatLongAlt(manualHomeCoord.latitude, manualHomeCoord.longitude, manualHomeCoord.altitude)
                        homeCordinate = QtPositioning.coordinate(manualHomeCoord.latitude, manualHomeCoord.longitude, manualHomeCoord.altitude)
                        MavlinkAdapter.setHomePoint()
                        MavlinkAdapter.requestHomePosition()
                        homeLocMarker.coordinate = homeCordinate
                        homeMenu.close()
                    }
                }
            }

            /*----------------------------------- MapPolyline Path----------------------------------------*/

            MapPolyline {
                id:polylineId
                line.width: 3
                line.color: 'white'
                path: []

            }

            MapPolyline {
                id:completedPathLine
                z : 10
                line.width: 3
                line.color: "#48B0E5"
                path: []
            }

            MapPolyline {
                id:landPolyline
                line.width: Qt.platform.os == "android" ? 3: 2.5
                line.color: 'white'//
            }

            MapPolyline {
                id:takeOffPolyline
                line.width: Qt.platform.os == "android" ? 3: 2.5
                line.color: 'white'//
            }

            MapPolyline {
                id:completedObsLine
                z : 10
                line.width: 3
                line.color: "#ff0000"
                path: []
            }

            MapPolyline {
                id:completedObsLine2
                z : 10
                line.width: 3
                line.color: "#ff0000"
                path: []
            }

            MapPolyline {
                id:completedObsLine3
                z : 10
                line.width: 3
                line.color: "#ff0000"
                path: []
            }

            MapPolyline {
                id:completedObsLine4
                z : 10
                line.width: 3
                line.color: "#ff0000"
                path: []
            }

            MapPolyline {
                id:geofencePolylineId
                line.width: 3
                line.color: "#f6f7f5"
                path: []
            }

            MapPolyline {
                id:dgcalineId
                line.width: 3
                path: []
                line.color: 'green'
            }

            MapPolyline {
                id: corridorPolyline
                line.width: Qt.platform.os == "android" ? 3: 3
                line.color: 'white'
                path: []
            }
            /*------------------------------VTOL Circle  -------------------------------------*/
            MapItemView {
                id : missionCircle
                height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                width: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                model: Lists
                visible: false
                delegate:genericMapCircle
            }

            /*---------------------------Mission Direction -----------------------------*/
            MapItemView {
                id : missionDirectionMarker
                height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                width: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                model: SurveyMissionDirection
                delegate:missionDireComp
            }


            /*--------------------------------------- GenericTextMapMarker ----------------------------------------------*/

            GenericTextMapMarker{
                id: landMarker
                z:20
                enableDrag :false
                text: "L"
                color: "green"
                visible: false
            }

            GenericTextMapMarker{
                id: landAltMarker
                z:20
                enableDrag :false
                text: "LS"
                color: "green"
                visible: false
            }

            GenericTextMapMarker{
                id:entryPointMarker
                enableDrag :false
                z:20
                text: "E"
                color: "green"
                visible: false
            }

            GenericTextMapMarker {
                id: takeOffMarker
                z:20
                enableDrag :false
                text: "T"
                color: "green"
                visible: false
                onCoordinateChanged: {

                    if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("plane") || VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadPlane"))
                    {
                        if(takeOffPolyline.pathLength() > 0){
                            for(var i =0; i<takeOffPolyline.pathLength(); i++){
                                takeOffPolyline.removeCoordinate(i)
                            }
                        }

                        takeOffPolyline.path = [
                                    { latitude: Lists.getLatitudeFromList(0), longitude: Lists.getLongitudeFromList(0)},
                                    { latitude: entryPointMarker.coordinate.latitude, longitude: entryPointMarker.coordinate.longitude},
                                    { latitude: takeOffMarker.coordinate.latitude, longitude: takeOffMarker.coordinate.longitude}]

                        console.log("takeOffPolyline ", takeOffPolyline.pathLength())
                    }
                }
            }

            ResumeMarker{
                id:rMarker
                visible: MavlinkAdapter.settedResumeMarker;
                coordinate:  QtPositioning.coordinate(MavlinkAdapter.getResumeCoord().latitude, MavlinkAdapter.getResumeCoord().longitude)
                text: "R"
                enableDrag: false
                color : StyleGlobalConsts.getThemeColor()
            }

            GenericTextMapMarker{
                id: roiWaypoint
                coordinate : QtPositioning.coordinate(RegionOfInterest.getROILatitude(), RegionOfInterest.getROILongitude())
                text: "R"
                color : StyleGlobalConsts.getThemeColor()
                mouseArea.acceptedButtons: Qt.LeftButton | Qt.RightButton
                mouseArea.onClicked :
                {
                    removeROIContextMenu.x =  mapAreaClick.mouseX - 10
                    removeROIContextMenu.y =  mapAreaClick.mouseY + 10
                    removeROIContextMenu.open()
                }
            }

            GenericTextMapMarker{
                id: homeLocMarker
                enabled: false
                visible: true //to show homemarker on flightview
                coordinate : homeCordinate
                text: "H"
                color: "#7ced68"
            }

            /*------------------------------------- Delegate Component For RallyPoints Sequence------------------------------------------*/
            Component{
                id: mapRPMarker
                MapQuickItem
                {
                    id: indexItem
                    anchorPoint.x: image.width/2
                    anchorPoint.y: image.height/2
                    coordinate: QtPositioning.coordinate(model.rallyLatitude,model.rallyLongitude);
                    transformOrigin: Item.Center
                    property real factor: 1
                    property string indexName: index + 1
                    visible: true
                    sourceItem: Image
                    {
                        id: image
                        width: 2*factor;
                        height: 2*factor
                        Rectangle{
                            id: indexRectangle
                            height: StyleGlobalConsts.windowHeight() * 0.025//22
                            width: StyleGlobalConsts.windowHeight() * 0.025//22
                            radius: StyleGlobalConsts.windowHeight() * 0.025//22
                            color: "#9c4690"
                            Text
                            {
                                text: indexName
                                anchors.verticalCenter: indexRectangle.verticalCenter
                                anchors.horizontalCenter: indexRectangle.horizontalCenter
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.bold: true
                                font.pixelSize: 14
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                color: StyleGlobalConsts.getSolidButtonTextColor()
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }
            }

            MapItemView {
                id : indexRPMarker
                x: -10
                y: -10
                height: StyleGlobalConsts.windowHeight() * 0.025//22
                width: StyleGlobalConsts.windowHeight() * 0.025//22
                delegate: mapRPMarker
            }

            /*---------------------------To Place Marker At Waypoints-----------------------------*/
            MapItemView {
                id : indexMarker
                x: -10
                y: -10
                height: StyleGlobalConsts.windowHeight() * 0.025//22
                width: StyleGlobalConsts.windowHeight() * 0.025//22
                delegate: mapIndexMarker
            }
            /*----------------------------Camera Item---------------------------------------------*/
            ListModel {
                id: cameraWypnt
            }

            MapItemView {
                id: mivMarker
                model: cameraWypnt
                z : 10
                delegate:
                    Component{
                    id:cameraWypt
                    MapQuickItem {
                        id: camerawyptmarker
                        anchorPoint.x: cameraMarkerImage.width/2
                        anchorPoint.y: cameraMarkerImage.height/2
                        coordinate: QtPositioning.coordinate(lat, lng)
                        sourceItem:
                            Image {
                            id: cameraMarkerImage
                            height: StyleGlobalConsts.windowHeight() * 0.025
                            width: StyleGlobalConsts.windowHeight() * 0.025
                            source:
                            {
                                if(currentMissionType === 1 || currentMissionType === 5 || currentMissionType === 6 || currentMissionType === 0)
                                    return (StyleGlobalConsts.getAssetPath()+"camerawypt.png")
                                else if (currentMissionType === 2)
                                    return (StyleGlobalConsts.getAssetPath()+"spray3.png")
                            }

                            antialiasing: true
                        }
                    }
                }
            }

            /*------------------------------------- Delegate Component For Map Waypoints Sequence------------------------------------------*/
            Component{
                id: mapIndexMarker
                MapQuickItem
                {
                    id: indexItem
                    anchorPoint.x: image.width/2
                    anchorPoint.y: image.height/2
                    coordinate: QtPositioning.coordinate(model.latitude,model.longitude);
                    transformOrigin: Item.Center
                    property real factor: 1
                    property int modelIndex: index
                    property int indexName: modelIndex + 1
                    visible: true
                    sourceItem: Image
                    {
                        id: image
                        width: 2*factor;
                        height: 2*factor
                        Rectangle{
                            id: indexRectangle
                            height: StyleGlobalConsts.windowHeight() * 0.025
                            width: StyleGlobalConsts.windowHeight() * 0.025
                            radius: StyleGlobalConsts.windowHeight() * 0.025
                            color: 'green'

                            Text
                            {
                                text: {
                                    if (getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                                        if(currentMissionType === 1 || currentMissionType === 2 )
                                        {
                                            if(indexName === 1){
                                                return Number(indexName)
                                            }
                                            else if(indexName === 2){
                                                return Number(SurveyPatternCreator.getSurveyWaypointsCount())
                                            }
                                        }
                                        else{
                                            return Number(indexName)
                                        }
                                    }
                                    else{
                                        ""}
                                }
                                anchors.verticalCenter: indexRectangle.verticalCenter
                                anchors.horizontalCenter: indexRectangle.horizontalCenter
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.bold: true
                                font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                color: StyleGlobalConsts.whiteColor()
                            }
                        }
                        Menu {
                            id: contextMenu
                            width: 100
                            background:Rectangle{
                                id:bgContextMenuRect
                                height: parent.height
                                width: parent.width
                                radius: 6
                            }
                            MenuItem {
                                height: 25
                                id: latitudeMenuItem
                            }
                            MenuItem {
                                height: 25
                                id: longituddMenuItem
                            }
                        }

                        MouseArea {
                            id : waypointsDelegateMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            propagateComposedEvents : true
                            preventStealing : true
                            onPressed :{
                            }
                        }
                    }
                }
            }

            /*---------------------------To Place Marker At Geofence Waypoints-----------------------------*/

            MapItemView {
                id : indexGeofenceMarker
                x: -10
                y: -10
                height: StyleGlobalConsts.windowHeight() * 0.025//22
                width: StyleGlobalConsts.windowHeight() * 0.025//22
                //    model: Geofence
                delegate: mapMarker
            }

            /*------------------------------------- Delegate Component For Map Geofence Waypoints Sequence------------------------------------------*/
            Component{
                id: mapMarker
                MapQuickItem
                {
                    id: indexItem
                    anchorPoint.x: image.width/2
                    anchorPoint.y: image.height/2
                    coordinate: QtPositioning.coordinate(model.fenceLatitude,model.fenceLongitude);
                    transformOrigin: Item.Center
                    property real factor: 1
                    property string indexName: index + 1
                    visible: true
                    sourceItem: Image
                    {
                        id: image
                        width: 2*factor;
                        height: 2*factor
                        Rectangle{
                            id: indexRectangle
                            height: StyleGlobalConsts.windowHeight() * 0.025//22
                            width: StyleGlobalConsts.windowHeight() * 0.025//22
                            radius: StyleGlobalConsts.windowHeight() * 0.025//22
                            color: "#C70009"
                            Text
                            {
                                text: indexName
                                anchors.verticalCenter: indexRectangle.verticalCenter
                                anchors.horizontalCenter: indexRectangle.horizontalCenter
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.bold: true
                                font.pixelSize: 14//StyleGlobalConsts.getRPASettingsLabelPixelSize()//16
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                color: StyleGlobalConsts.getSolidButtonTextColor()
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }
            }

            /*------------------------------------- Marker To Track Waypoint---------------------------------*/

            MapQuickItem {
                id: marker1
                coordinate: QtPositioning.coordinate(currentLatitude,currentLongitude);
                sourceItem: Image {
                    id: trackingImage
                    source:  StyleGlobalConsts.getAssetPath()+"drone2.png"//"/assets/downloadDrone.png"
                    height: StyleGlobalConsts.windowHeight() * 0.04//50;
                    width:  StyleGlobalConsts.windowHeight() * 0.04//50;
                    opacity: 1
                    fillMode: Image.PreserveAspectFit
                    antialiasing: true
                    mipmap: true
                }
                transform: Rotation
                {
                    id:rotationAngle;
                    angle: compassHeadingAngle-aeroGCSMap.bearing
                    origin.x:  trackingImage.width/2
                    origin.y:  trackingImage.height/2
                }
                anchorPoint.x: trackingImage.width/2
                anchorPoint.y: trackingImage.height/2
            }
        }


    }




    /*--------------------------------------- Path Load Onto Map ----------------------------------------------*/

    function loadPath(){
        if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
            var lines = []
            for(var i=0; i < pathController.geopath.size(); i++){
                lines[i] = pathController.geopath.coordinateAt(i)
            }
            return lines;
        }
    }

    function loadDGCAPath(){
        var lines = []
        for(var i=0; i < pathController.geopathDGCA.size(); i++){
            lines[i] = pathController.geopathDGCA.coordinateAt(i)
        }
        return lines;
    }

    function loadCompletedPath(){
        var lines = []
        for(var i=0; i < pathController.completedGeoPath.size(); i++){
            lines[i] = pathController.completedGeoPath.coordinateAt(i)
        }
        return lines;
    }

    function loadObsPath(){
        var lines = []
        for(var i=0; i < pathController.obstaclePathLine.size(); i++){
            lines[i] = pathController.obstaclePathLine.coordinateAt(i)
        }
        return lines;
    }

    function loadFirstObstaclePath() {
        var lines = []
        for(var i=0; i < ObstaclePolygon.firstObsgeopath.size(); i++){
            lines[i] = ObstaclePolygon.firstObsgeopath.coordinateAt(i)
        }
        return lines;
    }
    function loadSecondObstaclePath() {
        var lines = []
        //        console.log("ObstaclePolygon.secondObsgeopath.size()..  ",ObstaclePolygon.secondObsgeopath.size())
        for(var i=0; i < ObstaclePolygon.secondObsgeopath.size(); i++){
            lines[i] = ObstaclePolygon.secondObsgeopath.coordinateAt(i)
        }
        return lines;
    }

    function loadThirdObstaclePath() {
        var lines = []
        for(var i=0; i < ObstaclePolygon.thirdObsgeopath.size(); i++){
            lines[i] = ObstaclePolygon.thirdObsgeopath.coordinateAt(i)
        }
        return lines;
    }

    function loadFourthObstaclePath() {
        var lines = []
        for(var i=0; i < ObstaclePolygon.fourthObsgeopath.size(); i++){
            lines[i] = ObstaclePolygon.fourthObsgeopath.coordinateAt(i)
        }
        return lines;
    }

    function loadGeofencePath() {
        var lines = []
        for(var i=0; i < pathController.geofencePathLine.size(); i++){
            lines[i] = pathController.geofencePathLine.coordinateAt(i)
        }
        return lines;
    }

    function loadCorridorPath() {
        var lines = []
        for(var i=0; i < pathController.corridorGeopath.size(); i++){
            lines[i] = pathController.corridorGeopath.coordinateAt(i)
        }
        return lines;  //outerFenceLine
    }

    /*----------------------- Fly Actions --------------------------------*/


    Rectangle{
        id: flyActionRect
        height: missionFlyWindow.height * 0.6 //number of items . missionFlyWindow.height * 0.64
        width: missionFlyWindow.height * 0.115
        anchors.top: missonflyRect.top
        anchors.topMargin: (missionFlyWindow.height * 0.05)
        anchors.left: missonflyRect.left
        anchors.leftMargin: (missonflyRect.width * 0.01)
        radius: missionFlyWindow.height * 0.012
        color: StyleGlobalConsts.getBackgroundSecondaryColor()

        Rectangle{
            id: takeoffRect
            height: missionFlyWindow.height * (0.68) * 0.12
            width: flyActionRect.width * 0.86
            anchors.top: flyActionRect.top
            anchors.topMargin: missionFlyWindow.height * (0.68) * 0.003
            anchors.horizontalCenter: parent.horizontalCenter
            color: StyleGlobalConsts.getTransparentColor()
            Image{
                id: takeOffImage
                width: takeoffRect.width * 0.8
                height: takeoffRect.height * 0.8
                anchors.top:  takeoffRect.top
                anchors.topMargin: takeoffRect.height * 0.07
                anchors.left: takeoffRect.left
                anchors.horizontalCenter: parent.horizontalCenter
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "take-off.png"

                MouseArea{
                    id: takeOffMouseArea
                    width: parent.width
                    height: parent.height

                    onClicked: {
                        takeOffImage.opacity = 1.0
                        if(UIUpdater.getFlightArmedDisArmedStatus() === "ARMED"){
                            onArmedMessagebox.show()
                        }
                        else{
                            resetVariables()
                            if(MavlinkAdapter.getPlanContinuationStatus() === true && m_planContinuousFlag === false){
                                MavlinkAdapter.writePreviousMission()
                                MavlinkAdapter.clearMissionAll()
                                Lists.waypointUpload()
                                takeOffMarker.coordinate = QtPositioning.coordinate(currentLatitude,currentLongitude)
                                m_planContinuousFlag = true
                            }
                            else{
                                cameraWypnt.clear()
                                SurveyPatternCreator.resetArea()
                                if(MySerialPort.isSerialPortOpen() === true)
                                {
                                    takeOffImage.opacity = 1.0
                                    m_planContinuousFlag = false
                                    takeOffMarker.coordinate = QtPositioning.coordinate(currentLatitude,currentLongitude)

                                    flightPrecheckWndw.show()
                                }
                                else{
                                    takeOffImage.opacity = 1.0
                                    serialPortDisconnectedMessage.show()
                                }
                            }
                        }
                    }

                    onPressed:  {

                        takeOffImage.opacity = 0.6
                    }
                }
            }

            Text {
                id: flyImageText
                text: LocalStrings.getLocalTextValue("takeoff")
                anchors.top: takeOffImage.bottom
                anchors.topMargin: takeoffRect.height * 0.04
                anchors.horizontalCenter: takeOffImage.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
        }
        Rectangle{
            id: landRect
            height: missionFlyWindow.height * (0.68) * 0.1
            width: flyActionRect.width * 0.83
            color: StyleGlobalConsts.getTransparentColor()
            anchors.top: takeoffRect.bottom
            anchors.topMargin: missionFlyWindow.height * (0.68) * 0.035
            anchors.horizontalCenter: parent.horizontalCenter
            Image{
                id: landImage
                width: landRect.width * 0.85
                height: landRect.height * 0.85
                anchors.top:  landRect.top
                anchors.topMargin: landRect.height * 0.07
                anchors.left: landRect.left
                anchors.horizontalCenter: parent.horizontalCenter
                smooth: true
                mipmap: true
                opacity: 1.0
                fillMode: Image.PreserveAspectFit
                source:  StyleGlobalConsts.getThemeAssetPath("asset") + "land.png"

                MouseArea{
                    id: landMouseArea
                    width: landRect.width * 1.2
                    height: landRect.height * 1.2
                    onReleased:{
                        landImage.opacity = 1.0
                        landImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "land.png"
                    }
                    onPressed:  {
                        if(MySerialPort.isSerialPortOpen() === true)
                        {
                            landImage.opacity = 0.6
                            Flightflyplanning.flightLand()
                            FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
                            landImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "land.png"
                            LiveTracker.flight_end()
                            LiveTracker.stopSendingLiveData()
                            MavlinkAdapter.saveMissionToResumeIntoFile(SelectPlanBackend.getPlanName() + "/ResumeMission.json")
                        }
                    }
                }
            }

            Text {
                id: landImageText
                text: LocalStrings.getLocalTextValue("land1")
                anchors.top: landImage.bottom
                anchors.topMargin: landRect.height * 0.034
                anchors.horizontalCenter: landImage.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                color: StyleGlobalConsts.getTextPrimaryColor()
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()//11
            }

        }
        Rectangle{
            id: rtlRect
            height: missionFlyWindow.height * (0.68) * 0.12
            width: flyActionRect.width * 0.83
            anchors.top: landRect.bottom
            anchors.topMargin: missionFlyWindow.height * (0.68) * 0.05
            anchors.horizontalCenter: parent.horizontalCenter
            color: StyleGlobalConsts.getTransparentColor()
            Image{
                id:rtlImage
                width: resumeRect.width * 0.35
                height: resumeRect.height * 0.6
                anchors.top:  rtlRect.top
                anchors.topMargin: rtlRect.height * 0.073
                anchors.left: rtlRect.left
                anchors.horizontalCenter: parent.horizontalCenter
                smooth: true
                mipmap: true
                opacity: 1.0
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "rtl.png"
                MouseArea{
                    id: rtlImageMouseArea
                    width: rtlRect.width * 1.2
                    height: rtlRect.height * 1.2
                    onReleased:{
                        rtlImage.opacity = 1.0
                        rtlImage.source =  StyleGlobalConsts.getThemeAssetPath("asset") + "rtl.png"
                    }
                    onPressed:  {
                        if(MySerialPort.isSerialPortOpen() === true)
                        {

                            rtlImage.opacity = 0.6
                            rtlImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "rtl.png"
                            MavlinkAdapter.sendDoSprayerCommand(0)
                            Flightflyplanning.setMissionReturnToLaunch()
                            FlightNotifications.addFlightLogs(droneId, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), "Flight mission pause command is sent to device.")
                            var coordinate = QtPositioning.coordinate(currentLatitude,currentLongitude)
                            total_area = SurveyPatternCreator.calcDistance(coordinate).toFixed(2)
                            flightCoveredArea = flightCoveredArea + total_area
                            flightCoveredArea = flightCoveredArea.toFixed(2)
                            console.log("distance:",SurveyPatternCreator.calcDistance(coordinate).toFixed(2))
                            flightCoveredArea= flightCoveredArea +" " + areaUnit
                        }
                    }
                }
            }

            Text {
                id: rtlText
                text: LocalStrings.getLocalTextValue("rtl")
                anchors.top: rtlImage.bottom
                anchors.topMargin: rtlRect.height * 0.04
                anchors.horizontalCenter: rtlImage.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }


        }
        Rectangle{
            id: pauseRect
            height: missionFlyWindow.height * (0.68) * 0.12
            width: flyActionRect.width * 0.83
            color: StyleGlobalConsts.getTransparentColor()
            anchors.top: rtlRect.bottom
            anchors.topMargin: missionFlyWindow.height * (0.68) * 0.02
            anchors.horizontalCenter: parent.horizontalCenter

            Image{
                id: pauseTmage
                width: pauseRect.width * 0.4
                height: pauseRect.height * 0.6
                anchors.top:  pauseRect.top
                anchors.topMargin: pauseRect.height * 0.07
                anchors.left: pauseRect.left
                anchors.horizontalCenter: parent.horizontalCenter
                smooth: true
                mipmap: true
                opacity: 1.0
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "pause.png"
                MouseArea{
                    id: pauseImageMouseArea
                    width: pauseRect.width * 1.2
                    height: pauseRect.height * 1.2
                    onPressed:  {
                        if(MySerialPort.isSerialPortOpen() === true)
                        {
                            pauseTmage.opacity = 0.6
                            pauseTmage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "pause.png"
                            Flightflyplanning.setBrakeFlightMode(1)
                            FlightNotifications.addFlightLogs(droneId, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), "Flight mission pause command is sent to device.")
                        }
                    }
                    onReleased: {
                        pauseTmage.opacity = 1.0
                        pauseTmage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "pause.png"
                    }
                }
            }

            Text {
                id: pauseResumeText
                text: LocalStrings.getLocalTextValue("pause")
                anchors.top: pauseTmage.bottom
                anchors.topMargin: pauseRect.height * 0.04
                anchors.horizontalCenter: pauseTmage.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
        }
        Rectangle{
            id: resumeRect
            height: missionFlyWindow.height * (0.68) * 0.12
            width: flyActionRect.width * 0.83
            color: StyleGlobalConsts.getTransparentColor()
            anchors.top: pauseRect.bottom
            anchors.topMargin: missionFlyWindow.height * (0.68) * 0.02
            anchors.horizontalCenter: parent.horizontalCenter
            Image{
                id: resumeImage
                width: resumeRect.width * 0.4
                height: resumeRect.height * 0.6
                anchors.top:  resumeRect.top
                anchors.topMargin: resumeRect.height * 0.07
                anchors.left: resumeRect.left
                anchors.horizontalCenter: parent.horizontalCenter
                smooth: true
                mipmap: true
                opacity: 1.0
                fillMode: Image.PreserveAspectFit
                source:  StyleGlobalConsts.getThemeAssetPath("asset") +  "play.png"

                MouseArea{
                    id: resumeImageMouseArea
                    width: pauseRect.width * 1.2
                    height: pauseRect.height * 1.2
                    onPressed:  {
                        if(MySerialPort.isSerialPortOpen() === true)
                        {
                            resumeImage.opacity = 0.6
                            if(MavlinkAdapter.getResumeMissionRTLCommand() === "RTL" || MavlinkAdapter.getResumeMissionRTLCommand() === "LAND")
                            {
                                if(vehicleArmStatus === false)
                                {
                                    resetVariables()
                                    MavlinkAdapter.clearMissionAll()
                                    Lists.waypointUpload();
                                    takeOffMarker.coordinate = QtPositioning.coordinate(currentLatitude,currentLongitude)
                                }
                                else
                                {
                                    Flightflyplanning.setBrakeFlightMode(0)
                                }
                            }
                            else
                            {
                                Flightflyplanning.setMissionToContinueState()
                                Flightflyplanning.setBrakeFlightMode(0)
                                FlightNotifications.addFlightLogs(MySerialPort.droneIdProperty, DroneDetailsHelper.getCurrentDroneName(), "Flight", ProjectStructure.getFlightId(), "Flight mission start command is sent to device.")
                            }
                        }
                    }
                    onReleased: {
                        resumeImage.opacity = 1.0
                    }
                }
            }

            Text {
                id: resumeText
                text: LocalStrings.getLocalTextValue("resume")
                anchors.top: resumeImage.bottom
                anchors.topMargin: resumeRect.height * 0.06
                anchors.horizontalCenter: resumeImage.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"  //
                color: StyleGlobalConsts.getTextPrimaryColor()
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            }

        }



        Rectangle{
            id: logDownldRect
            height: missionFlyWindow.height * (0.68) * 0.14
            width: flyActionRect.width * 0.85
            color: StyleGlobalConsts.getTransparentColor()
            anchors.top: showDroneVideoRect.bottom
            anchors.topMargin: missionFlyWindow.height * (0.68) * 0.006
            anchors.horizontalCenter: parent.horizontalCenter
            visible: false
            Image{
                id: logDownldImage
                width: logDownldRect.width * 0.8
                height: logDownldRect.height * 0.8
                anchors.top:  logDownldRect.top
                anchors.topMargin: logDownldRect.height * 0.07
                anchors.left: logDownldRect.left
                anchors.horizontalCenter: parent.horizontalCenter
                mipmap: true
                opacity: 1.0
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") +  "logs.png"
                MouseArea{
                    id:logDownldMouseArea
                    anchors.fill: parent
                    onPressed: {
                        logDownldImage.opacity = 0.6
//                        RestApiHelper.sendDroneLogs()
                        logfileDownloadProgressBar.start()
                        isLogFile = 1
                    }
                    onReleased: {
                        logDownldImage.opacity = 1.0
                    }
                }
            }

            Text {
                id: logDownldImageText
                text:LocalStrings.getLocalTextValue("log")
                anchors.top: logDownldImage.bottom
                anchors.topMargin: logDownldRect.height * 0.05
                anchors.horizontalCenter: logDownldImage.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                color: StyleGlobalConsts.getTextPrimaryColor()
                font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
            }
        }

        Rectangle{
            id: showDroneVideoRect
            height: missionFlyWindow.height * (0.68) * 0.12
            width: flyActionRect.width * 0.83
            color: StyleGlobalConsts.getTransparentColor()
            anchors.top: resumeRect.bottom
            anchors.topMargin: missionFlyWindow.height * (0.712) * 0.02
            anchors.horizontalCenter: parent.horizontalCenter

            Image{
                id: showDroneVideoImage
                width: showDroneVideoRect.width * 0.5
                height: showDroneVideoRect.height * 0.6
                anchors.top:  showDroneVideoRect.top
                anchors.topMargin: showDroneVideoRect.height * 0.09
                anchors.left: showDroneVideoRect.left
                anchors.horizontalCenter: parent.horizontalCenter
                smooth: true
                mipmap: true
                opacity: 1.0
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") +  "camera.png"
                Timer {
                    id:           videoStartDelay
                    interval:     2000;
                    running:      false
                    repeat:       false
                    onTriggered:  VideoManager.restartVideo()
                }
                MouseArea{
                    id:cameraViewMouseArea
                    width: cameraView.width * 1.2
                    height: cameraView.height * 1.2
                    property bool isVideoToolboxSet : false
                    onPressed: {
                        showDroneVideoImage.opacity = 0.6
                        if(isVideoToolboxSet == false)
                        {
                            isVideoToolboxSet = true
                            VideoManager.setToolbox()
                        }
                        if(videoView.visible === false)
                        {
                            if(!VideoManager.streaming)
                            {
                                VideoManager.stopVideo()
                                videoStartDelay.start()
                            }
                            videoView.visible = true
                            if(VideoManager.fullScreen === true)
                                missonflyRect.visible = false
                            else
                                videoView.z =  100
                        }
                        else
                        {
                            videoView.visible = false
                            missonflyRect.visible=true
                        }
                    }
                    onReleased: showDroneVideoImage.opacity = 1.0
                }
            }

            Text {
                id: showDroneVideoImageText
                text: "Cam"
                anchors.top: showDroneVideoImage.bottom
                anchors.topMargin: showDroneVideoRect.height * 0.04
                anchors.horizontalCenter: showDroneVideoImage.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
        }


        Rectangle{
            id: armRect
            visible: false
            height: missionFlyWindow.height * (0.73) * 0.12
            width: flyActionRect.width * 0.83
            color: StyleGlobalConsts.getTransparentColor()
            anchors.top: showDroneVideoRect.bottom
            anchors.topMargin: missionFlyWindow.height * (0.68) * 0.02
            anchors.horizontalCenter: parent.horizontalCenter
            opacity: 1.0
            Image{
                id: armImage
                width: armRect.width * 0.4
                height: armRect.height * 0.6
                anchors.top:  armRect.top
                anchors.topMargin: armRect.height * 0.07
                anchors.left: armRect.left
                anchors.horizontalCenter: parent.horizontalCenter
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "arm.png"

                MouseArea{
                    id: armMouseArea
                    anchors.fill: parent
                    onClicked: {
                        console.log("ARMED...")
                        if(MySerialPort.isSerialPortOpen() === true)
                        {
                            Flightflyplanning.setFlightArmed();
                        }
                        else{
                            serialPortNotConnectedMessage.show()
                        }

                    }

                }
            }

            Text {
                id: armText
                text: "Arm"
                anchors.top: armImage.bottom
                anchors.topMargin: armRect.height * 0.04
                anchors.horizontalCenter: armImage.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }

        }
        Rectangle{
            id: disarmRect
            visible: false
            height: missionFlyWindow.height * (0.68) * 0.12
            width: flyActionRect.width * 0.83
            color: StyleGlobalConsts.getTransparentColor()
            anchors.top: armRect.bottom
            anchors.topMargin: missionFlyWindow.height * (0.73) * 0.02
            anchors.horizontalCenter: parent.horizontalCenter
            opacity: 1.0
            Image{
                id: disarmImage
                width: disarmRect.width * 0.4
                height: disarmRect.height * 0.6
                anchors.top:  disarmRect.top
                anchors.topMargin: disarmRect.height * 0.07
                anchors.left: disarmRect.left
                anchors.horizontalCenter: parent.horizontalCenter
                smooth: true
                mipmap: true
                opacity: 1.0
                fillMode: Image.PreserveAspectFit
                source:  StyleGlobalConsts.getThemeAssetPath("asset") + "disarm.png"

                MouseArea{
                    id: disarmMouseArea
                    anchors.fill: parent
                    onClicked: {
                        console.log("DISARMED...")
                        Flightflyplanning.setFlightDisarmed()
                    }
                }
            }

            Text {
                id: disarmText
                text: "Disarm"
                anchors.top: disarmImage.bottom
                anchors.topMargin: disarmRect.height * 0.034
                anchors.horizontalCenter: disarmImage.horizontalCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "Normal"
                color: StyleGlobalConsts.getTextPrimaryColor()
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()//11
            }
        }

    }

    //            Rectangle{
    //                id: vidRectS
    //                height: missionFlyWindow.height * (0.68) * 0.12
    //                width: armDisarmRect.width * 0.85
    //                color: StyleGlobalConsts.getTransparentColor()
    //                anchors.top: disarmRect.bottom
    //                anchors.topMargin: missionFlyWindow.height * (0.68) * 0.035
    //                anchors.horizontalCenter: parent.horizontalCenter
    //                opacity: 1.0

    //                Image{
    //                    id: vidRectSVideoImage
    //                    width: vidRectS.width * 0.85
    //                    height: vidRectS.height * 0.85
    //                    anchors.top:  vidRectS.top
    //                    anchors.topMargin: vidRectS.height * 0.07
    //                    anchors.left: vidRectS.left
    //                    anchors.horizontalCenter: parent.horizontalCenter
    //                    smooth: true
    //                    mipmap: true
    //                    opacity: 1.0
    //                    fillMode: Image.PreserveAspectFit
    //                    source: StyleGlobalConsts.getThemeAssetPath("asset") +  "camera.png"
    //                    Timer {
    //                        id:           vidRectSStartDelay
    //                        interval:     2000;
    //                        running:      false
    //                        repeat:       false
    //                        onTriggered:  VideoManager.restartVideo()
    //                    }
    //                    MouseArea{
    //                        id:vidRectSViewMouseArea
    //                        width: cameraView.width * 1.2
    //                        height: cameraView.height * 1.2
    //                        property bool isVideoToolboxSet : false
    //                        onPressed: {
    //                            if(isVideoToolboxSet == false)
    //                            {
    //                                isVideoToolboxSet = true
    //                                VideoManager.setToolbox()
    //                            }
    //                            if(videoView.visible === false)
    //                            {
    //                                VideoManager.stopVideo()
    //                                vidRectSStartDelay.start()
    //                                videoView.visible = true
    //                                if(VideoManager.fullScreen === true)
    //                                    missonflyRect.visible = false
    //                                else
    //                                    videoView.z =  100
    //                            }
    //                            else
    //                            {
    //                                videoView.visible = false
    //                                missonflyRect.visible=true
    //                            }
    //                        }
    //                    }
    //                }
    //            }
    //        }


    property real liveDetailsleftMargin : flightLiveDetailsRect.height * 0.1
    /*----------------------------Flight live Details  -----------------------------------------*/
    Rectangle{
        id: flightLiveDetailsRect
        width : missionFlyWindow.width * 0.55
        height: missionFlyWindow.height * 0.18
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        anchors.left: flyActionRect.left
        anchors.leftMargin: (flyActionRect.width  * 1.2)
        anchors.bottom: missionFlyWindow.bottom
        anchors.bottomMargin: missionFlyWindow.height * 0.02
        radius: wdgetRadius
        Rectangle{
            id:currentLocationRect
            height: flightLiveDetailsRect.height * 0.4
            width: flightLiveDetailsRect.width * 0.082
            color: StyleGlobalConsts.getTransparentColor()
            anchors.left: parent.left
            anchors.leftMargin:  flightLiveDetailsRect.height * 0.07

            Image{
                id: currentLocationImage
                width: currentLocationRect.width * 0.5
                height: currentLocationRect.height * 0.5
                anchors.left: currentLocationRect.left
                anchors.verticalCenter: parent.verticalCenter
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("asset") + "location.png"
            }
            Text {
                id: currentLatitudeText
                text: currentLatitude.toFixed(6)
                enabled: false
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                anchors.bottom: currentLocationImage.bottom
                anchors.bottomMargin: currentLocationImage.height * 0.52
                anchors.left: currentLocationImage.right
                anchors.leftMargin: currentLocationRect.width*0.1
                color: StyleGlobalConsts.getTextPrimaryColor()
                clip: true
            }
            Text {
                id: currentLongitudeText
                enabled: false
                text: currentLongitude.toFixed(6)
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.top: currentLatitudeText.bottom
                anchors.topMargin: currentLocationImage.height * 0.02
                anchors.left: currentLocationImage.right
                anchors.leftMargin: currentLocationRect.width*0.1
                clip: true
            }
        }
        Rectangle{
            id: coveredRect
            height: flightLiveDetailsRect.height * 0.4
            width: flightLiveDetailsRect.width * 0.3
            color: StyleGlobalConsts.getTransparentColor()
            anchors.top: currentFlightModeRect.bottom
            anchors.topMargin: flightLiveDetailsRect.height * 0.115
            anchors.left: homePointRect.right
            anchors.leftMargin: flightLiveDetailsRect.width * 0.17
            clip: true
            Image{
                id: coveredImage
                width: coveredRect.height * 0.5
                height: coveredRect.height * 0.5
                anchors.verticalCenter: parent.verticalCenter
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("asset") + "coveredArea.png"
            }
            Label {
                id: coveredAreaLabel
                text: flightCoveredArea
                width: coveredRect.width*0.8
                height: coveredRect.height
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: coveredImage.right
                anchors.leftMargin: coveredImage.height * 0.15
                anchors.top:coveredRect.top
                anchors.topMargin: coveredRect.height*0.25
                background: StyleGlobalConsts.getTransparentColor()
                clip: true
                Keys.onPressed: {
                    if (event.key !== Qt.Key_Left && event.key !== Qt.Key_Right) {
                        event.accepted = true
                    }
                }
            }
        }

        Rectangle {
            id: gpsSatelliteRect
            height: flightLiveDetailsRect.height * 0.4
            width: flightLiveDetailsRect.width * 0.2
            color: StyleGlobalConsts.getTransparentColor()
            anchors.left: currentLocationRect.right
            anchors.leftMargin: flightLiveDetailsRect.height * 0.57

            Image{
                id: gpsSatteliteImage
                width: gpsSatelliteRect.height * 0.5
                height: gpsSatelliteRect.height * 0.5
                anchors.left: gpsSatelliteRect.left
                anchors.leftMargin: gpsSatelliteRect.height * 0.1
                anchors.verticalCenter: parent.verticalCenter
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("asset") + "gps.png"
            }
            Label {
                id: gpsSatteliteText
                height: gpsSatelliteRect.height * 0.45
                width: gpsSatelliteRect.width * 0.5
                verticalAlignment: Text.AlignVCenter
                anchors.top: gpsSatelliteRect.top
                text:gpsSatelites + " sats"
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: gpsSatteliteImage.right
                anchors.leftMargin: gpsSatelliteRect.height * 0.11
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                clip: true
            }
            Label {
                id: gpsHdopText
                height: gpsSatelliteRect.height * 0.45
                width: gpsSatelliteRect.width * 0.6
                verticalAlignment: Text.AlignVCenter
                anchors.top: gpsSatteliteText.bottom
                text:UIUpdater.gpsHDOP.toFixed(1) + " hdop"
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: gpsSatteliteImage.right
                anchors.leftMargin: gpsSatelliteRect.height * 0.11
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                clip: true
            }
        }
        Rectangle {
            id: currentAltitudeRect
            height: flightLiveDetailsRect.height * 0.4
            width: flightLiveDetailsRect.width * 0.125
            color:StyleGlobalConsts.getTransparentColor()
            anchors.left: gpsSatelliteRect.right
            Image{
                id: currentAltitudeImage
                width: currentAltitudeRect.height * 0.45
                height: currentAltitudeRect.height * 0.55
                anchors.left: currentAltitudeRect.left
                anchors.verticalCenter: parent.verticalCenter
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("asset") + "height.png"
            }
            TextEdit {
                id: currentAltitudeText
                enabled: false
                verticalAlignment: Text.AlignVCenter
                anchors.verticalCenter: parent.verticalCenter
                text:currentAltitude.toFixed(2) + " " + altUnit
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.right: currentAltitudeRect.right
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                clip: true
            }

            Label{
                visible: false
                id : flightAltitudeUnit
                color: StyleGlobalConsts.getTextPrimaryColor()
                opacity: 0.6
                text: altUnit
                verticalAlignment: Text.AlignVCenter
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                anchors.left: currentAltitudeText.right
                anchors.leftMargin: (currentAltitudeText.width * 0.8)
            }
        }
        Rectangle{
            id:coveredFlightDistanceRect
            height: flightLiveDetailsRect.height * 0.3
            width: flightLiveDetailsRect.width * 0.2
            color: StyleGlobalConsts.getTransparentColor()
            anchors.left: rollpitchyawValueRect.right
            anchors.leftMargin: flightLiveDetailsRect.width * 0.12
            anchors.top : currentAltitudeRect.bottom
            anchors.topMargin :  flightLiveDetailsRect.height * 0.095

            Image{
                id: coveredFlightDistanceImage
                width: vibrationValueRect.height * 0.5
                height: vibrationValueRect.height * 0.6
                anchors.top: parent.top
                anchors.topMargin: coveredFlightDistanceRect.height * 0.01
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("asset") + "distance.png"
            }
            Text {
                id: coveredFlightDistanceText
                enabled: false
                text: flightCoveredDistance + " " +  flightAltitudeUnit.text
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: coveredFlightDistanceImage.right
                anchors.leftMargin: coveredFlightDistanceRect.width * 0.17
                color: StyleGlobalConsts.getTextPrimaryColor()
                clip: true
            }
        }
        Rectangle{
            id:homePointRect
            height: flightLiveDetailsRect.height * 0.3
            width: flightLiveDetailsRect.width * 0.2
            anchors.left: rollpitchyawValueRect.right
            anchors.leftMargin: flightLiveDetailsRect.width * 0.12
            anchors.top: currentAltitudeRect.bottom
            anchors.topMargin :  flightLiveDetailsRect.height * 0.27
            color: StyleGlobalConsts.getTransparentColor()
            Image {
                id : homePointImage
                width: vibrationValueRect.width * 0.6
                height: vibrationValueRect.height * 0.6
                anchors.verticalCenter: parent.verticalCenter
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "homeDist.png"
            }
            Label {
                id : homePointDistanceTextLabel
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                anchors.verticalCenter: parent.verticalCenter
                width: homePointRect.width * 0.65
                height: homePointRect.height * 0.5
                text: distFromHome.toFixed(3) + " " + altUnit
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: homePointImage.right
                anchors.leftMargin: homePointRect.width * 0.05
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                clip: true
            }
        }

        Rectangle {
            id: currentFlightModeRect
            height: flightLiveDetailsRect.height * 0.4
            width: flightLiveDetailsRect.width * 0.23
            color: StyleGlobalConsts.getTransparentColor()
            anchors.left: currentAltitudeRect.right
            anchors.leftMargin: coveredFlightDistanceRect.width * 1.2
            Image{
                id: currentFlightModeImage
                width: currentFlightModeRect.height * 0.4
                height: currentFlightModeRect.height * 0.4
                anchors.verticalCenter: parent.verticalCenter
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("asset") +  "mode.png"
            }
            AeroGCSComboBox {
                id: currentFlightModeText
                anchors.top: parent.top
                width: currentFlightModeRect.width  * 0.69
                height: currentFlightModeRect.height * 0.5
                indicatorHeight : currentFlightModeText.height * 0.45
                indicatorWidth : currentFlightModeText.height * 0.45
                model: UIUpdater.getCustomeModeList()
                ismodelData : true
                isHighlightedEnable: false
                borderColour: StyleGlobalConsts.getTransparentColor()
                anchors.left: currentFlightModeImage.right
                anchors.leftMargin: currentFlightModeRect.height * 0.1
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                focus: true
                setText: currentMode
                onSetTextChanged: {
                    currentFlightModeText.currentIndex =  Flightflyplanning.changeFlightModePopupIndex(currentMode)
                }
                onActivated: {
                    Flightflyplanning.changeFlightMode(currentFlightModeText.currentIndex)
                }
            }
            Label{
                id : flightArmedDisarmedStatus
                verticalAlignment: Text.AlignVCenter
                anchors.top: currentFlightModeText.bottom
                width: currentFlightModeRect.width * 0.65
                height: contentHeight
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: currentFlightModeImage.right
                anchors.leftMargin: currentFlightModeRect.height * 0.22
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                text: flightmode
            }
        }
        //Vibration Values
        Rectangle {
            id: vibrationValueRect
            height: flightLiveDetailsRect.height * 0.48
            width: flightLiveDetailsRect.width * 0.085
            color: StyleGlobalConsts.getTransparentColor()
            anchors.top: currentLocationRect.bottom
            anchors.topMargin: flightLiveDetailsRect.height * 0.12
            anchors.left: parent.left
            anchors.leftMargin : flightLiveDetailsRect.height * 0.07
            radius: flightLiveDetailsRect.radius
            Image{
                id: vibrationValueimage
                width: vibrationValueRect.height * 0.45
                height: vibrationValueRect.height * 0.45
                anchors.left: vibrationValueRect.left
                anchors.verticalCenter: parent.verticalCenter
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("asset") +  "vibrations.png"
            }
            Rectangle  {
                id: vibrationTextValueRect
                width: vibrationValueRect.height * 0.95
                height: parent.height
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: vibrationValueimage.right
                anchors.leftMargin: vibrationValueRect.height * 0.1
                color: StyleGlobalConsts.getTransparentColor()
                Text {
                    id: vibrationXText
                    enabled: false

                    color: StyleGlobalConsts.getTextPrimaryColor()
                    anchors.top: vibrationTextValueRect.top
                    width: parent.width
                    text: "X: " +vibrationX.toFixed(4)
                    anchors.left: vibrationTextValueRect.left
                    anchors.leftMargin: vibrationTextValueRect.width * 0.12
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize() * 0.97

                }
                Text {
                    id: vibrationYText
                    enabled: false
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Y: " +vibrationY.toFixed(4)
                    width: parent.width
                    anchors.left: vibrationTextValueRect.left
                    anchors.leftMargin: vibrationTextValueRect.width * 0.12
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize() * 0.97
                }
                Text {
                    id: vibrationZText
                    enabled: false
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    text: "Z: " +vibrationZ.toFixed(4)
                    anchors.bottom: parent.bottom
                    width: parent.width
                    anchors.left: vibrationTextValueRect.left
                    anchors.leftMargin: vibrationTextValueRect.width * 0.12
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize() * 0.97
                }
            }
        }

        Rectangle {
            id: rollpitchyawValueRect
            height: flightLiveDetailsRect.height * 0.48
            width: flightLiveDetailsRect.width * 0.085
            color: StyleGlobalConsts.getTransparentColor()
            anchors.left: vibrationValueRect.right
            anchors.leftMargin: flightLiveDetailsRect.width * 0.1
            anchors.top : gpsSatelliteRect.bottom
            anchors.topMargin :  flightLiveDetailsRect.height * 0.12
            radius: flightLiveDetailsRect.radius
            Image{
                id: rollpitchyawValueimage
                width: rollpitchyawValueRect.height * 0.5
                height: rollpitchyawValueRect.height * 0.6
                anchors.left: rollpitchyawValueRect.left
                anchors.verticalCenter: parent.verticalCenter
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("asset") +  "rPW.png"
            }
            Rectangle  {
                id: rollpitchyawTextValueRect
                width: rollpitchyawValueRect.height * 0.95
                height: parent.height
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: rollpitchyawValueimage.right
                anchors.leftMargin: rollpitchyawValueRect.height * 0.1
                color: StyleGlobalConsts.getTransparentColor()
                Text {
                    id: rollRText
                    enabled: false
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    text: "R: " +m_roll.toFixed(4)
                    anchors.top: rollpitchyawTextValueRect.top
                    width: parent.width
                    anchors.left: rollpitchyawTextValueRect.left
                    anchors.leftMargin: rollpitchyawTextValueRect.width * 0.12
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize() * 0.97
                }
                Text {
                    id: pitchPText
                    enabled: false
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    text: "P: " +m_pitch.toFixed(4)
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    anchors.left: rollpitchyawTextValueRect.left
                    anchors.leftMargin: rollpitchyawTextValueRect.width * 0.12
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize() * 0.97
                }
                Text {
                    id: yawYText
                    enabled: false
                    color: StyleGlobalConsts.getTextPrimaryColor()
                    anchors.bottom: parent.bottom
                    text: "Y: " +m_yaw.toFixed(4)
                    width: parent.width
                    anchors.left: rollpitchyawTextValueRect.left
                    anchors.leftMargin: rollpitchyawTextValueRect.width * 0.12
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize() * 0.97
                }
            }
        }

        Rectangle {
            id: coveredFlightTimeRect
            height: flightLiveDetailsRect.height * 0.4
            width: flightLiveDetailsRect.width * 0.2
            color: StyleGlobalConsts.getTransparentColor()
            anchors.left: currentAltitudeRect.right
            anchors.leftMargin: parent.width * 0.05
            anchors.top: flightLiveDetailsRect.top
            Image{
                id: coveredFlightTimeImage
                width: vibrationValueRect.height * 0.45
                height: vibrationValueRect.height * 0.4
                anchors.left: coveredFlightTimeRect.left
                anchors.leftMargin: coveredFlightTimeRect.height * 0.05
                anchors.verticalCenter: parent.verticalCenter
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source:  StyleGlobalConsts.getThemeAssetPath("asset") + "alarm-clock.png"
            }
            Label {
                id: coveredFlightTimeText
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                anchors.verticalCenter: parent.verticalCenter
                width: coveredFlightTimeRect.width * 0.65
                height: coveredFlightTimeRect.height * 0.5
                text: flightTime
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: coveredFlightTimeImage.right
                anchors.leftMargin: coveredFlightTimeRect.height * 0.01
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                clip: true
            }
        }


        Rectangle{
            id:rssiRect
            height: flightLiveDetailsRect.height * 0.4
            width: flightLiveDetailsRect.width * 0.2
            color: StyleGlobalConsts.getTransparentColor()
            anchors.left: homePointRect.left
            anchors.leftMargin: parent.width * 0.21
            anchors.top: coveredFlightTimeRect.bottom
            anchors.topMargin: flightLiveDetailsRect.height * 0.22

            //Added RSSI Value
            Text {
                id:rssiText
                enabled: false
                text:LocalStrings.getLocalTextValue("rssi")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                clip: true
            }
            Text {
                id:rssiValueText
                enabled: false
                text:LocalStrings.getLocalTextValue("singlezero")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                clip: true
                anchors.verticalCenter: rssiText.verticalCenter
                anchors.left: rssiText.right
                anchors.leftMargin: coveredFlightDistanceRect.height * 0.1
            }
        }

    }

    /*--------------------------------- Camera Rect -------------------------------------------*/
    Rectangle {
        id: videoRect
        radius: wdgetRadius
        anchors.top: attitudeWidget.bottom
        anchors.topMargin: (missionFlyWindow.height * 0.01)
        anchors.right: missonflyRect.right
        anchors.rightMargin: (missonflyRect.width * 0.01)
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        width: parent.width*0.18
        height: cameraView.currentState === 1 ?parent.width*0.12:parent.width*0.04
        opacity: cameraView.opacity
        clip: true
        state: attitudeWidget._isCollapsed ? "OFF" : "ON"
        CameraView{
            id : cameraView
            opacity: currentState === 1 ? 1 :0.7
            radiusW: wdgetRadius
        }
        states: [
            State {
                name: "ON"
                PropertyChanges { target: videoRect; width : missionFlyWindow.width*0.18 }
            },
            State {
                name: "OFF"
                PropertyChanges { target: videoRect; width:0}
            }
        ]

        transitions: [
            Transition {
                from: "ON"
                to: "OFF"
                NumberAnimation {
                    target: videoRect;
                    easing.type: Easing.Linear;
                    properties: "width";
                    duration: 250;
                }
            },
            Transition {
                from: "OFF"
                to: "ON"
                NumberAnimation {
                    target: videoRect;
                    easing.type: Easing.Linear;
                    properties: "width";
                    duration: 250;
                }
            }
        ]
    }

    /*--------------------------------- Home to current waypoint distance Rect -------------------------------------------*/
    Rectangle {
        id: distbutton
        width: gimbalSettingsRect.height*0.23
        height: width
        anchors.horizontalCenter: distRect.horizontalCenter
        anchors.top: distRect.bottom
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        anchors.topMargin: gimbalSettingsRect.height * 2
        radius: width/2
        state: "ON"
        states: [
            State {
                name: "ON"
                PropertyChanges { target: distbutton; anchors.topMargin : distRect.height*0.08 }
                PropertyChanges { target: distbutton; anchors.top : distRect.bottom }
                PropertyChanges { target: distRect; anchors.topMargin : missionFlyWindow.height * 0.025}
                PropertyChanges { target: distRect; anchors.top : missonflyRect.top }
            },
            State {
                name: "OFF"
                PropertyChanges { target: distbutton; anchors.topMargin : distRect.height*0.45 }
                PropertyChanges { target: distbutton; anchors.top : missonflyRect.top }
                PropertyChanges { target: distRect; anchors.topMargin : distRect.height*0.47}
                PropertyChanges { target: distRect; anchors.top : missonflyRect.top }
            }
        ]
        Image {
            id : buttonDistImage
            width: parent.width*0.58
            height: parent.height * 0.8
            anchors.centerIn: parent
            mipmap: true
            fillMode: Image.PreserveAspectFit
            source: StyleGlobalConsts.getThemeAssetPath("asset") + "up.png"
        }

        MouseArea {
            anchors.fill: parent
            onPressed:
            {
                console.log("Button Pressed distance", distRect.state)
                if( distRect.state === "ON")
                {
                    distbutton.anchors.topMargin = 0

                    buttonDistImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "down.png"
                    distRect.state = "OFF"
                }
                else if(distRect.state === "OFF")
                {
                    distbutton.anchors.topMargin = (missionFlyWindow.height * 0.025)

                    buttonDistImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "up.png"
                    distRect.state = "ON"
                }
            }
        }

    }
    Rectangle {
        id: distRect
        visible: false
        state: "ON"
        clip: true
        width:parent.width * 0.1
        height: parent.height * 0.07
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        radius: StyleGlobalConsts.getDropshadowRadius()
        anchors.horizontalCenter: missonflyRect.horizontalCenter
        anchors.top: flyActionRect.bottom
        anchors.topMargin: (flyActionRect.height * 0.6)
        Rectangle{
            id:homePointRect1
            visible: false
            width:parent.width * 0.49
            height: parent.height
            color: StyleGlobalConsts.getBackgroundSecondaryColor()
            radius: StyleGlobalConsts.getDropshadowRadius()
            anchors.left: parent.left
            Image {
                id : homePointImage1
                width: parent.width*0.3
                height: parent.height * 0.58
                anchors.left: parent.left
                anchors.leftMargin: homePointRect1.height*0.08
                anchors.verticalCenter: parent.verticalCenter
                mipmap: true
                fillMode: Image.PreserveAspectFit
                opacity: 1.0
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "homeDist.png"
            }
            Label {
                id : homePointDistanceTextLabel1
                anchors.left: homePointImage.right
                anchors.leftMargin: distRect.height*0.08
                anchors.top: homePointRect1.top
                anchors.topMargin: homePointRect1.height*0.15
                text: distFromHome.toFixed(3) + " " + altUnit
                font.pixelSize: StyleGlobalConsts.getButtonPixelSize() * 1.15
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
        }
        Rectangle{
            id : dividerRectangle
            width: 1
            height: parent.height * 0.8
            radius: 2
            color:"#3c3c3c"
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: homePointRect1.right
        }
        Rectangle{
            id:wayPointRect
            width:parent.width * 0.49
            height: parent.height
            color: StyleGlobalConsts.getBackgroundSecondaryColor()
            radius: StyleGlobalConsts.getDropshadowRadius()
            anchors.right:  parent.right
            Image {
                id : wayPointImage
                width: parent.width*0.3
                height: parent.height * 0.54
                anchors.left: dividerRectangle.right
                anchors.leftMargin: distRect.height*0.08
                anchors.verticalCenter: parent.verticalCenter
                mipmap: true
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "dist.png"
            }
            Label {
                id : wayPointDistTextLabel
                anchors.left: wayPointImage.right
                anchors.leftMargin: wayPointRect.height*0.08
                anchors.top: wayPointRect.top
                anchors.topMargin: wayPointRect.height*0.15
                text: distFromCurrent.toFixed(3) + " m"
                font.pixelSize: StyleGlobalConsts.getButtonPixelSize() * 1.15
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                color: StyleGlobalConsts.getTextPrimaryColor()
            }

        }

        states: [
            State {
                name: "ON"
                PropertyChanges { target: distRect; height:parent.height * 0.07}
                PropertyChanges { target: homePointImage1; opacity: 1.0 }
                PropertyChanges { target: homePointDistanceTextLabel1; opacity: 1.0 }
                PropertyChanges { target: wayPointImage; opacity: 1.0 }
                PropertyChanges { target: wayPointDistTextLabel; opacity: 1.0 }
            },
            State {
                name: "OFF"
                PropertyChanges { target: distRect; height:0}
                PropertyChanges { target: homePointImage1; opacity: 0 }
                PropertyChanges { target: homePointDistanceTextLabel1; opacity: 0 }
                PropertyChanges { target: wayPointImage; opacity: 0 }
                PropertyChanges { target: wayPointDistTextLabel; opacity: 0 }
            }
        ]

        transitions: [
            Transition {
                from: "ON"
                to: "OFF"
                NumberAnimation {
                    target: distRect;
                    easing.type: Easing.Linear;
                    properties: "height";
                    duration: 250;
                }
            },
            Transition {
                from: "OFF"
                to: "ON"
                NumberAnimation {
                    target: distRect;
                    easing.type: Easing.Linear;
                    properties: "height";
                    duration: 250;
                }
            }
        ]
    }
    /*--------------------------------- Gimbal Roll Pitch Yaw slider ---------------------------------------------*/

    Rectangle {
        id: button
        width: gimbalSettingsRect.height*0.23
        height: width
        anchors.right: gimbalSettingsRect.left
        anchors.top: gimbalSettingsRect.top
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        anchors.rightMargin: gimbalSettingsRect.height * 0.14
        anchors.topMargin: (missionFlyWindow.height * 0.025)
        radius: width/2
        state: attitudeWidget._isCollapsed ? "OFF" : "ON"

        states: [
            State {
                name: "ON"
                PropertyChanges { target: button; anchors.topMargin : gimbalSettingsRect.height*0.08 }
                PropertyChanges { target: button; anchors.top : gimbalSettingsRect.top }
                PropertyChanges { target: gimbalSettingsRect; anchors.topMargin : missionFlyWindow.height * 0.025}
                PropertyChanges { target: gimbalSettingsRect; anchors.top : videoRect.bottom }
            },
            State {
                name: "OFF"
                PropertyChanges { target: button; anchors.topMargin : gimbalSettingsRect.height*0.56 }
                PropertyChanges { target: button; anchors.top : missonflyRect.top }
                PropertyChanges { target: gimbalSettingsRect; anchors.topMargin : gimbalSettingsRect.height*0.47}
                PropertyChanges { target: gimbalSettingsRect; anchors.top : missonflyRect.top }
            }
        ]
        Image {
            id : buttonImage
            width: parent.width*0.58
            height: parent.height * 0.8
            anchors.centerIn: parent
            mipmap: true
            fillMode: Image.PreserveAspectFit
            source: StyleGlobalConsts.getThemeAssetPath("asset") + "next.png"
        }

        MouseArea {
            anchors.fill: parent
            onPressed:
            {
                console.log("Buttone Pressed Gimbal", gimbalSettingsRect.state)
                if( gimbalSettingsRect.state === "ON")
                {
                    button.anchors.rightMargin = gimbalSettingsRect.height * 0
                    gimbalGCSlLabel.opacity = 0
                    buttonImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "previous.png"
                    gimbalSettingsRect.state = "OFF"
                }
                else if(gimbalSettingsRect.state === "OFF")
                {
                    button.anchors.rightMargin = gimbalSettingsRect.height * 0.1
                    gimbalGCSlLabel.opacity = 1.0
                    buttonImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "next.png"
                    gimbalSettingsRect.state = "ON"
                }
            }
        }

    }

    Rectangle{
        state: "ON"
        id:gimbalSettingsRect
        width: videoRect.width
        height:  videoRect.currentState === 1 ? parent.width*0.09:parent.width*0.095
        anchors.right: missionFlyWindow.right
        anchors.rightMargin: missionFlyWindow.width*0.01
        anchors.top: attitudeWidget.bottom
        anchors.topMargin: cameraView.height*0.1
        radius: width * 0.035
        color: StyleGlobalConsts.getBackgroundSecondaryColor()

        states: [
            State {
                name: "ON"
                PropertyChanges { target: gimbalSettingsRect; width : StyleGlobalConsts.windowWidth() * 0.18 }
                PropertyChanges { target:  gimballLabel ; opacity :1.0}
                PropertyChanges { target:  gimbalRClLabel; opacity : 1.0}
                PropertyChanges { target:  gimbalGCSlLabel ; opacity : 1.0}
                PropertyChanges { target:  gimbalSwitch ; opacity : 1.0}
                PropertyChanges { target:  gcsYawSlider ; visible:true}
                PropertyChanges { target:  gcsPitchSlider ; visible:true}
                PropertyChanges { target:  rcYawLabel ; visible:true}
                PropertyChanges { target:  rcPitchLabel ; visible:true}

            },
            State {
                name: "OFF"
                PropertyChanges { target: gimbalSettingsRect; width:0}
                PropertyChanges { target:  gimballLabel ; opacity:0}
                PropertyChanges { target:  gimbalRClLabel; opacity:0}
                PropertyChanges { target:  gimbalGCSlLabel ; opacity:0}
                PropertyChanges { target:  gimbalSwitch ; opacity:0}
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
                    target: gimbalSettingsRect;
                    easing.type: Easing.Linear;
                    properties: "width";
                    duration: 250;
                }
            },
            Transition {
                from: "OFF"
                to: "ON"
                NumberAnimation{
                    target: gimbalSettingsRect
                    easing.type: Easing.Linear;
                    properties: "width";
                    duration: 250;

                }
            }
        ]

        Label {
            id : gimballLabel
            anchors.left: gimbalSettingsRect.left
            anchors.leftMargin: gimbalSettingsRect.width*0.06
            anchors.top: gimbalSettingsRect.top
            anchors.topMargin: gimbalSettingsRect.height*0.08
            text: LocalStrings.getLocalTextValue("gimbalLabel")
            font.pixelSize: StyleGlobalConsts.getButtonPixelSize() * 0.9
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextPrimaryColor()
        }

        Label {
            id : gimbalRClLabel
            anchors.right: gimbalSwitch.left
            anchors.rightMargin: StyleGlobalConsts.getButtonPixelSize() *0.1
            anchors.top: gimbalSettingsRect.top
            anchors.topMargin: gimbalSettingsRect.height*0.09
            text: LocalStrings.getLocalTextValue("rc")
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize() * 0.8
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextPrimaryColor()
        }

        GCSSwitch{
            id: gimbalSwitch
            anchors.right: gimbalGCSlLabel.left
            anchors.rightMargin: StyleGlobalConsts.getButtonPixelSize() *0.05
            anchors.verticalCenter: gimbalRClLabel.verticalCenter
            onCheckedChanged: {
                if(gimbalSwitch.checked === true){
                    gimbalSettingsSwitch = true
                    gcsYawSlider.enabled = true
                    gcsPitchSlider.enabled = true
                }
                else{
                    gimbalSettingsSwitch = false
                    gcsYawSlider.enabled = false
                    gcsPitchSlider.enabled = false
                }
            }
        }

        Label {
            id : gimbalGCSlLabel
            anchors.right: gimbalSettingsRect.right
            anchors.rightMargin: gimbalSettingsRect.width * 0.05
            anchors.top: gimbalSettingsRect.top
            anchors.topMargin: gimbalSettingsRect.height*0.09
            text: LocalStrings.getLocalTextValue("gcs")
            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize() * 0.8
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextPrimaryColor()
        }

        Label{
            id : rcRollLabel
            visible: false //to hide roll
            anchors.verticalCenter: gcsRollslider.verticalCenter
            anchors.left: gimbalSettingsRect.left
            anchors.leftMargin: gimbalSettingsRect.width*0.08
            text: LocalStrings.getLocalTextValue("roll")
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTextPrimaryColor()
        }

        GCSSlider{
            id:gcsRollslider
            visible: false //to hide roll
            from: CameraGimbleController.getRollMinServoPwmLimit()
            to: CameraGimbleController.getRollMaxServoPwmLimit()
            width: gimbalSettingsRect.width*0.6
            anchors.right:  gimbalSettingsRect.right
            anchors.rightMargin: gimbalSettingsRect.width*0.10
            anchors.top: gimbalSettingsRect.top
            anchors.topMargin: gimbalSettingsRect.height*0.3
            gcsSliderHeight: StyleGlobalConsts.getRectHeight() * 0.015
            gcsSliderHandleWidth : gimbalSettingsRect.width*0.01
            gcsSliderHandleHeight : gimbalSettingsRect.height*0.01
        }

        Label{
            id : rcPitchLabel
            text: LocalStrings.getLocalTextValue("pitch")
            anchors.left: gimbalSettingsRect.left
            anchors.leftMargin: gimbalSettingsRect.width*0.08
            anchors.verticalCenter: gcsPitchSlider.verticalCenter
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color: StyleGlobalConsts.getTextPrimaryColor()
        }

        GCSSlider{
            id: gcsPitchSlider
            from: CameraGimbleController.getTiltMinServoPwmLimit()
            to: CameraGimbleController.getTiltMaxServoPwmLimit()
            anchors.right:  gimbalSettingsRect.right
            anchors.rightMargin: gimbalSettingsRect.width*0.10
            anchors.top: gimbalSettingsRect.top
            anchors.topMargin: gimbalSettingsRect.height*0.4
            width: gimbalSettingsRect.width*0.6
            gcsSliderHeight: StyleGlobalConsts.getRectHeight() * 0.015
            gcsSliderHandleWidth : gimbalSettingsRect.width*0.01
            gcsSliderHandleHeight : gimbalSettingsRect.height*0.01
            onValueChanged: {
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle"))
                {
                    if(MySerialPort.isSerialPortOpen() === true && gimbalSettingsSwitch === true)
                    {
                        if(CameraGimbalSettings.getCameraGimbalYawPWM() >= 800 && CameraGimbalSettings.getCameraGimbalPitchPWM() >= 800 &&  CameraGimbalSettings.getCameraGimbalRollPWM() >= 800){
                            if(CameraGimbalSettings.getCameraGimbalYawPWM() <= 2500 && CameraGimbalSettings.getCameraGimbalPitchPWM() <= 2500 &&  CameraGimbalSettings.getCameraGimbalRollPWM() <= 2500){
                                CameraGimbalSettings.setCameraGimbalRollPitchYawValue(gcsRollslider.value,
                                                                                      gcsPitchSlider.value,
                                                                                      gcsYawSlider.value)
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
            anchors.left: gimbalSettingsRect.left
            anchors.leftMargin: gimbalSettingsRect.width*0.08
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
            color: StyleGlobalConsts.getTextPrimaryColor()
        }

        GCSSlider{
            id: gcsYawSlider
            from: CameraGimbleController.getPanMinServoPwmLimit()
            to: CameraGimbleController.getPanMaxServoPwmLimit()
            gcsSliderHeight: StyleGlobalConsts.getRectHeight() * 0.015
            gcsSliderHandleWidth : gimbalSettingsRect.width*0.01
            gcsSliderHandleHeight : gimbalSettingsRect.height*0.01
            anchors.right:  gimbalSettingsRect.right
            anchors.rightMargin: gimbalSettingsRect.width*0.10
            anchors.top: gimbalSettingsRect.top
            anchors.topMargin: gimbalSettingsRect.height*0.7
            width: gimbalSettingsRect.width*0.6
            onValueChanged: {
                if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle"))
                {
                    if(MySerialPort.isSerialPortOpen() === true && gimbalSettingsSwitch === true)
                    {
                        if(CameraGimbalSettings.getCameraGimbalYawPWM() >= 800 && CameraGimbalSettings.getCameraGimbalPitchPWM() >= 800 &&  CameraGimbalSettings.getCameraGimbalRollPWM() >= 800){
                            if(CameraGimbalSettings.getCameraGimbalYawPWM() <= 2500 && CameraGimbalSettings.getCameraGimbalPitchPWM() <= 2500 &&  CameraGimbalSettings.getCameraGimbalRollPWM() <= 2500){
                                console.log("gcsYawSlider value from slider-----------------------", gcsYawSlider.value, gcsYawSlider.value)
                                CameraGimbalSettings.setCameraGimbalRollPitchYawValue(gcsRollslider.value,
                                                                                      gcsPitchSlider.value,
                                                                                      gcsYawSlider.value)
                            }
                        }
                    }
                }
            }
        }
    }


    /*-------------------------- Camera button --------------------------------*/
    RoundButton{
        id : cameraButton
        visible: false
        width: StyleGlobalConsts.defaultButtonWidth()
        height: StyleGlobalConsts.defaultButtonHeight()
        radius: StyleGlobalConsts.defaultButtonRadius()
        anchors.right: missonflyRect.right
        anchors.rightMargin: missonflyRect.height * 0.15
        anchors.bottom:  parent.bottom
        anchors.bottomMargin: missonflyRect.height * 0.1
        palette {
            button: StyleGlobalConsts.getThemeColor()
        }
        Text{
            id: cameraButtonText
            text:  LocalStrings.getLocalTextValue("cam")
            color: StyleGlobalConsts.getSolidButtonTextColor()
            font.pixelSize: StyleGlobalConsts.getButtonPixelSize()
            font.weight: "DemiBold"
            anchors.centerIn: cameraButton
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        }
        onClicked: { // cameraController.sendCameraStartVideoCap()
            // cameraController.sendCameraTriggNowMsg()
            //  cameraController.sendCameraCaptureStatusRequest()
        }
    }


    //    Timer{
    //        id: batterySafeRTLTimer
    //        interval: 1000
    //        running: false
    //        repeat: true
    //        onTriggered: {
    //            batterySafeRTLCounter++
    //            BatterySafeRTL.getCurrentBatteryVoltageData(batterySafeRTLCounter);
    //        }
    //    }

    Timer{
        id: completedPathTimer
        interval: 1000
        running: false
        repeat: true
        onTriggered: {
            takeoff_check = true
            timeTakenByFlight =   FlightStatestics.getTimeStampSec(0) -  filghtStartTimeStamp
            var coordinate = QtPositioning.coordinate(currentLatitude.toFixed(7),currentLongitude.toFixed(7))
            pathController.addCompletedPathGeoCoordinates(coordinate)
            var sourceCordinate
            sourceCordinate =  QtPositioning.coordinate(homeLatitude,homeLongitude )

            var destCordinate
            destCordinate = QtPositioning.coordinate(currentLatitude.toFixed(6),
                                                     currentLongitude.toFixed(6))
            distFromHome = MissionHelper.calcDistanceBetweenTwoWaypoint(sourceCordinate, destCordinate)

            if(altUnit === "fts")
                distFromHome = SettingsHandler.convertMetersIntoFeets(altUnit,distFromHome)

            if(MySerialPort.isSerialPortOpen() === true){
                flightTime = FlightStatestics.getFlightCoveredTime(timeTakenByFlight)
            }
            flightCoveredDistance = FlightStatestics.getFlightCoveredDistance(timeTakenByFlight).toFixed(2)
            SettingsHandler.setCoveredDistance(flightCoveredDistance)
            coveredFlightDistanceText.text = flightCoveredDistance + " " + flightAltitudeUnit.text
            coveredFlightTimeText.text = flightTime

            MavlinkAdapter.checkCurrentFlightModeToResumePlan()
        }
    }

    Timer{
        id: delayTakeoff
        interval: 6000
        running: false
        repeat: false
        onTriggered: {
            delayTakeoff.stop()
            guidedToLoiterTimer.start()
            Flightflyplanning.changeFlightMode(5)
        }
    }

    Timer{
        id: guidedToLoiterTimer
        interval: 2000
        running: false
        repeat: false
        onTriggered: {
            Flightflyplanning.sendTakeOff(m_Altitude);
            guidedToLoiterTimer.stop()
            FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
            Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
        }
    }

    /*---------------------------- Error message display Rectangle------------------------------*/
    Rectangle{
        id: latestErrorMessage
        width:flightLiveDetailsRect.width
        height:errorMsgRect.height * 0.43
        anchors.bottom : flightLiveDetailsRect.top
        anchors.bottomMargin :  missionWaypointRect.height * 0.01
        anchors.left: flyActionRect.left
        anchors.leftMargin: (flyActionRect.width  * 1.2)
        color: StyleGlobalConsts.getBackgroundSecondaryColor()
        radius:height * 0.2
        Rectangle{
            id:latestMessageInnerRect
            width:latestErrorMessage.width
            height:latestErrorMessage.height
            radius:height * 0.5
            color: StyleGlobalConsts.getBackgroundSecondaryColor()
            Rectangle{
                id:latestErrorMessageTimestamp
                width:parent.width * 0.17
                height: parent.height
                anchors.left: latesterrorMessage.right
                anchors.leftMargin: parent.width * 0.03
                radius:height * 0.5
                color: StyleGlobalConsts.getBackgroundSecondaryColor()
                Text {
                    id: latesttimestamp
                    enabled: false
                    width: latestErrorMessageTimestamp.width
                    height: latestErrorMessageTimestamp.height
                    color: "green"
                    font.bold: true
                    anchors.left: latestErrorMessageTimestamp.left
                    anchors.leftMargin: latestErrorMessageTimestamp.height-50
                    anchors.top: latestErrorMessageTimestamp.top
                    anchors.topMargin: latestErrorMessageTimestamp.height * 0.2
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize() * 0.8
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    verticalAlignment: latestErrorMessageTimestamp.AlignVCenter
                    text: {
                        if(newErrorMessage)
                            var msgStr = newErrorMessage.split("_")[1]
                        if((msgStr).includes("PreArm") || (msgStr).includes("failsafe") || (msgStr).includes("Failsafe") || (msgStr).includes("Breached"))
                            latesttName.color = "red"
                        else
                            latesttName.color = "green"
                        return (msgStr.length >1) ? msgStr : ""
                    }
                }
            }
            Rectangle{
                id: latesterrorMessage
                width:parent.width * 0.67
                height: parent.height
                anchors.left:parent.left
                radius:height * 0.5
                color: StyleGlobalConsts.getBackgroundSecondaryColor()
                Text {
                    id: latesttName
                    enabled: false
                    width: latestErrorMessageTimestamp.width
                    height: latesterrorMessage.height
                    anchors.left: latesterrorMessage.left
                    anchors.leftMargin: latesterrorMessage.height * 0.7
                    color: "green"
                    font.bold: true
                    anchors.top: latesterrorMessage.top
                    anchors.topMargin: latesterrorMessage.height * 0.2
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize() * 0.8
                    text: {
                        if(newErrorMessage)
                            var msgStr = newErrorMessage.split("_")[0]
                        if((msgStr).includes("PreArm") || (msgStr).includes("failsafe") || (msgStr).includes("Failsafe") || (msgStr).includes("Breached"))
                            latesttName.color = "red"
                        else
                            latesttName.color = "green"
                        return (msgStr.length >1) ? msgStr : ""
                    }
                }

            }
            Rectangle{
                id: listButton
                width:parent.width * 0.035
                height: parent.height
                anchors.left: latestErrorMessageTimestamp.right
                anchors.leftMargin: parent.width * 0.05
                radius:height * 0.5
                color: StyleGlobalConsts.getBackgroundSecondaryColor()
                Image {
                    id : buttonListImage
                    width: listButton.width * 0.55
                    height: listButton.height * 0.8
                    anchors.centerIn: parent
                    mipmap: true
                    fillMode: Image.PreserveAspectFit
                    source: StyleGlobalConsts.getThemeAssetPath("asset") + "up.png"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked:
                    {
                        if( errorMsgRect.visible  == false)
                        {
                            errorMsgRect.visible = true
                            width: missionWaypointRect.width * 0
                            height: missionWaypointRect.height * 0
                            buttonListImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "up.png"
                        }
                        else if(errorMsgRect.visible  == true)
                        {
                            errorMsgRect.visible = false
                            width: missionWaypointRect.width * 0.4
                            height: missionWaypointRect.height * 0.08
                            buttonListImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "down.png"
                        }
                    }
                }

            }
        }
    }

    Rectangle{
        id: errorMsgRect
        visible: false
        radius:height * 0.12
        width: flightLiveDetailsRect.width * 1
        height: missionWaypointRect.height * 0.1
        anchors.bottom: latestErrorMessage.top
        anchors.bottomMargin: latestErrorMessage.height * 0.2
        anchors.left: flyActionRect.left
        anchors.leftMargin: (flyActionRect.width  * 1.2)
        color: StyleGlobalConsts.getBackgroundSecondaryColor()

        Component {
            id: errorMessageDelegate
            Rectangle{
                id:errorMessageInnerRect
                width:errorMsgRect.width * 0.8
                height:errorMsgRect.height * 0.34
                anchors.centerIn: errorMsgRect.Center
                color: StyleGlobalConsts.getBackgroundSecondaryColor()
                radius:height * 0.2
                Rectangle{
                    id:errorMessage
                    width:parent.width * 0.7
                    height: parent.height
                    anchors.left:parent.left
                    anchors.leftMargin: errorMessageInnerRect.width * 0.03
                    color: StyleGlobalConsts.getBackgroundSecondaryColor()
                    Text {
                        id: tName
                        enabled: false
                        width: errorMessage.width
                        height: errorMessage.height
                        anchors.top: errorMessage.top
                        anchors.topMargin: errorMessage.height * 0.1
                        anchors.left: errorMessage.left
                        text: model.modelData.split("_")[0]
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }
                Rectangle{
                    id:errorMessageTimestamp
                    width:parent.width * 0.2
                    height: parent.height
                    anchors.left: errorMessage.right
                    anchors.leftMargin: errorMessage.width * 0.18
                    color: StyleGlobalConsts.getBackgroundSecondaryColor()
                    radius:height * 0.2
                    Text {
                        id: timestamp
                        enabled: false
                        width: errorMessageTimestamp.width
                        height: errorMessageTimestamp.height
                        anchors.top: errorMessageTimestamp.top
                        anchors.left: errorMessageTimestamp.left
                        anchors.leftMargin: errorMessageTimestamp.width * 0.28
                        anchors.topMargin: errorMessageTimestamp.height * 0.1
                        text: model.modelData.split("_")[1]
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }
            }
        }

        ListView {
            id:listview
            clip: true
            anchors.fill: parent
            anchors.left:parent.left
            anchors.leftMargin: parent.height * 0.2
            model: errorMessages
            delegate: errorMessageDelegate
            ScrollBar.vertical: ScrollBar {}
        }
    }



}
