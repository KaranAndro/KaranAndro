import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12

Item {

    id : myMissionPlanWindow
    visible: true
    width: 1366
    height: 768
    signal sendPush()
  //  title: qsTr("MissionPlan")

    Loader {
        id : loader
    }

    FontLoader {
        id:openSansNormal
        source:'Fonts/Open_Sans_Regular.ttf'
    }

    Rectangle {
        id : missionPlanRect
        height: myMissionPlanWindow.height
        width: myMissionPlanWindow.width
        // border.color: "#000000"
    }

    /*--------------------------- Mission Plan Rectangle -------------------------*/
    Rectangle {
        id : missonPlanMainRect
        width: myMissionPlanWindow.width
        height: ( myMissionPlanWindow.height * 0.88)
        anchors.top: myMissionPlanWindow.top
       // anchors.topMargin:  ( myMissionPlanWindow.height * 0.05)
//                border{
//                    width: 2
//                }
    }

    DropShadow {
        id: dropShadowMissonPlanMainRect
        anchors.fill: missonPlanMainRect
        verticalOffset: 3
        horizontalOffset: 3
        samples: 17
        color: "lightgray"
        source: missonPlanMainRect
    }

    /*-----------------------------------------------------------------------------------*/
    Rectangle{
        id : missionMapRect
        height: (missonPlanMainRect.width * 0.46)
        width:  (missonPlanMainRect.width * 0.48)
      //  border.color: "#000000"
        anchors.top: missonPlanMainRect.top
        anchors.topMargin: missonPlanMainRect.width * 0.001
        anchors.left: missonPlanMainRect.left
        anchors.leftMargin: 50
       // anchors.verticalCenter:  missonPlanMainRect.verticalCenter

        /*---------------------------- here Map with Plugin-----------------------------------*/


        Plugin {
            id: hereMaps
            name: "here"
            PluginParameter { name: "here.app_id"; value: "oBB4FivcP23m2UZQCj8K" }
            PluginParameter { name: "here.token"; value: "P-D8XRRGeVt0YphUuOImeA" }
        }

        Map {
            id: mapOfWorld
            anchors.centerIn: parent;
            anchors.fill: parent
            activeMapType: supportedMapTypes[1];
            zoomLevel: 18
            plugin: hereMaps
            center: QtPositioning.coordinate(19.997454, 73.789803)
        }
    }


    /*------------------------------ Information about flight mission --------------------------------*/


    Rectangle {
        id : missionInfoRect
        height: (missionMapRect.height * 0.8)
        width: (missionMapRect.height * 0.45)
      //  border.color: "#000000"
        anchors.left: missionMapRect.right
        anchors.verticalCenter: missionMapRect.verticalCenter
    }

    DropShadow {
        id: dropShadowMissionInfoRect
        anchors.fill: missionInfoRect
        verticalOffset: 3
        horizontalOffset: 3
        samples: 17
        color: "lightgray"
        source: missionInfoRect
    }

    Label {
        id : flightSurveyLabel
        text: "FLIGHT FOR SURVEY"
        verticalAlignment: Text.AlignVCenter
        width:  (missionInfoRect.height * 0.35)
        height: (missionInfoRect.height * 0.065)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.06)
        font.family: "openSansNormal"
        font.pixelSize: 16
        font.bold: true
    }


    Label {
        id: flightSurveySubLabel
        text: qsTr("Edited - 5 hrs ago")
        verticalAlignment: Text.AlignVCenter
        width:  (missionInfoRect.height * 0.35)
        height: (missionInfoRect.height * 0.05)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.12)
        font.family: "openSansNormal"
        font.pixelSize: 16
        color: "gray"
    }

    Rectangle {
        id : subLineRect
        border.color: "#ECEBEA"
        width:  (missionInfoRect.width)
        height: (missionInfoRect.height * 0.003)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.2)
        color: "#EDEEF3"
    }

    Label {
        id : flightLocationLabel
        text: "LOCATION"
        verticalAlignment: Text.AlignVCenter
        width:  (missionInfoRect.height * 0.35)
        height: (missionInfoRect.height * 0.06)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.23)
        font.family: "openSansNormal"
        font.pixelSize: 16
        font.bold: true
    }

    Label {
        id : subLocationLabel
        text: qsTr("123132.99,093280")
        verticalAlignment: Text.AlignVCenter
        width:  (missionInfoRect.height * 0.35)
        height: (missionInfoRect.height * 0.05)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.285)
        font.family: "openSansNormal"
        font.pixelSize: 16
        color: "gray"
    }

    Label {
        id : flightTypeLabel
        text:  "FLIGHT TYPE"
        verticalAlignment: Text.AlignVCenter
        width:  (missionInfoRect.height * 0.35)
        height: (missionInfoRect.height * 0.06)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.363)
        font.family: "openSansNormal"
        font.pixelSize: 16
        font.bold: true
    }

    Label {
        id : subFlightTypeLabel
        text: qsTr("Waypoint - 5 Stops")
        verticalAlignment: Text.AlignVCenter
        width:  (missionInfoRect.height * 0.35)
        height: (missionInfoRect.height * 0.06)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.41)
        font.family: "openSansNormal"
        font.pixelSize: 16
        color: "gray"
    }

    Rectangle {
        id : subLineRect2
        border.color: "#ECEBEA"
        width:  (missionInfoRect.width)
        height: (missionInfoRect.height * 0.003)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.49)
        color: "#EDEEF3"
    }


    /*----------------------------------- Flight Time---------------------------------------*/
    Rectangle {
        id : flightTimeRect
        // border.color: "#333333"
        width:  (missionInfoRect.height * 0.4)
        height: (missionInfoRect.height * 0.08)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.52)
        Image {
            id: flightTimeImage
            width: 30
            height: 30
            anchors.verticalCenter: flightTimeRect.verticalCenter
            anchors.left: flightTimeRect.left
            source: "/assets/alarm_24px.png"
        }

        Label {
            id : flightTimeLabel
            text:  "3 Hrs Flight"
            verticalAlignment: Text.AlignVCenter
            width:  (missionInfoRect.height * 0.3)
            height: (missionInfoRect.height * 0.09)
            anchors.left: flightTimeRect.left
            anchors.leftMargin: (flightTimeImage.height * 1.5)//50//(timeImageRect.height * 0.2)
            font.family: "openSansNormal"
            font.pixelSize: 14
            font.bold: true
        }
    }

    /*-------------------------------- Flight Altiutde-------------------------------*/

    Rectangle {
        id : flightAltitudeRect
        // border.color: "#333333"
        width:  (missionInfoRect.height * 0.4)
        height: (missionInfoRect.height * 0.08)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.61)

        Image {
            id: flightAltImage
            width: 30
            height: 30
            anchors.verticalCenter: flightAltitudeRect.verticalCenter
            anchors.left: flightAltitudeRect.left
            source: "/assets/local_airport.png"
        }


        Label {
            id : flightAltitudeLabel
            text:  "150 Fts Altitude"
            verticalAlignment: Text.AlignVCenter
            width:  (missionInfoRect.height * 0.3)
            height: (missionInfoRect.height * 0.09)
            anchors.left: flightAltitudeRect.left
            anchors.leftMargin: (flightAltImage.height * 1.5)//50//(timeImageRect.height * 0.2)
            font.family: "openSansNormal"
            font.pixelSize: 14
            font.bold: true
        }
    }
    /*---------------------------------  Flight Speed -------------------------------------*/


    Rectangle {
        id : flightSpeedRect
        // border.color: "#333333"
        width:  (missionInfoRect.height * 0.4)
        height: (missionInfoRect.height * 0.08)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.top: missionInfoRect.top
        anchors.topMargin: (missionInfoRect.height * 0.7)
        Image {
            id: flightSpeedImage
            width: 30
            height: 30
            anchors.verticalCenter: flightSpeedRect.verticalCenter
            anchors.left: flightSpeedRect.left
            source: "/assets/near_me_24px.png"
        }
        Label {
            id : flightSpeedLabel
            text: "750 KMS/Hr Speed"
            verticalAlignment: Text.AlignVCenter
            width:  (missionInfoRect.height * 0.3)
            height: (missionInfoRect.height * 0.09)
            anchors.left: flightSpeedRect.left
            anchors.leftMargin: (flightSpeedImage.height * 1.5)//50//(timeImageRect.height * 0.2)
            font.family: "openSansNormal"
            font.pixelSize: 14
            font.bold: true
        }
    }

    /*---------------------------- Flight Mission Next Button -----------------------------*/

    RoundButton{
        id : missionPlanNextButton
        y: 606
        radius: 25
        anchors.horizontalCenterOffset: -14
        anchors.bottomMargin: 48
        width:  (missionInfoRect.height * 0.35)
        height: (missionInfoRect.height * 0.08)
        anchors.horizontalCenter: missionInfoRect.horizontalCenter
        anchors.bottom: missionInfoRect.bottom
        palette {
            button: "#48B0E5"
        }

        Text {
            id: missionPlanNextText
            x: -2
            y: 0
            text: qsTr("Next")
            color: "#FFFFFF"
            font.family: "openSansNormal"
            font.pixelSize: 18
            width:  (missionInfoRect.height * 0.35)
            height: (missionInfoRect.height * 0.08)
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
        }
        onClicked: {
            sendPush()
//            loader.source ="FlightSummary.qml"
//            myMissionPlanWindow.close();
        }
    }

    DropShadow {
        id: dropShadowMissionMapRect
        anchors.fill: missionMapRect
        verticalOffset: 3
        horizontalOffset: 3
        samples: 17
        color: "lightgray"
        source: missionMapRect
    }

}
