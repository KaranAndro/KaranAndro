/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick 2.12
import VideoManagerLib 1.0
import QtQuick.Controls 2.14
import StyleGlobalConstsLib 1.0

Item{
    id:         _root
    visible:    true//VideoManager.hasVideo
    property var sizeChange: onHandleSizeChange
    width:  StyleGlobalConsts.windowWidth() * 0.277
    height:  StyleGlobalConsts.windowHeight()  * 0.26
    property alias screenSizeMouseArea: flyViewVideoMouseArea
    Drag.active: flyViewVideoMouseArea.drag.active
    Drag.hotSpot.x: 10
    Drag.hotSpot.y: 10

    Rectangle{
        id : bkGround
        anchors.fill: parent
        color:"black"
    }
    //-- Video Streaming
    FlightDisplayViewVideo {
        id:             videoStreaming
        anchors.fill:   parent
        useSmallFont:   true
        visible:        VideoManager.isGStreamer
    }
    //-- UVC Video (USB Camera or Video Device)
    Loader {
        id:             cameraLoader
        anchors.fill:   parent
        visible:        false//!VideoManager.isGStreamer
      //  source:         VideoManager.uvcEnabled ? "qrc:/qml/FlightDisplayViewUVC.qml" : "qrc:/qml/FlightDisplayViewDummy.qml"
    }

    Label {
       // text: qsTr("Double-click to exit full screen")
        font.pointSize: 20
        visible: VideoManager.fullScreen && flyViewVideoMouseArea.containsMouse
        anchors.centerIn: parent

        onVisibleChanged: {
            if (visible) {
                labelAnimation.start()
            }
        }

        PropertyAnimation on opacity {
            id: labelAnimation
            duration: 10000
            from: 1.0
            to: 0.0
            easing.type: Easing.InExpo
        }
    }

    MouseArea {
        id: flyViewVideoMouseArea
        anchors.fill:       parent
        enabled:            true
        hoverEnabled: true
        drag.target: VideoManager.fullScreen ? undefined : _root
        drag.threshold: 35
        onDoubleClicked: {
                _root.anchors.right = undefined
                _root.anchors.top = undefined
                _root.anchors.topMargin = undefined
                _root.anchors.rightMargin =  undefined
            }
    }

    function onHandleSizeChange()
    {
    }
}
