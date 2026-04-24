import QtQuick 2.14
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5
import QtQuick.Controls 2.5
import QtQuick.Dialogs 1.3
import QtPositioning 5.14

import GeoJsonerLib 1.0
import "mapitems"
import "../MissionManager/Mission/MapPlugin"

ApplicationWindow {
    id: win
    visible: true
    width: 512
    height: 512
    menuBar: mainMenu
    title: qsTr("Shape Viewer: ")

    FileDialog {
        visible: false
        id: fileDialog
        title: LocalStrings.getLocalTextValue("chooseAGeoJSONfile")
        nameFilters: ["GeoJSON files (*.geojson *.json)"]
        onAccepted: {
            aeroGCSMap.clearAllItems()
            geoJsoner.load(fileDialog.fileUrl)
        }
    }


    FileDialog {
        visible: false
        id: fileDialog1
        title: LocalStrings.getLocalTextValue("chooseAShapeFile")
        nameFilters: ["Shape files (*.shape *.shp)"]
        onAccepted: {
            aeroGCSMap.clearAllItems()
            geoJsoner.shapeParser(fileDialog1.fileUrl)
        }
    }

    FileDialog {
        visible: false
        id: debugWriteDialog
        title: "Write Qvariant debug view"
        nameFilters: ["GeoJSON files (*.geojson *.json)"]
        onAccepted: {
            geoJsoner.writeDebug(geoJsoner.toVariant(miv), debugWriteDialog.fileUrl);
        }
    }

    MenuBar {
        id: mainMenu

        Menu {
            title: "&File"
            id : geoJsonMenu
            MenuItem {
                text: "&GeoJson"
                onTriggered: {
                    fileDialog.open()
                }
            }
            MenuItem {
                text: "&Shape"
                onTriggered: {
                    fileDialog1.open()
                }
            }
            MenuItem {
                text: "&Clear"
                onTriggered: {
                    aeroGCSMap.clearAllItems()
                }
            }
        }
    }

    GeoJsoner {
        id: geoJsoner
    }

    Plugin {
        id: mapPlugin
        name: "googlemaps"
        parameters: [
            PluginParameter { name: "googlemaps.api_key"; value: "AIzaSyAl4e5Qaf5mYadK_BH3G7721yEcgt_Xcu0" }
        ]
    }

    AeroGCSMapPlugins{
        id: aeroGCSMapPlugins
    }

    AeroGCSMap {
        id: aeroGCSMap
        anchors.fill: parent
        anchors.centerIn: parent
        plugin: aeroGCSMapPlugins.googleMapPlugin
        MouseArea {
            id: mapAreaClick
            anchors.rightMargin: win.width *0.003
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
        }

        function clearAllItems()
        {
            geoJsoner.clear();
        }

        MapItemView {
            id: miv
            parent: aeroGCSMap
            model: geoJsoner.model
            delegate: ShapeDelegate {
            }
        }
    }

}
