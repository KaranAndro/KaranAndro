import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12
Map {
    id: mapOfWorld
    anchors.centerIn: parentCenterIn
    anchors.fill: parent
    zoomLevel: 17
    center: mapCenter
    gesture.enabled :  true
    opacity: 0.99
    gesture.acceptedGestures: (MapGestureArea.PanGesture | MapGestureArea.PinchGesture | MapGestureArea.FlickGesture
                               |MapGestureArea.RotationGesture | MapGestureArea.TiltGesture | MapGestureArea.acceptedGestures |
                               MapGestureArea.maximumZoomLevelChange)

    property var mapCenter: mapOfWorld.center
    property var parentCenterIn: mapOfWorld.anchors.centerIn
    property var parentFill: mapOfWorld.anchors.fill
    property bool mapGestureAcceptance: mapOfWorld.gesture.enabled
    property bool mapAcceptedGesture: mapOfWorld.gesture.acceptedGestures

}
