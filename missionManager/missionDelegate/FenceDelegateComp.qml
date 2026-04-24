import QtQuick 2.12
import QtQuick 2.4
import QtQuick.Window 2.2
import QtQuick.Controls 1.4
import QtQuick.Controls 2.5
import QtQuick.Controls 2.2
import QtQuick.Controls.Styles 1.4
import QtQuick.Layouts 1.1
import Qt.labs.calendar 1.0
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import UIUpdaterLib 1.0
import SettingsHandlerLib 1.0
import FlightflyplanningLib 1.0
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import VerticalPlanGenerationLib 1.0
import SerialPortLib 1.0
import MainWindowGlobalContextLib 1.0
import FlightNotificationsLib 1.0
import VehicleTypeManagerLib 1.0
import MissionHelperLib 1.0
import CoordinateConverterLib 1.0
import "../../"
import "../../GenericComp"


/*------------------------------------- Delegate Component For Map Geofence Waypoints Sequence------------------------------------------*/

Component{
    id: geofenceMarker
    MapQuickItem
    {
        id: geoindexItem
        anchorPoint.x: indexRectangle.width/2
        anchorPoint.y: indexRectangle.height/2
        coordinate: QtPositioning.coordinate(model.fenceLatitude,model.fenceLongitude);
        property real factor: 1
        property int indexName: index + 1
        property bool isDragged: false

        visible: true

        MessageBox{
            id: aeroGCSWpDeleteMsg
            messageDescription: LocalStrings.getLocalTextValue("deleteFenceWp")
            onOkButtonClickSignal: {
                aeroGCSWpDeleteMsg.hide()
            }
        }

        Menu {
            id: roiContextMenu
            width:Qt.platform.os == "android" ?StyleGlobalConsts.getRectWidth() * 0.18 : StyleGlobalConsts.getRectWidth() * 0.12
            height:Qt.platform.os == "android" ? StyleGlobalConsts.getRectHeight() * 0.115: StyleGlobalConsts.getRectHeight() * 0.08
            background: Rectangle {
                id: bgRectangle1
                width:Qt.platform.os == "android" ? parent.width*1.2 : parent.width
                height:Qt.platform.os == "android" ? parent.height :parent.height*0.8
                anchors.centerIn: parent
                color: "white"
                opacity: 0.6
                radius: 6
                layer.enabled: true
                clip: true
            }
            MenuItem {
                id: roiContextMenuItem
                width: parent.width
                anchors.top: roiContextMenu.top
                Text{
                    id: roiContextMenuItemText
                    width: parent.width
                    anchors.top: parent.top
                    anchors.left: parent.left
                    text: ""
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize:Qt.platform.os == "android" ?StyleGlobalConsts.getSmallLabelPixelSize() :StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getSolidButtonTextColor()
                }
                Image {
                    id: waypointDistMenuItemImage
                    source: StyleGlobalConsts.getThemeAssetPath("asset") + "wayptDists.png"
                    fillMode: Image.PreserveAspectFit
                    height: parent.height *0.5
                    width: parent.width*0.5
                    anchors.top: roiContextMenuItemText.bottom
                    anchors.topMargin: parent.height *0.2
                    anchors.left: parent.left
                }
                background: Item {
                    implicitWidth: roiContextMenuItemText.contentWidth
                    implicitHeight: roiContextMenuItemText.contentHeight

                    Rectangle {
                        anchors.fill: parent
                        color: StyleGlobalConsts.getTransparentColor()
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                roiContextMenu.close()
                            }
                        }
                    }
                }
            }
        }
        function updateCoord(){
            loadFenceWindow()
            m_listView.currentIndex = indexName - 1
            m_listView.focus = true
            var fenceCoord =  QtPositioning.coordinate(coordinate.latitude,coordinate.longitude);
            var fenceListCount = Geofence.getGeoFenceListCount()
            if(indexName -1 === 0 ){
                if(indexName -1 === 0 ){
                    var listCount = Geofence.getGeoFenceListCount()
                    pathController.replaceFenceCoordinate(indexName -1 ,fenceCoord);
                    pathController.replaceFenceCoordinate(listCount ,fenceCoord);
                    Geofence.refreshFenceListModel(indexName -1,fenceCoord,flightAltitudeRect.textBoxText, flightSpeedRect.textBoxText, "coord")
                }
            }
            else{
                pathController.replaceFenceCoordinate(indexName-1 ,fenceCoord);
                Geofence.refreshFenceListModel(indexName-1,fenceCoord, flightAltitudeRect.textBoxText, flightSpeedRect.textBoxText, "coord")
            }
            var r = CoordinateConverter.wgs84ToEPSG24381(Geofence.getFenceLatitudeFromList(listView.currentIndex).toFixed(6),Geofence.getFenceLongitudeFromList(listView.currentIndex).toFixed(6))
            flightLatitudeRect.textBoxText = r.easting.toFixed(2)//Geofence.getFenceLatitudeFromList(listView.currentIndex).toFixed(6)
            flightLongitudeRect.textBoxText = r.northing.toFixed(2)//Geofence.getFenceLongitudeFromList(listView.currentIndex).toFixed(6)
        }
        sourceItem:Rectangle{
            id: indexRectangle
            height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.040 : StyleGlobalConsts.windowHeight() * 0.022
            width: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.040 : StyleGlobalConsts.windowHeight() * 0.022
            radius: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.060 : StyleGlobalConsts.windowHeight() * 0.022
            color: StyleGlobalConsts.getFenceDelegteClr()
            Text
            {
                text: indexName
                anchors.verticalCenter: indexRectangle.verticalCenter
                anchors.horizontalCenter: indexRectangle.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.bold: true
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                color: StyleGlobalConsts.getSolidButtonTextColor()
            }
            MouseArea {
                id : geofenceDelegateMouseArea
                cursorShape: geofenceDelegateMouseArea.drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                anchors.fill: parent
                propagateComposedEvents : true
                preventStealing : true
                hoverEnabled: true
                drag.target:{
                    if ( true ){
                        geoindexItem
                    }
                }
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onPressed: {
                    m_listView.currentIndex = indexName - 1
                    m_listView.focus = true
                    isDragged = false
                    indexRectangle.color = StyleGlobalConsts.getFenceDelegteClr()
                    indexRectangle.opacity = 0.6
                     loadFenceWindow()
                     waypointcomp()
                }
                onReleased: {
                    m_listView.currentIndex = indexName - 1
                    m_listView.focus = true
                    isDragged = false
                    roiContextMenu.close()
                    indexRectangle.color = StyleGlobalConsts.getFenceDelegteClr()
                    indexRectangle.opacity = 1.0
                    updateCoord()
                }
                onClicked: {
                        m_listView.currentIndex = indexName - 1
                        m_listView.focus = true
                        geofenceDelegateMouseArea.focus = true
                    var r = CoordinateConverter.wgs84ToEPSG24381(Geofence.getFenceLatitudeFromList(listView.currentIndex).toFixed(6),Geofence.getFenceLongitudeFromList(listView.currentIndex).toFixed(6))
                        flightLatitudeRect.textBoxText =r.easting.toFixed(2) //Geofence.getLatitudeFromList(listView.currentIndex).toFixed(6)
                        flightLongitudeRect.textBoxText =r.northing.toFixed(2) //Geofence.getLongitudeFromList(listView.currentIndex).toFixed(6)
                }
            }

            states: State {
                name: "hidden"; when: geofenceDelegateMouseArea.activeFocus
                PropertyChanges { target: indexRectangle; color: StyleGlobalConsts.getThemeColor()}
            }

            onXChanged: {
                geoindexItem.x += x
            }

            onYChanged: {
                geoindexItem.y += y
            }
        }

        onCoordinateChanged:{
            if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle")){
                updateCoord()
            }
        }
    }
}
