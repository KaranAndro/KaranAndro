import QtQuick 2.12
import QtQuick.Window 2.2
import QtQuick.Controls 2.5
import QtQuick.Controls.Styles 1.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import UIUpdaterLib 1.0
import SettingsHandlerLib 1.0
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import MissionStatisticsLib 1.0
import VerticalPlanGenerationLib 1.0
import MissionHelperLib 1.0
import VehicleTypeManagerLib 1.0
import CoordinateConverterLib 1.0

/*------------------------------------- Delegate Component For Map Waypoints Sequence------------------------------------------*/
Component{
    id: mapIndexMarker
    MapQuickItem
    {
        id: indexItem
        coordinate: QtPositioning.coordinate(model.latitude,model.longitude);
        property int modelIndex: index
        property int indexName: modelIndex + 1
        visible: true
        anchorPoint.x: indexRectangle.width/2
        anchorPoint.y: indexRectangle.height/2
        sourceItem:Rectangle{
                id: indexRectangle
                height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.040 : StyleGlobalConsts.windowHeight() * 0.028
                width: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.040 : StyleGlobalConsts.windowHeight() * 0.028
                radius: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.028
                color:StyleGlobalConsts.getGenericTextMapBoxColor()
                border.color: StyleGlobalConsts.getGenericTextBoxColor()
                border.width: 3
                Drag.active : mapAreaClick.drag.active
                onXChanged: {
                    indexItem.x += x
                }
                onYChanged: {
                    indexItem.y += y
                }
                Text {
                    id : indexText
                    text: {
                        if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                            if(SettingsHandler.getMissionPlanType() === 1 ){
                                if(indexName === 1){
                                    return Number(indexName)
                                }
                                else if(indexName === 2){
                                    return Number(indexName/*MapObstacleAvoidanceManager.getSurveyListCountWithOA()*/)
                                }
                            }
                            else{

                                return Number(indexName)
                            }
                        }
                        return ""
                    }
                    anchors.verticalCenter: indexRectangle.verticalCenter
                    anchors.horizontalCenter: indexRectangle.horizontalCenter
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.bold: true
                    font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    color: StyleGlobalConsts.getTransparentcolor()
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

                ToolTip{
                    id: roiContextMenu
                    text: ""
                    width: StyleGlobalConsts.getRectWidth() * 0.1
                    height: StyleGlobalConsts.getRectHeight() * 0.05
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    palette.toolTipText: StyleGlobalConsts.getTextPrimaryColor()
                    background: Rectangle {
                        id: bgRectangle1
                        width: parent.width
                        height: parent.height
                        anchors.centerIn: parent
                        color: StyleGlobalConsts.getBackgroundSecondaryColor()
                        layer.enabled: true
                        clip: true
                    }
                }

                MouseArea {
                    id : waypointsDelegateMouseArea
                    drag.target: {
                        if ((SettingsHandler.getMissionPlanType() === 0 && (rallySwitchStatus === false)) )
                        {
                            if(VerticalPlanGeneration.getVerticalPlanFlag() === 0){
                                indexItem
                            }
                        }
                    }
                    cursorShape: waypointsDelegateMouseArea.drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    anchors.fill: parent
                    propagateComposedEvents : true
                    preventStealing : true
                    hoverEnabled: true
                    onPressed: {
                        if ((SettingsHandler.getMissionPlanType() === 0)){
                            m_listView.currentIndex = indexName - 1
                            m_listView.focus = true
                            indexRectangle.color = StyleGlobalConsts.getGenericTextMapActivColor()
                            loadWaypointsWindow()
                            waypointcomp()
                            if(m_listView.currentIndex != 0){
                                var sourceCordinate
                                sourceCordinate =  QtPositioning.coordinate(Lists.getLatitudeFromList(listView.currentIndex),
                                                                            Lists.getLongitudeFromList(listView.currentIndex))
                                var destCordinate
                                destCordinate =  QtPositioning.coordinate(Lists.getLatitudeFromList(listView.currentIndex-1),
                                                                          Lists.getLongitudeFromList(listView.currentIndex-1))
                                roiContextMenu.x = Qt.platform.os == "android" ? mouseX+20: mouseX+10 //+ 15
                                roiContextMenu.y = Qt.platform.os == "android" ? mouseY-120: mouseY-20
                                //  roiContextMenu.open(MissionHelper.calcDistanceBetweenTwoWaypoint(sourceCordinate,destCordinate).toFixed(2)+"m")
                            }
                            else{
                                var sourceCordinate1
                                sourceCordinate1 =  QtPositioning.coordinate(Lists.getLatitudeFromList(listView.currentIndex),
                                                                             Lists.getLongitudeFromList(listView.currentIndex))
                                var destCordinate1
                                destCordinate1 = QtPositioning.coordinate(Lists.getLatitudeFromList(listView.currentIndex+1),
                                                                          Lists.getLongitudeFromList(listView.currentIndex+1))
                                roiContextMenu.x = Qt.platform.os == "android" ? mouseX+20: mouseX+10 //+ 15
                                roiContextMenu.y = Qt.platform.os == "android" ? mouseY-120: mouseY-20
                            }



                        }
                    }
                    onReleased: {
                        // roiContextMenu.close()
                        if ((SettingsHandler.getMissionPlanType() === 0) ){
                            m_listView.currentIndex = indexName - 1
                            m_listView.focus = true
                            indexRectangle.color = StyleGlobalConsts.getGenericTextMapBoxColor()
                        }
                        else if(SettingsHandler.getMissionPlanType() === 4){
                            m_listView.currentIndex = indexName - 1
                            m_listView.focus = true
                            indexRectangle.color = StyleGlobalConsts.getGenericTextMapBoxColor()
                        }
                    }
                    onClicked: {
                        // if((SettingsHandler.getMissionPlanType() === 0))
                        // {
                            m_listView.currentIndex = indexName - 1
                            m_listView.focus = true
                            waypointsDelegateMouseArea.focus = true                        
                           var r = CoordinateConverter.wgs84ToEPSG24381(Lists.getLatitudeFromList(listView.currentIndex).toFixed(6), Lists.getLongitudeFromList(listView.currentIndex).toFixed(6))
                            flightLatitudeRect.textBoxText = r.easting.toFixed(2)//Lists.getLatitudeFromList(listView.currentIndex).toFixed(6)
                            flightLongitudeRect.textBoxText = r.northing.toFixed(2)//Lists.getLongitudeFromList(listView.currentIndex).toFixed(6)
                           var eastNorthToLatLong = CoordinateConverter.epsg24381ToWGS84(flightLatitudeRect.textBoxText,flightLongitudeRect.textBoxText)
                           takeofftoentryRectText.text = eastNorthToLatLong.latitude.toFixed(6)
                           entrytofirstRectText.text = eastNorthToLatLong.longitude.toFixed(6)
//                            mgrsString = CoordinateConverter.latLonToMGRS(Lists.getLatitudeFromList(listView.currentIndex).toFixed(6), Lists.getLongitudeFromList(listView.currentIndex).toFixed(6))
//                            landstarttolandRectText.text = mgrsString
                            flightAltitudeRect.textBoxText = Lists.getAltitudeFromList(listView.currentIndex).toFixed(2)
                            flightSpeedRect.textBoxText = Lists.getSpeedFromList(listView.currentIndex).toFixed(2)
                            cameraActionSwitch.checked = Lists.getCameraActionFromList(listView.currentIndex)
                        //    objectDropSwitch.checked = Lists.getObjectDropActionFromList(listview.currentIndex)
                            editGimbleRoll.text = Lists.getGimbalRollFromList(listView.currentIndex)
                            editGimblePitch.text = Lists.getGimbalPitchFromList(listView.currentIndex)
                            editGimbleYaw.text = Lists.getGimbalYawFromList(listView.currentIndex)
                            editHoverTime.text = Lists.getDoConditionalDelayFromList(listView.currentIndex)
                      //  }
                    }

                }

                states: State {
                    name: "hidden"; when: waypointsDelegateMouseArea.activeFocus
                    PropertyChanges { target: indexRectangle; color:StyleGlobalConsts.getThemeColor() }
                }
            }

        onCoordinateChanged: {
            if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                loadWaypointsWindow()
                var getListCount = Lists.getListCount()
                m_listView.currentIndex = indexName - 1
                m_listView.focus = true
                isPlanSaved = false
                addRallySwitch.checked = false
                if(SettingsHandler.getMissionPlanType() === 0 || SettingsHandler.getMissionPlanType() === 3 || SettingsHandler.getMissionPlanType() === 4){
                    var cordinate =  QtPositioning.coordinate(coordinate.latitude,coordinate.longitude);
                    Lists.refreshListModel(indexName-1 ,cordinate,
                                           Lists.getAltitudeFromList(listView.currentIndex),
                                           Lists.getSpeedFromList(listView.currentIndex),
                                           "waypoint",
                                           Lists.getGimbalPitchFromList(listView.currentIndex),
                                           Lists.getGimbalYawFromList(listView.currentIndex),
                                           Lists.getGimbalRollFromList(listView.currentIndex),
                                           Lists.getDoConditionalDelayFromList(listView.currentIndex),
                                           "0",
                                           Lists.getCameraActionFromList(listView.currentIndex),Lists.getObjectDropActionFromList(listView.currentIndex))
                    pathController.replaceGeoCoordinate( indexName-1 ,cordinate)

                    var r = CoordinateConverter.wgs84ToEPSG24381(Lists.getLatitudeFromList(listView.currentIndex).toFixed(6), Lists.getLongitudeFromList(listView.currentIndex).toFixed(6))
                    flightLatitudeRect.textBoxText = r.easting.toFixed(2)//Lists.getLatitudeFromList(listView.currentIndex).toFixed(6)
                    flightLongitudeRect.textBoxText = r.northing.toFixed(2)//Lists.getLongitudeFromList(listView.currentIndex).toFixed(6)
                    var eastNorthToLatLong = CoordinateConverter.epsg24381ToWGS84(flightLatitudeRect.textBoxText,flightLongitudeRect.textBoxText)
                     takeofftoentryRectText.text = eastNorthToLatLong.latitude.toFixed(6)
                     entrytofirstRectText.text = eastNorthToLatLong.longitude.toFixed(6)
//                    mgrsString = CoordinateConverter.latLonToMGRS(Lists.getLatitudeFromList(listView.currentIndex).toFixed(6), Lists.getLongitudeFromList(listView.currentIndex).toFixed(6))
//                    landstarttolandRectText.text = mgrsString
                    flightAltitudeRect.textBoxText = Lists.getAltitudeFromList(listView.currentIndex).toFixed(2)
                    flightSpeedRect.textBoxText = Lists.getSpeedFromList(listView.currentIndex).toFixed(2)
                    editGimbleRoll.text = Lists.getGimbalRollFromList(listView.currentIndex)
                    editGimblePitch.text = Lists.getGimbalPitchFromList(listView.currentIndex)
                    editGimbleYaw.text = Lists.getGimbalYawFromList(listView.currentIndex)
                    cameraActionSwitch.checked = Lists.getCameraActionFromList(listView.currentIndex)
                    //console.log("getObjectdroplist",Lists.getObjectDropActionFromList(listview.currentIndex)," ", Lists.getCameraActionFromList(listView.currentIndex))
                   // objectDropSwitch.checked = Lists.getObjectDropActionFromList(listview.currentIndex)
                    editHoverTime.text = Lists.getDoConditionalDelayFromList(listView.currentIndex)
                    if(listView.currentIndex === 0){
                        homeToFirstWpPath()
                    }
                    if(Lists.getListCount() > 1)
                    {
                        if (listView.currentIndex === 0) {
                            var destCordinate222 = QtPositioning.coordinate(
                                        Lists.getLatitudeFromList(listView.currentIndex+1),
                                        Lists.getLongitudeFromList(listView.currentIndex+1)
                                        );
                            roiContextMenu.text = MissionHelper.calcDistanceBetweenTwoWaypoint(coordinate, destCordinate222).toFixed(2) + "m";
                        } else {
                            var destCordinate22 = QtPositioning.coordinate(
                                        Lists.getLatitudeFromList(listView.currentIndex - 1),
                                        Lists.getLongitudeFromList(listView.currentIndex - 1)
                                        );
                            roiContextMenu.text = MissionHelper.calcDistanceBetweenTwoWaypoint(coordinate, destCordinate22).toFixed(2) + "m";
                        }
                    }
                    if(VerticalPlanGeneration.getVerticalPlanFlag() === 1){
                        flightTotalDistText.text = VerticalPlanGeneration.getMaximumScaleAltitude().toFixed(2)
                    }
                    else if(SettingsHandler.getMissionPlanType() === 4){
                        circularMissionWidget.updateMissionStatistics()
                    }
                    else{
                        flightTotalDistText.text = Lists.printGeoCoordinates().toFixed(2)
                        totaltimeRectText.text = Lists.calcTotalWaypointFlightTime()
                    }
                   // cameraActionSwitch.checked = Lists.getCameraActionFromList(listView.currentIndex)
                  //  objectDropSwitch.checked = Lists.getObjectDropActionFromList(listview.currentIndex)
                }

                if(VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("plane") || VehicleTypeManager.getVehicleType() === LocalStrings.getLocalTextValue("quadPlane"))
                {
                    if(SettingsHandler.getMissionPlanType() === 0){
                        if(Lists.getListCount() === 1 || Lists.getListCount() === 2 ){
                            landAltCoord = VehicleTypeManager.calcLandAltCoord()
                            takeEntryptCoord = VehicleTypeManager.calcTakeoffEntryptCoord()
                            landAltMarker.landAltMarkerSignal()
                            entryPointMarker.takeoffEntryPointSignal()
                        }
                        else{
                            loadLandPath()
                            loadTakeOffPath()
                        }
                    }

                    else if(indexName === Lists.getListCount()-1 && Lists.getListCount() > 0){
                        if(VehicleTypeManager.getInitialIndex() === 0){
                            landAltCoord = VehicleTypeManager.calcLandAltCoord()
                            takeEntryptCoord = VehicleTypeManager.calcTakeoffEntryptCoord()
                            landAltMarker.landAltMarkerSignal()
                            entryPointMarker.takeoffEntryPointSignal()
                        }
                    }

                    else if(Lists.getListCount() > 0){
                        loadLandPath()
                    }
                }
                missionCircle.model = 0
                missionCircle.model = Lists
                loadLandPath()
                loadTakeOffPath()
            }
        }
    }
}
