import QtQuick 2.0
import QtQuick 2.12
import QtQuick.Window 2.2
import QtQuick.Controls 2.5
import QtQuick.Controls.Styles 1.4
import QtQuick.Layouts 1.1
import Qt.labs.calendar 1.0
import QtLocation 5.6
import QtPositioning 5.5
import QtLocation 5.14
import QtGraphicalEffects 1.12
import QtQuick.Controls 2.4
import QtCharts 2.0
import QtQuick.Layouts 1.3
import StyleGlobalConstsLib 1.0

Item {
    id : groupingComponentId
    width: StyleGlobalConsts.windowWidth()
    height: StyleGlobalConsts.windowHeight()

    function allHideComponentsVisibility() {
        state = "OFF";
    }

    function allshowComponentsVisibility() {
        state = "ON";
    }
    states: [
        State {
            name: "ON"
            PropertyChanges { target: attitudeWidget; visible: true}
            PropertyChanges { target:  plotWaypointsListRect ; visible: false}
            PropertyChanges { target:  mapAreaClick; enabled: true}
            PropertyChanges { target:  flightActionRect ; visible: true}
            PropertyChanges { target:  flightLiveDetailsRect ; visible: true}
            PropertyChanges { target:  indexMarker ; visible: true}
            PropertyChanges { target:  indexGeofenceMarker ; visible: true}
            PropertyChanges { target:  geofencePolylineId ; visible: true}
            PropertyChanges { target:  polylineId ; visible: true}
            PropertyChanges { target:  completedPathLine ; visible: true}
            PropertyChanges { target:  button ; visible: true}
            PropertyChanges { target:  button1 ; visible: true}
            PropertyChanges { target:  mapCentrebtn ; visible: true}
            PropertyChanges { target:  homeTofirstWpPolyline ; visible: true}
            PropertyChanges { target:  headToActiveWp ; visible: isSerialPortOpen}
            PropertyChanges { target:  headToTargetWp ; visible: isSerialPortOpen}
            PropertyChanges { target:  currHeadLine ; visible: isSerialPortOpen}
            PropertyChanges { target:  projectionLinesLable ; visible: isSerialPortOpen}

        },
        State {
            name: "OFF"
            PropertyChanges { target: attitudeWidget; visible: false}
            PropertyChanges { target: plotWaypointsListRect ; visible: false}
            PropertyChanges { target: mapAreaClick; enabled: false}
            PropertyChanges { target: flightActionRect ; visible: false}
            PropertyChanges { target: flightLiveDetailsRect ; visible: false}
            PropertyChanges { target:  indexMarker ; visible: false}
            PropertyChanges { target:  indexGeofenceMarker ; visible: false}
            PropertyChanges { target:  geofencePolylineId ; visible: false}
            PropertyChanges { target:  polylineId ; visible: false}
            PropertyChanges { target:  completedPathLine ; visible: false}
            PropertyChanges { target:  button ; visible: false}
            PropertyChanges { target:  button1 ; visible: false}
            PropertyChanges { target:  mapCentrebtn ; visible: false}
            PropertyChanges { target:  videoView ; visible: false}
            PropertyChanges { target:  homeTofirstWpPolyline ; visible: false}
            PropertyChanges { target:  headToActiveWp ; visible: false}
            PropertyChanges { target:  headToTargetWp ; visible: false}
            PropertyChanges { target:  currHeadLine ; visible: false}
            PropertyChanges { target:  projectionLinesLable ; visible: false}
        }
    ]
}
