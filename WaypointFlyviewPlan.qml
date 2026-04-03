import QtQuick 2.14
import QtQuick.Window 2.14
import QtQuick.Controls 2.14
import QtQuick.Controls.Styles 1.4
import QtQuick.Layouts 1.1
import QtLocation 5.14
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.3
import QtQuick.Controls 2.4
import QtCharts 2.0
import QtQuick.Dialogs 1.2
import QtQuick.Controls.Material 2.2
import ProjectStructureLib 1.0
import SelectPlanBackendLib 1.0
import UIUpdaterLib 1.0
import SettingsHandlerLib 1.0
import FlightflyplanningLib 1.0
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import FileOpenWrapperLib 1.0
import MissionStatisticsLib 1.0
import VerticalPlanGenerationLib 1.0
import SerialPortLib 1.0
import FlightNotificationsLib 1.0
import FileManagerLib 1.0
import MavlinkAdapterLib 1.0
import MavRallyLib 1.0
import VehicleTypeManagerLib 1.0
import GPSUpdateLib 1.0
import TerrainSettingsLib 1.0
import GeoJsonerLib 1.0
import FlightStatesticsLib 1.0
import HandleMavlinkResponseLib 1.0
import CameraTriggerControllerLib 1.0
import MainWindowGlobalContextLib 1.0
import safetyLib 1.0
import AudioModuleLib 1.0
import CameraGimbleControllerLib 1.0
import CameraGimbalSettingsLib 1.0
import MissionHelperLib 1.0
import SrtFileLib 1.0
import VideoManagerLib 1.0
import RegionOfInterestLib 1.0
import ImgTrackingLib 1.0
import NoflyZoneDatabaseLib 1.0
import AeroMapEngineControllerLib   1.0
import LiveTrackerLib 1.0
import GCSLogsLib 1.0
import ReadDatabaseLib 1.0
import CoordinateConverterLib 1.0
import "VideoStreaming"
import "GenericComp"
import "MissionManager/MissionDelegate"
import "MissionManager/Mission/MapPlugin"
import "MissionManager/Mission"
import "ProjectModule"
import "MissionManager/Mission/MissionUpload"
import "geoShapes"
import "OfflineMaps"


Rectangle {
    id : waypointaListWindow
    objectName: LocalStrings.getLocalTextValue("navbarFLyViewTitle")
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property string t: LocalStrings.getLocalTextValue("flyView")
    property double verticalPlanAlt
    property var lastCoord
    property var  m_listView : listView
    property var homeCordinate : QtPositioning.coordinate(19.906166, 73.824265)
    property string m_cameraDimentionUnit : "mm"
    property double m_takeOffAltitude: 15
    property double m_landAltitude:15
    property double wpRadiusParamValue:5
    property var roiCoord : QtPositioning.coordinate(0,0)
    property int rallyPointIndex: 0
    property var cameraConfigArray: []
    property bool isFenceDragEnable: false
    property double m_gimbleRoll: 0.0
    property double m_gimblePitch: 0.0
    property double m_gimbleYaw: 0.0
    property double flightAltitude: 1.0
    property double flightSpeed: 1.0
    property double flightAltitudeValue: 10
    property var landAltCoord: QtPositioning.coordinate(0,0)
    property var takeEntryptCoord: QtPositioning.coordinate(0,0)
    property int showCircle : 0
    property bool isLandAltMarkerDragged: false
    property bool isTakeoffEntryPointDragged: false
    property bool liveTrackingSwitch : false
    property bool editEnabled : true
    property int compassHeadingAngle : UIUpdater.vfrHeading
    property double currentLatitude : UIUpdater.lat
    property double currentLongitude : UIUpdater.lon
    property double currentAltitude : UIUpdater.alt
    property double currentFlyAltitude : FlightStatestics.currMissionAltitude
    property  int currentMissionType : SettingsHandler.currentMissionType
    property double homeLatitude : SettingsHandler.homeLatitude
    property double homeLongitude : SettingsHandler.homeLongitude
    property double homeAltitude : SettingsHandler.homeAltitude
    property string  speedUnit: SettingsHandler.currentSpeedUnit
    property string  altUnit: SettingsHandler.currentAltUnit
    property string  areaUnit: SettingsHandler.currentAreaUnit
    property var noOfWaypoints
    property bool waypointDetailsFlag: true
    property bool waypointFenceRadiusFlag: false
    property bool isFenceEnabled : false
    property bool isWaypointTextBoxVisible: true
    property bool isVtolPointVisible: false

    property double minFenceValue: 0
    property double maxFenceValue: 0
    //......NewFlyview.....//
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
    property string markerLL: "(NA,NA)"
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
    property bool missionStartFlag: false
    property real wdgetRadius : waypointaListWindow.height * 0.01
    property int  isLogFile: 1
    property double distFromHome: 0
    property double distFromCurrent: 0
    property int listIndex: 0
    property bool vehicleArmStatus: false
    property double vibrationX : UIUpdater.vibe_x
    property double vibrationY : UIUpdater.vibe_y
    property double vibrationZ : UIUpdater.vibe_z
    property var coords :QtPositioning.coordinate(0,0)
    property double currentVelocity : UIUpdater.velocity
    property double m_roll_angle : UIUpdater.rollAngleValue
    property double m_pitch_angle : UIUpdater.pitchAngleValue
    property double m_yaw_angle : UIUpdater.yawAngleValue
    property double m_roll : UIUpdater.rollValue
    property double m_pitch : UIUpdater.pitchValue
    property double m_yaw : UIUpdater.yawValue
    property int gpsSatelites : UIUpdater.satelliteVisible
    property double m_batteryStatus : UIUpdater.sysBatteryVoltage
    property double m_currentValue : UIUpdater.batteryCurrent
    property string flightmode: UIUpdater.vehicleArmingStatus
    property string currentMode: UIUpdater.knownMode
    property string droneId : MySerialPort.droneIdProperty
    property double battVolt : UIUpdater.batteryVoltage
    property var manualHomeCoord : QtPositioning.coordinate(0,0)
    property  var errorMessages: HandleMavlinkResponse.errorMessagesList
    property string newErrorMessage: HandleMavlinkResponse.m_errorMessage
    property bool _simplePhotoCaptureIsIdle: true
    property bool liveStreamFlag: false
    signal sendPop()
    property bool vectorMap: true
    property bool googleMapShow: true
    property bool vehicleupdate: false
    property bool tiffDataMap: true
    property var selectedRasterMap
    property var selectedVectorMap
    property var selectedBaseMap
    property var mapEngineManager: AeroMapEngineController
    property int mapItemZidx : aeroGCSMap1.z + 1
    property var baseSupportedMaps: []
    property double currHeadAngle : UIUpdater.headAngle
    property double activeHeadAngle : MySerialPort.headAngle
    property double desiredHeadAngle : MySerialPort.desiredHeadAngle
    property bool isSerialPortOpen : MySerialPort.isPortOpen
    property var pathlineListData:[];
    // property var nearbyZones: []
    property real latitude
    property real longitude
    property string mgrsString: ""
     property bool gridEnbl: true
    ListModel {
        id: markerModel
    }
    ComponentGrouping{
        id : componentGrouping
    }

    MapSelectCombobox{
        id: mapSelectComp
    }

    NoflyZoneDatabase{
        id: noflyObj
    }

    ReadDatabase
    {
        id: readData
    }


    onFocusChanged:{
        if (focus && getCurrentViewName() ===  LocalStrings.getLocalTextValue("navbarFLyViewTitle"))
        {
            waypointFlyViewFocus()
            noflyObj.populateModel()
        }
    }

    Connections{
        target: MissionHelper
        onFootprintDataChangedMarker:{
            mapRectItem.model = 0
            mapRectItem.model = RectList
        }
    }

    Connections{
        target: MySerialPort
        onParamDownloadSuccessfully:{
            waypointFlyViewFocus()
        }
    }

    Connections{
        target: UIUpdater
        onGpsDataChanged:{
            if((UIUpdater.getGPSLatitudeValue() === 00 || UIUpdater.getGPSLongitudeValue() === 00)){
                aeroGCSMap.center =  QtPositioning.coordinate(19.9488493,73.8665468)
                homeLocMarker.coordinate =  SettingsHandler.homeLatLong()
                takeOffMarker.coordinate = SettingsHandler.homeLatLong()
            }
            else{
                MissionHelper.getImageBB()
                if(!isVehicleupdate){
                    aeroGCSMap.center = vehicleArmStatus ? SettingsHandler.homeLatLong() : QtPositioning.coordinate(UIUpdater.lat,UIUpdater.lon)
                    isVehicleupdate = true
                }
                if(!vehicleupdate){
                    clearExistingMission()
                    loadTakeOffPath()
                    loadLandPath()
                    homeToFirstWpPath()
                    vehicleupdate = true
                }

                if(mapCentrebtn.homloc){
                    aeroGCSMap.center =  QtPositioning.coordinate(UIUpdater.lat,UIUpdater.lon)
                }
                homeLocMarker.coordinate = vehicleArmStatus ? SettingsHandler.homeLatLong() : QtPositioning.coordinate(currentLatitude,currentLongitude,currentFlyAltitude)
                takeOffMarker.coordinate = vehicleArmStatus ? SettingsHandler.homeLatLong() : QtPositioning.coordinate(currentLatitude,currentLongitude,currentFlyAltitude)
                var  currcoordinate1 = QtPositioning.coordinate(currentLatitude,currentLongitude,currentAltitude)
                Lists.checkMylistIsEmpty(currcoordinate1, flightAltitudeRect.textBoxText,flightSpeedRect.textBoxText, "",editGimblePitch.text,editGimbleYaw.text,editGimbleRoll.text,editHoverTime.text,"0",cameraActionStatus,objectDropStatus);

                if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadCopter"))
                {
                    showCircle = false
                    missionCircle.visible = showCircle
                }
                else{
                    if(VehicleTypeManager.getWPRadius() === 0){
                        showCircle = false
                        missionCircle.visible = showCircle
                    }
                    else{
                        showCircle = true
                        missionCircle.visible = showCircle
                    }
                }
            }
        }
    }

    Connections{
        target:VehicleTypeManager
        onVehicleChanged:{
            if(Lists.getListCount() > 1){
                vehicleChangedMessage.show()
            }
            else{
                vehicleChangedMessage.hide()
                Geofence.clearGeoFenceData()
                pathController.clearGeofenceGeoPath();
                pathController.generateFenceForMission(fenceSlider.value)
                takeEntryptCoord = VehicleTypeManager.calcTakeoffEntryptCoord()
                entryPointMarker.takeoffEntryPointSignal()
                loadTakeOffPath()
                loadLandPath()
                homeToFirstWpPath()
            }
        }
    }


    function readFrameclassType(){
        readData.readFromDatabase("FRAME_CLASS");
        frameClasIndex = readData.getParamValue();
        readData.readFromDatabase("FRAME_TYPE");
        frametpeIndex = readData.getParamValue();
    }

    function  updatelandlastpntdist(){
        m_listView.currentIndex = Lists.getListCount() - 1
        m_listView.focus = true
        var lastPointCoor =  QtPositioning.coordinate(Lists.getLatitudeFromList(m_listView.currentIndex),
                                                      Lists.getLongitudeFromList(m_listView.currentIndex))
        var  landaltCordinate = SettingsHandler.getLandAltCoord()
        landstarttolastRectText.text= MissionHelper.calcDistanceBetweenTwoWaypoint(landaltCordinate,lastPointCoor).toFixed(2) + " " + altUnit
    }
    function updatetakeOffToentryDist(){
        var takeoffCordinate = SettingsHandler.getTakeOffCoord()
        var takeoffEntryptCordinate = SettingsHandler.getTakeoffEntryCoord()
        //takeofftoentryRectText.text  = MissionHelper.calcDistanceBetweenTwoWaypoint(takeoffCordinate,takeoffEntryptCordinate).toFixed(2) + " " + altUnit
    }
    function updatetakeOffTofirstDis(){
        var takeoffFirstCordinate = QtPositioning.coordinate(Lists.getLatitudeFromList(0),
                                                             Lists.getLongitudeFromList(0))
        var takeoffEntryptCordinate = SettingsHandler.getTakeoffEntryCoord()
       // entrytofirstRectText.text  = MissionHelper.calcDistanceBetweenTwoWaypoint(takeoffFirstCordinate,takeoffEntryptCordinate).toFixed(2) + " " + altUnit
    }
    function updatelandAlttoLandPoint(){
        var landCordinate
        var landALTCordinate
        SettingsHandler.setLandCoord(landMarker.coordinate)
        SettingsHandler.setLandAltCoord(landAltMarker.coordinate)
        landCordinate = SettingsHandler.getLandCoord()
        landALTCordinate = SettingsHandler.getLandAltCoord()
        //landstarttolandRectText.text = MissionHelper.calcDistanceBetweenTwoWaypoint(landCordinate,landALTCordinate).toFixed(2) + " " + altUnit
    }

    function loadFenceWindow(){
        if(detailsFenceSep.visible === true && Geofence.getGeoFenceListCount()>0 ){
            var r = CoordinateConverter.wgs84ToEPSG24381(Geofence.getFenceLatitudeFromList(0).toFixed(6), Geofence.getFenceLongitudeFromList(0).toFixed(6))
            flightLatitudeRect.textBoxText = r.easting.toFixed(2)//Geofence.getFenceLatitudeFromList(0).toFixed(6)
            flightLongitudeRect.textBoxText = r.northing.toFixed(2)//Geofence.getFenceLongitudeFromList(0).toFixed(6)
            var eastNorthToLatLong = CoordinateConverter.epsg24381ToWGS84(flightLatitudeRect.textBoxText,flightLongitudeRect.textBoxText)
             takeofftoentryRectText.text = eastNorthToLatLong.latitude.toFixed(6)
             entrytofirstRectText.text = eastNorthToLatLong.longitude.toFixed(6)
        }
        flightLatitudeRect.enabled = false
        flightLongitudeRect.enabled = false
        listView.model = Geofence.getListGeoFenceStartingFromOne()
        listView.focus = true
        camDetailsLabel.text = LocalStrings.getLocalTextValue("fenceDetails")
        waypointHeadingLabel.color = StyleGlobalConsts.getMsgBoxColor()
        fenceHeadingLabel.color =  StyleGlobalConsts.whiteColor()
        detailsFenceSep.visible = true
        detailsWaypSep.visible = false
        cameraCameraDetailsRect.visible = true
        waypointDetailsFlag = true
        isVtolPointVisible = false
        waypointSelectRect.visible = true
        gimbleYawRectangle.visible = false
        gimbleRollRectangle.visible =false
        gimblePitchRectangle.visible = false
        subGimbleYawRectangle.visible = false
        subGimblePitchRectangle.visible = false
        subGimbleRollRectangle.visible = false
        hoverRectangle.visible = false
        subHoverTimeRectangle.visible = false
        addRallySwitch.visible = false
        addRallyLabel.visible = false
        flightLatitudeRect.anchors.top= cameraCameraDetailsRect.top
        flightLatitudeRect.anchors.topMargin= (missonWayPointMainRect.height * 1.2 * 0.05)
        flightLatitudeRect.anchors.left= cameraCameraDetailsRect.left
        flightLatitudeRect.anchors.leftMargin= (cameraCameraDetailsRect.width * 0.08)
        plotWaypointsListRect.height=  Qt.platform.os === "android" ? ( (StyleGlobalConsts.getAspectRatio() < 2) ? (StyleGlobalConsts.windowHeight() * 0.69) : (StyleGlobalConsts.windowHeight() * 0.87)) : (StyleGlobalConsts.windowHeight() * 0.45)
        fenceDetailsRect.anchors.top = camDetailsRect.bottom
        waypointsFlickable.contentHeight =  plotWaypointsListRect.height*0.98
        cameraSelectSwitch.visible = false
        fenceRectangle.visible = true
        flightLatitudeRect.visible=true
        flightLongitudeRect.visible=true
        cameraSelectSwitch.visible = false
        applyWpButton.visible = false
        applyToAllWpButton.visible = false
        takeOffalt.visible=false
        landAlt.visible=false
        wpRad.visible=false
        isWaypointTextBoxVisible = false
        indexGeofenceMarker.visible = true
        indexMarker.enabled = true
        entryPointMarker.enableDrag = true
        landAltMarker.enableDrag = true
        landMarker.enableDrag = true
        isFenceEnabled = true
    }

    function vehicleTakeOff(){
        completedPathTimer.start()
        filghtStartTimeStamp = FlightStatestics.getTimeStampSec(0)
        MavlinkAdapter.setFlightEndFlag(0)
        flightCoveredDistance = 0.0
        flightLiveDetailsRect.resetVariables()

        if(currentMode === LocalStrings.getLocalTextValue("autoMode"))
        {
            if(UIUpdater.getSystemStatusValue() === 3)
            {
                Flightflyplanning.setGuidedFlightMode();
                Flightflyplanning.setFlightArmed();
                delayTakeoff.start()
                FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
            }
            else
            {
                Flightflyplanning.setGuidedFlightMode(UIUpdater.getBaseModeValue())
                Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
            }
        }
        else if(currentMode !== LocalStrings.getLocalTextValue("guidedMode"))
        {
            Flightflyplanning.setGuidedFlightMode();
            Flightflyplanning.setFlightArmed();
            delayTakeoff.start()
            FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
        }
    }

    MessageBox{
        id: vehicleChangedMessage
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: LocalStrings.getLocalTextValue("misssionPlanCreatedWrnMsg")
        onOkButtonClickSignal: {
            clearExistingMission()
            takeEntryptCoord = VehicleTypeManager.calcTakeoffEntryptCoord()
            entryPointMarker.takeoffEntryPointSignal()
            loadTakeOffPath()
            loadLandPath()
            homeToFirstWpPath()
            vehicleChangedMessage.hide()
        }
        onCancelButtonClickSignal: {
            MySerialPort.closeSerialPort(1)
            vehicleChangedMessage.hide()
        }
    }

    MessageDialog{
        id: aeroGCSErrorMessage
        title: LocalStrings.getLocalTextValue("planNotifications")
        text: ""
        onAccepted: {
            aeroGCSErrorMessage.close()
        }
    }

    MessageBox{
        id: aeroGCSTakeoffErrorMessage
        messageDescription: ""
        onOkButtonClickSignal: {
            aeroGCSTakeoffErrorMessage.hide()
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
        id: aeroGCSVideoStreamMsg
        messageDescription: ""
        text.onLinkActivated: Qt.openUrlExternally(link)

        onOkButtonClickSignal: {
            aeroGCSVideoStreamMsg.hide()
        }
    }

    GeoJsoner {
        id: geoJsoner
    }

    function clearAllItems()
    {
        geoJsoner.clear();
    }

    StackView.onRemoved: {
        waypointaListWindow.pop()
    }

    function pop(){
        isNewTrackingSessionReceived = false
        isliveTrackerAskForSession = false
        uIUpdateTimer.stop()
        completedPathTimer.stop()
        takeoff_check = false
        failsafeTimer.stop()
        AudioModule.setOnFlyView(false);
        SrtFile.stopTimer()
        sendPop()
    }

    function loadPathForNofly(currentClickCoord) {
        var lines = [];
        var pathlineList = [];

        // Extract points from pathController
        for (var i = 0; i < pathController.geopath.size(); i++) {
            lines[i] = pathController.geopath.coordinateAt(i);
        }

        // Take the last waypoint from the existing path
        var lastWaypoint = lines.length > 0 ? lines[lines.length - 1] : null;

        // If there's a valid last waypoint and a current click coordinate is provided
        if (lastWaypoint && currentClickCoord) {
            // Add the last waypoint to the pathlineList
            pathlineList.push(lastWaypoint);

            // Interpolate points between the last waypoint and the current click coordinate
            var interpolatedPoints = pathController.interpolatePoints(lastWaypoint, currentClickCoord, 5);
            pathlineList = pathlineList.concat(interpolatedPoints);

            // Add the current click coordinate as the final point
            pathlineList.push(currentClickCoord);
        }

        pathlineListData = pathlineList;

        console.log("Final list of points:", pathlineListData);
        return pathlineList;
    }

    Connections{
        target: HandleMavlinkResponse
        onTakeOffPropertyChanged :
        {
            if(waypointaListWindow.visible == true)
            {
                if(HandleMavlinkResponse.getTakeOffResult() === LocalStrings.getLocalTextValue("takeOffCommandSucess"))
                {
                    var source
                    source =  QtPositioning.coordinate(homeLatitude,homeLongitude)
                    var destination
                    destination = QtPositioning.coordinate(Lists.getLatitudeFromList(0),
                                                           Lists.getLongitudeFromList(0))
                    Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
                    homeLocMarker.coordinate = vehicleArmStatus ? SettingsHandler.homeLatLong() : QtPositioning.coordinate(currentLatitude,currentLongitude,currentFlyAltitude)
                    if( currentMode !== LocalStrings.getLocalTextValue("autoMode"))
                    {
                        Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
                    }
                    FlightNotifications.addFlightLogs(droneId, "", "Flight", ProjectStructure.getFlightId(),LocalStrings.getLocalTextValue("flightGuideModeCommd"))
                    FlightNotifications.addFlightLogs(droneId, "", "Flight", ProjectStructure.getFlightId(),LocalStrings.getLocalTextValue("flightTakeoffModeCommd"))
                }
                else{
                    Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
                    completedPathTimer.stop()
                    takeoff_check = false
                    filghtStartTimeStamp = FlightStatestics.getTimeStampSec(0)
                }
            }
        }
        onLandPropertyChanged :
        {
            if(waypointaListWindow.visible == true)
            {
                if(HandleMavlinkResponse.getLandResult() === LocalStrings.getLocalTextValue("landingSuccesful"))
                {
                    FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
                    TerrainSettings.setAltitudeMode("Relative")
                    homeLocMarker.coordinate = vehicleArmStatus ? SettingsHandler.homeLatLong() : QtPositioning.coordinate(currentLatitude,currentLongitude,currentFlyAltitude)
                }
            }
        }
        onGetRTLStatus:{
            var source
            source =  QtPositioning.coordinate(homeLatitude,homeLongitude)
            var destination
            destination = QtPositioning.coordinate(Lists.getLatitudeFromList(listIndex),
                                                   Lists.getLongitudeFromList(listIndex))
            distFromCurrent = MissionHelper.calcDistanceBetweenTwoWaypoint(source, destination)
        }
    }

    // Emits when recived RC channels pwm
    Connections{
        target: MySerialPort
        onVehicleDisArmed:{
            if(vehicleArmStatus === true )
            {
//              if(HandleMavlinkResponse.getMotorTestFlag() === false){
                completedPathTimer.stop()
                takeoff_check = false
                filghtStartTimeStamp = FlightStatestics.getTimeStampSec(0)
                vehicleArmStatus = false
                missionStartFlag = false
                indexGeofenceMarker.enabled = true
                indexMarker.enabled = true
                entryPointMarker.enableDrag = true
                landAltMarker.enableDrag = true
                landMarker.enableDrag = true
                mapAreaClick.enabled = true
                indexGeofenceMarker.visible = true
                //SettingsHandler.stopRecording()
                 if(HandleMavlinkResponse.getMotorTestFlag() === false){
                 LiveTracker.flight_log_end()
                 SettingsHandler.captureScreenshot()
                if(VideoManager.streaming){
                    if (VideoManager.recording) {
                        VideoManager.stopRecording()
                        flyviewCameraActions.set(0,{name: "CameraRecord", isVisible: true ,isEnable:true, imageUrl: "recording.png"})
                        aeroGCSVideoStreamMsg.messageDescription = LocalStrings.getLocalTextValue("vidRecSave") + "\n" + SettingsHandler.recVideoSavePath()
                        aeroGCSVideoStreamMsg.show()
                    }
                  }
                }
            }
        }
        onVehicleArmed:{
            vehicleArmStatus = true
            listIndex =0
            distFromHome=0
            distFromCurrent=0
            completedPathTimer.start()
            gcsFailsafeTrigger = false
            flightCoveredDistance = 0.0
            flightCoveredArea = 0.0
            if(isPlanSaved === false){
                SelectPlanBackend.setPlanName("")
                SelectPlanBackend.setPlan("")
            }
            filghtStartTimeStamp = FlightStatestics.getTimeStampSec(0)
            MavlinkAdapter.setFlightEndFlag(0)
            pathController.clearCompletedPath()
            aeroGCSErrorMessage.text = HandleMavlinkResponse.getArmingResult();
            attitudeWidget.visible = true
            button.visible = true
            plotWaypointsListRect.visible = false
            indexGeofenceMarker.enabled = false
            indexGeofenceMarker.visible = false
            indexMarker.enabled = false
            entryPointMarker.enableDrag = false
            landAltMarker.enableDrag = false
            landMarker.enableDrag = false
            mapAreaClick.enabled = false
//            LiveTracker.flight_log_start()
//            SettingsHandler.startRecording()
            console.log("HandleMavlinkResponse.getMotorTestFlag()",HandleMavlinkResponse.getMotorTestFlag())
            if(HandleMavlinkResponse.getMotorTestFlag() === false){
             LiveTracker.flight_log_start()
            if(VideoManager.streaming){
                if (!VideoManager.recording) {
                VideoManager.startRecording()
                flyviewCameraActions.set(0,{name: "CameraRecord", isVisible: true ,isEnable:true, imageUrl: "recordingTheme.png"})
                aeroGCSVideoStreamMsg.messageDescription = LocalStrings.getLocalTextValue("vidRecStart")
                aeroGCSVideoStreamMsg.show()
                }
            }
            else{
                aeroGCSVideoStreamMsg.messageDescription = LocalStrings.getLocalTextValue("streamoffVid")
                aeroGCSVideoStreamMsg.show()
            }
          }
        }
        onRcPWMChannelSignal: {
            if(isSerialPortOpen === true && getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                if(CameraGimbalSettings.getCameraGimbalYawPWM() >= 800 && CameraGimbalSettings.getCameraGimbalPitchPWM() >= 800){
                    if(CameraGimbalSettings.getCameraGimbalYawPWM() <= 2500 && CameraGimbalSettings.getCameraGimbalPitchPWM() <= 2500){
                        if(UIUpdater.getRCChannelCounts() > 0){
                            gimbalSettingsRect.gimbalSwitchValue()
                        }
                    }
                }
            }
        }
    }

    Connections{
        target: SettingsHandler
        onMapPathChanged: {
            var isOpen = geoJsoner.shapeParser("file:///" +Qt.resolvedUrl(path))
            if(!isOpen)
            {
                dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("geographicalDataNotFound")
                dataValidationMessagebox.show()
            }
        }
    }
    Connections{
        target : mainWindowWithStackView
        onFlyviewPlanUpload: {
            flightPrecheckWndw.show()
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("flgtPrChk"))
        }
    }

    function wpSwitchoff(){
        fenceHeadingRect.width = plotWaypointsListRect.width * 0.28
        fenceHeadingRect.height = plotWaypointsListRect.width * 0.1
        waypointHeadingRect.width = plotWaypointsListRect.width * 0.4
        waypointHeadingRect.height = plotWaypointsListRect.width * 0.1
        indexGeofenceMarker.visible = true
        indexMarker.enabled = true
        entryPointMarker.enableDrag = true
        landAltMarker.enableDrag = true
        landMarker.enableDrag = true
        isFenceEnabled = false
        plotWaypointsListRect.visible = false
        attitudeWidget.visible = true
        button.visible = true
        markerModel.clear()
        vehicleTypeSelect()
        if(SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("plane") || SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("quadPlane"))
        {

            if(VehicleTypeManager.getWPRadius() === 0){
                showCircle = false
                missionCircle.visible = showCircle
            }
            else{
                showCircle = true
                missionCircle.visible = showCircle
            }
            var firstWpCoord = MySerialPort.isSerialPortOpen() ? VehicleTypeManager.calcWPFirstCoord():homeLocMarker.coordinate
            Lists.checkMylistIsEmpty(firstWpCoord, flightAltitudeRect.textBoxText,flightSpeedRect.textBoxText, "",editGimblePitch.text,editGimbleYaw.text,editGimbleRoll.text,editHoverTime.text,"0",cameraActionStatus,objectDropStatus);
        }
        else{
            showCircle = false
            missionCircle.visible = showCircle
            var currCordinate = homeLocMarker.coordinate
            Lists.checkMylistIsEmpty(currCordinate, flightAltitudeRect.textBoxText,flightSpeedRect.textBoxText, "",editGimblePitch.text,editGimbleYaw.text,editGimbleRoll.text,editHoverTime.text,"0",cameraActionStatus,objectDropStatus);
        }
    }

    function cameraVisible(){
        if(detailsFenceSep.visible === true)
            loadFenceWindow()
        else
            loadWaypointsWindow()
        plotWaypointsListRect.visible = true
        attitudeWidget.visible = false
        videoView.visible = false
        buttonImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "videoCamera.png"
        button.visible = true
        button.color = StyleGlobalConsts.getBlackTransparentColor()
    }

    function waypointcomp(){
        plotWaypointsListRect.visible = true
        attitudeWidget.visible = false
        videoView.visible = false
        buttonImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "videoCamera.png"
        button.visible = true
        button.color = StyleGlobalConsts.getBlackTransparentColor()
        pathController.clearCompletedPath()
    }

    function vehicleTypeSelect(){
        var fenceListCount = Geofence.getGeoFenceListCount()
        if(Lists.getListCount() === 0 && fenceListCount === 0){
            flightActionRect.getAutomaticView()
            pathController.generateFenceForMission(fenceSlider.value)

        }
        else{
            flightActionRect.getAutomaticView()
        }
    }

    function openWaypointPlans()
    {
        fileOpenObject.readFileName(SelectPlanBackend.getPlanName()+ "/Mission.json");
        fileOpenObject.readGeofenceFileName(SelectPlanBackend.getPlanName() + "/Geofence.json")

        if (!fileOpenObject.readJsonFile() || !fileOpenObject.readGeofenceJsonFile() || !RallyPoint.readRallyPointJsonFile(ProjectStructure.getRallyPointPath()))
        {
            return false;
        }

        Lists.clearDataMarkers()
        Geofence.clearGeoFenceData()
        pathController.clearGeoPath()
        pathController.clearGeofenceGeoPath()
        pathController.addOpenPath()
        Geofence.addGeofenceIntoAssest()
        pathController.openGeofencePathToEdit()
        MissionStatistics.setEditPlanFlag(1)

        return true;
    }

    function uploadMissionPlan()
    {
        if(GPSUpdate.getIsGPSUpdateStarted())
            GPSUpdate.stopUpdates()
        liveTrackingSwitch = false
        vanillaPlanSavedMessagebox.hide()
        if(isSerialPortOpen){
            Geofence.geofenceUpload()
            TerrainSettings.setAltitudeMode("Relative")
            if(VehicleTypeManager.getVehicleType() === SettingsHandler.getVehicleTypeSetFromUI()){
                MavlinkAdapter.clearMissionAll()
                Flightflyplanning.setDefaultSpeedToMission(SettingsHandler.getFlightSpeed())
                Lists.waypointUpload()
                Geofence.geofenceUpload()
            }
            else{
                dataValidationMessagebox.messageDescription =  LocalStrings.getLocalTextValue("invalidVehicleType")
                dataValidationMessagebox.show()
            }
        }
        else{
            serialPortNotConnectedMessage.show()
        }
    }

    function setWidgetHeight(){
        if(waypointDetailsFlag===false && waypointFenceRadiusFlag===false){
            if(SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("plane") || SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("quadPlane"))
            {
                plotWaypointsListRect.height=  Qt.platform.os === "android" ? ( (StyleGlobalConsts.getAspectRatio() < 2) ? (StyleGlobalConsts.windowHeight() * 0.69) : (StyleGlobalConsts.windowHeight() * 0.87)) : (StyleGlobalConsts.windowHeight() * 0.5)
                fenceDetailsRect.anchors.top = camDetailsRect.bottom
                waypointsFlickable.contentHeight =  plotWaypointsListRect.height
            }
            else{
                plotWaypointsListRect.height=  Qt.platform.os === "android" ? ( (StyleGlobalConsts.getAspectRatio() < 2) ? (StyleGlobalConsts.windowHeight() * 0.69) : (StyleGlobalConsts.windowHeight() * 0.87)) : (StyleGlobalConsts.windowHeight() * 0.33)
                fenceDetailsRect.anchors.top = camDetailsRect.bottom
                waypointsFlickable.contentHeight =  plotWaypointsListRect.height
            }
        }
        else if(waypointDetailsFlag===false && waypointFenceRadiusFlag===true){
            if(SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("plane") || SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("quadPlane"))
            {
                plotWaypointsListRect.height=  Qt.platform.os === "android" ? ( (StyleGlobalConsts.getAspectRatio() < 2) ? (StyleGlobalConsts.windowHeight() * 0.69) : (StyleGlobalConsts.windowHeight() * 0.87)) : (StyleGlobalConsts.windowHeight() * 0.42)
                fenceDetailsRect.anchors.top = camDetailsRect.bottom
                waypointsFlickable.contentHeight =  plotWaypointsListRect.height*0.98
            }
            else{
                plotWaypointsListRect.height=  Qt.platform.os === "android" ? ( (StyleGlobalConsts.getAspectRatio() < 2) ? (StyleGlobalConsts.windowHeight() * 0.69) : (StyleGlobalConsts.windowHeight() * 0.87)) : (StyleGlobalConsts.windowHeight() * 0.42)
                fenceDetailsRect.anchors.top = camDetailsRect.bottom
                waypointsFlickable.contentHeight =  plotWaypointsListRect.height*0.98
            }
        }
        else if(waypointDetailsFlag===true && waypointFenceRadiusFlag===false){
            if(SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("plane") || SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("quadPlane"))
            {
                fenceDetailsRect.anchors.top = cameraCameraDetailsRect.bottom
                plotWaypointsListRect.height= (StyleGlobalConsts.windowHeight() *  0.765)
                waypointsFlickable.contentHeight = plotWaypointsListRect.height * 1.4
            }
            else{
                fenceDetailsRect.anchors.top = cameraCameraDetailsRect.bottom
                plotWaypointsListRect.height= (StyleGlobalConsts.windowHeight() * 0.79)
                waypointsFlickable.contentHeight = plotWaypointsListRect.height * 1.04
            }
        }
        else if(waypointDetailsFlag===true && waypointFenceRadiusFlag===true){
            if(SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("plane") || SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("quadPlane"))
            {
                fenceDetailsRect.anchors.top = cameraCameraDetailsRect.bottom
                plotWaypointsListRect.height= (StyleGlobalConsts.windowHeight() * 0.765)
                waypointsFlickable.contentHeight = plotWaypointsListRect.height*1.35
            }
            else{
                fenceDetailsRect.anchors.top = cameraCameraDetailsRect.bottom
                plotWaypointsListRect.height= (StyleGlobalConsts.windowHeight() * 1)
                waypointsFlickable.contentHeight = plotWaypointsListRect.height*1.08

            }
        }

    }

    Connections{
        target: GPSUpdate
        onReceivedLoc:{
            if(liveTrackingSwitch == true || LiveTrackerList.getListCount() === 0 )
            {
                LiveTrackerList.clearDataMarkers()
                GPSUpdate.addCordInList()
            }
        }
        onTurnOnGPS:{
            if(liveTrackingSwitch == true)
                liveTrackingSwitch = false
        }
    }

    Connections{
        target: VideoManager
        onFrameCapture:{
            framecaptureMessagebox.show()
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("imgCptrSuc"))
        }
    }

    NewProject{
        id:newProjWindComp
    }
    FenceDelegateComp{
        id: fenceDelegateComp
    }
    RallyPointDelegateComp{
        id: rallyPointDelegateComp
    }
    MissionDelegateComp{
        id: missionDelegateComp
    }
    GenericMapCircle{
        id: genericMapCircle
    }
    CameraTriggerController{
        id:cameraController
    }
    SafetyController{
        id: safetyController
    }

    FileOpenWrapper
    {
        id :fileOpenObject
    }
    ProgressBarCustom{
        id: downloadProgressBar
        visible: false
        anchors.centerIn: parent
        description: LocalStrings.getLocalTextValue("terrainDataDownload")
        width: Qt.platform.os == "android" ?  StyleGlobalConsts.windowWidth() * 0.45 : StyleGlobalConsts.windowWidth() * 0.28
        height: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.34 : StyleGlobalConsts.windowHeight() * 0.2
        callAfterComplete:downloadComp
        updateProgress:downloadUpdate
        cancelButton: cancelDownload
    }

    MarkerLocation{
        id:markerLocations
    }
    function downloadComp()
    {
        downloadProgressBar.end()
    }
    function cancelDownload(){
    }
    function downloadUpdate()
    {
        return 0
    }

    ProgressBarCustom{
        id: progressBar
        visible: false
        anchors.centerIn: parent
        description: LocalStrings.getLocalTextValue("terrainDataUpload")
        width: Qt.platform.os == "android" ?  StyleGlobalConsts.windowWidth() * 0.45 : StyleGlobalConsts.windowWidth() * 0.28
        height: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.34 : StyleGlobalConsts.windowHeight() * 0.2
        callAfterComplete:comp
        updateProgress:update
        cancelButton: cancelProgressBar
    }

    function comp(){
        progressBar.end()
    }

    function cancelProgressBar(){
        progressBar.end()
        FileManager.cancelFileUploading()
        TerrainSettings.setAltitudeMode("Relative")
    }

    function update() {
        var progCount = FileManager.getProgressBarValue()
        if(progCount>100)
            return (progCount * 100)
    }

    function setNewSpeedToWaypoints(){
        if(flightSpeed > 0 ){
            setRollPitchYawtoWaypoint()
        }
        else{
            GCSLogs.w(t, LocalStrings.getLocalTextValue("speedRangeMsg") + speedUnit + ".")
            flightSpeedRect.textBoxText = flightSpeed
            dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("speedRangeMsg") + speedUnit + "."
            dataValidationMessagebox.show()

        }
    }

    function setRollPitchYawtoWaypoint(){
        if(editGimbleRoll.text   && editGimbleYaw.text  && editGimblePitch.text){
            if( editHoverTime.text){
                if(editGimbleRoll.text >=0 && editGimbleRoll.text <= 90 && editGimblePitch.text >=0 && editGimblePitch.text <= 90 && editGimbleYaw.text >= -180 && editGimbleYaw.text <= 180){
                    sendWaypointsPlan()
                }
                else{
                    if(editGimbleRoll.text >=0 && editGimbleRoll.text <= 90) {
                    }
                    else{
                        GCSLogs.w(t, LocalStrings.getLocalTextValue("flightRollLimit"))
                        editGimbleRoll.text = "00"
                        dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("flightRollLimit")
                        dataValidationMessagebox.show()
                    }
                    if(editGimbleYaw.text >= -180 && editGimbleYaw.text <= 180){
                    }
                    else{
                        GCSLogs.w(t, LocalStrings.getLocalTextValue("flightYawLimit"))
                        editGimbleYaw.text = "0"
                        dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("flightYawLimit")
                        dataValidationMessagebox.show()
                    }
                    if(editGimblePitch.text >=0 && editGimblePitch.text <= 90){
                    }
                    else{
                        GCSLogs.w(t, LocalStrings.getLocalTextValue("flightPitchLimit"))
                        editGimblePitch.text = "00"
                        dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("flightPitchLimit")
                        dataValidationMessagebox.show()
                    }
                }
            }
            else{
                GCSLogs.e(t, LocalStrings.getLocalTextValue("holdDuration"))
                dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("holdDuration")
                dataValidationMessagebox.show()
            }
        }
        else{
            if(currentMissionType === 0){
                GCSLogs.e(t, LocalStrings.getLocalTextValue("gimbleValueCheck"))
                dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("gimbleValueCheck")
                dataValidationMessagebox.show()
            }
        }
    }

    function sendWaypointsPlan(){
        SettingsHandler.setMapZoomLevel( aeroGCSMap.zoomLevel)
        nextButtonTimer.start()
    }

    MessageBox{
        id : aeroGCSAllWaypointDeleteMessage
        messageDetails : LocalStrings.getLocalTextValue("yes")
        messageDescription:  {
            if(RallyPoint.getRallyCount() > 0 && rallySwitchStatus === true){
                LocalStrings.getLocalTextValue("deleteAllRallyWaypointMessage")
            }
            else{
                LocalStrings.getLocalTextValue("deleteAllmissionWaypointMessage")
            }
        }
        onOkButtonClickSignal: {
            pathController.clearCompletedPath()
            if( RallyPoint.getRallyCount() > 0 && rallySwitchStatus === true){
                RallyPoint.clearRallyPoint()
                aeroGCSAllWaypointDeleteMessage.hide()
            }
            else
            {
                Lists.clearDataMarkers()
                pathController.clearGeoPath()
                m_listView.focus = m_listView.currentIndex
                flightAltitudeRect.textBoxText = SettingsHandler.getFlightAltitude().toFixed(2)
                flightSpeedRect.textBoxText = SettingsHandler.getFlightSpeed().toFixed(2)
                Lists.checkMylistIsEmpty(homeCordinate,
                                         flightAltitudeRect.textBoxText, flightSpeedRect.textBoxText,"homecoord",
                                         editGimblePitch.text,editGimbleYaw.text,
                                         editGimbleRoll.text,editHoverTime.text,
                                         "0",cameraActionStatus,objectDropStatus);
                aeroGCSAllWaypointDeleteMessage.hide()
            }
        }
        onCancelButtonClickSignal: {
            aeroGCSAllWaypointDeleteMessage.hide()
        }
    }

    MessageBox {
        id : homeWaypointMessagebox
        messageDescription: LocalStrings.getLocalTextValue("homeLocationMessage")
        onOkButtonClickSignal: homeWaypointMessagebox.hide()
    }

    MessageBox{
        id: validationMessageBox
        messageDescription: LocalStrings.getLocalTextValue("takeOffaltRangeMsg")
        onOkButtonClickSignal: {
            validationMessageBox.hide()
        }
    }

    MessageBox{
        id : fileUploadedMessageBox
        messageDescription: LocalStrings.getLocalTextValue("fileUploadedMessage")
        onOkButtonClickSignal: {
            fileUploadedMessageBox.hide()
            if( currentMissionType === 0){
                if(VehicleTypeManager.getVehicleType() === SettingsHandler.getVehicleTypeSetFromUI()){
                    MavlinkAdapter.clearMissionAll()
                    Flightflyplanning.setDefaultSpeedToMission(SettingsHandler.getFlightSpeed())
                    pathController.addDGCAGeoCoordinates()
                    Lists.waypointUpload()
                    Geofence.geofenceUpload()
                }
                else{
                    dataValidationMessagebox.messageDescription =  LocalStrings.getLocalTextValue("invalidVehicleType")
                    dataValidationMessagebox.show()
                }
            }
            else{
                MavlinkAdapter.clearMissionAll()
                Flightflyplanning.setDefaultSpeedToMission(SettingsHandler.getFlightSpeed())
                pathController.addDGCAGeoCoordinates()
                Lists.waypointUpload()
                Geofence.geofenceUpload()
            }
        }
    }


    MessageBox{
        id: aeroGCSWaypointDeleteMessage
        messageDetails : LocalStrings.getLocalTextValue("yes")
        onOkButtonClickSignal: {
            if(RallyPoint.getRallyCount() > 0 && rallySwitchStatus === true){
                RallyPoint.removeRallyPointAtIndex(rallyPointIndex)
                aeroGCSWaypointDeleteMessage.hide()
            }
            else if(m_listView.currentIndex >= 0){
                listView.currentIndex = m_listView.currentIndex
                if(detailsWaypSep.visible === true)
                {
                    if( listView.currentIndex > 0 && rallySwitchStatus === false)
                    {
                        Lists.removeAssetAtIndex(listView.currentIndex)
                        pathController.removeGeoCoordinateAtIndex(listView.currentIndex)
                        m_listView.focus = m_listView.currentIndex
                        var r = CoordinateConverter.wgs84ToEPSG24381(Lists.getLatitudeFromList(m_listView.currentIndex-1).toFixed(6), Lists.getLongitudeFromList(m_listView.currentIndex-1).toFixed(6))
                        flightLatitudeRect.textBoxText = r.easting.toFixed(2)//Lists.getLatitudeFromList(m_listView.currentIndex-1).toFixed(6)
                        flightLongitudeRect.textBoxText = r.northing.toFixed(2) //Lists.getLongitudeFromList(m_listView.currentIndex-1).toFixed(6)
                        var eastNorthToLatLong = CoordinateConverter.epsg24381ToWGS84(flightLatitudeRect.textBoxText,flightLongitudeRect.textBoxText)
                         takeofftoentryRectText.text = eastNorthToLatLong.latitude.toFixed(6)
                         entrytofirstRectText.text = eastNorthToLatLong.longitude.toFixed(6)
//                        mgrsString = CoordinateConverter.latLonToMGRS(Lists.getLatitudeFromList(m_listView.currentIndex-1).toFixed(6), Lists.getLongitudeFromList(m_listView.currentIndex-1).toFixed(6))
//                        landstarttolandRectText.text = mgrsString
                        flightAltitudeRect.textBoxText = Lists.getAltitudeFromList(m_listView.currentIndex-1).toFixed(2)
                        flightSpeedRect.textBoxText = Lists.getSpeedFromList(m_listView.currentIndex-1).toFixed(2)
                        editGimbleRoll.text = Lists.getGimbalRollFromList(m_listView.currentIndex-1)
                        editGimblePitch.text = Lists.getGimbalPitchFromList(m_listView.currentIndex-1)
                        editGimbleYaw.text = Lists.getGimbalYawFromList(m_listView.currentIndex-1)
                        editHoverTime.text = Lists.getDoConditionalDelayFromList(m_listView.currentIndex-1)
                        cameraActionSwitch.checked = Lists.getCameraActionFromList(listView.currentIndex -1)
                        // objectDropSwitch.checked = Lists.getObjectDropActionFromList(listview.currentIndex - 1)
                        aeroGCSWaypointDeleteMessage.hide()
                        m_listView.focus = m_listView.currentIndex
                        if(VerticalPlanGeneration.getVerticalPlanFlag() === 1){
                            verticalPlanAlt = Lists.getAltitudeFromList(Lists.getListCount()-1).toFixed(2)
                            VerticalPlanGeneration.setMaximumScaleAltitude(verticalPlanAlt)
                            flightTotalDistText.text = VerticalPlanGeneration.getMaximumScaleAltitude().toFixed(2)
                            indexGeofenceMarker.visible= false
                            rallySwitchStatus = false
                            addRallySwitch.visible = false
                            addRallyLabel.visible = false
                        }
                        else{
                            flightTotalDistText.text = Lists.printGeoCoordinates().toFixed(2)
                            totaltimeRectText.text = Lists.calcTotalWaypointFlightTime()
                        }
                        loadTakeOffPath()
                        loadLandPath()
                    }

                    else{
                        aeroGCSWaypointDeleteMessage.hide()
                        homeWaypointMessagebox.show()
                    }
                }
                else{
                    if( listView.currentIndex > 0 ){
                        Geofence.removeGeofenceAssetAtIndex(listView.currentIndex)
                        pathController.removeGeofenceCoordinateAtIndex(listView.currentIndex)
                        m_listView.focus = m_listView.currentIndex
                        aeroGCSWaypointDeleteMessage.hide()
                    }
                    else{
                        if(Geofence.getGeoFenceListCount() === 1){
                            Geofence.removeGeofenceAssetAtIndex(listView.currentIndex)
                            pathController.removeGeofenceCoordinateAtIndex(listView.currentIndex)
                            pathController.generateFenceForMission(fenceSlider.value)
                            var wgstoepsg = CoordinateConverter.wgs84ToEPSG24381(Geofence.getFenceLatitudeFromList(listView.currentIndex).toFixed(6), Geofence.getFenceLongitudeFromList(listView.currentIndex).toFixed(6))
                            flightLatitudeRect.textBoxText = wgstoepsg.easting.toFixed(2)//Geofence.getFenceLatitudeFromList(listView.currentIndex).toFixed(6)
                            flightLongitudeRect.textBoxText = wgstoepsg.northing.toFixed(2)//Geofence.getFenceLongitudeFromList(listView.currentIndex).toFixed(6)
                            aeroGCSWaypointDeleteMessage.hide()
                        }
                        else{
                            Geofence.removeGeofenceAssetAtIndex(listView.currentIndex)
                            pathController.removeGeofenceCoordinateAtIndex(listView.currentIndex)
                            var fenceListCount = Geofence.getGeoFenceListCount()
                            var coord = QtPositioning.coordinate(Geofence.getFenceLatitudeFromList(0),Geofence.getFenceLongitudeFromList(0))
                            pathController.replaceFenceCoordinate(fenceListCount,coord)
                            m_listView.focus = m_listView.currentIndex
                            var latlongtoestNorth = CoordinateConverter.wgs84ToEPSG24381(Geofence.getFenceLatitudeFromList(listView.currentIndex).toFixed(6), Geofence.getFenceLongitudeFromList(listView.currentIndex).toFixed(6))
                            flightLatitudeRect.textBoxText = latlongtoestNorth.easting.toFixed(2)//Geofence.getFenceLatitudeFromList(listView.currentIndex).toFixed(6)
                            flightLongitudeRect.textBoxText = latlongtoestNorth.northing.toFixed(2)//Geofence.getFenceLongitudeFromList(listView.currentIndex).toFixed(6)
                            aeroGCSWaypointDeleteMessage.hide()
                        }
                    }
                }
            }
            else{
                aeroGCSWaypointDeleteMessage.hide()
                waypointMessagebox.messageDescription = LocalStrings.getLocalTextValue("waypointCheck")
                waypointMessagebox.show()
            }

            var fenceListCounts = Geofence.getGeoFenceListCount()
            var waypointFencelistcount = isFenceEnabled === false ? listView.currentIndex <= 1 : listView.currentIndex = 0
            if(waypointFencelistcount && fenceListCounts === 0){
                plotWaypointsListRect.visible = false
                attitudeWidget.visible = true
                button.visible = true
                flightActionRect.getAutomaticView()
            }
        }
        onCancelButtonClickSignal: {
            aeroGCSWaypointDeleteMessage.hide()
        }
    }

    MessageBox {
        id: waypointMessagebox
        onOkButtonClickSignal:{
            setProjectFlag =true
            waypointMessagebox.hide()
            vanillaPlanSavedMessagebox.hide()
        }
    }
    MessageBox{
        id: onArmedMessagebox
        messageDescription: LocalStrings.getLocalTextValue("takeoffWarning")
        onOkButtonClickSignal: {
            onArmedMessagebox.hide()
        }
    }
    MessageBox{
        id: onManualArmedMessagebox
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: LocalStrings.getLocalTextValue("vehicleArmConfirmWrnMsg")
        onOkButtonClickSignal: {
            Flightflyplanning.setFlightArmed();
            onManualArmedMessagebox.hide()
        }
        onCancelButtonClickSignal: onManualArmedMessagebox.hide()
    }

    MessageBox {
        id: firstDisarmConfirmationBox
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: LocalStrings.getLocalTextValue("vehicleDisarmWrnMsg")
        onOkButtonClickSignal: {
            Flightflyplanning.setFlightDisarmed()
            firstDisarmConfirmationBox.hide()
        }
        onCancelButtonClickSignal: firstDisarmConfirmationBox.hide()
    }

    MessageBox {
        id: dataValidationMessagebox
        onOkButtonClickSignal: dataValidationMessagebox.hide()
    }
    MessageBox {
        id: framecaptureMessagebox
        messageDescription : LocalStrings.getLocalLogsTextValue("imgCptrSuc")
        onOkButtonClickSignal:{
            flyviewCameraActions.set(1,{name: "CameraPhoto", isVisible: true ,isEnable:true, imageUrl: "camPhoto.png"})
            framecaptureMessagebox.hide()
        }
    }
    MessageBox{
        id: serialPortNotConnectedMessage
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription: LocalStrings.getLocalTextValue("serialPortNotConnected")
        onOkButtonClickSignal: {
            myserilpart.show()
            serialPortNotConnectedMessage.hide()
        }
        onCancelButtonClickSignal:  serialPortNotConnectedMessage.hide()
    }

    MessageBox {
        id: rallyPointMessage
        messageDescription: LocalStrings.getLocalTextValue("rallyPointlmt")
        onOkButtonClickSignal:  rallyPointMessage.hide()
    }

    MessageBox {
        id: vanillaPlanSavedMessagebox
        messageDescription: LocalStrings.getLocalTextValue("vanillaPlanSaved")
        onOkButtonClickSignal:{
            vanillaPlanSavedMessagebox.hide()
        }
    }

    Rectangle {
        id : missionWaypointListRect
        height: waypointaListWindow.height
        width: waypointaListWindow.width
        visible: true
    }

    Rectangle{
        id: navBar
        width: mainWindowWithStackView.navBar.width
        height: mainWindowWithStackView.navBar.height
    }
    FlightActionComponent{
        id : flightActionRect
        anchors.top: parent.top
        anchors.topMargin: (parent.height * 0.0751)
        anchors.left: parent.left
        anchors.leftMargin: (parent.width * 0.01)
    }

    FlightLiveDetails{
        id : flightLiveDetailsRect
        anchors.left: parent.left
        anchors.leftMargin: (parent.width * 0.017)
        anchors.bottom: waypointaListWindow.bottom
        anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.0535 /*: StyleGlobalConsts.windowHeight() * 0.015*/
    }
    ListModel {
        id: legendsModel
        ListElement { labelText: "Direct to active WP"; legendColor: "#DD53FF" }
        ListElement { labelText: "Target Heading"; legendColor: "#004CA6" }
        ListElement { labelText: "Current Heading"; legendColor: "#F60201" }
    }
    Rectangle{
        id: projectionLinesLable
        visible: true
        width : StyleGlobalConsts.windowWidth() * 0.285
        height: StyleGlobalConsts.windowWidth() * 0.20 * 0.064
        color: StyleGlobalConsts.getTransparentColor()
        radius: wdgetRadius
        z :10
        anchors.left: parent.left
        anchors.leftMargin: (parent.width * 0.017)
        anchors.bottom: waypointaListWindow.bottom
        anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.015
        Row{
            id : projectionLinesLableRow
            anchors.top : parent.top
            anchors.fill: parent
            spacing: parent.width * 0.0285
            Repeater{
                id : repeatLabels
                model : legendsModel
                delegate:
                    Rectangle{
                    width: parent.width * 0.35
                    height: parent.height
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()
                    opacity: isSerialPortOpen? 0.9 : 0.5
                    radius: 6
                    Rectangle{
                        width: parent.height * 0.5
                        height: parent.height  * 0.5
                        radius: parent.height * 0.5/2
                        color: legendColor
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width * 0.05
                    }
                    Label {
                        id: headingLabel
                        text: labelText
                        verticalAlignment: Text.AlignVCenter
                        color:  StyleGlobalConsts.getTextPrimaryColor()
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width * 0.2
                        anchors.verticalCenter: parent.verticalCenter
                        font.bold: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTinyLabelPixelSize()
                        clip: true
                    }
                }
            }
        }
    }

    // This widget are display the ui offline map download
    AreaDownloadWidget{
        id : offlineMapWdget
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: parent.height*0.15
        anchors.rightMargin: parent.width*0.017
        _map : aeroGCSMap
        visible: false
        radius: wdgetRadius
        mapBoundary : mainMapBoundary
        onClose: mainMapBoundary.visible = false
    }
    function offlineMapVisible(){
        offlineMapWdget.leaveInfoView()
    }

    function openOfflineMapDownload() {
        if (offlineMapWdget.visible) {
            offlineMapWdget.visible = false;
            return;
        }

        if (VideoManager.fullScreen) {
            dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("pleaseSwitchToFullscreenMap");
            dataValidationMessagebox.show();
            return;
        }
        componentGrouping.allHideComponentsVisibility();
        mainMapBoundary.visible = true;
        mainMapBoundary.updateRectLocn();
        offlineMapWdget._currentSelection = null;
        offlineMapWdget.addNewSet();
        offlineMapWdget.savedCenter = QtPositioning.coordinate(
                    aeroGCSMap.center.latitude,
                    aeroGCSMap.center.longitude
                    );
        offlineMapWdget.savedZoom = aeroGCSMap.zoomLevel;
        offlineMapWdget.savedMapType = aeroGCSMap.activeMapType;
        offlineMapWdget.open();
    }

    function moveAlltoMap1()
    {
        aeroGCSMap.removeMapItemGroup(itemGroup)
        aeroGCSMap1.addMapItemGroup(itemGroup)

        aeroGCSMap.removeMapItem(droneTracker)
        aeroGCSMap1.addMapItem(droneTracker)

        aeroGCSMap.removeMapItem(roiWaypoint)
        aeroGCSMap1.addMapItem(roiWaypoint)

        aeroGCSMap.removeMapItem(homeLocMarker)
        aeroGCSMap1.addMapItem(homeLocMarker)

        aeroGCSMap.removeMapItem(takeOffMarker)
        aeroGCSMap1.addMapItem(takeOffMarker)

        aeroGCSMap.removeMapItem(entryPointMarker)
        aeroGCSMap1.addMapItem(entryPointMarker)

        aeroGCSMap.removeMapItem(landMarker)
        aeroGCSMap1.addMapItem(landMarker)

        aeroGCSMap.removeMapItem(landAltMarker)
        aeroGCSMap1.addMapItem(landAltMarker)

        aeroGCSMap.removeMapItemView(miv)
        aeroGCSMap1.addMapItemView(miv)

        aeroGCSMap.removeMapItemView(locationmarker)
        aeroGCSMap1.addMapItemView(locationmarker)

        aeroGCSMap.removeMapItemView(mapRectItem)
        aeroGCSMap1.addMapItemView(mapRectItem)

        aeroGCSMap.removeMapItemView(missionCircle)
        aeroGCSMap1.addMapItemView(missionCircle)

        aeroGCSMap.removeMapItemView(indexMarker)
        aeroGCSMap1.addMapItemView(indexMarker)


        aeroGCSMap.removeMapItemView(rPMarker)
        aeroGCSMap1.addMapItemView(rPMarker)

        aeroGCSMap.removeMapItemView(indexGeofenceMarker)
        aeroGCSMap1.addMapItemView(indexGeofenceMarker)

        aeroGCSMap.removeMapItemView(mivMarker)
        aeroGCSMap1.addMapItemView(mivMarker)

        aeroGCSMap.removeMapItem(tlAnchor)
        aeroGCSMap1.addMapItem(tlAnchor)

        aeroGCSMap.removeMapItem(brAnchor)
        aeroGCSMap1.addMapItem(brAnchor)

        aeroGCSMap.removeMapItem(headToActiveWp)
        aeroGCSMap1.addMapItem(headToActiveWp)

        aeroGCSMap.removeMapItem(headToTargetWp)
        aeroGCSMap1.addMapItem(headToTargetWp)

        aeroGCSMap.removeMapItem(currHeadLine)
        aeroGCSMap1.addMapItem(currHeadLine)

    }


    function moveAlltoMap()
    {
        aeroGCSMap1.removeMapItemGroup(itemGroup)
        aeroGCSMap.addMapItemGroup(itemGroup)

        aeroGCSMap1.removeMapItem(droneTracker)
        aeroGCSMap.addMapItem(droneTracker)

        aeroGCSMap1.removeMapItem(roiWaypoint)
        aeroGCSMap.addMapItem(roiWaypoint)

        aeroGCSMap1.removeMapItem(homeLocMarker)
        aeroGCSMap.addMapItem(homeLocMarker)

        aeroGCSMap1.removeMapItem(takeOffMarker)
        aeroGCSMap.addMapItem(takeOffMarker)

        aeroGCSMap1.removeMapItem(entryPointMarker)
        aeroGCSMap.addMapItem(entryPointMarker)

        aeroGCSMap1.removeMapItem(landMarker)
        aeroGCSMap.addMapItem(landMarker)

        aeroGCSMap1.removeMapItem(landAltMarker)
        aeroGCSMap.addMapItem(landAltMarker)

        aeroGCSMap1.removeMapItemView(miv)
        aeroGCSMap.addMapItemView(miv)

        aeroGCSMap1.removeMapItemView(locationmarker)
        aeroGCSMap.addMapItemView(locationmarker)

        aeroGCSMap1.removeMapItemView(mapRectItem)
        aeroGCSMap.addMapItemView(mapRectItem)

        aeroGCSMap1.removeMapItemView(missionCircle)
        aeroGCSMap.addMapItemView(missionCircle)

        aeroGCSMap1.removeMapItemView(indexMarker)
        aeroGCSMap.addMapItemView(indexMarker)

        aeroGCSMap1.removeMapItemView(rPMarker)
        aeroGCSMap.addMapItemView(rPMarker)

        aeroGCSMap1.removeMapItemView(indexGeofenceMarker)
        aeroGCSMap.addMapItemView(indexGeofenceMarker)

        aeroGCSMap1.removeMapItemView(mivMarker)
        aeroGCSMap.addMapItemView(mivMarker)

        aeroGCSMap1.removeMapItem(tlAnchor)
        aeroGCSMap.addMapItem(tlAnchor)

        aeroGCSMap1.removeMapItem(brAnchor)
        aeroGCSMap.addMapItem(brAnchor)

        aeroGCSMap.removeMapItem(headToActiveWp)
        aeroGCSMap1.addMapItem(headToActiveWp)

        aeroGCSMap.removeMapItem(headToTargetWp)
        aeroGCSMap1.addMapItem(headToTargetWp)

        aeroGCSMap.removeMapItem(currHeadLine)
        aeroGCSMap1.addMapItem(currHeadLine)

    }
    /*------------------------------------ Offline Mission Plan-----------------------------------*/
    Rectangle {
        id : missonWayPointMainRect
        width: waypointaListWindow.width
        height: ( waypointaListWindow.height)
        anchors.top: missionWaypointListRect.top

        /*-------------------------- Map ----------------------------*/
        AeroGCSMapPlugins{
            id: aeroGCSMapPlugins
        }
        AeroGCSMap {
            id: aeroGCSMap
            visible: true
            anchors.fill: parent
            center: homeCordinate
            anchors.centerIn: parent
            plugin: aeroGCSMapPlugins.myMapsPlugin
            onMapReadyChanged: {
                for (var k = 0; k < aeroGCSMap.supportedMapTypes.length; k++) {
                    if ("Google Satellite" === aeroGCSMap.supportedMapTypes[k].name) {
                        aeroGCSMap.activeMapType = aeroGCSMap.supportedMapTypes[k]
                        return
                    }
                }
            }
            onZoomLevelChanged:{
                updateGrid()
                SettingsHandler.setMapZoomLevel(aeroGCSMap.zoomLevel)
            }
            onCenterChanged: {
                updateGrid()
            }



            function updateGrid() {
                latitude = center.latitude
                longitude = center.longitude
//               var r = CoordinateConverter.wgs84ToEPSG24381(latitude, longitude)
//                utmString = "Zone: " + r.zone + "  Easting: " + r.easting.toFixed(2) + "  Northing: " + r.northing.toFixed(2)

        //        if (r) {
         //           utmString = "Zone: " + r.zone + "  Easting: " + r.easting.toFixed(2) + "  Northing: " + r.northing.toFixed(2)
        //        } else {
        //            utmString = "Conversion failed!"
        //        }
                gridCanvas.requestPaint()
            }

            Canvas {
                id: gridCanvas
                anchors.fill: parent
                opacity:1.0
                renderStrategy: Canvas.Threaded
                antialiasing: true
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    if(gridEnbl){

                        // --- Dynamically adjust grid size ---
                        var cellCount = Math.floor(6 + aeroGCSMap.zoomLevel * 2)
                        if (cellCount < 6) cellCount = 6
                        if (cellCount > 50) cellCount = 50 // performance cap

                        var spacing = width / cellCount
                        ctx.strokeStyle = "orange"//"rgba(255,0,0,0.6)"
                        ctx.lineWidth = 1.2

                        // --- Draw vertical and horizontal grid lines ---
                        for (var i = 0; i <= cellCount; i++) {
                            ctx.beginPath()
                            ctx.moveTo(i * spacing, 0)
                            ctx.lineTo(i * spacing, height)
                            ctx.stroke()
                        }

                        for (var j = 0; j <= cellCount; j++) {
                            ctx.beginPath()
                            ctx.moveTo(0, j * spacing)
                            ctx.lineTo(width, j * spacing)
                            ctx.stroke()
                        }

                        //                    // --- Draw grid labels safely ---
                        //                        ctx.font = "bold 14px Arial"
                        //                        ctx.fillStyle ="white"//StyleGlobalConsts.getGenericTextMapBoxColor() //"black"
                        //                        ctx.textBaseline = "top"

                        var latRange = 180 / cellCount
                        var lonRange = 360 / cellCount

                        for (var i2 = 0; i2 < cellCount; i2++) {
                            for (var j2 = 0; j2 < cellCount; j2++) {
                                var lat = aeroGCSMap.center.latitude + (j2 - cellCount / 2) * latRange
                                var lon = aeroGCSMap.center.longitude + (i2 - cellCount / 2) * lonRange

                                var label = ""
                                //                                try {
                                //                                    var mgrs = CoordinateConverter.latLonToMGRS(lat, lon)
                                //                                    if (mgrs && mgrs.length > 0) {
                                //                                        // Safe split and access
                                //                                        var parts = mgrs.split(" ")
                                //                                        label = parts.length > 0 ? parts[0] : mgrs
                                //                                    } else {
                                //                                        label = lat.toFixed(1) + "," + lon.toFixed(1)
                                //                                    }
                                //                                } catch (e) {
                                //                                    label = lat.toFixed(1) + "," + lon.toFixed(1)
                                //                                }
                                //                                if (label !== undefined && label !== null)
                                //                                    ctx.fillText(label, i2 * spacing + 4, j2 * spacing + 4)
                            }
                        }
                    }
                }
            }


            MapItemView {
                id: repNoFly
                model: nearbyZones
                z: 100
                delegate: MapPolygon {
                    id: noflyPolygon
                    border.width: 0
                    color:modelData.zone_type=== 0 ? "#40FF0000" :"#40FFFF00"
                    // z: 10
                    property var parsedPolygonPoints: []
                    Component.onCompleted: {
                        if (modelData.area_type === 1 && modelData.polygon_points) {
                            try {
                                var parsed = JSON.parse(modelData.polygon_points)
                                var coords = []
                                for (var i = 0; i < parsed.length; i++) {
                                    coords.push(QtPositioning.coordinate(parsed[i].lat, parsed[i].lon))
                                }
                                parsedPolygonPoints = coords
                            } catch(e) {
                                console.log("Error parsing polygon points", e)
                                parsedPolygonPoints = []
                            }
                        }
                    }
                    path: pathController.generateAreaPath(
                              QtPositioning.coordinate(
                                  modelData.latitude,
                                  modelData.longitude
                                  ),
                              modelData.radius,
                              modelData.area_type,
                              100,
                              parsedPolygonPoints
                              )
                }
            }


            MouseArea {
                id: mapAreaClick
                anchors.rightMargin: StyleGlobalConsts.windowWidth()*0.003
                anchors.horizontalCenterOffset: -1
                anchors.fill: aeroGCSMap
                anchors.centerIn: aeroGCSMap
                propagateComposedEvents : true
                hoverEnabled: false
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

                onClicked:{
                    if(mouse.button === Qt.RightButton && currentMissionType === 0 && VerticalPlanGeneration.getVerticalPlanFlag() === 0)
                    {
                        mapAreaClick.enabled = true
                        roiCoord = aeroGCSMap.toCoordinate((Qt.point((mouse.x),(mouse.y))));
                        roiWaypoint.visible = false
                        var pos = mapToItem(roiContextMenu, 0, height)
                        roiContextMenu.open(pos.x - roiContextMenu.width * 0.0001 , pos.y - roiContextMenu.height * 0.00001)
                        roiContextMenu.x =  mapAreaClick.mouseX
                        roiContextMenu.y =  mapAreaClick.mouseY
                        roiContextMenu.visible = true
                    }
                    else{
                        cameraVisible()
                        pathController.clearCompletedPath()
                        vehicleTypeSelect()
                        if(detailsFenceSep.visible === true) //(wpFenceSwitch.checked === true)
                        {
                            var cordinate = aeroGCSMap.toCoordinate((Qt.point((mouse.x),(mouse.y))));
                            cordinate.altitude = flightAltitudeRect.textBoxText
                            Geofence.addGeoFenceAsset(cordinate, flightAltitudeRect.textBoxText, flightSpeedRect.textBoxText, "coord")
                            pathController.addGeofenceCoordinates(cordinate);
                        }
                        else if(rallySwitchStatus === true && RallyPoint.getRallyCount() < 6){
                            cordinate = aeroGCSMap.toCoordinate((Qt.point((mouse.x),(mouse.y))));
                            RallyPoint.addRallyPointAsset(cordinate, flightAltitudeRect.textBoxText, flightSpeedRect.textBoxText, "coord")
                        }
                        else if(rallySwitchStatus === true &&  RallyPoint.getRallyCount() === 6){
                            rallyPointMessage.show()
                        }
                        else
                        {
                            isPlanSaved = false
                            addRallySwitch.checked = false
                            if(currentMissionType === 0 && detailsWaypSep.visible === true){
                                m_listView.focus = m_listView.currentIndex
                                cordinate = aeroGCSMap.toCoordinate((Qt.point((mouse.x),(mouse.y))));
                                editGimblePitch.text =LocalStrings.getLocalTextValue("two0")
                                editGimbleYaw.text = LocalStrings.getLocalTextValue("two0")
                                editGimbleRoll.text = LocalStrings.getLocalTextValue("two0")
                                editHoverTime.text =LocalStrings.getLocalTextValue("two0")
                                cameraActionStatus = 0
                                objectDropStatus = 0
                                cameraActionSwitch.checked = false
                                objectDropSwitch.checked = false
                                Lists.addAsset( cordinate,  flightAltitudeRect.textBoxText ,
                                               flightSpeedRect.textBoxText,"waypoint",
                                               editGimblePitch.text,
                                               editGimbleYaw.text,
                                               editGimbleRoll.text,
                                               editHoverTime.text,
                                               "0",
                                               cameraActionStatus,
                                               objectDropStatus)
                                pathController.addGeoCoordinates(cordinate);
                                var r = CoordinateConverter.wgs84ToEPSG24381(Lists.getLatitudeFromList(m_listView.currentIndex).toFixed(6), Lists.getLongitudeFromList(m_listView.currentIndex).toFixed(6))
                                flightLatitudeRect.textBoxText = r.easting.toFixed(2)//Lists.getLatitudeFromList(m_listView.currentIndex).toFixed(6)
                                flightLongitudeRect.textBoxText = r.northing.toFixed(2)//Lists.getLongitudeFromList(m_listView.currentIndex).toFixed(6)
                                var eastNorthToLatLong = CoordinateConverter.epsg24381ToWGS84(flightLatitudeRect.textBoxText,flightLongitudeRect.textBoxText)
                                 takeofftoentryRectText.text = eastNorthToLatLong.latitude.toFixed(6)
                                 entrytofirstRectText.text = eastNorthToLatLong.longitude.toFixed(6)
//                                mgrsString = CoordinateConverter.latLonToMGRS(Lists.getLatitudeFromList(m_listView.currentIndex).toFixed(6), Lists.getLongitudeFromList(m_listView.currentIndex).toFixed(6))
//                                landstarttolandRectText.text = mgrsString
                                flightAltitudeRect.textBoxText = Lists.getAltitudeFromList(m_listView.currentIndex).toFixed(2)
                                flightSpeedRect.textBoxText = Lists.getSpeedFromList(m_listView.currentIndex).toFixed(2)
                                editGimbleRoll.text = Lists.getGimbalRollFromList(m_listView.currentIndex)
                                editGimblePitch.text = Lists.getGimbalPitchFromList(m_listView.currentIndex)
                                editGimbleYaw.text = Lists.getGimbalYawFromList(m_listView.currentIndex)
                                editHoverTime.text = Lists.getDoConditionalDelayFromList(m_listView.currentIndex)
                                cameraActionSwitch.checked = Lists.getCameraActionFromList(m_listView.currentIndex)
                                objectDropSwitch.checked = Lists.getObjectDropActionFromList(m_listView.currentIndex)
                                roiContextMenu.close()
                                if(SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("plane") || SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("quadPlane"))
                                {
                                    if(Lists.getListCount() > 0){
                                        landAltCoord = VehicleTypeManager.calcLandAltCoord()
                                        landAltMarker.landAltMarkerSignal()
                                    }
                                    else {
                                        landAltMarker.landAltMarkerSignal()
                                    }
                                }
                            }
                        }
                    }
                }
            }
            MapQuickItem {
                id: headToActiveWp
                z: 14
                visible: isSerialPortOpen
                coordinate: QtPositioning.coordinate(currentLatitude, currentLongitude)
                sourceItem: Rectangle {
                    id: headToActiveWpImage
                    width: 2
                    height: StyleGlobalConsts.windowHeight() * 2
                    color: StyleGlobalConsts.getHeadToActiveWpColor()
                    radius: width / 2
                }
                transform: Rotation {
                    id: headToActiveWprotationAngle
                    angle: activeHeadAngle
                }
            }
            MapQuickItem {
                id: headToTargetWp
                z: 15
                visible: isSerialPortOpen
                coordinate: QtPositioning.coordinate(currentLatitude, currentLongitude)
                sourceItem: Rectangle {
                    id: headToTargetWpImage
                    width: 2
                    height: StyleGlobalConsts.windowHeight() * 2
                    color: StyleGlobalConsts.getHeadToTargetWpColor()
                    radius: width / 2
                }
                transform: Rotation {
                    id: headToTargetWprotationAngle
                    angle: desiredHeadAngle;
                }
            }
            MapQuickItem {
                id: currHeadLine
                z: 17
                visible: isSerialPortOpen
                coordinate: QtPositioning.coordinate(currentLatitude,currentLongitude)
                sourceItem: Rectangle {
                    id: currHeadLineImage
                    width: 2
                    height: StyleGlobalConsts.windowHeight() * 2
                    color: "red"
                    radius: width / 2
                }
                transform: Rotation {
                    id: currHeadLinerotationAngle
                    angle: currHeadAngle;
                }
            }

            /*------------------------------------- Marker To Track Waypoint---------------------------------*/
            MapQuickItem {
                id: droneTracker
                z:15
                coordinate: QtPositioning.coordinate(currentLatitude,currentLongitude)
                sourceItem: Image {
                    id: trackingImage
                    source:  "../Assets/drone2.png"
                    height: StyleGlobalConsts.windowHeight() * 0.03
                    width: StyleGlobalConsts.windowHeight() * 0.03
                    fillMode: Image.PreserveAspectFit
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


            ContextMenu{
                id : removeROIContextMenu
                anchors.centerIn: parent
                contextMenuWidth:parent.width*0.07
                contextMenuHeight:parent.height*0.04
                contextMenuRadius : 10
                contextMenuHoverEnable: false
                contextMenuItemHeight : contextMenuHeight
                menuItems: ["Remove ROI"]
                leftMargin: parent.width*0.0085
                onItemOpened: {
                    if (menuItem === menuItems[0]) {
                        roiWaypoint.visible = false
                        roiCoord = QtPositioning.coordinate(0,0)
                        RegionOfInterest.setIsROIAdded(false)
                        removeROIContextMenu.close()
                    }
                }
            }
            ContextMenu{
                id : roiContextMenu
                contextMenuHeight: parent.height*0.035
                contextMenuWidth:parent.width*0.055
                visible: false
                spacing: 0
                contextMenuItemHeight :contextMenuHeight
                contextMenuHoverEnable: true
                menuItems: [LocalStrings.getLocalTextValue("addROI")]
                leftMargin: parent.width*0.009
                onItemOpened: {
                    if (menuItem === menuItems[0]) {
                        roiWaypoint.visible = true
                        RegionOfInterest.setIsROIAdded(true)
                        RegionOfInterest.setROILatitude(roiCoord.latitude)
                        RegionOfInterest.setROILongitude(roiCoord.longitude)
                        roiContextMenu.close()
                    }
                }
                MouseArea{
                    anchors.fill:roiContextMenu
                    onClicked: {
                        roiContextMenu.close()
                    }
                }
            }

            GenericTextMapMarker{
                id: roiWaypoint
                coordinate : roiCoord
                enableDrag :true
                text: LocalStrings.getLocalTextValue("r")
                color:StyleGlobalConsts.getGenericTextMapBoxColor()
                mouseArea.acceptedButtons: Qt.LeftButton | Qt.RightButton
                onCoordinateChanged: {
                    RegionOfInterest.setROILatitude(roiCoord.latitude)
                    RegionOfInterest.setROILongitude(roiCoord.longitude)
                }
                mouseArea.onClicked :
                {
                    GCSLogs.i(t, LocalStrings.getLocalTextValue("addROI")+ " "+LocalStrings.getLocalLogsTextValue("btnClkd"));
                    removeROIContextMenu.x =  mapAreaClick.mouseX
                    removeROIContextMenu.y =  mapAreaClick.mouseY
                    var pos = mapToItem(removeROIContextMenu, 0, height)
                    removeROIContextMenu.open(removeROIContextMenu.x, removeROIContextMenu.y)
                }
                mouseArea.onReleased: {
                    GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("rmvRoi")+ " "+LocalStrings.getLocalLogsTextValue("btnClkd"));
                    removeROIContextMenu.close()
                }
            }

            /*---------------------------To Place Home Marker-----------------------------*/
            GenericTextMapMarker{
                id: homeLocMarker
                z:12
                coordinate : homeCordinate
                enableDrag :false
                visible: true
                text: LocalStrings.getLocalTextValue("h")
                onCoordinateChanged:{
                    homeToFirstWpPath()
                }
            }

            GenericTextMapMarker {
                id: takeOffMarker
                z:13
                enableDrag :false
                text: LocalStrings.getLocalTextValue("t")
                color: StyleGlobalConsts.getGenericTextMapBoxColor()
                visible: false
                changeColor : StyleGlobalConsts.getGenericTextMapBoxColor()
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

                    }
                }
            }

            GenericTextMapMarker{
                id:entryPointMarker
                coordinate:  takeEntryptCoord
                enableDrag :true
                z:15
                text: LocalStrings.getLocalTextValue("e")
                color: StyleGlobalConsts.getGenericTextMapBoxColor()
                visible: true
                changeColor: StyleGlobalConsts.getGenericTextMapBoxColor()
                onTakeoffEntryPointSignal: {
                    entryPointMarker.coordinate = takeEntryptCoord
                    loadTakeOffPath()
                }
                onCoordinateMoved:{
                    isTakeoffEntryPointDragged = true
                }
                onCoordinateChanged: {
                    takeEntryptCoord = coordinate
                    if(entryPointMarker.enabled === true){
                        SettingsHandler.setTakeOffCoord(takeOffMarker.coordinate, entryPointMarker.coordinate)

                    }
                    loadTakeOffPath()
                    updatetakeOffTofirstDis()
                    updatetakeOffToentryDist()
                }
                mouseArea.onPressed: {
                    loadWaypointsWindow()
                    waypointcomp()
                }

            }

            GenericTextMapMarker{
                id: landMarker
                z:12
                enableDrag :true
                text: LocalStrings.getLocalTextValue("l")
                color: StyleGlobalConsts.getGenericTextMapBoxColor()
                visible: true
                changeColor: StyleGlobalConsts.getGenericTextMapBoxColor()
                onCoordinateChanged: {
                    loadLandPath()
                    updatelandlastpntdist()
                    updatelandAlttoLandPoint()
                    SettingsHandler.setLandCoord(landMarker.coordinate)
                }
                mouseArea.onPressed: {
                    loadWaypointsWindow()
                    waypointcomp()
                }
            }

            GenericTextMapMarker{
                id: landAltMarker
                z:30
                coordinate : landAltCoord
                enableDrag :true
                text: LocalStrings.getLocalTextValue("lS")
                color: StyleGlobalConsts.getGenericTextMapBoxColor()
                visible: true
                onLandAltMarkerSignal : {
                    landAltMarker.coordinate = landAltCoord
                    landMarker.coordinate = MySerialPort.isSerialPortOpen()? QtPositioning.coordinate(currentLatitude,currentLongitude,currentAltitude): homeLocMarker.coordinate
                    loadLandPath()
                }
                onCoordinateMoved:{
                    isLandAltMarkerDragged = true
                }
                onCoordinateChanged: {
                    landAltCoord = coordinate
                    loadLandPath()
                    updatelandlastpntdist()
                    updatelandAlttoLandPoint()
                    if(landAltMarker.enabled === true){
                        SettingsHandler.setLandAltCoord(landAltMarker.coordinate)
                    }
                }
                mouseArea.onPressed: {
                    loadWaypointsWindow()
                    waypointcomp()
                }

            }
            MapItemGroup {
                id: itemGroup
                MapPolyline {
                    id:completedPathLine
                    z: miv2.z + 3
                    line.width: 3
                    line.color: StyleGlobalConsts.getWyPtnPolyClr()
                    path: []
                }

                MapPolyline {
                    id:polylineId
                    z: miv2.z + 1
                    line.width: Qt.platform.os == "android" ? 3: 3
                    line.color:StyleGlobalConsts.getGenericTextMapBoxColor()
                }


                MapPolyline {
                    id:homeTofirstWpPolyline
                    z: miv2.z + 1
                    line.width: Qt.platform.os == "android" ? 3: 3
                    line.color: StyleGlobalConsts.getGenericTextMapBoxColor()
                }

                MapPolyline {
                    id:takeOffPolyline
                    z: miv2.z + 1
                    line.width: Qt.platform.os == "android" ? 3: 2.5
                    line.color:StyleGlobalConsts.getGenericTextMapBoxColor()
                }

                MapPolyline {
                    id:landPolyline
                    z: miv2.z + 1
                    line.width: Qt.platform.os == "android" ? 3: 2.5
                    line.color: StyleGlobalConsts.getGenericTextMapBoxColor()
                }

                MapPolyline {
                    id:geofencePolylineId
                    z: miv2.z + 1
                    line.width: Qt.platform.os == "android" ? 4 : 2.8
                    line.color:StyleGlobalConsts.getFenceDelegteClr()
                    path: [ ]
                }
                MapRectangle {
                    id: mainMapBoundary
                    z: miv2.z + 1
                    color:StyleGlobalConsts.getMapBoundryColor()
                    border.width: 4
                    border.color:StyleGlobalConsts.getFenceDelegteClr()
                    visible: true
                    topLeft {
                        latitude:tlAnchor.coordinate.latitude
                        longitude: tlAnchor.coordinate.longitude
                    }
                    bottomRight {
                        latitude:brAnchor.coordinate.latitude
                        longitude: brAnchor.coordinate.longitude
                    }
                    MouseArea {
                        id: dragArea
                        anchors.fill: parent
                        drag.target: parent
                        enabled: tlAnchor.visible && brAnchor.visible

                        onPositionChanged: {
                            // Update the rectangle coordinates based on drag movement
                            var deltaLat = dragArea.mouseY / mainMapBoundary.map.pixelSize
                            var deltaLon = dragArea.mouseX / mainMapBoundary.map.pixelSize

                            mainMapBoundary.topLeft.latitude -= deltaLat
                            mainMapBoundary.topLeft.longitude += deltaLon

                            mainMapBoundary.bottomRight.latitude -= deltaLat
                            mainMapBoundary.bottomRight.longitude += deltaLon

                            tlAnchor.coordinate = QtPositioning.coordinate(mainMapBoundary.topLeft.latitude,mainMapBoundary.topLeft.longitude)
                            brAnchor.coordinate = QtPositioning.coordinate(mainMapBoundary.bottomRight.latitude,mainMapBoundary.bottomRight.longitude)
                        }
                        onReleased: {
                            tlAnchor.coordinate = QtPositioning.coordinate(mainMapBoundary.topLeft.latitude,mainMapBoundary.topLeft.longitude)
                            brAnchor.coordinate = QtPositioning.coordinate(mainMapBoundary.bottomRight.latitude,mainMapBoundary.bottomRight.longitude)
                            offlineMapWdget.handleChanges()
                        }
                    }
                    function updateRectLocn(){
                        topLeft = MissionHelper.calcDestinationGeocoordFromHeading(aeroGCSMap.center,200,315);
                        bottomRight = MissionHelper.calcDestinationGeocoordFromHeading(aeroGCSMap.center,200,135);
                        tlAnchor.coordinate = topLeft
                        brAnchor.coordinate = bottomRight
                    }
                }

            }

            MapItemView {
                id: miv
                visible: vectorMap
                z: 10
                parent: aeroGCSMap
                model: geoJsoner.model
                delegate: ShapeDelegate {

                }
            }

            MapItemView {
                id : locationmarker
                z: miv2.z + 1
                model: markerModel
                visible: false
                delegate:markerLocations
            }

            MapItemView {
                id: mapRectItem
                visible: true
                model: RectList
                z: 1000
                delegate: MapPolygon {
                    id: polygon11
                    color: StyleGlobalConsts.getTransparentColor()
                    border.color: StyleGlobalConsts.getMapItmClr()
                    opacity: 0.6
                    border.width: 3.5
                    property var polygonPath: [
                        QtPositioning.coordinate(model.getFirstLat, model.getFirstLong),
                        QtPositioning.coordinate(model.getSecLat, model.getSecLong),
                        QtPositioning.coordinate(model.getThirdLat, model.getThirdLong),
                        QtPositioning.coordinate(model.getFourthLat, model.getFourthLong)
                    ]
                    path: polygonPath
                }
            }
            /*------------------------------VTOL Circle  -------------------------------------*/
            MapItemView {
                id : missionCircle
                z: miv2.z + 1
                height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                width: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                model: Lists
                visible: false
                delegate:genericMapCircle
            }

            /*---------------------------To Place Marker At Waypoints-----------------------------*/
            MapItemView {
                id : indexMarker
                x: 0
                y: 0
                z: miv2.z + 1
                height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                width: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                model: Lists
                delegate: missionDelegateComp
            }

            /*---------------------------To Place Marker At Geofence Waypoints-----------------------------*/
            MapItemView {
                id : indexGeofenceMarker
                x: 0
                y: 0
                z: miv2.z + 1
                height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                width: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                model: Geofence
                delegate: fenceDelegateComp
            }

            /*---------------------------To Place Marker At Rallypoints-----------------------------*/
            MapItemView {
                id : rPMarker
                x: 0
                y: 0
                z: miv2.z + 1
                height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                width: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
                model: RallyPoint
                delegate: rallyPointDelegateComp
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
                                if(currentMissionType === 1 || currentMissionType === 3 || currentMissionType === 4 || currentMissionType === 0)
                                {
                                    return (StyleGlobalConsts.getAssetPath()+"camerawypt.png")

                                }

                            }

                        }
                    }
                }
            }

            GenericTextMapMarker{
                id: tlAnchor
                z:30
                coordinate : mainMapBoundary.topLeft
                enableDrag : mainMapBoundary.visible
                visible: mainMapBoundary.visible
                h : StyleGlobalConsts.windowHeight() * 0.025
                text: ""
                changeColor:StyleGlobalConsts.getGenericTextMapBoxColor()
                color:StyleGlobalConsts.getGenericTextMapBoxColor()
                colorActive:StyleGlobalConsts.getGenericTextMapActivColor()
                onCoordinateMoving:{
                    if(tlAnchor.x > brAnchor.x)
                        tlAnchor.x = brAnchor.x-0.01
                    if(tlAnchor.y > brAnchor.y)
                        tlAnchor.y = brAnchor.y-0.01
                    mainMapBoundary.topLeft = tlAnchor.coordinate
                }
                mouseArea.onReleased: offlineMapWdget.handleChanges()
            }

            GenericTextMapMarker {
                id: brAnchor
                z: 30
                coordinate: mainMapBoundary.bottomRight
                enableDrag: mainMapBoundary.visible
                visible: mainMapBoundary.visible
                h : StyleGlobalConsts.windowHeight() * 0.025
                text: ""
                changeColor:StyleGlobalConsts.getGenericTextMapBoxColor()
                color: StyleGlobalConsts.getGenericTextMapBoxColor()
                colorActive: StyleGlobalConsts.getGenericTextMapActivColor()
                onCoordinateMoving: {
                    if (brAnchor.x < tlAnchor.x)
                        brAnchor.x = tlAnchor.x + 0.01
                    if (brAnchor.y < tlAnchor.y)
                        brAnchor.y = tlAnchor.y + 0.01
                    mainMapBoundary.bottomRight = brAnchor.coordinate
                }
                mouseArea.onReleased: offlineMapWdget.handleChanges()
            }
        }


        // This map working after the camera fullscreen
        AeroGCSMap {
            id: aeroGCSMap1
            gesture.enabled: true
            gesture.acceptedGestures : MapGestureArea.NoGesture
            visible: false
            anchors.fill: parent
            anchors.centerIn: parent
            plugin: aeroGCSMapPlugins.myMapsPlugin
            center: aeroGCSMap.center
            bearing :aeroGCSMap.bearing
            zoomLevel: aeroGCSMap.zoomLevel
            z: aeroGCSMap.z + 1
            color: StyleGlobalConsts.getTransparentColor()

            onMapReadyChanged: {
                for (var i = 0; i < aeroGCSMap1.supportedMapTypes.length; i++) {
                    if ("CustomURL Custom" === aeroGCSMap1.supportedMapTypes[i].name) {
                        aeroGCSMap1.activeMapType =  aeroGCSMap1.supportedMapTypes[i]
                        return
                    }
                }
            }

            MapItemView {
                id: miv2
                visible: vectorMap
                z: 10
                parent: aeroGCSMap1
                model: geoJsoner.model
                delegate: ShapeDelegate {
                }
            }
        }
        /*---------------------------------- Waypoint Widget Rectangle------------------------------------------*/
        Rectangle {
            id : plotWaypointsListRect
            visible: false
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            height: Qt.platform.os === "android" ? (StyleGlobalConsts.windowHeight() * 0.85) : (StyleGlobalConsts.windowHeight() * 0.5)
            width:  Qt.platform.os === "android" ? (StyleGlobalConsts.windowWidth() * 0.85) : (StyleGlobalConsts.windowWidth() * 0.20)
            radius: 10
            z: 20
            anchors.top: missonWayPointMainRect.top
            anchors.topMargin: Qt.platform.os === "android" ? (missonWayPointMainRect.height * 0.06) : (missonWayPointMainRect.height * 0.15)
            anchors.right: missonWayPointMainRect.right
            anchors.rightMargin: (missonWayPointMainRect.height * 0.02)
            ScrollView {
                id: waypointsScrollview
                clip: true
                anchors.fill: parent
                ScrollBar.vertical.policy:Qt.platform.os == "android" ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
                Flickable {
                    id : waypointsFlickable
                    contentHeight: Qt.platform.os == "android" ? missonWayPointMainRect.height * 1.4 * StyleGlobalConsts.getRatio() : plotWaypointsListRect.height*1.6
                    width: Qt.platform.os == "android" ? parent.width : parent.width

                    Rectangle{
                        id :wayFenceHeadRect
                        width: plotWaypointsListRect.width
                        height: plotWaypointsListRect.width * 0.12
                        anchors.left: parent.left
                        anchors.top: parent.top
                        color: StyleGlobalConsts.getBackgroundSecondaryColor()

                        GCSSeperator {
                            id:detailsWaypSep
                            visible: true
                            height: 3
                            width: plotWaypointsListRect.width* 0.4
                            color: StyleGlobalConsts.getThemeColor()
                            opacity: 1.0
                            anchors.top: parent.bottom
                        }
                        GCSSeperator {
                            id:detailsFenceSep
                            visible: false
                            height: 3
                            width: plotWaypointsListRect.width* 0.4
                            color: StyleGlobalConsts.getThemeColor()
                            opacity: 1.0
                            anchors.left: parent.left
                            anchors.leftMargin: plotWaypointsListRect.width * 0.4
                            anchors.top: parent.bottom
                        }
                    }
                    Rectangle{
                        id:waypointHeadingRect
                        width: plotWaypointsListRect.width * 0.4
                        height: plotWaypointsListRect.width * 0.1
                        anchors.left: parent.left
                        anchors.leftMargin: plotWaypointsListRect.width * 0.01
                        anchors.top: parent.top
                        anchors.topMargin: plotWaypointsListRect.width*0.01
                        color: StyleGlobalConsts.getBackgroundSecondaryColor()
                        Label {
                            id: waypointHeadingLabel
                            text: LocalStrings.getLocalTextValue("waypointLabel")
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.styleName: Font.Normal
                            font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                            color: StyleGlobalConsts.whiteColor()
                            width: plotWaypointsListRect.width * 0.1
                            height: plotWaypointsListRect.width * 0.2
                            anchors.left: parent.left
                            anchors.leftMargin: plotWaypointsListRect.width * 0.072
                            anchors.top: parent.top
                            anchors.topMargin: plotWaypointsListRect.width*0.02
                            opacity: 1.0
                        }
                        MouseArea {
                            id: waypointHeadingArea
                            anchors.fill: parent
                            onClicked: {
                                cameraSelectSwitch.visible = true
                                loadWaypointsWindow()
                                indexGeofenceMarker.visible = true
                                indexMarker.enabled = true
                                entryPointMarker.enableDrag = true
                                landAltMarker.enableDrag = true
                                landMarker.enableDrag = true
                                isFenceEnabled = false
                            }
                        }
                    }

                    Rectangle{
                        id:fenceHeadingRect
                        width: plotWaypointsListRect.width * 0.28
                        height: plotWaypointsListRect.width * 0.1
                        anchors.left:waypointHeadingRect.right
                        anchors.leftMargin: plotWaypointsListRect.width * 0.08
                        anchors.top: parent.top
                        anchors.topMargin: plotWaypointsListRect.width*0.01
                        color: StyleGlobalConsts.getBackgroundSecondaryColor()
                        Label {
                            id: fenceHeadingLabel
                            text: LocalStrings.getLocalTextValue("fence")
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.styleName: Font.Normal
                            font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                            color: StyleGlobalConsts.getMsgBoxColor()
                            width: plotWaypointsListRect.width * 0.1
                            height: plotWaypointsListRect.width * 0.2
                            anchors.top: parent.top
                            anchors.topMargin: plotWaypointsListRect.width*0.02
                            anchors.left: fenceHeadingRect.left
                            anchors.leftMargin: plotWaypointsListRect.width * 0.04
                        }
                        MouseArea{
                            id:fenceHeadingArea
                            anchors.fill: parent
                            onClicked: {
                                loadFenceWindow()
                                fenceSlider.value = SettingsHandler.getFenceArea()
                            }
                        }
                    }

                    Rectangle{
                        id: closeButtonBgRect
                        width: StyleGlobalConsts.defaultButtonHeight()*0.9
                        height: StyleGlobalConsts.defaultButtonHeight()*0.9
                        radius: StyleGlobalConsts.defaultButtonHeight()
                        anchors.right: parent.right
                        anchors.rightMargin: plotWaypointsListRect.width * 0.05
                        anchors.top: parent.top
                        anchors.topMargin: plotWaypointsListRect.width*0.015
                        color:StyleGlobalConsts.getBackgroundSecondaryColor()
                        Image {
                            id: closeImage
                            source: "qrc:/Assets/HellaGCSTheme/closeBtn.png"
                            height: closeButtonBgRect.height * 0.45
                            width: closeButtonBgRect.width * 0.45
                            anchors.centerIn: parent
                            smooth: true
                            fillMode: Image.PreserveAspectFit
                        }
                        MouseArea {
                            id : closeImageMouseArea
                            anchors.fill: parent
                            onClicked: {
                                plotWaypointsListRect.visible = false
                                attitudeWidget.visible = true
                                addRallySwitch.checked = false
                                rallySwitchStatus = false
                            }
                        }
                    }
                    GCSSeperator {
                        id:camDetailsSep
                        visible: false
                        height: 2
                        width: plotWaypointsListRect.width
                        color: StyleGlobalConsts.getCamrSepClr()
                        anchors.top: waypointHeadingRect.top
                        anchors.topMargin: plotWaypointsListRect.width*0.12
                    }
                    Rectangle{
                        id :camDetailsRect
                        anchors.left: parent.left
                        anchors.top:camDetailsSep.bottom
                        anchors.topMargin: camDetailsSep.height*0.08
                        height: plotWaypointsListRect.width * 0.1
                        width: plotWaypointsListRect.width
                        color: StyleGlobalConsts.getBackgroundPrimaryColor()
                        Label{
                            id: camDetailsLabel
                            text: LocalStrings.getLocalTextValue("waypointDetails")
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.styleName: Font.Normal
                            font.pixelSize: Qt.platform.os == "android" ? StyleGlobalConsts.getSmallLabelPixelSize() : StyleGlobalConsts.getRPASettingsLabelPixelSize()
                            anchors.left: parent.left
                            anchors.leftMargin: (plotWaypointsListRect.width * 0.08)
                            anchors.top: parent.top
                            anchors.topMargin: camDetailsRect.width * 0.013
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                            height: plotWaypointsListRect.height * 0.001
                            width: (plotWaypointsListRect.width * 0.82)
                        }
                        Rectangle{
                            id: cameraSelectSwitch
                            visible: true
                            width:parent.width * 0.042
                            height: parent.height
                            anchors.right: parent.right
                            anchors.rightMargin: (plotWaypointsListRect.width * 0.08)
                            anchors.top: parent.top
                            anchors.topMargin: camDetailsRect.height * 0.017
                            color: StyleGlobalConsts.getTransparentColor()
                            Image {
                                id : cameraSelectSwitchImage
                                width: cameraSelectSwitch.width
                                height: cameraSelectSwitch.height
                                anchors.centerIn: parent
                                fillMode: Image.PreserveAspectFit
                                source: StyleGlobalConsts.getThemeAssetPath("asset") + "downArrow.png"
                                rotation: 180
                            }
                            MouseArea{
                                anchors.fill : parent
                                onClicked: {
                                    if(detailsWaypSep.visible === true){
                                        if(cameraCameraDetailsRect.visible === true)
                                        {
                                            cameraSelectSwitchImage.rotation = 360
                                            cameraCameraDetailsRect.visible = false
                                            waypointDetailsFlag = false
                                            setWidgetHeight()
                                            waypointSelectRect.visible = false
                                            if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadCopter") || VehicleTypeManager.getVehicleType() === ""){
                                                missionStatSep.anchors.bottomMargin = plotWaypointsListRect.height*0.04
                                            }
                                        }
                                        else{
                                            cameraSelectSwitchImage.rotation = 180
                                            cameraCameraDetailsRect.visible = true
                                            waypointDetailsFlag = true
                                            setWidgetHeight()
                                            waypointSelectRect.visible = true
                                            if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadCopter") || VehicleTypeManager.getVehicleType() === ""){
                                                missionStatSep.anchors.bottomMargin = (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? plotWaypointsListRect.height*0.008 : plotWaypointsListRect.height*0.01
                                            }
                                        }
                                    }
                                    else{
                                        cameraCameraDetailsRect.visible = true
                                        waypointDetailsFlag = true
                                    }
                                }
                            }
                        }
                    }

                    Rectangle{
                        id :waypointSelectRect
                        anchors.left: parent.left
                        anchors.top:camDetailsRect.bottom
                        anchors.topMargin: plotWaypointsListRect.height*0.01
                        height: plotWaypointsListRect.height * 0.06
                        width: plotWaypointsListRect.width
                        color: StyleGlobalConsts.getBackgroundPrimaryColor()
                        Label{
                            id: waypointSelectLabel
                            text: LocalStrings.getLocalTextValue("selectWaypoint")
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.styleName: Font.Normal
                            font.pixelSize: Qt.platform.os == "android" ? StyleGlobalConsts.getSmallLabelPixelSize() : StyleGlobalConsts.getTextEditLabelPixelSize()
                            anchors.left: parent.left
                            anchors.leftMargin: (plotWaypointsListRect.width * 0.08)
                            anchors.top: parent.top
                            anchors.topMargin: camDetailsRect.width * 0.016
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                            height: plotWaypointsListRect.height * 0.001
                            width: (plotWaypointsListRect.width * 0.82)
                        }

                        GenericComboBox {
                            id : listView
                            anchors.right: parent.right
                            anchors.rightMargin: StyleGlobalConsts.windowWidth() * 0.04
                            anchors.top: parent.top
                            anchors.topMargin: camDetailsRect.width * 0.013
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.2
                            backrecColor:StyleGlobalConsts.getTransparentColor()
                            borderColor: StyleGlobalConsts.getTextSecondaryColor()
                            model: Lists.getListIndicesStartingFromOne()
                            setText: listView.currentIndex + 1
                            onCurrentIndexChanged: {
                                if(detailsWaypSep.visible === true){
                                    listView.model =Lists.getListIndicesStartingFromOne()
                                    listView.focus = true
                                    listView.setText = listView.currentIndex + 1
                                    var r = CoordinateConverter.wgs84ToEPSG24381(Lists.getLatitudeFromList(listView.currentIndex).toFixed(6), Lists.getLongitudeFromList(listView.currentIndex).toFixed(6))
                                    flightLatitudeRect.textBoxText = r.easting.toFixed(2)//Lists.getLatitudeFromList(listView.currentIndex).toFixed(6)
                                    flightLongitudeRect.textBoxText =r.northing.toFixed(2) //Lists.getLongitudeFromList(listView.currentIndex).toFixed(6)
                                   var eastNorthToLatLong = CoordinateConverter.epsg24381ToWGS84(flightLatitudeRect.textBoxText,flightLongitudeRect.textBoxText)
                                    takeofftoentryRectText.text = eastNorthToLatLong.latitude.toFixed(6)
                                    entrytofirstRectText.text = eastNorthToLatLong.longitude.toFixed(6)
//                                    mgrsString = CoordinateConverter.latLonToMGRS(Lists.getLatitudeFromList(listView.currentIndex).toFixed(6), Lists.getLongitudeFromList(listView.currentIndex).toFixed(6))
//                                    landstarttolandRectText.text = mgrsString
                                    flightAltitudeRect.textBoxText = Lists.getAltitudeFromList(listView.currentIndex).toFixed(2)
                                    flightSpeedRect.textBoxText = Lists.getSpeedFromList(listView.currentIndex).toFixed(2)
                                    editGimbleRoll.text = Lists.getGimbalRollFromList(listView.currentIndex)
                                    editGimblePitch.text = Lists.getGimbalPitchFromList(listView.currentIndex)
                                    editGimbleYaw.text = Lists.getGimbalYawFromList(listView.currentIndex)
                                    editHoverTime.text = Lists.getDoConditionalDelayFromList(listView.currentIndex)
                                    cameraActionSwitch.checked = Lists.getCameraActionFromList(listView.currentIndex)
                                    objectDropSwitch.checked = Lists.getObjectDropActionFromList(listView.currentIndex)
                                }
                                else{
                                    listView.model = Geofence.getListGeoFenceStartingFromOne()
                                    listView.focus = true
                                    listView.setText = listView.currentIndex + 1
                                    var r = CoordinateConverter.wgs84ToEPSG24381(Geofence.getFenceLatitudeFromList(listView.currentIndex).toFixed(6), Geofence.getFenceLongitudeFromList(listView.currentIndex).toFixed(6))
                                    flightLatitudeRect.textBoxText = r.easting.toFixed(2)//Geofence.getFenceLatitudeFromList(listView.currentIndex).toFixed(6)
                                    flightLongitudeRect.textBoxText = r.northing.toFixed(2)//Geofence.getFenceLongitudeFromList(listView.currentIndex).toFixed(6)
                                }
                            }
                        }
                    }
                    /*-------------------------------- Flight Latitude--------------------------------*/
                    Rectangle{
                        id : cameraCameraDetailsRect
                        color: StyleGlobalConsts.getTransparentColor()
                        height: plotWaypointsListRect.width*1.23
                        width: plotWaypointsListRect.width
                        anchors.top: waypointSelectRect.bottom
                        GenericRectangle {
                            id : takeOffalt
                            textBoxwidth: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                            visible:false
                            enabled: editEnabled
                            anchors.top: parent.top
                            anchors.topMargin: (missonWayPointMainRect.height * 0.7 * 0.05)
                            anchors.left: parent.left
                            anchors.leftMargin: (parent.width * 0.08)
                            textBoxText: m_takeOffAltitude
                            textBoxTitle : LocalStrings.getLocalTextValue("takeOffAltitude")
                            textBoxTitleTopMargin:-takeOffalt.height*0.7
                            textBoxUnit : altUnit
                            titleTextColor: StyleGlobalConsts.getThemeColor()
                            color:StyleGlobalConsts.getTransparentColor()
                            border.color: StyleGlobalConsts.getTextSecondaryColor()
                            property double userEnteredAltitude: 0
                            onTextChanged:{
                                var altitudeValue = parseFloat(textBoxText);
                                if (!isNaN(altitudeValue))
                                    userEnteredAltitude = altitudeValue; // Update the userEnteredAltitude property
                            }
                            onTextBoxTextChanged:{
                                if ((takeOffalt.textBoxText <= 0))
                                {
                                    validationMessageBox.messageDescription = LocalStrings.getLocalTextValue("takeOffaltRangeMsg") + SettingsHandler.getUnitDistance() + "."
                                    validationMessageBox.show()
                                }
                            }
                        }

                        GenericRectangle {
                            id : landAlt
                            textBoxwidth: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                            visible:false
                            enabled: editEnabled
                            anchors.verticalCenter: takeOffalt.verticalCenter
                            anchors.right: parent.right
                            anchors.rightMargin: (parent.width * 0.08)
                            textBoxText: m_landAltitude
                            textBoxTitle : LocalStrings.getLocalTextValue("landAltitude")
                            textBoxTitleTopMargin:-landAlt.height*0.7
                            titleTextColor: StyleGlobalConsts.getThemeColor()
                            color:StyleGlobalConsts.getTransparentColor()
                            border.color: StyleGlobalConsts.getTextSecondaryColor()
                            textBoxUnit : altUnit
                            property double userEnteredAltitude: 0
                            onTextChanged: {
                                var altitudeValue = parseFloat(textBoxText);
                                if (!isNaN(altitudeValue)) {
                                    userEnteredAltitude = altitudeValue;
                                }
                            }
                            onTextBoxTextChanged:{
                                if ((landAlt.textBoxText <= 0))
                                {
                                    validationMessageBox.messageDescription = LocalStrings.getLocalTextValue("landAltRangeMsg") + " " + SettingsHandler.getUnitDistance() + "."
                                    validationMessageBox.show()
                                }
                            }
                        }

                        GenericRectangle {
                            id : wpRad
                            textBoxwidth: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                            visible:false
                            enabled: editEnabled
                            anchors.top: takeOffalt.bottom
                            anchors.topMargin: Qt.platform.os == "android" ? flightAltitudeRect.height * 0.7 : (missonWayPointMainRect.height * 0.7 * 0.06)
                            anchors.left: parent.left
                            anchors.leftMargin : (parent.width * 0.08)
                            textBoxText:VehicleTypeManager.getWPRadius()
                            textBoxTitle : LocalStrings.getLocalTextValue("wpRadius")
                            titleTextColor: StyleGlobalConsts.getThemeColor()
                            color:StyleGlobalConsts.getTransparentColor()
                            border.color: StyleGlobalConsts.getTextSecondaryColor()
                            textBoxTitleTopMargin:-wpRad.height*0.7
                            textBoxUnit : altUnit
                            onTextBoxTextChanged: {
                                if(wpRad.textBoxText > 32767 || wpRad.textBoxText <= 0) {
                                    GCSLogs.w(t, LocalStrings.getLocalTextValue("wpRangePopMsg"));
                                    validationMessageBox.messageDescription = LocalStrings.getLocalTextValue("wpRangePopMsg")
                                    validationMessageBox.show()
                                }
                            }
                        }

                        GenericRectangle{
                            id: flightLatitudeRect
                            textBoxwidth: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                            enabled: false
                            anchors.top: parent.top
                            anchors.topMargin: (missonWayPointMainRect.height * 0.7 * 0.05)
                            textBoxText:LocalStrings.getLocalTextValue("zeroText")
                            anchors.left: parent.left
                            anchors.leftMargin: (parent.width * 0.08)
                            textBoxTitle: "Easting(X)"//LocalStrings.getLocalTextValue("lat")
                            textBoxTitleTopMargin:-flightLatitudeRect.height*0.7
                            titleTextColor: StyleGlobalConsts.getThemeColor()
                            color:StyleGlobalConsts.getTransparentColor()
                            border.color: StyleGlobalConsts.getTextSecondaryColor()
                            maximumLength:9
                            onTextBoxTextChanged: manualEditActive = true
                          }

                        GenericRectangle{
                            id: flightLongitudeRect
                            textBoxwidth: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                            enabled: false
                            textBoxText:LocalStrings.getLocalTextValue("zeroText")
                            anchors.verticalCenter: flightLatitudeRect.verticalCenter
                            anchors.right: parent.right
                            anchors.rightMargin: (parent.width * 0.08)
                            textBoxTitle:"Northing(Y)"//LocalStrings.getLocalTextValue("long")
                            textBoxTitleTopMargin:-flightLongitudeRect.height*0.7
                            titleTextColor: StyleGlobalConsts.getThemeColor()
                            color:StyleGlobalConsts.getTransparentColor()
                            border.color: StyleGlobalConsts.getTextSecondaryColor()
                            maximumLength:9
                            onTextBoxTextChanged: manualEditActive = true

                        }

                        GenericRectangle{
                            id: flightAltitudeRect
                            textBoxwidth: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                            visible: isWaypointTextBoxVisible
                            enabled: editEnabled
                            anchors.top: flightLatitudeRect.bottom
                            anchors.topMargin: Qt.platform.os == "android" ? flightAltitudeRect.height * 0.7 : (missonWayPointMainRect.height * 0.7 * 0.06)
                            anchors.left: parent.left
                            anchors.leftMargin: (parent.width * 0.08)
                            textBoxText:flightAltitude
                            textBoxTitle:LocalStrings.getLocalTextValue("alt")
                            textBoxTitleTopMargin:-flightAltitudeRect.height*0.7
                            titleTextColor: StyleGlobalConsts.getThemeColor()
                            color:StyleGlobalConsts.getTransparentColor()
                            border.color: StyleGlobalConsts.getTextSecondaryColor()
                            validator: DoubleValidator{bottom: 0.0}
                            maximumLength: 5
                            onTextBoxTextChanged: {
                                if(Lists.getListCount() > 0){
                                    if(currentMissionType === 0){
                                        if(flightAltitudeRect.textBoxText <= 0 || flightAltitudeRect.textBoxText > StyleGlobalConsts.customAltitude())
                                        {
                                            GCSLogs.w(t, LocalStrings.getLocalTextValue("altitudeZeroValidation") + " " + StyleGlobalConsts.customAltitude() + altUnit + ".");
                                            flightAltitudeRect.textBoxText = ""
                                            dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("altitudeZeroValidation") + " " + StyleGlobalConsts.customAltitude() + altUnit + "."
                                            dataValidationMessagebox.show()
                                        }
                                    }
                                }
                            }
                        }
                        GenericRectangle{
                            id: flightSpeedRect
                            textBoxwidth: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                            visible: isWaypointTextBoxVisible
                            enabled: editEnabled
                            anchors.top: flightLatitudeRect.bottom
                            anchors.topMargin: Qt.platform.os == "android" ? flightAltitudeRect.height * 0.7 : (missonWayPointMainRect.height * 0.7 * 0.06)
                            anchors.verticalCenter: flightAltitudeRect.verticalCenter
                            anchors.right: parent.right
                            anchors.rightMargin: (parent.width * 0.08)
                            textBoxTitle:LocalStrings.getLocalTextValue("speed")
                            textBoxTitleTopMargin:-flightSpeedRect.height*0.7
                            textBoxText:flightSpeed
                            height:flightAltitudeRect.height
                            titleTextColor: StyleGlobalConsts.getThemeColor()
                            color:StyleGlobalConsts.getTransparentColor()
                            border.color: StyleGlobalConsts.getTextSecondaryColor()
                            validator: DoubleValidator{bottom: 0.0}
                            maximumLength: 5
                            onTextBoxTextChanged: {
                                if(Lists.getListCount() > 0){
                                    if(SettingsHandler.getMissionPlanType() === 0){
                                        if(flightSpeedRect.textBoxText <=0 || flightSpeedRect.textBoxText > StyleGlobalConsts.customSpeed())
                                        {
                                            GCSLogs.w(t, LocalStrings.getLocalTextValue("speedZeroValidation") + " " + StyleGlobalConsts.customSpeed() + speedUnit + ".");
                                            flightSpeedRect.textBoxText = ""
                                            dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("speedZeroValidation") + " " + StyleGlobalConsts.customSpeed() + speedUnit + "."
                                            dataValidationMessagebox.show()
                                        }
                                    }
                                }
                            }
                        }
                        /*--------------------------- Take Action Combobox ----------------------*/
                        Label {
                            id: subWaypointComboboxRectangle
                            visible:isWaypointTextBoxVisible
                            width: contentWidth *1.1
                            height: contentHeight
                            anchors.top: flightAltitudeRect.bottom
                            anchors.topMargin: (missonWayPointMainRect.height * 0.8 * 0.06)
                            anchors.left: parent.left
                            anchors.leftMargin: (parent.width * 0.08)
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTextSecondaryColor()
                            text: LocalStrings.getLocalTextValue("cameraTrigger")
                            font.weight: "Bold"
                        }

                        GCSSwitch{
                            id: cameraActionSwitch
                            visible:isWaypointTextBoxVisible
                            anchors.left: subWaypointComboboxRectangle.right
                            anchors.verticalCenter:  subWaypointComboboxRectangle.verticalCenter
                            onCheckedChanged: {
                                if(cameraActionSwitch.checked === true){
                                    cameraActionStatus = 1
                                }
                                else{
                                    cameraActionStatus = 0
                                }
                            }
                        }


                        Label {
                            id: addRallyLabel
                            visible:isWaypointTextBoxVisible
                            width: contentWidth *1.3
                            height: contentHeight
                            anchors.top: flightAltitudeRect.bottom
                            anchors.topMargin: (missonWayPointMainRect.height * 0.8 * 0.06)
                            anchors.left: cameraActionSwitch.right
                            anchors.leftMargin: (parent.width * 0.06)
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTextSecondaryColor()
                            text: LocalStrings.getLocalTextValue("rallyPoint")
                            font.weight: "Bold"
                        }
                        GCSSwitch{
                            id: addRallySwitch
                            visible:isWaypointTextBoxVisible
                            anchors.right: parent.right
                            anchors.rightMargin: (parent.width * 0.06)
                            anchors.verticalCenter:  addRallyLabel.verticalCenter
                            onCheckedChanged: {
                                if(addRallySwitch.checked === true){
                                    rallySwitchStatus = true
                                }
                                else{
                                    rallySwitchStatus = false
                                }
                            }
                        }

                        Label {
                            id: objectDropSwitchLabel
                            visible:isWaypointTextBoxVisible
                            width: contentWidth *1.1
                            height: contentHeight
                            anchors.top: subWaypointComboboxRectangle.bottom
                            anchors.topMargin:  parent.width * 0.11
                            anchors.left: parent.left
                            anchors.leftMargin: (parent.width * 0.08)
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTextSecondaryColor()
                            text: "Object Drop"
                            font.weight: "Bold"
                        }

                        GCSSwitch{
                            id: objectDropSwitch
                            visible:isWaypointTextBoxVisible
                            anchors.right: cameraActionSwitch.right
                            anchors.verticalCenter:  objectDropSwitchLabel.verticalCenter
                            onCheckedChanged: {
                                if(objectDropSwitch.checked === true){
                                    objectDropStatus = 1
                                }
                                else{
                                    objectDropStatus = 0
                                }
                            }
                        }

                        GCSCheckbox{
                            id : gimbleSettingsCheckbox
                            visible: isWaypointTextBoxVisible
                            enabled: editEnabled
                            anchors.verticalCenter: gimbleSettings.verticalCenter
                            anchors.left: gimbleSettings.right
                            anchors.leftMargin: (gimbleSettings.width * 0.5)
                            checkable: true
                            nextCheckState :{
                                if (checkState === Qt.Checked){
                                    SettingsHandler.setGimbalAction(1)
                                    editGimblePitch.enabled = true
                                    editGimbleRoll.enabled = true
                                    editGimbleYaw.enabled = true
                                    gimbleYawRectangle.visible = true
                                    gimbleRollRectangle.visible =true
                                    gimblePitchRectangle.visible = true
                                    subGimbleYawRectangle.visible = true
                                    subGimblePitchRectangle.visible = true
                                    subGimbleRollRectangle.visible = true
                                    if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadCopter")){
                                        cameraCameraDetailsRect.height=(gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)?plotWaypointsListRect.width*1.05 : plotWaypointsListRect.width*0.9
                                    }
                                }
                                else if(checkState === Qt.Unchecked){
                                    SettingsHandler.setGimbalAction(0);
                                    editGimblePitch.enabled = false
                                    editGimbleRoll.enabled = false
                                    editGimbleYaw.enabled = false
                                    gimbleYawRectangle.visible = false
                                    gimbleRollRectangle.visible =false
                                    gimblePitchRectangle.visible = false
                                    subGimbleYawRectangle.visible = false
                                    subGimblePitchRectangle.visible = false
                                    subGimbleRollRectangle.visible = false
                                    if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadCopter")){
                                        cameraCameraDetailsRect.height=(gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)?plotWaypointsListRect.width*1.05 : plotWaypointsListRect.width*0.9
                                    }
                                }
                            }
                        }
                        Label {
                            id: gimbleSettings
                            visible: isWaypointTextBoxVisible
                            anchors.left: parent.left
                            anchors.leftMargin: (parent.width * 0.08)
                            anchors.top: objectDropSwitchLabel.bottom
                            anchors.topMargin:   (missonWayPointMainRect.height * 0.6 * 0.06)
                            text:LocalStrings.getLocalTextValue("gimblelabel")
                            font.styleName: Font.Normal
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Rectangle {
                            id : gimblePitchRectangle
                            visible: gimbleSettingsCheckbox.checked === true ? true : false
                            enabled: editEnabled
                            border.color: StyleGlobalConsts.getTextSecondaryColor()
                            height: Qt.platform.os == "android" ? missonWayPointMainRect.height * 0.7 * 0.13 * StyleGlobalConsts.getRatio() : (flightAltitudeRect.height*0.75)
                            width: Qt.platform.os == "android" ? (parent.width * 0.25) :  (parent.width * 0.155)
                            anchors.top: Qt.platform.os == "android" ? gimbleSettings.bottom :gimbleSettings.bottom
                            anchors.topMargin:missonWayPointMainRect.height * 0.7 * 0.06
                            anchors.left: parent.left
                            anchors.leftMargin: (parent.width * 0.08)
                            color: StyleGlobalConsts.getTransparentColor()
                            TextInput{
                                id :editGimblePitch
                                enabled: false
                                height: (gimblePitchRectangle.height)
                                width: (gimblePitchRectangle.width * 0.8)
                                anchors.horizontalCenter: parent.horizontalCenter
                                verticalAlignment: Text.AlignVCenter
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                                maximumLength: 2
                                validator: RegExpValidator { regExp: /[0-9]+/ }
                                inputMethodHints: Qt.ImhDigitsOnly
                                clip: true
                                anchors.left: gimblePitchRectangle.left
                                anchors.leftMargin: (gimblePitchRectangle.width * 0.1)
                                color: StyleGlobalConsts.getTextSecondaryColor()
                            }
                        }

                        Label {
                            id: subGimblePitchRectangle
                            visible: gimbleSettingsCheckbox.checked === true ? true : false
                            width: contentWidth + 10
                            height: contentHeight
                            anchors.bottom: gimblePitchRectangle.top
                            anchors.bottomMargin:(subWaypointComboboxRectangle.height * 0.27)
                            anchors.left: gimblePitchRectangle.left
                            verticalAlignment: Text.AlignVCenter
                            color: StyleGlobalConsts.getThemeColor()
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()*0.8
                            text: LocalStrings.getLocalTextValue("pitch")
                            font.letterSpacing:1
                            font.weight: "Bold"
                        }

                        Rectangle {
                            id : gimbleRollRectangle
                            visible: gimbleSettingsCheckbox.checked === true ? true : false
                            border.color: StyleGlobalConsts.getTextSecondaryColor()
                            height: Qt.platform.os == "android" ? missonWayPointMainRect.height * 0.7 * 0.13 * StyleGlobalConsts.getRatio() : (flightAltitudeRect.height*0.75)
                            width: Qt.platform.os == "android" ? (parent.width * 0.25) :  (parent.width * 0.155)
                            anchors.verticalCenter: gimblePitchRectangle.verticalCenter
                            color: StyleGlobalConsts.getTransparentColor()
                            anchors.left: gimblePitchRectangle.right
                            anchors.leftMargin: gimblePitchRectangle.width*0.325
                            TextInput{
                                id :editGimbleRoll
                                enabled: false
                                text: m_gimbleRoll
                                height: (gimbleRollRectangle.height)
                                width: (gimbleRollRectangle.width * 0.8)
                                verticalAlignment: Text.AlignVCenter
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                                maximumLength: 2
                                validator: RegExpValidator { regExp: /[0-9-]+/ }
                                inputMethodHints: Qt.ImhDigitsOnly
                                clip: true
                                anchors.left: gimbleRollRectangle.left
                                anchors.leftMargin: (gimbleRollRectangle.width * 0.1)
                                color: StyleGlobalConsts.getTextSecondaryColor()
                            }
                        }

                        Label {
                            id: subGimbleRollRectangle
                            visible: gimbleSettingsCheckbox.checked === true ? true : false
                            anchors.left: gimbleRollRectangle.left
                            anchors.bottom: gimbleRollRectangle.top
                            anchors.bottomMargin:(subWaypointComboboxRectangle.height * 0.27)
                            text: LocalStrings.getLocalTextValue("roll")
                            height: contentHeight
                            width: contentWidth
                            verticalAlignment: Text.AlignVCenter
                            color: StyleGlobalConsts.getThemeColor()
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()*0.8
                            font.letterSpacing: 1
                            font.weight: "Bold"
                        }

                        Rectangle {
                            id : gimbleYawRectangle
                            visible: gimbleSettingsCheckbox.checked === true ? true : false
                            enabled: editEnabled
                            border.color:  StyleGlobalConsts.getTextSecondaryColor()
                            height: Qt.platform.os == "android" ? missonWayPointMainRect.height * 0.7 * 0.13 * StyleGlobalConsts.getRatio() : (flightAltitudeRect.height*0.75)
                            width: Qt.platform.os == "android" ? (parent.width * 0.25) :  (parent.width * 0.155)
                            anchors.verticalCenter: gimblePitchRectangle.verticalCenter
                            anchors.left: gimbleRollRectangle.right
                            anchors.leftMargin: gimblePitchRectangle.width*0.325
                            color: StyleGlobalConsts.getTransparentColor()
                            TextInput{
                                id :editGimbleYaw
                                enabled: false
                                height: (gimbleYawRectangle.height)
                                width: (gimbleYawRectangle.width * 0.8)
                                anchors.horizontalCenter: parent.horizontalCenter
                                verticalAlignment: Text.AlignVCenter
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                                maximumLength: 4
                                validator: RegExpValidator { regExp: /[0-9-]+/ }
                                inputMethodHints: Qt.ImhDigitsOnly
                                clip: true
                                anchors.left: gimbleYawRectangle.left
                                anchors.leftMargin: (gimbleYawRectangle.width * 0.1)
                                color: StyleGlobalConsts.getTextSecondaryColor()
                            }
                        }

                        Label {
                            id: subGimbleYawRectangle
                            visible: gimbleSettingsCheckbox.checked === true ? true : false
                            anchors.left: gimbleYawRectangle.left
                            anchors.bottom: gimbleYawRectangle.top
                            anchors.bottomMargin:(subWaypointComboboxRectangle.height * 0.27)
                            text:LocalStrings.getLocalTextValue("yaw")
                            height: contentHeight
                            width: contentWidth
                            color: StyleGlobalConsts.getThemeColor()
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()*0.8
                            font.letterSpacing: 1
                            font.weight: "Bold"
                        }

                        GCSCheckbox{
                            id : flightHoverCheckbox
                            visible: isWaypointTextBoxVisible
                            enabled: editEnabled
                            anchors.right: parent.right
                            anchors.rightMargin: (parent.width * 0.11)
                            anchors.top: objectDropSwitchLabel.bottom
                            anchors.topMargin: (missonWayPointMainRect.height * 0.6 * 0.06)
                            checkable: true
                            nextCheckState :{
                                if (checkState === Qt.Checked){
                                    SettingsHandler.setDoDelayAction(1);
                                    editHoverTime.enabled = true
                                    hoverRectangle.visible = true
                                    subHoverTimeRectangle.visible = true
                                    if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadCopter") || VehicleTypeManager.getVehicleType() === ""){
                                        cameraCameraDetailsRect.height=(gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)?plotWaypointsListRect.width*1.05 : plotWaypointsListRect.width*0.9
                                    }
                                }
                                else if (checkState === Qt.Unchecked){
                                    SettingsHandler.setDoDelayAction(0);
                                    editHoverTime.enabled = false
                                    hoverRectangle.visible = false
                                    subHoverTimeRectangle.visible = false
                                    if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadCopter") || VehicleTypeManager.getVehicleType() === ""){
                                        cameraCameraDetailsRect.height=(gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)?plotWaypointsListRect.width*1.05 : plotWaypointsListRect.width*0.9
                                    }
                                }
                            }
                        }

                        Label{
                            id : hoverSettings
                            visible: isWaypointTextBoxVisible
                            anchors.right: parent.right
                            anchors.rightMargin: (parent.width * 0.21)
                            anchors.verticalCenter: flightHoverCheckbox.verticalCenter
                            text: LocalStrings.getLocalTextValue("holdLabel")
                            font.styleName: Font.Normal
                            verticalAlignment: Text.AlignVCenter
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }

                        Rectangle {
                            id : hoverRectangle
                            visible:flightHoverCheckbox.checked === true ? true:false
                            border.color:StyleGlobalConsts.getTextSecondaryColor()
                            height: Qt.platform.os == "android" ? missonWayPointMainRect.height * 0.7 * 0.13 * StyleGlobalConsts.getRatio() : (flightAltitudeRect.height*0.75)
                            width: Qt.platform.os == "android" ? (parent.width * 0.27) :  (parent.width * 0.155)
                            anchors.verticalCenter: gimblePitchRectangle.verticalCenter
                            anchors.right: parent.right
                            anchors.rightMargin: (parent.width * 0.12)
                            color: StyleGlobalConsts.getTransparentColor()
                            TextInput{
                                id :editHoverTime
                                height: (hoverRectangle.height)
                                width: (hoverRectangle.width * 0.8)
                                enabled: false
                                verticalAlignment: Text.AlignVCenter
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                                maximumLength: 4
                                text: "0"
                                validator: RegExpValidator { regExp: /[0-9]+/ }
                                inputMethodHints: Qt.ImhDigitsOnly
                                clip: true
                                anchors.top: hoverRectangle.top
                                anchors.left: hoverRectangle.left
                                anchors.leftMargin: 10
                                color: StyleGlobalConsts.getTextSecondaryColor()
                            }
                        }

                        Label {
                            id : subHoverTimeRectangle
                            visible:flightHoverCheckbox.checked === true ? true:false
                            width: contentWidth + 10
                            height: contentHeight
                            anchors.bottom:  Qt.platform.os == "android" ? hoverRectangle.top : hoverRectangle.top
                            anchors.bottomMargin: (subWaypointComboboxRectangle.height * 0.27)
                            anchors.left: hoverRectangle.left
                            text: LocalStrings.getLocalTextValue("duration")
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()*0.8
                            color:  StyleGlobalConsts.getThemeColor()
                            font.weight: "Bold"
                        }

                        GenericRectangle{
                            id:noOfWaypoint
                            textBoxwidth: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                            enabled: editEnabled
                            visible:false
                            anchors.top:  flightSpeedRect.bottom
                            anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.06)
                            anchors.right:  parent.right
                            anchors.rightMargin: parent.width * 0.08
                            textBoxTitle:LocalStrings.getLocalTextValue("noofwaypoint")
                            textBoxTitleTopMargin:-noOfWaypoint.height*0.7
                            maximumLength:9
                            textBoxText:"05"
                        }

                        GenericRoundButton {
                            id : applyWpButton
                            visible: false
                            anchors.top: (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? hoverRectangle.bottom : flightHoverCheckbox.bottom
                            anchors.topMargin:(gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? missonWayPointMainRect.height * 0.025 : missonWayPointMainRect.height * 0.03
                            anchors.right: parent.right
                            anchors.rightMargin: parent.width * 0.08
                            textBtn: LocalStrings.getLocalTextValue("apply")
                            onClicked: {
                                if(SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("plane") || SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("quadPlane")){
                                    m_takeOffAltitude = takeOffalt.textBoxText
                                    m_landAltitude = landAlt.textBoxText
                                    VehicleTypeManager.setWPRadiusParam(wpRad.textBoxText)
                                    missionCircle.model = 0
                                    missionCircle.model = Lists
                                    SettingsHandler.setTakeOffAltitude(m_takeOffAltitude)
                                    SettingsHandler.setLandAltitude(m_landAltitude)
                                    SettingsHandler.setLandAltCoord(landAltMarker.coordinate)
                                    SettingsHandler.setLandCoord(landMarker.coordinate)
                                    GCSLogs.i(t,LocalStrings.getLocalTextValue("apply")+" "+LocalStrings.getLocalLogsTextValue("btnClkd"));
                                }

                                if(SettingsHandler.getMissionPlanType() === 0){
                                    Lists.setNewCameraActionToWaypoint(cameraActionStatus,listView.currentIndex)
                                    Lists.setNewObjectDropToWaypoint(objectDropStatus,listView.currentIndex)
                                    manualEditActive = false // allow map to sync again
                                           // Convert EPSG (Easting/Northing) → WGS84 (Lat/Lon)
//                                           var coord = CoordinateConverter.epsg24381ToWGS84(
//                                               Number(flightLatitudeRect.textBoxText),
//                                               Number(flightLongitudeRect.textBoxText)
//                                           )

                                    var coord = CoordinateConverter.epsg24381ToWGS84(flightLatitudeRect.textBoxText,flightLongitudeRect.textBoxText)
                                    takeofftoentryRectText.text = coord.latitude.toFixed(6)
                                    entrytofirstRectText.text = coord.longitude.toFixed(6)
                                    var cordinate =  QtPositioning.coordinate(coord.latitude.toFixed(6),coord.longitude.toFixed(6))
                                           // Update the waypoint’s coordinate in the model and map
                                           Lists.refreshListModel(listView.currentIndex, cordinate,
                                                                  Lists.getAltitudeFromList(listView.currentIndex),
                                                                  Lists.getSpeedFromList(listView.currentIndex),
                                                                  "waypoint",
                                                                  Lists.getGimbalPitchFromList(listView.currentIndex),
                                                                  Lists.getGimbalYawFromList(listView.currentIndex),
                                                                  Lists.getGimbalRollFromList(listView.currentIndex),
                                                                  Lists.getDoConditionalDelayFromList(listView.currentIndex),
                                                                  "0",
                                                                  Lists.getCameraActionFromList(listView.currentIndex),
                                                                  Lists.getObjectDropActionFromList(listView.currentIndex))
                                           pathController.replaceGeoCoordinate(listView.currentIndex, cordinate)

                                    if (indexMarker && indexMarker.children.length > 0) {
                                               for (var i = 0; i < indexMarker.children.length; ++i) {
                                                   var item = indexMarker.children[i];
                                                   if (item.modelIndex === listView.currentIndex) {
                                                       item.coordinate = cordinate; // ✅ Update marker position
                                                       break;
                                                   }
                                               }
                                           }
//                                    var r = CoordinateConverter.wgs84ToEPSG24381(Lists.getLatitudeFromList(listView.currentIndex).toFixed(6), Lists.getLongitudeFromList(listView.currentIndex).toFixed(6))
//                                    flightLatitudeRect.textBoxText = r.easting.toFixed(2)//Lists.getLatitudeFromList(listView.currentIndex).toFixed(6)
//                                    flightLongitudeRect.textBoxText =r.northing.toFixed(2) //Lists.getLongitudeFromList(listView.currentIndex).toFixed(6)
//                                    var eastNorthToLatLong = CoordinateConverter.epsg24381ToWGS84(flightLatitudeRect.textBoxText,flightLongitudeRect.textBoxText)
//                                    takeofftoentryRectText.text = eastNorthToLatLong.latitude.toFixed(6)
//                                    entrytofirstRectText.text = eastNorthToLatLong.longitude.toFixed(6)
                                    if(flightAltitudeRect.textBoxText && flightSpeedRect.textBoxText)
                                    {
                                        isPlanSaved = false
                                        SettingsHandler.setFlightAltitude(flightAltitudeRect.textBoxText)
                                        SettingsHandler.setFlightSpeed(flightSpeedRect.textBoxText);
                                        GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("altSpdStSuc"))

                                        m_gimbleRoll = editGimbleRoll.text
                                        m_gimblePitch = editGimblePitch.text
                                        m_gimbleYaw = editGimbleYaw.text
                                        flightAltitude = flightAltitudeRect.textBoxText
                                        flightSpeed = flightSpeedRect.textBoxText

                                        if((m_gimbleRoll <= 90.0) && (m_gimblePitch <= 90) && (m_gimbleYaw <= 180) && (m_gimbleYaw >= -180) && (flightSpeed >0 ) && (flightAltitude > 0)){
                                            Lists.setNewAltitudeToWaypoint(flightAltitudeRect.textBoxText,listView.currentIndex)
                                            Lists.setNewSpeedToWaypoint(flightSpeedRect.textBoxText,listView.currentIndex)
                                            Lists.setNewGimbalPitchToWaypoint(editGimblePitch.text,listView.currentIndex)
                                            Lists.setNewGimbalYawToWaypoint(editGimbleYaw.text,listView.currentIndex)
                                            Lists.setNewGimbalRollToWaypoint(editGimbleRoll.text,listView.currentIndex)
                                            Lists.setNewDoConditionalDelay(editHoverTime.text,listView.currentIndex)
                                            GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("alPramStSuc"))
                                        }
                                        else if(m_gimbleRoll > 90){
                                            editGimbleRoll.text = "00"
                                            m_gimbleRoll = 0.0
                                            dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("flightRollLimit")
                                            dataValidationMessagebox.show()
                                            GCSLogs.w(t, LocalStrings.getLocalTextValue("flightRollLimit"))
                                        }
                                        else if(m_gimblePitch > 90){
                                            editGimblePitch.text = "00"
                                            m_gimblePitch = 0.0
                                            dataValidationMessagebox.messageDescription =  LocalStrings.getLocalTextValue("flightPitchLimit")
                                            dataValidationMessagebox.show()
                                            GCSLogs.w(t, LocalStrings.getLocalTextValue("flightPitchLimit"))
                                        }
                                        else if( m_gimbleYaw < -180 || m_gimbleYaw > 180 ){
                                            editGimbleYaw.text = "00"
                                            m_gimbleYaw = 0.0
                                            dataValidationMessagebox.messageDescription =  LocalStrings.getLocalTextValue("flightYawLimit")
                                            dataValidationMessagebox.show()
                                            GCSLogs.w(t, LocalStrings.getLocalTextValue("flightYawLimit"))
                                        }
                                        else if(flightAltitude <= 0){
                                            flightAltitudeRect.textBoxText = flightAltitude
                                            dataValidationMessagebox.messageDescription =  LocalStrings.getLocalTextValue("altitudeInM")
                                            dataValidationMessagebox.show()
                                            GCSLogs.w(t, LocalStrings.getLocalTextValue("altitudeInM"))
                                        }
                                        else if(flightSpeed <= 0){
                                            flightSpeedRect.textBoxText = flightSpeed
                                            dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("speedRangeMsg") + speedUnit + "."
                                            dataValidationMessagebox.show()
                                            GCSLogs.w(t, LocalStrings.getLocalTextValue("speedRangeMsg"))
                                        }
                                    }
                                    else {
                                        homeWaypointMessagebox.messageDescription =LocalStrings.getLocalTextValue("enterAllInputs")
                                        homeWaypointMessagebox.show()
                                    }
                                }
                            }
                        }
                        GenericRoundButton {
                            id : applyToAllWpButton
                            visible: false
                            anchors.verticalCenter: applyWpButton.verticalCenter
                            anchors.right: applyWpButton.left
                            anchors.rightMargin: parent.width * 0.08
                            textBtn: "Apply To All"
                            onClicked: {
                                if(flightAltitudeRect.textBoxText && flightSpeedRect.textBoxText){
                                    Lists.applyAltitudeSpeedToAllWp(flightAltitudeRect.textBoxText, flightSpeedRect.textBoxText)
                                    dataValidationMessagebox.messageDescription = "Altitude and speed are set to all waypoints."
                                    dataValidationMessagebox.show()
                                }
                                else{
                                    dataValidationMessagebox.messageDescription = "Please enter altitude and speed."
                                    dataValidationMessagebox.show()
                                }
                            }
                        }
                    }
                }
                GCSSeperator {
                    id:missionStatSep
                    visible:isWaypointTextBoxVisible
                    color:"#EAEAEA"
                    height: 1
                    width: plotWaypointsListRect.width
                    anchors.bottom: fenceDetailsRect.top
                    anchors.bottomMargin:(gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? plotWaypointsListRect.height*0.01 : plotWaypointsListRect.height*0.015
                }
                Rectangle{
                    id :fenceDetailsRect
                    visible: isWaypointTextBoxVisible
                    anchors.left: parent.left
                    anchors.top: cameraCameraDetailsRect.bottom
                    height: plotWaypointsListRect.width * 0.1
                    width: plotWaypointsListRect.width
                    color: StyleGlobalConsts.getBackgroundPrimaryColor()
                    Label{
                        id: fenceLabel
                        text: LocalStrings.getLocalTextValue("missionStatistic")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.styleName: Font.Normal
                        font.pixelSize: Qt.platform.os == "android" ? StyleGlobalConsts.getSmallLabelPixelSize() : StyleGlobalConsts.getRPASettingsLabelPixelSize()
                        anchors.left: parent.left
                        anchors.leftMargin: (fenceDetailsRect.width * 0.08)
                        anchors.top: parent.top
                        anchors.topMargin: fenceDetailsRect.width * 0.0185
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                        height: plotWaypointsListRect.height * 0.001
                        width: (plotWaypointsListRect.width * 0.82)
                    }

                    Rectangle{
                        id: fenceSwitch
                        visible: false
                        enabled: editEnabled
                        width:parent.width * 0.042
                        height: parent.height
                        anchors.right: parent.right
                        anchors.rightMargin:plotWaypointsListRect.width * 0.095
                        color: StyleGlobalConsts.getTransparentColor()
                        GCSSwitch{
                            id: wpFenceSwitch
                            enabled: true
                            anchors.centerIn: parent
                            visible: true
                            checked: false
                        }
                    }
                }
                Rectangle{
                    id : fenceRectangle
                    visible: false
                    color: StyleGlobalConsts.getTransparentColor()
                    height: Qt.platform.os === "android" ? (StyleGlobalConsts.windowHeight() * 0.85) : (StyleGlobalConsts.windowHeight() * 0.1)
                    width: Qt.platform.os === "android" ? (missonWayPointMainRect.width * 0.28) : (missonWayPointMainRect.height * 0.47)
                    anchors.top: camDetailsRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.17)
                    Label{
                        id: fenceBoundryLabel
                        visible: true
                        text: LocalStrings.getLocalTextValue("fenceBoundryLabel")
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.styleName: Font.Normal
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize() * 0.8
                        verticalAlignment: Text.AlignVCenter
                        color: StyleGlobalConsts.getThemeColor()
                        height: flightLatitudeRect.height * 0.7
                        width: (plotWaypointsListRect.width * 0.82)
                        anchors.left: parent.left
                        anchors.leftMargin: (plotWaypointsListRect.width * 0.078)
                        anchors.bottom:fenceSlider.top
                        anchors.bottomMargin:flightLatitudeRect.height * 0.08
                    }
                    GCSSlider{
                        id : fenceSlider
                        value: 1000
                        width: flightLatitudeRect.width * 1.8
                        anchors.left: parent.left
                        anchors.leftMargin: (plotWaypointsListRect.width * 0.06)
                        anchors.top: flightLatitudeRect.bottom
                        anchors.topMargin: flightLatitudeRect.height * 0.024
                        gcsSliderFrom: minFenceValue
                        gcsSliderTo: maxFenceValue
                        gcsSliderEnable: true
                        onGcsSliderChanged:{
                            Geofence.clearGeoFenceData()
                            pathController.clearGeofenceGeoPath();
                            pathController.generateFenceForMission(gcsSliderValue)
                            fenceBoundryText.text = gcsSliderValue.toFixed(0) + " " + altUnit
                            SettingsHandler.setFenceArea(gcsSliderValue)
                        }
                    }
                    Label {
                        id : fenceBoundryText
                        text: "1000 " + altUnit
                        height: (flightLatitudeRect.height )
                        width: (flightLatitudeRect.width)
                        anchors.left: fenceSlider.right
                        anchors.top: flightLatitudeRect.bottom
                        anchors.topMargin: flightLatitudeRect.height * 0.02
                        verticalAlignment: Text.AlignVCenter
                        font.styleName: Font.Normal
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()*0.8
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                    Label{
                        id: fenceMinSlidertextLabel
                        height: contentHeight
                        width: contentWidth + 10
                        text: "Min"
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize:StyleGlobalConsts.getTextEditPixelSize()*0.8
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        anchors.top: fenceSlider.bottom
                        anchors.topMargin: fenceSlider.height * 0.57
                        anchors.left: parent.left
                        anchors.leftMargin: (plotWaypointsListRect.width * 0.085)
                    }
                    Label{
                        id: fenceMinSlidertext
                        height: contentHeight
                        width: contentWidth + 10
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize:StyleGlobalConsts.getTextEditPixelSize()*0.8
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        anchors.top: fenceMinSlidertextLabel.bottom
                        anchors.topMargin: fenceSlider.height * 0.2
                        anchors.left: parent.left
                        anchors.leftMargin: (plotWaypointsListRect.width * 0.085)
                    }
                    Label{
                        id: fenceMaxSlidertextLabel
                        height: contentHeight
                        width: contentWidth + 10
                        text: "Max"
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize:StyleGlobalConsts.getTextEditPixelSize()*0.8
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        anchors.top: fenceSlider.bottom
                        anchors.topMargin: fenceSlider.height * 0.5
                        anchors.left:   fenceMinSlidertextLabel.right
                        anchors.leftMargin: plotWaypointsListRect.width * 0.5

                    }
                    Label{
                        id: fenceMaxSlidertext
                        height: contentHeight
                        width: contentWidth + 10
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize:StyleGlobalConsts.getTextEditPixelSize()*0.8
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        anchors.top: fenceMaxSlidertextLabel.bottom
                        anchors.topMargin: fenceSlider.height * 0.2
                        anchors.left:   fenceMinSlidertextLabel.right
                        anchors.leftMargin: plotWaypointsListRect.width * 0.5
                    }
                }

                Rectangle {
                    id : flightTotalDistRect
                    visible: isWaypointTextBoxVisible
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    height:  StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.52
                    width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                    anchors.top:  fenceDetailsRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.033)
                    anchors.left:  parent.left
                    anchors.leftMargin: parent.width * 0.082
                    color:StyleGlobalConsts.getTransparentColor()
                    Label {
                        id :flightTotalDistText
                        height: (flightTotalDistRect.height )
                        width: contentWidth
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        clip: true
                        anchors.left: flightTotalDistRect.left
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                    Label {
                        id :flightTotalDistUnit
                        height: (flightTotalDistRect.height )
                        width: contentWidth
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        clip: true
                        anchors.left: flightTotalDistText.right
                        anchors.leftMargin: parent.height * 0.1
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }
                Label {
                    id: totaldistanceLabel
                    visible: isWaypointTextBoxVisible
                    text: LocalStrings.getLocalTextValue("toaldistance")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.styleName: Font.Normal
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.top:  fenceDetailsRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.015)
                    anchors.left:  parent.left
                    anchors.leftMargin: parent.width * 0.08
                }
                Rectangle {
                    id : totaltimeRect
                    visible: isWaypointTextBoxVisible
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    height:  StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.52
                    width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                    anchors.top:  fenceDetailsRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.033)
                    anchors.right:  parent.right
                    anchors.rightMargin: parent.width * 0.067
                    color: StyleGlobalConsts.getTransparentColor()
                    Label {
                        id :totaltimeRectText
                        enabled: false
                        text :Lists.calcTotalWaypointFlightTime()
                        height: (totaltimeRect.height )
                        width: (totaltimeRect.width)
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        clip: true
                        anchors.left: totaltimeRect.left
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }

                Label {
                    id: totaltimeLabel
                    visible: isWaypointTextBoxVisible
                    text: LocalStrings.getLocalTextValue("totalTime")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.styleName: Font.Normal
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.top:  fenceDetailsRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.015)
                    anchors.left:  totaldistanceLabel.right
                    anchors.leftMargin: parent.width * 0.23
                }
                Rectangle {
                    id : takeofftoentryRect
                    visible: isWaypointTextBoxVisible
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    height:  StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.52
                    width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                    anchors.top:  flightTotalDistRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.033)
                    anchors.left:  parent.left
                    anchors.leftMargin: parent.width * 0.082
                    color: StyleGlobalConsts.getTransparentColor()
                    Label {
                        id :takeofftoentryRectText
                        enabled: false
                        text: ""
                        height: (takeofftoentryRect.height )
                        width: (takeofftoentryRect.width)
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        clip: true
                        anchors.left: takeofftoentryRect.left
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }
                Label {
                    id: takeofftoentryLabel
                    visible: isWaypointTextBoxVisible
                    text: "Latitude"//LocalStrings.getLocalTextValue("takeOFFDistLabel")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.styleName: Font.Normal
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.top:  flightTotalDistRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.015)
                    anchors.left:  parent.left
                    anchors.leftMargin: parent.width * 0.08
                }

                Rectangle {
                    id : entrytofirstRect
                    visible: isWaypointTextBoxVisible
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    height:  StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.52
                    width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                    anchors.top:  totaltimeRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.033)
                    anchors.right:  parent.right
                    anchors.rightMargin: parent.width * 0.06
                    color: StyleGlobalConsts.getTransparentColor()
                    Label {
                        id :entrytofirstRectText
                        enabled: false
                        text : ""
                        height: (entrytofirstRect.height )
                        width: (entrytofirstRect.width)
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        clip: true
                        anchors.left: entrytofirstRect.left
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }

                Label {
                    id: entrytofirstRectLabel
                    visible: isWaypointTextBoxVisible
                    text: "Longitude"//LocalStrings.getLocalTextValue("entrytofirstPt")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.styleName: Font.Normal
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.top:  totaltimeRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.015)
                    anchors.left:  takeofftoentryLabel.right
                    anchors.leftMargin: parent.width * 0.335
                }

                Rectangle {
                    id : landstarttolandRect
                    visible: isVtolPointVisible//isVtolPointVisible
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    height:  StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.52
                    width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                    anchors.top:  takeofftoentryRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.033)
                    anchors.left:  parent.left
                    anchors.leftMargin: parent.width * 0.082
                    color: StyleGlobalConsts.getTransparentColor()
                    Label {
                        id :landstarttolandRectText
                        enabled: false
                        text: ""
                        height: (landstarttolandRect.height )
                        width: (landstarttolandRect.width)
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        clip: true
                        anchors.left: landstarttolandRect.left
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }
                Label {
                    id: landstarttolandRectLabel
                    visible: isVtolPointVisible//isVtolPointVisible
                    text: "MGRS"//LocalStrings.getLocalTextValue("lstoland")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.styleName: Font.Normal
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.top:  takeofftoentryRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.015)
                    anchors.left:  parent.left
                    anchors.leftMargin: parent.width * 0.08
                }
                Rectangle {
                    id : landstarttolastRect
                    visible: isVtolPointVisible
                    radius: StyleGlobalConsts.rpaSettingsTextEditRadius()
                    height:  StyleGlobalConsts.rpaSettingsTextEditHeight()* 0.52
                    width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.29
                    anchors.top:  entrytofirstRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.033)
                    anchors.right:  parent.right
                    anchors.rightMargin: parent.width * 0.058
                    color: StyleGlobalConsts.getTransparentColor()
                    Label {
                        id :landstarttolastRectText
                        enabled: false
                        text : ""
                        height: (landstarttolastRect.height )
                        width: (landstarttolastRect.width)
                        verticalAlignment: Text.AlignVCenter
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        clip: true
                        anchors.left: landstarttolastRect.left
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                }

                Label {
                    id: landstarttolastRectLabel
                    visible: isVtolPointVisible
                    text: LocalStrings.getLocalTextValue("lasttoLS")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.styleName: Font.Normal
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.top:  entrytofirstRect.bottom
                    anchors.topMargin:(missonWayPointMainRect.height * 0.7 * 0.015)
                    anchors.left:  landstarttolandRectLabel.right
                    anchors.leftMargin: parent.width * 0.13
                }
                Timer{
                    id: nextButtonTimer
                    interval: 100
                    running: false
                    repeat: true
                    property int counter: 0
                    onTriggered: {
                        counter++
                        if(counter > 3){
                            if(flightAltitudeRect.textBoxText && flightSpeedRect.textBoxText)
                            {
                                SettingsHandler.setHomeLatLongAlt(homeLocMarker.coordinate.latitude,homeLocMarker.coordinate.longitude,currentAltitude)
                                homeCordinate = QtPositioning.coordinate(homeLatitude, homeLongitude)
                                MavlinkAdapter.requestHomePosition()
                                SettingsHandler.setCameraAction(cameraActionStatus);
                                SettingsHandler.setObjectDropAction(objectDropStatus)
                                Lists.printGeoCoordinates()
                                Lists.printGeoCoordinateswithRTLDist()
                                MavRally.clearRallyMission()
                                MavRally.sendRP()
                                SettingsHandler.setFlightAltitude(flightAltitude)
                                SettingsHandler.setFlightSpeed(flightSpeed)
                                SettingsHandler.setTakeOffCoord(takeOffMarker.coordinate, entryPointMarker.coordinate)
                                SettingsHandler.setTakeOffAltitude(flightAltitude)
                                if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("plane") || VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadPlane"))
                                {
                                    SettingsHandler.setTakeOffAltitude(m_takeOffAltitude)
                                    SettingsHandler.setLandAltitude(m_landAltitude)
                                    SettingsHandler.setLandAltCoord(landAltMarker.coordinate)
                                    SettingsHandler.setLandCoord(landMarker.coordinate)
                                }
                                if(Lists.getListCount() > 1){
                                    MavRally.clearRallyMission()
                                    MavRally.sendRP()
                                    isPlanSaved = true
                                    MissionStatistics.saveMissionStatistics(ProjectStructure.getMissionStatisticsPath())
                                    Lists.saveFile(ProjectStructure.getPlanPath(),cameraActionStatus,objectDropStatus);
                                    Geofence.saveGeofenceData(ProjectStructure.getDGCSfencePath())
                                    Geofence.saveDGCAFence(ProjectStructure.getGeofencePath())
                                    RallyPoint.saveRallyPoint(ProjectStructure.getRallyPointPath())
                                    vanillaPlanSavedMessagebox.show()
                                    GCSLogs.i(t, LocalStrings.getLocalTextValue("vanillaPlanSaved"))
                                }
                            }
                            else{
                                waypointMessagebox.messageDescription = LocalStrings.getLocalTextValue("enterAllInputs");
                                waypointMessagebox.show()
                            }
                            SettingsHandler.setLoadKML(0)
                            nextButtonTimer.stop()
                            counter = 0
                        }
                    }
                }

                GenericRoundButton {
                    id : nextButton
                    anchors.right: parent.right
                    anchors.rightMargin:Qt.platform.os == "android" ? missonWayPointMainRect.height * 0.03 : missonWayPointMainRect.height * 0.028
                    anchors.bottom: parent.bottom
                    textBtn: LocalStrings.getLocalTextValue("save")
                    onClicked: {
                        GCSLogs.i(t,LocalStrings.getLocalTextValue("save")+" "+LocalStrings.getLocalLogsTextValue("btnClkd"));
                        var fenceListCount = Geofence.getGeoFenceListCount()
                        if(fenceListCount === 0){
                            GCSLogs.w(t,LocalStrings.getLocalTextValue("geofenceWaypointValidation"));
                            dataValidationMessagebox.messageDescription = LocalStrings.getLocalTextValue("geofenceWaypointValidation")
                            dataValidationMessagebox.show()
                        }
                        else if(!Geofence.pointInsidePolygon(fenceListCount))
                        {
                            GCSLogs.w(t,LocalStrings.getLocalTextValue("missionOutsideOfFences"));
                            waypointMessagebox.messageDescription = LocalStrings.getLocalTextValue("missionOutsideOfFence")
                            waypointMessagebox.show()
                            return
                        }
                        else{
                            if(flightAltitudeRect.textBoxText && flightSpeedRect.textBoxText)
                            {
                                if(Lists.getListCount() > 1){
                                    if(setProjectFlag === true){
                                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("svPlnPopup"))
                                        newProjWindComp.loadNewProjWindow()
                                        setProjectFlag = false
                                        SettingsHandler.setFenceArea(fenceSlider.value)
                                    }else{
                                        setNewSpeedToWaypoints()
                                        newProjWindComp.visible = false
                                        SettingsHandler.setFenceArea(fenceSlider.value)
                                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("svPlnpHid"))
                                    }
                                }
                                else{
                                    waypointMessagebox.messageDescription = LocalStrings.getLocalTextValue("waypointValidation");
                                    waypointMessagebox.show()
                                }
                            }
                            else{
                                GCSLogs.w(t,LocalStrings.getLocalTextValue("enterAllInputs"))
                                dataValidationMessagebox.messageDescription =  LocalStrings.getLocalTextValue("enterAllInputs")
                                dataValidationMessagebox.show()
                            }
                        }
                    }
                }
                GenericRoundButton{
                    id: deleteButton
                    enabled: editEnabled
                    radius: StyleGlobalConsts.defaultButtonRadius()
                    anchors.right: nextButton.left
                    anchors.rightMargin:Qt.platform.os == "android" ? missonWayPointMainRect.height * 0.03 : missonWayPointMainRect.width * (0.02)
                    anchors.bottom: parent.bottom
                    textBtn: LocalStrings.getLocalTextValue("clr")
                    onClicked: {
                        GCSLogs.i(t,LocalStrings.getLocalTextValue("clr")+" "+LocalStrings.getLocalLogsTextValue("btnClkd"));
                        if(rallySwitchStatus === true){
                            if(RallyPoint.getRallyCount() > 0){
                                GCSLogs.w(t,LocalStrings.getLocalTextValue("deleteRallyPointMessage"));
                                aeroGCSWaypointDeleteMessage.messageDescription = LocalStrings.getLocalTextValue("deleteRallyPointMessage")
                                aeroGCSWaypointDeleteMessage.show()
                            }
                        }
                        else {
                            if(m_listView.currentIndex >= 0){
                                if(detailsFenceSep.visible === true){
                                    if(Geofence.getGeoFenceListCount() === 0){
                                        GCSLogs.w(t,LocalStrings.getLocalTextValue("geofenceWaypointValidation"));
                                        aeroGCSWaypointDeleteMessage.messageDescription =LocalStrings.getLocalTextValue("geofenceWaypointValidation")
                                        aeroGCSWaypointDeleteMessage.show()
                                    }
                                    else{
                                        if(Geofence.getGeoFenceListCount() > 3){
                                            aeroGCSWaypointDeleteMessage.messageDescription = LocalStrings.getLocalTextValue("deleteFenceWaypointMessage")
                                            aeroGCSWaypointDeleteMessage.show()
                                        }
                                        else{
                                            validationMessageBox.messageDescription =LocalStrings.getLocalTextValue("geofenceWaypointMaintainMsg")
                                            validationMessageBox.show()
                                        }
                                    }
                                }
                                else{
                                    GCSLogs.w(t,LocalStrings.getLocalTextValue("deleteWaypointMessage"));
                                    aeroGCSWaypointDeleteMessage.messageDescription = LocalStrings.getLocalTextValue("deleteWaypointMessage")
                                    aeroGCSWaypointDeleteMessage.show()
                                }
                            }
                            else{
                                GCSLogs.w(t,LocalStrings.getLocalTextValue("waypointCheck"));
                                waypointMessagebox.messageDescription = LocalStrings.getLocalTextValue("waypointCheck")
                                waypointMessagebox.show()
                            }
                        }
                    }
                }
            }
        }


        DropShadow {
            id: dropShadowSelectLocationRect
            visible: false
            anchors.fill: plotWaypointsListRect
            verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
            horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
            radius: StyleGlobalConsts.getDropshadowRadius()
            samples: StyleGlobalConsts.getDropshadowSamples()
            color: StyleGlobalConsts.getDropshadowColor()
            source: plotWaypointsListRect
        }
    }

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
            sourceCordinate = SettingsHandler.homeLatLong()

            var destCordinate
            destCordinate = QtPositioning.coordinate(currentLatitude.toFixed(6),
                                                     currentLongitude.toFixed(6))
            distFromHome = MissionHelper.calcDistanceBetweenTwoWaypoint(sourceCordinate, destCordinate)
            if(altUnit === "fts")
                distFromHome = SettingsHandler.convertMetersIntoFeets(altUnit,distFromHome)
            if(isSerialPortOpen === true){
                flightTime = FlightStatestics.getFlightCoveredTime(timeTakenByFlight)
            }
            flightCoveredDistance = FlightStatestics.getFlightCoveredDistance(timeTakenByFlight).toFixed(2)
            SettingsHandler.setCoveredDistance(flightCoveredDistance)
            flightLiveDetailsRect.coveredflightDistanceText.text = flightCoveredDistance + " " + flightLiveDetailsRect.flightaltitudeUnit.text
            flightLiveDetailsRect.coveredflightTimeText.text = flightTime
        }
    }

    Timer{
        id: uIUpdateTimer
        interval: 100
        running: false
        repeat: true
        property int count: 0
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
                        FlightNotifications.addFlightLogs(droneId, "", "Flight", ProjectStructure.getFlightId(), "No RC Receiver, RC Failsafe")
                        var timestamp = Qt.formatTime(new Date(),"hh:mm:ss:zzz")
                        HandleMavlinkResponse.errorMessageList.prepend("No RC Receiver, RC Failsafe"+ "_" +timestamp)
                    }
                }
            }         /* low action threshold */                           /* critical action threshold */
            else if(safetyController.getLowActionEnableStatus() !== 0 || safetyController.getCriticalActionEnableStatus() !== 0)
            {
                if(batteryLowThresholdValue >= m_batteryStatus || batteryCriticalThresholdValue >= m_batteryStatus)
                {
                    if(currentMode === LocalStrings.getLocalTextValue("land") || currentMode === LocalStrings.getLocalTextValue("rtl"))
                    {
                        failsafeTimerCounter++
                        if(failsafeTimerCounter < 4){
                            FlightNotifications.addFlightLogs(droneId, "", "Flight", ProjectStructure.getFlightId(), "Voltage below threshold, Battery Failsafe")
                            var timestamp = Qt.formatTime(new Date(),"hh:mm:ss:zzz")
                            HandleMavlinkResponse.errorMessageList.prepend("No RC Receiver, RC Failsafe"+ "_" +timestamp)
                        }
                    }
                }
            }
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
            missionStartFlag = true
        }
    }

    FlightPreCheckWindow{
        id: flightPrecheckWndw
        onClickConfirm: {
            if(isSerialPortOpen === true)
            {
                if(isLogFile === 1)
                {
                    if ( currentMode === LocalStrings.getLocalTextValue("autoMode"))
                    {
                        if(UIUpdater.getSystemStatusValue() === 3)
                        {
                            flightLiveDetailsRect.resetVariables()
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
                    else if ( currentMode !== LocalStrings.getLocalTextValue("guidedMode"))
                    {
                        Flightflyplanning.setGuidedFlightMode();
                        Flightflyplanning.setFlightArmed();
                        delayTakeoff.start()
                        FlightStatestics.updateCompletedPlanStatus(SelectPlanBackend.getPlanName());
                    }
                    else if( currentMode === LocalStrings.getLocalTextValue("guidedMode"))
                    {
                        Flightflyplanning.setAutoFlightMode(UIUpdater.getBaseModeValue())
                        FlightNotifications.addFlightLogs(droneId, "", "Flight", ProjectStructure.getFlightId(), LocalStrings.getLocalTextValue("flightGuideModeCommd"))
                        FlightNotifications.addFlightLogs(droneId, "", "Flight", ProjectStructure.getFlightId(), LocalStrings.getLocalTextValue("flightTakeoffModeCommd"))
                    }
                }
                else
                {
                    aeroGCSTakeoffErrorMessage.messageDescription = LocalStrings.getLocalTextValue("downloadOldLogFileMsg")
                    aeroGCSTakeoffErrorMessage.show()
                }
            }
            else{
                serialPortDisconnectedMessage.hide()
            }
            Flightflyplanning.setFlightArmed();
            flightPrecheckWndw.hide()
        }
        onClickCancel: {
            flightPrecheckWndw.hide()
        }
    }

    /*--------------------------------- Attitude widget ------------------------------------------*/
    AttitudeWidget{
        id : attitudeWidget
        width: parent.width*0.18
        anchors.bottom:  waypointaListWindow.bottom
        anchors.right:  waypointaListWindow.right
        radiusW: wdgetRadius
        _heading: compassHeadingAngle
        _rollAngle:m_roll_angle
        _pitchAngle:m_pitch_angle
        _dirStr:dirStr
        _headingToHome:headingToHome
    }
    /*---------------------------- Error message display Rectangle------------------------------*/
    Rectangle{
        id: latestErrorMessage
        visible: isSerialPortOpen ? true : false
        width:parent.width* 0.4
        height:errorMsgRect.height*0.5
        anchors.top: waypointaListWindow.top
        anchors.topMargin: (waypointaListWindow.height * 0.09)
        anchors.left: Qt.platform.os == "android" ? flightActionRect.left : flightActionRect.left
        anchors.leftMargin: Qt.platform.os == "android" ? (waypointaListWindow.width * 0.08) : (waypointaListWindow.width * 0.05)
        color: Qt.rgba(0,0,0,0)
        radius: 3

        Rectangle{
            id:latestMessageInnerRect
            width:latestErrorMessage.width
            height:latestErrorMessage.height
            radius:16
            color: StyleGlobalConsts.getBlackTransparentColor()
            Rectangle{
                id:latestErrorMessageTimestamp
                width:parent.width * 0.13
                height: parent.height
                anchors.right: parent.right
                anchors.rightMargin: parent.width * 0.04
                radius:height * 0.5
                color: Qt.rgba(0,0,0,0)
                Text {
                    id: latesttimestamp
                    enabled: false
                    width: latestErrorMessageTimestamp.width
                    height:  latestErrorMessageTimestamp.height
                    color: StyleGlobalConsts.whiteColor()
                    font.bold: true
                    anchors.right: parent.right
                    anchors.rightMargin : parent.width * 0.001
                    anchors.top: latestErrorMessageTimestamp.top
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize() ? StyleGlobalConsts.getRPASettingsLabelPixelSize() * 0.8 : 12
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts ? mainWindowWithStackView.aeroGCSDefaultFonts : "default"
                    verticalAlignment: Text.AlignVCenter
                    text: {
                        var msgStr = ""
                        if (newErrorMessage) {
                            var parts = newErrorMessage.split("_")
                            if (parts.length > 1)
                                msgStr = parts[1]
                        }
                        if (msgStr.includes("PreArm") || msgStr.includes("failsafe") || msgStr.includes("Failsafe") || msgStr.includes("Breached"))
                            latesttName.color = StyleGlobalConsts.redColor()
                        else
                            latesttName.color = StyleGlobalConsts.whiteColor()

                        return (msgStr.length > 1) ? msgStr : ""
                    }
                }
            }
            Rectangle{
                id: latesterrorMessage
                width:parent.width * 0.67
                height: parent.height
                anchors.left:parent.left
                radius:height * 0.5
                color: Qt.rgba(0,0,0,0)
                Text {
                    id: latesttName
                    enabled: false
                    width: latestErrorMessageTimestamp.width
                    height: latesterrorMessage.height
                    anchors.left: latesterrorMessage.left
                    anchors.leftMargin: latesterrorMessage.height * 0.7
                    color: StyleGlobalConsts.whiteColor()
                    font.bold: true
                    anchors.top: latesterrorMessage.top
                    anchors.topMargin: latesterrorMessage.height * 0.3
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize() * 0.8
                    text: {
                        var msgStr = ""
                        if(newErrorMessage)
                            msgStr = newErrorMessage.split("_")[0]
                        if((msgStr).includes("PreArm") || (msgStr).includes("failsafe") || (msgStr).includes("Failsafe") || (msgStr).includes("Breached"))
                            latesttName.color = StyleGlobalConsts.redColor()
                        else
                            latesttName.color = StyleGlobalConsts.whiteColor()
                        return (msgStr.length >1) ? msgStr : ""
                    }
                }

            }
            Timer {
                id: popupTimer
                interval: 3000
                onTriggered: {
                    latestErrorMessage.visible = false
                    popupTimer.stop()
                }
            }
            Connections {
                target: HandleMavlinkResponse
                onErrorMessageListChanged: {
                    if(offlineMapWdget.visible===true){
                        latestErrorMessage.visible=false;

                    }else{
                        latestErrorMessage.visible = isSerialPortOpen ? true : false
                        popupTimer.start()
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
                color: Qt.rgba(0,0,0,0)
                visible: false
                Image {
                    id : buttonListImage
                    width: listButton.width * 0.55
                    height: listButton.height * 0.8
                    anchors.centerIn: parent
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
                            width: waypointaListWindow.width * 0
                            height: waypointaListWindow.height * 0
                            buttonListImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "up.png"
                        }
                        else if(errorMsgRect.visible  == true)
                        {
                            errorMsgRect.visible = false
                            width: waypointaListWindow.width * 0.4
                            height: waypointaListWindow.height * 0.08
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
        height: waypointaListWindow.height * 0.1
        anchors.bottom: latestErrorMessage.top
        anchors.bottomMargin: latestErrorMessage.height * 0.2
        anchors.left:  parent.left
        anchors.leftMargin: Qt.platform.os == "android" ? (plotWaypointsListRect.width * 0.08) : (plotWaypointsListRect.width * 0.05)
        color: StyleGlobalConsts.getBlackTransparentColor()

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
                    anchors.leftMargin: errorMessage.width * 0.22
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

    // Camera option model like recording, image capture, camera trigger, gimbal settings
    ListModel {
        id: flyviewCameraActions
        ListElement { name: "CameraRecord"; isVisible: true; isEnable:true; imageUrl: "recording.png";}
        ListElement { name: "CameraPhoto" ; isVisible: true; isEnable:true; imageUrl: "camPhoto.png" }
        ListElement { name: "CameraTrigger" ; isVisible: true; isEnable:true; imageUrl: "camTrigger.png" }
        ListElement { name: "Gimbal" ; isVisible: true; isEnable:true; imageUrl: "camGimbal.png" }
    }


    // Video stream widget in ui

    FlyViewVideo {
        id: videoView
        anchors.top: missonWayPointMainRect.top
        anchors.topMargin: Qt.platform.os === "android" ? (missonWayPointMainRect.height * 0.06) : (missonWayPointMainRect.height * 0.16)
        anchors.right: waypointaListWindow.right
        anchors.rightMargin: Qt.platform.os == "android" ? (waypointaListWindow.width * 0.02) : (waypointaListWindow.width * 0.016)
        property real oldSize: width
        visible: false

        MouseArea {
            id : dummyMouseArea
            anchors.fill: mouseAreaBB
        }
        Rectangle{
            id : mouseAreaBB
            anchors.centerIn: parent
            width: videoView.height*(VideoManager.videoSize.width/VideoManager.videoSize.height)
            height: parent.height
            color:StyleGlobalConsts.getTextFieldDisable()
            clip: true

            MouseArea {
                id : vidClickedMouseArea
                anchors.fill: parent
                propagateComposedEvents :true
                property point dragStartPosition: Qt.point(0,0)
                property bool rectAdded: false
                property bool rectEvnt: false
                onWidthChanged: TrackerRectangleModel.setVideoViewArea(Qt.rect(x,y,width,height))
                onHeightChanged: TrackerRectangleModel.setVideoViewArea(Qt.rect(x,y,width,height))

                onClicked: {
                    if(!rectEvnt)
                    {
                        MissionHelper.getImageBB(mouse.x,mouse.y,videoView.width,videoView.height)
                        var mappedLat = MissionHelper.getImageMapPointToUTMX().toFixed(7)
                        var mappedLong =  MissionHelper.getImageMapPointToUTMY().toFixed(7)
                        markerLL= "Lat: " + mappedLat + "\n" +"Long: " + mappedLong
                        markerModel.append({latitude: mappedLat, longitude: mappedLong});
                        locationmarker.model = markerModel
                        locationmarker.visible = true;
                    }
                    rectEvnt = false
                }
                onPressed: {

                    vidClickedMouseArea.dragStartPosition = Qt.point(mouse.x,mouse.y);
                    rectAdded = false
                }

                onPositionChanged: {
                    if(rectAdded == false)
                    {
                        rectEvnt = true
                        rectAdded = true
                        TrackerRectangleModel.addRectangle(Qt.rect(Math.min(mouse.x, vidClickedMouseArea.dragStartPosition.x),
                                                                   Math.min(mouse.y, vidClickedMouseArea.dragStartPosition.y),
                                                                   Math.abs(mouse.x - vidClickedMouseArea.dragStartPosition.x),
                                                                   Math.abs(mouse.y - vidClickedMouseArea.dragStartPosition.y)));
                    }

                    // Calculate the size of the rectangle while dragging
                    var width = Math.abs(mouse.x - vidClickedMouseArea.dragStartPosition.x);
                    var height = Math.abs(mouse.y - vidClickedMouseArea.dragStartPosition.y);

                    // Update the rectangle size
                    TrackerRectangleModel.setRecProperty(TrackerRectangleModel.rectCount() - 1,
                                                         Qt.rect(Math.min(mouse.x, vidClickedMouseArea.dragStartPosition.x),
                                                                 Math.min(mouse.y, vidClickedMouseArea.dragStartPosition.y),
                                                                 width,
                                                                 height));
                    var rect = Qt.rect(Math.min(mouse.x, vidClickedMouseArea.dragStartPosition.x),
                                       Math.min(mouse.y, vidClickedMouseArea.dragStartPosition.y),
                                       width,
                                       height)
                    //console.log("x:",vidClickedMouseArea.x," y:",vidClickedMouseArea.y," w:",vidClickedMouseArea.width," h:",vidClickedMouseArea.height)
                    // console.log("ROI : ","x:",rect.x," y:",rect.y," w:",rect.width," h:",rect.height)
                }

                onReleased: {
                    if(rectAdded==true)
                    {
                        TrackerRectangleModel.startTracking(TrackerRectangleModel.rectCount()- 1)
                    }

                    rectAdded = false
                    //                    console.log("onReleased on Image at (" ,mouse.x ,", ", mouse.y , ")");
                }

                Repeater {
                    model: TrackerRectangleModel
                    anchors.fill: parent
                    Rectangle {
                        width: model.width
                        height: model.height
                        color: StyleGlobalConsts.getTextFieldDisable()
                        x: model.x
                        y: model.y
                        border.width: 2
                        border.color: "blue"
                        visible: model.tracking
                    }
                }
            }
        }
        Rectangle {
            id: aeroGCSResizeMapRect
            visible: false
            width:Qt.platform.os == "android" ? StyleGlobalConsts.windowWidth() * 0.3 : StyleGlobalConsts.windowWidth() * 0.277
            height: StyleGlobalConsts.windowHeight()*0.305
            anchors.top: videoView.top
            anchors.topMargin:Qt.platform.os == "android" ? (videoView.height * 0.05) : (videoView.height * 0.16)
            anchors.right: videoView.right
            anchors.rightMargin: Qt.platform.os == "android" ? (videoView.width * 0.02) : (videoView.width * 0.016)
        }

        Image {
            id: camfeedImage
            visible: false
            width:Qt.platform.os == "android" ? videoView.width * 0.65 : videoView.width * 0.8
            height:Qt.platform.os == "android" ? videoView.height * 0.65 : videoView.height * 0.6
            anchors.centerIn: parent
            fillMode: Image.PreserveAspectFit
            source: StyleGlobalConsts.getThemeAssetPath("asset") + "camerafeed.png"
        }
        Rectangle{
            id: camResizeImage
            width:Qt.platform.os == "android" ? videoView.width * 0.16 : videoView.width * 0.082
            height:Qt.platform.os == "android" ? videoView.height * 0.16 : videoView.height * 0.12
            radius: videoView.width * 0.06
            color: StyleGlobalConsts.getTextFieldDisable()
            anchors.right :aeroGCSMap.parent == missonWayPointMainRect ? parent.right : aeroGCSResizeMapRect.right
            anchors.rightMargin:aeroGCSMap.parent == missonWayPointMainRect ?  StyleGlobalConsts.windowWidth()*0.0019 : StyleGlobalConsts.windowWidth()*0.0004
            anchors.top :aeroGCSMap.parent == missonWayPointMainRect ? parent.top : aeroGCSResizeMapRect.top
            anchors.topMargin:aeroGCSMap.parent == missonWayPointMainRect ?  StyleGlobalConsts.windowHeight()*0.0076 : StyleGlobalConsts.windowHeight()*0.006
            Image {
                id:imgres
                anchors.centerIn: parent
                height:parent.height*0.67
                fillMode: Image.PreserveAspectFit
                source: StyleGlobalConsts.getThemeAssetPath("asset") + "maximizeCamera.png"
            }
            MouseArea{
                anchors.fill:camResizeImage
                onPressed: {
                    camResizeImage.opacity = 0.8
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkcamReszBtn"));

                    VideoManager.fullScreen = !VideoManager.fullScreen
                    if(VideoManager.fullScreen)
                    {
                        videoView.oldSize = videoView.width
                        videoView.width = StyleGlobalConsts.windowWidth()
                        videoView.height = StyleGlobalConsts.windowHeight()
                        videoView.anchors.right = videoView.parent.right
                        videoView.anchors.top = videoView.parent.top
                        videoView.anchors.topMargin =0
                        videoView.anchors.rightMargin =0
                        aeroGCSResizeMapRect.visible = true
                        attitudeWidget.visible = true
                        flightActionRect.visible = true
                        flightLiveDetailsRect.visible = true
                        attitudeWidget.parent = videoView
                        flightActionRect.parent = videoView
                        flightLiveDetailsRect.parent = videoView
                        button1.parent = videoView
                        button.parent = videoView
                        navBar.parent = videoView
                        latestErrorMessage.parent = videoView
                        aeroGCSMap.parent = aeroGCSResizeMapRect
                        aeroGCSMap1.parent = aeroGCSResizeMapRect
                        aeroGCSMap.zoomLevel = aeroGCSMap.zoomLevel - 1
                        if(isSerialPortOpen)
                            aeroGCSMap.center = vehicleArmStatus ? SettingsHandler.homeLatLong() : QtPositioning.coordinate(UIUpdater.lat,UIUpdater.lon)
                        else
                            aeroGCSMap.center =  SettingsHandler.homeLatLong()
                        mapAreaClick.enabled = false
                        indexMarker.enabled = false
                        entryPointMarker.enableDrag = false
                        landAltMarker.enableDrag = false
                        landMarker.enableDrag = false
                        indexGeofenceMarker.enabled = false
                        mainWindowWithStackView.navBar.visible = true
                        if(gimbalSettingsRect.visible === true)
                        {
                            gimbalSettingsRect.visible = false
                            flyviewCameraActions.set(3,{name: "Gimbal", isVisible: true ,isEnable:true, imageUrl: "camGimbal.png"})
                        }
                        gimbalSettingsRect.visible = false
                        camImageRect.visible = false
                        camResizeImage.width = Qt.platform.os == "android" ? videoView.width * 0.06 : videoView.width * 0.025
                        camResizeImage.height = Qt.platform.os == "android" ? videoView.height * 0.06 : videoView.height * 0.035
                        imgres.height = camResizeImage.height * 0.6
                        camfeedImage.visible = false
                        locationmarker.visible = true;
                        buttonImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "Mapcamer2.png"
                        buttonImage.width = waypointaListWindow.height*0.028
                        buttonImage.height = waypointaListWindow.height*0.028
                    }
                    else
                    {
                        videoView.width =videoView.oldSize
                        videoView.height = StyleGlobalConsts.windowHeight() * 0.26
                        mainWindowWithStackView.navBar.visible = true
                        videoView.anchors.top = waypointaListWindow.top
                        videoView.anchors.topMargin = Qt.platform.os == "android" ? (waypointaListWindow.height * 0.05) : (waypointaListWindow.height * 0.16)
                        videoView.anchors.right = waypointaListWindow.right
                        videoView.anchors.rightMargin = Qt.platform.os == "android" ? (waypointaListWindow.width * 0.02) : (waypointaListWindow.width * 0.016)
                        aeroGCSResizeMapRect.visible = false
                        attitudeWidget.visible = true
                        flightActionRect.visible = true
                        flightLiveDetailsRect.visible = true
                        attitudeWidget.parent = waypointaListWindow
                        flightActionRect.parent = waypointaListWindow
                        flightLiveDetailsRect.parent = waypointaListWindow
                        navBar.parent = waypointaListWindow
                        latestErrorMessage.parent = waypointaListWindow
                        button1.parent = waypointaListWindow
                        button.parent = waypointaListWindow
                        aeroGCSMap.parent = missonWayPointMainRect
                        aeroGCSMap1.parent = missonWayPointMainRect
                        aeroGCSMap.zoomLevel = SettingsHandler.getMapZoomLevel()
                        mapAreaClick.enabled = vehicleArmStatus ? false : true
                        if(isSerialPortOpen)
                            aeroGCSMap.center = vehicleArmStatus ? SettingsHandler.homeLatLong() : QtPositioning.coordinate(UIUpdater.lat,UIUpdater.lon)
                        else
                            aeroGCSMap.center =  SettingsHandler.homeLatLong()
                        indexMarker.enabled = vehicleArmStatus ? false : true
                        entryPointMarker.enableDrag = vehicleArmStatus ? false : true
                        landAltMarker.enableDrag = vehicleArmStatus ? false : true
                        landMarker.enableDrag = vehicleArmStatus ? false : true
                        indexGeofenceMarker.enabled = vehicleArmStatus ? false : true
                        camResizeImage.width = Qt.platform.os == "android" ? videoView.width * 0.16 : videoView.width * 0.082
                        camResizeImage.height = Qt.platform.os == "android" ? videoView.height * 0.16 : videoView.height * 0.12
                        imgres.height = camResizeImage.height * 0.67
                        gimbalSettingsRect.visible = false
                        camImageRect.visible = true
                        camfeedImage.visible = true
                        locationmarker.visible = true;
                        buttonImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "videoCamera2.png"
                        buttonImage.width = waypointaListWindow.height * 0.033
                        buttonImage.height = waypointaListWindow.height * 0.036
                    }
                }
                onReleased: {
                    camResizeImage.opacity = 1.0
                }
            }
        }

        GimbalFlyviewSettings{
            id : gimbalSettingsRect
            visible: false
            width: parent.width
            height: parent.height * 0.1
            anchors.top:Qt.platform.os == "android" ? camImageRect.bottom : videoView.top
            anchors.topMargin:Qt.platform.os == "android" ? 0 : waypointaListWindow.height * 0.307
            radius: width * 0.02
            GCSSeperator {
                id:gimbalrectsep
                visible: false
                width: parent.width * 0.98
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        Rectangle{
            id : camImageRect
            width: parent.width
            height: parent.width * 0.0978
            anchors.top: videoView.top
            anchors.topMargin:waypointaListWindow.height * 0.259
            radius: width * 0.02
            color: StyleGlobalConsts.getGenericComponentColor()
            visible: true
            Row{
                id : cameraImgRow
                anchors.top : parent.top
                anchors.fill: parent
                spacing:Qt.platform.os == "android" ? camImageRect.width * 0.012 : camImageRect.width * 0.09
                Repeater{
                    id : repeatActions
                    model : flyviewCameraActions
                    delegate:Rectangle{
                        id : listImgRect
                        width:Qt.platform.os == "android" ? camImageRect.width * 0.19 : camImageRect.width * 0.18
                        height:Qt.platform.os == "android" ? camImageRect.height : camImageRect.height * 0.8
                        anchors.verticalCenter: parent.verticalCenter
                        color: StyleGlobalConsts.getGenericComponentColor()
                        radius: width * 0.02
                        Image {
                            id: camImage
                            width:Qt.platform.os == "android" ? listImgRect.width : listImgRect.width * 0.95
                            height:Qt.platform.os == "android" ? listImgRect.height * 0.8 : listImgRect.height * 0.95
                            anchors.centerIn: parent
                            fillMode: Image.PreserveAspectFit
                            source: StyleGlobalConsts.getThemeAssetPath("asset") + imageUrl
                            Timer {
                                id:             simplePhotoCaptureTimer
                                interval:       500
                                onTriggered:    _simplePhotoCaptureIsIdle = true
                            }

                            MouseArea{
                                id:cameraImageMouseArea
                                width: parent.width
                                height: parent.height
                                hoverEnabled: true
                                onEntered: {
                                    if(index === 0){
                                        camWidgMenu.text=LocalStrings.getLocalTextValue("recrd")
                                    }
                                    else if(index===1){
                                        camWidgMenu.text=LocalStrings.getLocalTextValue("captr")
                                    }
                                    else if(index===2){
                                        camWidgMenu.text=LocalStrings.getLocalTextValue("camTrig")
                                    }
                                    else if(index===3){
                                        camWidgMenu.text=LocalStrings.getLocalTextValue("gimblelabel")
                                    }
                                    camWidgMenu.open(mouseX, camImageRect.height*1.5);
                                }
                                onExited:{
                                    camWidgMenu.close()
                                }
                                onPressed: {
                                    if(index === 0)
                                    {
                                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkRecordingBtn"));
                                        camImage.opacity = 0.8
                                        if(_simplePhotoCaptureIsIdle === true)
                                        {
                                            if(VideoManager.streaming){
                                                if (VideoManager.recording) {
                                                    VideoManager.stopRecording()
                                                    imageUrl = "recording.png"
                                                    aeroGCSVideoStreamMsg.messageDescription = LocalStrings.getLocalTextValue("vidRecSave") +"\n" + SettingsHandler.recVideoSavePath()
                                                    aeroGCSVideoStreamMsg.show()
                                                } else {
                                                    VideoManager.startRecording()
                                                    imageUrl = "recordingTheme.png"
                                                    aeroGCSVideoStreamMsg.messageDescription = "Mission recording start."
                                                    aeroGCSVideoStreamMsg.show()
                                                }
                                            }
                                            else{
                                                aeroGCSVideoStreamMsg.messageDescription = LocalStrings.getLocalTextValue("streamoffVid")
                                                aeroGCSVideoStreamMsg.show()
                                            }
                                        }

                                    }
                                    else if(index === 1)
                                    {
                                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkCaptureBtn"));
                                        camImage.opacity = 0.8
                                        if(_simplePhotoCaptureIsIdle === true)
                                        {
                                            if(VideoManager.streaming){
                                                _simplePhotoCaptureIsIdle = false
                                                VideoManager.grabImageFrameCapt()
                                                simplePhotoCaptureTimer.start()
                                                flyviewCameraActions.set(1,{name: "CameraPhoto", isVisible: true ,isEnable:false, imageUrl: "imagecaptureTheme.png"})

                                            }
                                            else{
                                                aeroGCSVideoStreamMsg.messageDescription = LocalStrings.getLocalTextValue("streamOffImg")
                                                aeroGCSVideoStreamMsg.show()
                                            }
                                        }
                                    }
                                    else if(index === 2)
                                    {
                                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkCamraTrigrBtn"))
                                        camImage.opacity = 0.8
                                        cameraController.sendCameraStartVideoCap()
                                        cameraController.sendCameraTriggNowMsg()
                                        cameraController.sendCameraCaptureStatusRequest()
                                        imageUrl = "camTriggTheme.png"
                                    }
                                    else if(index === 3) {
                                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkGimbleBtn"))
                                        camImage.opacity = 0.8
                                        if(gimbalSettingsRect.visible === false)
                                        {
                                            gimbalSettingsRect.visible = true
                                            gimbalrectsep.visible = true
                                            imageUrl = "gimbal.png"
                                        }
                                        else if(gimbalSettingsRect.visible === true)
                                        {
                                            gimbalSettingsRect.visible = false
                                            gimbalrectsep.visible = false
                                            imageUrl = "camGimbal.png"

                                        }
                                    }
                                }
                                onReleased: {
                                    if(index === 0)
                                    {
                                        camImage.opacity = 1.0
                                    }
                                    else if(index === 1)
                                    {
                                        camImage.opacity = 1.0
                                        imageUrl = "camPhoto.png"
                                    }
                                    else if(index === 2)
                                    {
                                        camImage.opacity = 1.0
                                        imageUrl = "camTrigger.png"

                                    }
                                    else if(index === 3) {
                                        camImage.opacity = 1.0
                                    }
                                }
                            }
                        }
                        ToolTip{
                            id: camWidgMenu
                            width: Math.max(implicitWidth, contentWidth * 1.155)
                            height: Math.max(implicitHeight, contentHeight * 1.65)
                            visible: false
                            spacing: 0
                            enabled: true
                            x: camImageRect.x
                            y: camImageRect.height
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            palette.toolTipText: StyleGlobalConsts.getTextPrimaryColor()
                            background: Rectangle{
                                id:camWidgMenubackrec
                                width: parent.width
                                height: parent.height
                                anchors.fill: parent
                                border.color: "grey"
                                color: StyleGlobalConsts.getBlackTransparentColor()
                                radius: StyleGlobalConsts.getDropshadowRadius()
                                clip: true
                            }
                        }
                    }
                }
            }
        }
    }

    /*--------------------------------- Camera open close button ---------------------------------------------*/
    Rectangle {
        id: button
        visible: false
        width: waypointaListWindow.height*0.0555
        height: width
        anchors.right : waypointaListWindow.right
        anchors.rightMargin : Qt.platform.os == "android" ? waypointaListWindow.width*0.02 : waypointaListWindow.width*0.016
        anchors.top: waypointaListWindow.top
        anchors.topMargin: waypointaListWindow.height * 0.076
        color: StyleGlobalConsts.getBlackTransparentColor()
        radius: width/2
        Image {
            id : buttonImage
            width:Qt.platform.os == "android" ? parent.width * 0.5 :  parent.width * 0.7
            height: parent.height * 0.6
            anchors.centerIn: parent
            fillMode: Image.PreserveAspectFit
            source: VideoManager.fullScreen ? StyleGlobalConsts.getThemeAssetPath("asset") + "Mapcamer.png" :StyleGlobalConsts.getThemeAssetPath("asset") + "videoCamera.png"
        }
        Timer {
            id:           videoStartDelay
            interval:     2000;
            running:      false
            repeat:       false
            onTriggered:  VideoManager.restartVideo()
        }
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            property bool isVideoToolboxSet : false
            onPressed:
            {
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkCmrWgt"))
                if(VideoManager.fullScreen === false)
                {
                    if(videoView.visible === true)
                    {
                        videoView.visible = false
                        button.color = StyleGlobalConsts.getBlackTransparentColor()
                        buttonImage.source = VideoManager.fullScreen ? StyleGlobalConsts.getThemeAssetPath("asset") + "Mapcamer.png" :StyleGlobalConsts.getThemeAssetPath("asset") + "videoCamera.png"
                    }
                    else if(videoView.visible === false)
                    {
                        plotWaypointsListRect.visible = false
                        videoView.visible = true
                        attitudeWidget.visible = true
                        button.color = StyleGlobalConsts.getThemeColor()
                        buttonImage.source = VideoManager.fullScreen ? StyleGlobalConsts.getThemeAssetPath("asset") + "Mapcamer2.png" :StyleGlobalConsts.getThemeAssetPath("asset") + "videoCamera2.png"
                        if(isVideoToolboxSet == false)
                        {
                            isVideoToolboxSet = true
                            VideoManager.setToolbox()
                        }
                        if(!VideoManager.streaming)
                        {
                            VideoManager.stopVideo()
                            videoStartDelay.start()
                        }
                    }
                }
                else if(VideoManager.fullScreen === true){
                    if(aeroGCSResizeMapRect.visible === true){
                        aeroGCSResizeMapRect.visible = false
                        camResizeImage.visible = false
                        button.color = StyleGlobalConsts.getBlackTransparentColor()
                        buttonImage.source = VideoManager.fullScreen ? StyleGlobalConsts.getThemeAssetPath("asset") + "Mapcamer.png" :StyleGlobalConsts.getThemeAssetPath("asset") + "videoCamera.png"
                    }
                    else if(aeroGCSResizeMapRect.visible === false){
                        aeroGCSResizeMapRect.visible = true
                        camResizeImage.visible = true
                        button.color = StyleGlobalConsts.getThemeColor()
                        buttonImage.source = VideoManager.fullScreen ? StyleGlobalConsts.getThemeAssetPath("asset") + "Mapcamer2.png" :StyleGlobalConsts.getThemeAssetPath("asset") + "videoCamera2.png"
                    }
                }
            }
            onReleased: button.opacity = 1.0
            onEntered: dropShadowbuttonRect.visible = true
            onExited:{
                dropShadowbuttonRect.visible = false
                button.opacity = 1.0
            }
        }
    }
    DropShadow {
        id: dropShadowbuttonRect
        visible: false
        anchors.fill: button
        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
        radius: StyleGlobalConsts.getDropshadowRadius()
        samples: StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getDropshadowColor()
        source: button
    }


    // open maplayer,vector map , raster map selection ui
    Rectangle {
        id: button1
        visible: true
        width: waypointaListWindow.height*0.0555
        height: width
        anchors.right : button.left
        anchors.rightMargin : Qt.platform.os == "android" ? waypointaListWindow.width*0.02 : waypointaListWindow.width*0.016
        anchors.top: waypointaListWindow.top
        anchors.topMargin: waypointaListWindow.height * 0.076
        color: StyleGlobalConsts.getBlackTransparentColor()
        radius: width/2
        Image {
            id : buttonImage1
            width:Qt.platform.os == "android" ? parent.width * 0.5 :  parent.width * 0.7
            height: parent.height * 0.6
            anchors.centerIn: parent
            fillMode: Image.PreserveAspectFit
            source: "qrc:/assets/mapLayers.png"
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                mapSelectComp.show()
                GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("mpSlcLyrBtn"))
                GCSLogs.i(t,LocalStrings.getLocalTextValue("mpSlcLyrLdSuc"))
            }
            onPressed:  {
                button1.opacity = 0.6
            }
            onReleased: button1.opacity = 1.0
            onEntered: dropShadowbutton1Rect.visible = true
            onExited:{
                dropShadowbutton1Rect.visible = false
                button1.opacity = 1.0
            }
        }
    }
    DropShadow {
        id: dropShadowbutton1Rect
        visible: false
        anchors.fill: button1
        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
        radius: StyleGlobalConsts.getDropshadowRadius()
        samples: StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getDropshadowColor()
        source: button1
    }

    // drone location center button
    Rectangle {
        id: mapCentrebtn
        visible: true
        property bool homloc: false
        width: waypointaListWindow.height*0.0555
        height: width
        anchors.right : button1.left
        anchors.rightMargin : Qt.platform.os == "android" ? waypointaListWindow.width*0.02 : waypointaListWindow.width*0.016
        anchors.top: waypointaListWindow.top
        anchors.topMargin: waypointaListWindow.height * 0.076
        color: mapCentrebtn.homloc?StyleGlobalConsts.getThemeColor():StyleGlobalConsts.getBlackTransparentColor()
        radius: width/2
        Image {
            id : mapCentreImage
            width:Qt.platform.os == "android" ? parent.width * 0.5 :  parent.width * 0.7
            height: parent.height * 0.6
            anchors.centerIn: parent
            fillMode: Image.PreserveAspectFit
            source: mapCentrebtn.homloc? StyleGlobalConsts.getThemeAssetPath("asset") + "Centermap2.png" : "qrc:/assets/Centermap.png"
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("mpCntre"))
                if(mapCentrebtn.homloc){
                    mapCentrebtn.homloc=false
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("mpCntrOf"))
                }
                else
                    mapCentrebtn.homloc=true
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("mpCntrOn"))
            }
            onPressed:  {
                mapCentrebtn.opacity = 0.6
            }
            onReleased: mapCentrebtn.opacity = 1.0
            onEntered: dropShadowshowmapCentrebtn.visible = true
            onExited:{
                dropShadowshowmapCentrebtn.visible = false
                mapCentrebtn.opacity = 1.0
            }
        }
    }
    DropShadow {
        id: dropShadowshowmapCentrebtn
        visible: false
        anchors.fill: mapCentrebtn
        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
        radius: StyleGlobalConsts.getDropshadowRadius()
        samples: StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getDropshadowColor()
        source: mapCentrebtn
    }

    //Enable Gridview on Map
    Rectangle {
        id: mapGridbtn
        visible: true
        property bool homloc: false
        width: waypointaListWindow.height*0.0555
        height: width
        anchors.right : mapCentrebtn.left
        anchors.rightMargin : Qt.platform.os == "android" ? waypointaListWindow.width*0.02 : waypointaListWindow.width*0.016
        anchors.top: waypointaListWindow.top
        anchors.topMargin: waypointaListWindow.height * 0.076
        color: gridEnbl?StyleGlobalConsts.getThemeColor():StyleGlobalConsts.getBlackTransparentColor()
        radius: width/2
        Image {
            id : mapGridImage
            width: parent.width * 0.5
            height: parent.height * 0.5
            anchors.centerIn: parent
            fillMode: Image.PreserveAspectFit
            source: "qrc:/assets/HellaGCSTheme/Grid_Black.png"
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true3
            onClicked: {
                if(gridEnbl){
                    gridEnbl=false
                }
                else{
                    gridEnbl=true
                }
                mapGridImage.source = gridEnbl? "qrc:/assets/HellaGCSTheme/Grid_Black.png": "qrc:/assets/HellaGCSTheme/Grid_White.png"
                gridCanvas.requestPaint()
            }
            onPressed:  {
                mapGridbtn.opacity = 0.6
            }
            onReleased: mapGridbtn.opacity = 1.0
            onEntered: dropShadowshowmapCentrebtn.visible = true
            onExited:{
                dropShadowshowmapCentrebtn.visible = false
                mapGridbtn.opacity = 1.0
            }
        }
    }

    DropShadow {
        id: dropShadowMapGridbtn
        visible: false
        anchors.fill: mapGridbtn
        verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
        horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
        radius: StyleGlobalConsts.getDropshadowRadius()
        samples: StyleGlobalConsts.getDropshadowSamples()
        color: StyleGlobalConsts.getDropshadowColor()
        source: mapGridbtn
    }

    // This function work in homepoint to first waypoint path draw the ui
    function homeToFirstWpPath(){
        if(VehicleTypeManager.currentVehicleType === LocalStrings.getLocalTextValue("quadCopter")){
            homeTofirstWpPolyline.visible = true
            if(Lists.getListCount()>0){
                if(homeTofirstWpPolyline.pathLength() > 0){
                    for(var i=0; i < homeTofirstWpPolyline.pathLength(); i++){
                        homeTofirstWpPolyline.removeCoordinate(i)
                    }
                }
                homeTofirstWpPolyline.path = [
                            { latitude: Lists.getLatitudeFromList(0), longitude: Lists.getLongitudeFromList(0)},
                            { latitude: homeLocMarker.coordinate.latitude, longitude: homeLocMarker.coordinate.longitude} ]

            }
        }
        else{
            homeTofirstWpPolyline.visible = false
            if(Lists.getListCount()>0){
                if(homeTofirstWpPolyline.pathLength() > 0){
                    for(var j=0; j < homeTofirstWpPolyline.pathLength(); j++){
                        homeTofirstWpPolyline.removeCoordinate(i)
                    }
                }
            }
        }
    }


    /*--------------------------------------- Path Load Onto Map ----------------------------------------------*/
    function loadTakeOffPath(){
        if(SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("plane") || SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("quadPlane"))
        {
            takeOffMarker.visible = true
            entryPointMarker.visible = true
            if(Lists.getListCount()> 0){
                if(takeOffPolyline.pathLength() > 0){
                    for(var i =0; i<takeOffPolyline.pathLength(); i++){
                        takeOffPolyline.removeCoordinate(i)
                    }
                }
                var takeoffLat
                var takeoffLng
                takeoffLat = Lists.getLatitudeFromList(0)
                takeoffLng = Lists.getLongitudeFromList(0)
                takeOffPolyline.path = [
                            { latitude: takeoffLat, longitude: takeoffLng},
                            { latitude: entryPointMarker.coordinate.latitude, longitude: entryPointMarker.coordinate.longitude},
                            { latitude: takeOffMarker.coordinate.latitude, longitude: takeOffMarker.coordinate.longitude}]
                updatetakeOffTofirstDis()
                updatetakeOffToentryDist()
                flightTotalDistText.text = Lists.printGeoCoordinates().toFixed(2)
                totaltimeRectText.text = Lists.calcTotalWaypointFlightTime()

            }
        }
        else{
            takeOffMarker.visible = false
            entryPointMarker.visible = false

            if(takeOffPolyline.pathLength() > 0){
                for(var k =0; k<takeOffPolyline.pathLength(); k++){
                    takeOffPolyline.removeCoordinate(k)
                }
            }
        }
    }

    function loadLandPath(){
        if(SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("plane") || SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("quadPlane"))
        {
            if(landPolyline.pathLength() > 0){
                for(var i =0; i<landPolyline.pathLength(); i++){
                    landPolyline.removeCoordinate(i)
                }
            }

            if(Lists.getListCount() > 0){
                landAltMarker.visible = true
                landMarker.visible = true
                landPolyline.path = [
                            { latitude: Lists.getLatitudeFromList(Lists.getListCount()-1), longitude: Lists.getLongitudeFromList(Lists.getListCount()-1)},
                            { latitude: landAltMarker.coordinate.latitude, longitude: landAltMarker.coordinate.longitude},
                            { latitude: landMarker.coordinate.latitude, longitude: landMarker.coordinate.longitude} ]
                updatelandlastpntdist()
                updatelandAlttoLandPoint()
                flightTotalDistText.text = Lists.printGeoCoordinates().toFixed(2)
                totaltimeRectText.text = Lists.calcTotalWaypointFlightTime()
            }
            else{
                landAltMarker.visible = false
                landMarker.visible = false
            }
        }
        else{
            if(landPolyline.pathLength() > 0){
                for(var j =0; j<landPolyline.pathLength(); j++){
                    landPolyline.removeCoordinate(j)
                }
            }
            landAltMarker.visible = false
            landMarker.visible = false
        }
    }

    function loadPath() {
        var lines = []
        for(var i=0; i < pathController.geopath.size(); i++){
            lines[i] = pathController.geopath.coordinateAt(i)
        }
        console.log("lines corddd",lines)
        return lines;
    }

    function loadCompletedPath(){
        var lines = []
        for(var i=0; i < pathController.completedGeoPath.size(); i++){
            lines[i] = pathController.completedGeoPath.coordinateAt(i)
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

    function loadGeofencePolygonPath() {
        var lines = []
        for(var i=0; i < pathController.geofencePolygonPathLine.size(); i++){
            lines[i] = pathController.geofencePolygonPathLine.coordinateAt(i)
        }
        return lines;
    }

    function loadOuterPolygonPath() {
        var lines = []
        for(var i=0; i < pathController.outerFenceLine.size(); i++){
            lines[i] = pathController.outerFenceLine.coordinateAt(i)
        }
        return lines;  //outerFenceLine
    }

    function loadCorridorPath() {
        var lines = []
        for(var i=0; i < pathController.corridorGeopath.size(); i++){
            lines[i] = pathController.corridorGeopath.coordinateAt(i)
        }
        return lines;
    }

    // Existing mission clear using this function
    function clearExistingMission(){
        MissionStatistics.setEditPlanFlag(0)
        setProjectFlag = true
        Lists.clearDataMarkers()
        pathController.clearGeoPath()
        if(takeOffPolyline.pathLength() > 0){
            for(var i =0; i<takeOffPolyline.pathLength(); i++){
                takeOffPolyline.removeCoordinate(i)
            }
        }
        if(landPolyline.pathLength() > 0){
            landAltMarker.visible = false
            landMarker.visible = false
            for(var a =0; a<landPolyline.pathLength(); a++){
                landPolyline.removeCoordinate(a)
            }
        }
        SettingsHandler.setFenceArea(minFenceValue)
        Geofence.clearGeoFenceData()
        pathController.clearGeofenceGeoPath();
        pathController.generateFenceForMission(minFenceValue)
        pathController.clearCompletedPath()
        RallyPoint.clearRallyPoint()

        RegionOfInterest.setIsROIAdded(false)
        isPlanSaved = false
        rallySwitchStatus = false
    }


    // Waypoint window widget display on th UI using this function
    function loadWaypointsWindow(){
        if(detailsWaypSep.visible === true && Lists.getListCount() > 0){
            var r = CoordinateConverter.wgs84ToEPSG24381(Lists.getLatitudeFromList(0).toFixed(6), Lists.getLongitudeFromList(0).toFixed(6))
            flightLatitudeRect.textBoxText = r.easting.toFixed(2)//Lists.getLatitudeFromList(0).toFixed(6)
            flightLongitudeRect.textBoxText = r.northing.toFixed(2)//Lists.getLongitudeFromList(0).toFixed(6)
            var eastNorthToLatLong = CoordinateConverter.epsg24381ToWGS84(flightLatitudeRect.textBoxText,flightLongitudeRect.textBoxText)
             takeofftoentryRectText.text = eastNorthToLatLong.latitude.toFixed(6)
             entrytofirstRectText.text = eastNorthToLatLong.longitude.toFixed(6)
//            mgrsString = CoordinateConverter.latLonToMGRS(Lists.getLatitudeFromList(0).toFixed(6), Lists.getLongitudeFromList(0).toFixed(6))
//            landstarttolandRectText.text = mgrsString
            flightAltitudeRect.textBoxText = Lists.getAltitudeFromList(0).toFixed(2)
            flightSpeedRect.textBoxText = Lists.getSpeedFromList(0).toFixed(2)
        }
        flightLatitudeRect.enabled = true
        flightLongitudeRect.enabled = true
        camDetailsLabel.text = LocalStrings.getLocalTextValue("waypointDetails")
        fenceHeadingLabel.color = StyleGlobalConsts.getMsgBoxColor()
        waypointHeadingLabel.color =  StyleGlobalConsts.whiteColor()
        detailsWaypSep.visible = true
        detailsFenceSep.visible = false
        cameraSelectSwitch.visible = true
        setWidgetHeight()
        totaltimeRectText.text = Lists.calcTotalWaypointFlightTime()
        flightTotalDistText.text = Lists.printGeoCoordinates().toFixed(2)
        flightSpeedRect.textBoxText = flightSpeed
        waypointFenceRadiusFlag = false
        fenceDetailsRect.anchors.top = cameraCameraDetailsRect.bottom
        waypointsFlickable.contentHeight = plotWaypointsListRect.height
        isWaypointTextBoxVisible = true
        applyWpButton.visible = true
        applyToAllWpButton.visible = true
        fenceRectangle.visible = false
        gimbleYawRectangle.visible = (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? true : false
        gimbleRollRectangle.visible =(gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? true : false
        gimblePitchRectangle.visible = (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? true : false
        subGimbleYawRectangle.visible = (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? true : false
        subGimblePitchRectangle.visible = (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? true : false
        subGimbleRollRectangle.visible = (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? true : false
        hoverRectangle.visible = (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? true : false
        subHoverTimeRectangle.visible = (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? true : false
        if(VerticalPlanGeneration.getVerticalPlanFlag() === 1){
            rallySwitchStatus = false
            addRallySwitch.visible = false
            addRallyLabel.visible = false
        }
        else{

        }
        listView.model = Lists.getListIndicesStartingFromOne()
        nextButton.anchors.bottomMargin = (plotWaypointsListRect.width * 0.075)
        deleteButton.anchors.bottomMargin = (plotWaypointsListRect.width * 0.075)
        if(VehicleTypeManager.getVehicleType()  === LocalStrings.getLocalTextValue("plane") || VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadPlane"))
        {
            setWidgetHeight()
            cameraCameraDetailsRect.height=plotWaypointsListRect.width*1.65
            takeOffalt.visible=true
            landAlt.visible=true
            wpRad.visible=true
            isVtolPointVisible = true
            flightLatitudeRect.visible=true
            flightLongitudeRect.visible=true
            isWaypointTextBoxVisible = true
            takeOffalt.textBoxText = SettingsHandler.getTakeOffAltitude()
            landAlt.textBoxText = SettingsHandler.getLandAltitude()
            wpRad.textBoxText = VehicleTypeManager.getWPRadius()
            flightLatitudeRect.anchors.top= wpRad.bottom
            flightLatitudeRect.anchors.topMargin=(missonWayPointMainRect.height * 0.7 * 0.06)
            flightLatitudeRect.anchors.left= cameraCameraDetailsRect.left
            flightLatitudeRect.anchors.leftMargin= (cameraCameraDetailsRect.width * 0.08)
            addRallySwitch.visible = false
            addRallyLabel.visible = false
            fenceDetailsRect.anchors.topMargin = (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)?fenceDetailsRect.height * 2.6 : fenceDetailsRect.height * 1

        }
        else{
            setWidgetHeight()
            cameraCameraDetailsRect.height=(gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)? plotWaypointsListRect.width*1.05 : plotWaypointsListRect.width*0.9
            takeOffalt.visible=false
            isVtolPointVisible = false
            landAlt.visible=false
            wpRad.visible=false
            flightLatitudeRect.visible=true
            flightLongitudeRect.visible=true
            isWaypointTextBoxVisible = true
            flightLatitudeRect.anchors.top= cameraCameraDetailsRect.top
            flightLatitudeRect.anchors.topMargin= (missonWayPointMainRect.height * 0.7 * 0.05)
            flightLatitudeRect.anchors.left= cameraCameraDetailsRect.left
            flightLatitudeRect.anchors.leftMargin= (cameraCameraDetailsRect.width * 0.08)
            fenceDetailsRect.anchors.topMargin = (gimbleSettingsCheckbox.checked === true || flightHoverCheckbox.checked === true)?fenceDetailsRect.height * 2.9 : fenceDetailsRect.height * 2.4
            addRallySwitch.visible = true
            addRallyLabel.visible = true
        }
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

    Connections{
        target: FileManager
        onStartFileUploading: {
            progressBar.start()
        }
        onFileUploadingDone:  progressBar.end()
    }

    Connections{
        target: pathController
        onGeopathChanged:{
            polylineId.path = loadPath()

        }
        onGeofencePathChanged:{
            geofencePolylineId.path = loadGeofencePath()

        }
        onCompletedPathChanged : {
            completedPathLine.path = loadCompletedPath()
        }
    }

    function flyViewFocus(){
        if(!vehicleArmStatus){
            flightLiveDetailsRect.resetVariables()
        }
        homeLocMarker.coordinate = vehicleArmStatus ? SettingsHandler.homeLatLong() : QtPositioning.coordinate(currentLatitude,currentLongitude,currentFlyAltitude)
        completedPathLine.path = loadCompletedPath()
        errorMsgRect.visible = false
        buttonListImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "up.png"
        if(gimbalSettingsRect.visible === true)
        {
            gimbalSettingsRect.visible = false
            flyviewCameraActions.set(3,{name: "Gimbal", isVisible: true ,isEnable:true, imageUrl: "camGimbal.png" })
        }
        AudioModule.setOnFlyView(true);
        TerrainSettings.setAltitudeMode("Relative")

        flightLiveDetailsRect.coveredflightDistanceText.text = "00.00"
        gimbalSettingsRect.camGimbalSliderValue()
        mainWindowWithStackView.navBar.onUpdateNavBar(objectName, LocalStrings.getLocalTextValue("navbarFLyViewTitle"))
        SettingsHandler.readGeneralSettingsData();
        SettingsHandler.updateUnits()
        gcsFailsafeTrigger = false
        flightLiveDetailsRect.coveredflightDistanceText.text= "0.0"
        safetyController. getUpdatedSafetyController()
        flightLiveDetailsRect.coveredflightDistanceText.text = (flightCoveredDistance).toFixed(2) + " " + flightLiveDetailsRect.flightaltitudeUnit.text
        rcMapThrottle = UIUpdater.getRCThrottlePWMValue()
        batteryLowThresholdValue =  safetyController.getLowActionThresholdValue()
        batteryCriticalThresholdValue = safetyController.getCriticalActionThresholdValue()
        uIUpdateTimer.start()
        failsafeTimer.start()
        mapCentreLatitude =  Lists.getLatitudeFromList(0)
        mapCentreLongitude = Lists.getLongitudeFromList(0)
    }

    function updateFlightAltitude() {
        if (altUnit === "m") {
            SettingsHandler.setFlightAltitude(flightAltitudeValue)
            SettingsHandler.setTakeOffAltitude(m_takeOffAltitude)
            SettingsHandler.setLandAltitude(m_landAltitude)
            VehicleTypeManager.setWPRadiusParam(wpRadiusParamValue)
        } else if (altUnit === "fts") {
            SettingsHandler.setFlightAltitude(SettingsHandler.convertMetersIntoFeets(altUnit,flightAltitudeValue))
            SettingsHandler.setTakeOffAltitude(SettingsHandler.convertMetersIntoFeets(altUnit,m_takeOffAltitude))
            SettingsHandler.setLandAltitude(SettingsHandler.convertMetersIntoFeets(altUnit,m_landAltitude))
            VehicleTypeManager.setWPRadiusParam(SettingsHandler.convertMetersIntoFeets(altUnit,wpRadiusParamValue))
        }
    }

    function updateFlightSpeed() {
        if (speedUnit === "m/s") {
            SettingsHandler.setFlightSpeed(4)
        }
        else if (speedUnit === "ft/s") {
            SettingsHandler.setFlightSpeed(SettingsHandler.convertMPSIntoFPS(4))
        }
        else if (speedUnit === "mph") {
            SettingsHandler.setFlightSpeed(SettingsHandler.convertMPSIntoMPH(4))
        }
        else if (speedUnit === "km/h") {
            SettingsHandler.setFlightSpeed(SettingsHandler.convertMPSIntoKMPH(4))
        }
        else if (speedUnit === "kn") {
            SettingsHandler.setFlightSpeed(SettingsHandler.convertMPSIntoKnots(4))
        }
    }

    function waypointFlyViewFocus(){
        readFrameclassType()
        SettingsHandler.readGeneralSettingsData();
        SettingsHandler.setMissionPlanType(0)
        SettingsHandler.loadMapSettFile()
        updateFlightAltitude()
        updateFlightSpeed()
        homeCordinate = QtPositioning.coordinate( 13.934749,76.693202)
        SettingsHandler.setMapZoomLevel(aeroGCSMap.zoomLevel)
        mainWindowWithStackView.navBar.onUpdateNavBar(objectName, LocalStrings.getLocalTextValue("navbarFLyViewTitle"))
        setWidgetHeight()
        flyViewFocus()
        flightTotalDistUnit.text = altUnit

        if(altUnit === "fts"){
            minFenceValue = SettingsHandler.convertMetersIntoFeets(altUnit,1000)
            maxFenceValue = SettingsHandler.convertMetersIntoFeets(altUnit,5000)
            fenceMinSlidertext.text = minFenceValue + " " + altUnit
            fenceMaxSlidertext.text = maxFenceValue + " " + altUnit
        }
        else{
            minFenceValue = 1000
            maxFenceValue = 5000
            fenceMinSlidertext.text = minFenceValue + altUnit
            fenceMaxSlidertext.text = maxFenceValue + altUnit
        }
        //fenceSlider.value = SettingsHandler.getFenceArea()

        if(UIUpdater.getGPSLatitudeValue() === 00 || UIUpdater.getGPSLongitudeValue() === 00)
        {
            SettingsHandler.setHomeLatLongAlt(homeLatitude,homeLongitude,homeAltitude)
            aeroGCSMap.center =  QtPositioning.coordinate( 13.934749,76.693202)
            homeLatitude =  13.934749
            homeLongitude = 76.693202
            homeAltitude = 580
        }
        else{
            aeroGCSMap.center = vehicleArmStatus ? SettingsHandler.homeLatLong() : QtPositioning.coordinate(UIUpdater.getGPSLatitudeValue(),UIUpdater.getGPSLongitudeValue())
            SettingsHandler.setHomeLatLongAlt(UIUpdater.getGPSLatitudeValue(),UIUpdater.getGPSLongitudeValue(),UIUpdater.getGPSAltitudeValue())
        }

        if(plotWaypointsListRect.visible === false){
            button.visible = true
            attitudeWidget.visible = true
        }

        polylineId.line.color =StyleGlobalConsts.getGenericTextMapBoxColor()
        rallySwitchStatus = false
        addRallySwitch.checked = false
        rallyPointIndex = 0
        isLandAltMarkerDragged = false
        nextButton.textBtn = LocalStrings.getLocalTextValue("save")
        pathController.clearCompletedPath()
        plotWaypointsListRect.height = 0
        plotWaypointsListRect.width = 0
        roiWaypoint.visible = false
        if(currentLatitude !== 0 && isSerialPortOpen)
        {
            homeCordinate = QtPositioning.coordinate(currentLatitude, currentLongitude,currentAltitude)
            SettingsHandler.setHomeLatLongAlt(homeCordinate.latitude, homeCordinate.longitude, homeCordinate.altitude)
            MavlinkAdapter.requestHomePosition()
        }
        else
        {
            homeCordinate = QtPositioning.coordinate(homeLatitude, homeLongitude,SettingsHandler.getHomeAltitude())
            SettingsHandler.setHomeLatLongAlt(homeCordinate.latitude, homeCordinate.longitude, homeCordinate.altitude)
            MavlinkAdapter.requestHomePosition()
        }
        if(takeOffPolyline.pathLength() > 0){
            for(var i =0; i<takeOffPolyline.pathLength(); i++){
                takeOffPolyline.removeCoordinate(i)
            }
        }
        if(landPolyline.pathLength() > 0){
            landAltMarker.visible = false
            landMarker.visible = false
            for(var a =0; a<landPolyline.pathLength(); a++){
                landPolyline.removeCoordinate(a)
            }
        }

        if(isSerialPortOpen){
            takeOffMarker.coordinate = QtPositioning.coordinate(currentLatitude,currentLongitude)
        }
        else{
            takeOffMarker.coordinate = QtPositioning.coordinate(homeLatitude, homeLongitude)
        }
        geofencePolylineId.visible = true
        aeroGCSMap.zoomLevel = SettingsHandler.getMapZoomLevel()
        applyWpButton.setActive(false)
        applyToAllWpButton.setActive(false)
        deleteButton.setActive(false)
        nextButton.setActive(true)
        indexMarker.model = Lists
        listView.model = Lists.getListCount()
        listView.focus = true
        SettingsHandler.updateUnits()
        flightAltitudeRect.textBoxUnit = altUnit
        flightSpeedRect.textBoxUnit = speedUnit
        SettingsHandler.getDistanceUnit();
        flightSpeed = SettingsHandler.getFlightSpeed()
        flightAltitude = SettingsHandler.getFlightAltitude()
        flightAltitudeRect.textBoxText = SettingsHandler.getFlightAltitude().toFixed(2)
        if(VerticalPlanGeneration.getVerticalPlanFlag() === 1){
            rallySwitchStatus = false
            addRallySwitch.visible = false
            addRallyLabel.visible = false
            if(flightTotalDistRect.textBoxsimpleLable===LocalStrings.getLocalTextValue("toaldistance")){
                flightTotalDistRect.enabled = false
            }
            else{
                flightTotalDistRect.enabled = true
            }
            flightTotalDistRect.textBoxsimpleLable = LocalStrings.getLocalTextValue("maxalt")
            flightTotalDistText.text = VerticalPlanGeneration.getMaximumScaleAltitude()
            waypointHeadingLabel.text = LocalStrings.getLocalTextValue("vert")
            camDetailsLabel.text = LocalStrings.getLocalTextValue("verticalDetails")
            noOfWaypoint.visible = true
            noOfWaypoint.text = VerticalPlanGeneration.getWpNumber()
            waypointHeadingLabel.anchors.topMargin = Qt.platform.os == "android" ? (parent.height * 0.01) : parent.width * 0.01
            roiWaypoint.visible = false

            setWidgetHeight()
        }
        else{
            camDetailsLabel.text = LocalStrings.getLocalTextValue("waypointDetails")
            noOfWaypoint.visible = false
            flightTotalDistRect.enabled = false
            polylineId.path = loadPath()
            setWidgetHeight()
        }
        plotWaypointsListRect.height = Qt.platform.os === "android" ? (StyleGlobalConsts.windowHeight() * 0.85) : (StyleGlobalConsts.windowHeight() * 0.5)
        plotWaypointsListRect.width = Qt.platform.os === "android" ? (StyleGlobalConsts.windowWidth() * 0.85) : (StyleGlobalConsts.windowWidth() * 0.20)
        if(detailsFenceSep.visible === true)
            loadFenceWindow()
        else
            loadWaypointsWindow()
        editGimblePitch.text =  LocalStrings.getLocalTextValue("two0")
        editGimbleYaw.text =  LocalStrings.getLocalTextValue("two0")
        editGimbleRoll.text =  LocalStrings.getLocalTextValue("two0")
        editHoverTime.text =  LocalStrings.getLocalTextValue("two0")
        flightHoverCheckbox.checked = false
        gimbleSettingsCheckbox.checked = false
        cameraActionStatus = 0
        objectDropStatus = 0
        cameraActionSwitch.checked = false
        objectDropSwitch.checked = false

        if(MissionStatistics.getEditPlanFlag() === 1 ){
            openWaypointPlans()
        }
        if(SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("plane") || SettingsHandler.getVehicleTypeSetFromUI() === LocalStrings.getLocalTextValue("quadPlane"))
        {
            var landAltCoord = SettingsHandler.getLandAltCoord()
            var landCoord =SettingsHandler.getLandCoord()
            var extraCoord = SettingsHandler.getTakeoffEntryCoord()
            landAltMarker.coordinate = landAltCoord
            landMarker.coordinate = landCoord
            entryPointMarker.coordinate = extraCoord
            loadTakeOffPath()
            loadLandPath()
            if(VehicleTypeManager.getWPRadius() === 0){
                showCircle = false
                missionCircle.visible = showCircle
            }
            else{
                showCircle = true
                missionCircle.visible = showCircle
            }
            var firstWpCoord = VehicleTypeManager.calcWPFirstCoord()
            Lists.checkMylistIsEmpty(firstWpCoord, flightAltitudeRect.textBoxText,flightSpeedRect.textBoxText, "",editGimblePitch.text,editGimbleYaw.text,editGimbleRoll.text,editHoverTime.text,"0",cameraActionStatus,objectDropStatus);
        }
        else{
            homeLocMarker.coordinate =  SettingsHandler.homeLatLong()
            Lists.checkMylistIsEmpty(SettingsHandler.homeLatLong(), flightAltitudeRect.textBoxText,flightSpeedRect.textBoxText, "",editGimblePitch.text,editGimbleYaw.text,editGimbleRoll.text,editHoverTime.text,"0",cameraActionStatus,objectDropStatus);
            showCircle = false
            missionCircle.visible = showCircle

        }
    }
}
