import QtQuick                          2.11
import QtQuick.Controls                 2.4
import VideoManagerLib                  1.0
import StyleGlobalConstsLib 1.0

import org.freedesktop.gstreamer.GLVideoItem 1.0

Rectangle{
    id: flightDisplayVideoWndw
    objectName: qsTr("FlightDisplayVideoWndw")
    visible:true
    color : "transparent"
    property var sizeChange: onHandleSizeChange
    property bool isFullSCreen: true
    property alias screenSizeMouseArea: screenSizeMouseArea
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()

    property double _ar:                VideoManager.aspectRatio
    property var    _videoSettings:     VideoManager.videoSettings    
    property var    _videoReceiver:     VideoManager.videoReceiver
    property bool    _dynamicCameras:    true //_activeVehicle ? _activeVehicle.dynamicCameras : null
    property bool   _connected:         true
    property int    _curCameraIndex:    0//_dynamicCameras ? _dynamicCameras.currentCamera : 0
    property bool   _isCamera:          true //_dynamicCameras ? _dynamicCameras.cameras.count > 0 : false
    // property var    _camera:            _isCamera ? _dynamicCameras.cameras.get(_curCameraIndex) : null
    property bool   _hasZoom:           false //_camera && _camera.hasZoom
    property int    _fitMode:           _videoSettings.videoFit

    Drag.active: screenSizeMouseArea.drag.active
    Drag.hotSpot.x: 10
    Drag.hotSpot.y: 10

//    Rectangle {
//        id:             noVideo
//        anchors.fill:   parent
//        color:          "black"//Qt.rgba(0,0,0,0.75)
//        visible:        false //!(_videoReceiver && _videoReceiver.videoRunning)
//        Label {
//            text:               _videoSettings.streamEnabled ? qsTr("WAITING FOR VIDEO") : qsTr("VIDEO DISABLED")
//            color:              "white"
//            anchors.centerIn:   parent
//        }
////        MouseArea {
////            anchors.fill: parent
////            onClicked: {
////                VideoManager.fullScreen = !VideoManager.fullScreen
////                if(VideoManager.fullScreen)
////                {
////                    flightDisplayVideoWndw.width = StyleGlobalConsts.windowWidth()
////                    flightDisplayVideoWndw.height = StyleGlobalConsts.windowHeight()
////                    flightDisplayVideoWndw.anchors.right = flightDisplayVideoWndw.parent.right
////                    flightDisplayVideoWndw.anchors.top = flightDisplayVideoWndw.parent.top
////                    flightDisplayVideoWndw.anchors.topMargin =0
////                    flightDisplayVideoWndw.anchors.rightMargin =0
////                    isFullSCreen = true
////                }
////                else
////                {
////                    flightDisplayVideoWndw.width = StyleGlobalConsts.windowWidth()*0.3
////                    flightDisplayVideoWndw.height = StyleGlobalConsts.windowHeight()*0.3
////                    flightDisplayVideoWndw.anchors.right = flightDisplayVideoWndw.parent.right
////                    flightDisplayVideoWndw.anchors.top = flightDisplayVideoWndw.parent.top
////                    flightDisplayVideoWndw.anchors.topMargin = StyleGlobalConsts.windowHeight() * 0.373
////                    flightDisplayVideoWndw.anchors.rightMargin = StyleGlobalConsts.windowWidth() * 0.01

////                    flightDisplayVideoWndw.anchors.right = undefined
////                    flightDisplayVideoWndw.anchors.top = undefined
////                    flightDisplayVideoWndw.anchors.topMargin = undefined
////                    flightDisplayVideoWndw.anchors.rightMargin =  undefined
////                    isFullSCreen = false
////                }
////                sizeChange()
////            }
////        }
//    }
    Rectangle {
        id : mainVideoRect
        anchors.fill:   parent
        color:          "black"
        visible:        true //_videoReceiver && _videoReceiver.videoRunning
        function getWidth() {
            //-- Fit Width or Stretch
            if(_fitMode === 0 || _fitMode === 2) {
                return parent.width
            }
            //-- Fit Height
            return _ar != 0.0 ? parent.height * _ar : parent.width
        }
        function getHeight() {
            //-- Fit Height or Stretch
            if(_fitMode === 1 || _fitMode === 2) {
                return parent.height
            }
            //-- Fit Width
            return _ar != 0.0 ? parent.width * (1 / _ar) : parent.height
        }

        GstGLVideoItem {
            id: video
            objectName: "videoItem"
            anchors.centerIn: parent
            width: parent.width
            height: parent.height
        }

//        Component {
//            id: videoBackgroundComponent
//            Item {
//                anchors.fill: parent

//                GstGLVideoItem {
//                    id: video
//                    objectName: "videoItem"
//                    anchors.centerIn: parent
//                    width: parent.width
//                    height: parent.height
//                }
//            }
////            GCSVideoBackground {
////                id:             videoContent
////                receiver:       _videoReceiver
////                display:        _videoReceiver && _videoReceiver.videoSurface

////                Connections {
////                    target:         _videoReceiver
////                    onImageFileChanged: {
////                        videoContent.grabToImage(function(result) {
////                            if (!result.saveToFile(_videoReceiver.imageFile)) {
////                                console.error('Error capturing video frame');
////                            }
////                        });
////                    }
////                }
////            }
//        }
//        Loader {
//            // GStreamer is causing crashes on Lenovo laptop OpenGL Intel drivers. In order to workaround this
//            // we don't load a VideoBackground object when video is disabled. This prevents any video rendering
//            // code from running. Setting VideoBackground.receiver/display = null does not work to prevent any
//            // video OpenGL from being generated. Hence the Loader to completely remove it.
//            height:             parent.getHeight()
//            width:              parent.getWidth()
//            anchors.centerIn:   parent
//            visible:            _videoReceiver && _videoReceiver.videoRunning
//            sourceComponent:    videoDisabled ? null : videoBackgroundComponent

//            property bool videoDisabled: _videoSettings.videoSource === _videoSettings.disabledVideoSource
//        }

//        MouseArea {
//            id:screenSizeMouseArea
//            anchors.fill: parent
//            drag.target: VideoManager.fullScreen ? undefined : flightDisplayVideoWndw
//            onClicked: {
//                VideoManager.fullScreen = !VideoManager.fullScreen
//                if(VideoManager.fullScreen)
//                {
//                    flightDisplayVideoWndw.width = StyleGlobalConsts.windowWidth()
//                    flightDisplayVideoWndw.height = StyleGlobalConsts.windowHeight()
//                    flightDisplayVideoWndw.anchors.right = flightDisplayVideoWndw.parent.right
//                    flightDisplayVideoWndw.anchors.top = flightDisplayVideoWndw.parent.top
//                    flightDisplayVideoWndw.anchors.topMargin =0
//                    flightDisplayVideoWndw.anchors.rightMargin =0
//                    isFullSCreen = true
//                }
//                else
//                {
//                    flightDisplayVideoWndw.width = StyleGlobalConsts.windowWidth()*0.3
//                    flightDisplayVideoWndw.height = StyleGlobalConsts.windowHeight()*0.3
//                    flightDisplayVideoWndw.anchors.right = flightDisplayVideoWndw.parent.right
//                    flightDisplayVideoWndw.anchors.top = flightDisplayVideoWndw.parent.top
//                    flightDisplayVideoWndw.anchors.topMargin = StyleGlobalConsts.windowHeight() * 0.373
//                    flightDisplayVideoWndw.anchors.rightMargin = StyleGlobalConsts.windowWidth() * 0.01

//                    flightDisplayVideoWndw.anchors.right = undefined
//                    flightDisplayVideoWndw.anchors.top = undefined
//                    flightDisplayVideoWndw.anchors.topMargin = undefined
//                    flightDisplayVideoWndw.anchors.rightMargin =  undefined
//                    isFullSCreen = false
//                }
//                sizeChange()
//            }
//        }
    }

    MouseArea {
        id:screenSizeMouseArea
        anchors.fill: parent
        drag.target: VideoManager.fullScreen ? undefined : flightDisplayVideoWndw
        onClicked: {
            VideoManager.fullScreen = !VideoManager.fullScreen
            if(VideoManager.fullScreen)
            {
                flightDisplayVideoWndw.width = StyleGlobalConsts.windowWidth()
                flightDisplayVideoWndw.height = StyleGlobalConsts.windowHeight()
                flightDisplayVideoWndw.anchors.right = flightDisplayVideoWndw.parent.right
                flightDisplayVideoWndw.anchors.top = flightDisplayVideoWndw.parent.top
                flightDisplayVideoWndw.anchors.topMargin =0
                flightDisplayVideoWndw.anchors.rightMargin =0
                isFullSCreen = true
            }
            else
            {
                flightDisplayVideoWndw.width = StyleGlobalConsts.windowWidth()*0.3
                flightDisplayVideoWndw.height = StyleGlobalConsts.windowHeight()*0.3
                flightDisplayVideoWndw.anchors.right = flightDisplayVideoWndw.parent.right
                flightDisplayVideoWndw.anchors.top = flightDisplayVideoWndw.parent.top
                flightDisplayVideoWndw.anchors.topMargin = StyleGlobalConsts.windowHeight() * 0.373
                flightDisplayVideoWndw.anchors.rightMargin = StyleGlobalConsts.windowWidth() * 0.01

                flightDisplayVideoWndw.anchors.right = undefined
                flightDisplayVideoWndw.anchors.top = undefined
                flightDisplayVideoWndw.anchors.topMargin = undefined
                flightDisplayVideoWndw.anchors.rightMargin =  undefined
                isFullSCreen = false
            }
            sizeChange()
        }
    }
    function onHandleSizeChange()
    {        
    }
}
