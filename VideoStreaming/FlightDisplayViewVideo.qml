

import QtQuick                          2.11
import QtQuick.Controls                 2.4
import VideoManagerLib 1.0
import QtQuick.Controls 2.14
import StyleGlobalConstsLib 1.0
import org.freedesktop.gstreamer.GLVideoItem    1.0

Item {
    id:     root
    clip:   true

    property bool useSmallFont: true

    property double _ar:                VideoManager.aspectRatio
    property bool   _showGrid:          VideoManager.videoSettings.gridLines > 0
    property var    _dynamicCameras:    null
    property bool   _connected:         true
    property int    _curCameraIndex:     0
    property bool   _isCamera:           false
    property var    _camera:             null
    property bool   _hasZoom:           _camera && _camera.hasZoom
    property int    _fitMode:           VideoManager.videoSettings.videoFit
    property bool thermal_fulll : false
    property double _thermalHeightFactor: 0.85 //-- TODO

    Rectangle {
        id:             noVideo
        anchors.fill:   parent
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        color:          StyleGlobalConsts.getBackgroundPrimaryColor()//Qt.rgba(0,0,0,0.75)
        visible:        !(VideoManager.decoding)
        Label {
            text:               VideoManager.videoSettings.streamEnabled ? qsTr("Camera OFF") : qsTr("VIDEO DISABLED")
            color:              StyleGlobalConsts.getTabbarSelectionColor()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            font.weight: "DemiBold"
            font.pixelSize:Qt.platform.os == "android" ?  StyleGlobalConsts.getRPASettingsLabelPixelSize()*0.65 :  StyleGlobalConsts.getRPASettingsLabelPixelSize()
            anchors.centerIn:   parent
        }
    }
    Rectangle {
        anchors.fill:   parent
        color:          "black"
        visible:        VideoManager.decoding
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
        Component {
            id: videoBackgroundComponent
            GstGLVideoItem {
                id:             videoContent
                objectName:     "videoContent"
                property var receiver

                Rectangle {
                    color:  Qt.rgba(1,1,1,0.5)
                    height: parent.height
                    width:  1
                    x:      parent.width * 0.33
                    visible: _showGrid && !VideoManager.fullScreen
                }
                Rectangle {
                    color:  Qt.rgba(1,1,1,0.5)
                    height: parent.height
                    width:  1
                    x:      parent.width * 0.66
                    visible: _showGrid && !VideoManager.fullScreen
                }
                Rectangle {
                    color:  Qt.rgba(1,1,1,0.5)
                    width:  parent.width
                    height: 1
                    y:      parent.height * 0.33
                    visible: _showGrid && !VideoManager.fullScreen
                }
                Rectangle {
                    color:  Qt.rgba(1,1,1,0.5)
                    width:  parent.width
                    height: 1
                    y:      parent.height * 0.66
                    visible: _showGrid && !VideoManager.fullScreen
                }
            }
        }
        Loader {
            // GStreamer is causing crashes on Lenovo laptop OpenGL Intel drivers. In order to workaround this
            // we don't load a QGCVideoBackground object when video is disabled. This prevents any video rendering
            // code from running. Setting QGCVideoBackground.receiver = null does not work to prevent any
            // video OpenGL from being generated. Hence the Loader to completely remove it.
            height:             parent.getHeight()
            width:              parent.getWidth()
            anchors.centerIn:   parent
            visible:            VideoManager.decoding
            sourceComponent:    videoBackgroundComponent

            property bool videoDisabled: VideoManager.videoSettings.videoSource === VideoManager.videoSettings.disabledVideoSource
        }

        //-- Thermal Image
        Item {
            id:                 thermalItem
            width:              height * VideoManager.thermalAspectRatio
            height:             _camera ? (_camera.thermalMode === thermal_fulll ? parent.height : (_camera.thermalMode === thermal_pip ? StyleGlobalConsts.getRPASettingsLabelPixelSize() * 0.5 * 12 : parent.height * _thermalHeightFactor)) : 0
            anchors.centerIn:   parent
            visible:            false//VideoManager.hasThermal && _camera.thermalMode !== thermal_off
            function pipOrNot() {
                if(_camera) {
                    if(_camera.thermalMode === thermal_pip) {
                        anchors.centerIn    = undefined
                        anchors.top         = parent.top
                        anchors.topMargin   = mainWindow.header.height + (StyleGlobalConsts.getRPASettingsLabelPixelSize()*0.5 * 0.5)
                        anchors.left        = parent.left
                        anchors.leftMargin  = StyleGlobalConsts.getRPASettingsLabelPixelSize()*0.5 * 12
                    } else {
                        anchors.top         = undefined
                        anchors.topMargin   = undefined
                        anchors.left        = undefined
                        anchors.leftMargin  = undefined
                        anchors.centerIn    = parent
                    }
                }
            }
            Connections {
                target:                 _camera
                onThermalModeChanged:   thermalItem.pipOrNot()
            }
            onVisibleChanged: {
                thermalItem.pipOrNot()
            }
            GstGLVideoItem {
                id:             thermalVideo
                objectName:     "thermalVideo"
                anchors.fill:   parent
                property var receiver:       VideoManager.thermalVideoReceiver
            }
        }
        //-- Zoom
        PinchArea {
            id:             pinchZoom
            enabled:        _hasZoom
            anchors.fill:   parent
            onPinchStarted: pinchZoom.zoom = 0
            onPinchUpdated: {
                if(_hasZoom) {
                    var z = 0
                    if(pinch.scale < 1) {
                        z = Math.round(pinch.scale * -10)
                    } else {
                        z = Math.round(pinch.scale)
                    }
                    if(pinchZoom.zoom != z) {
                        _camera.stepZoom(z)
                    }
                }
            }
            property int zoom: 0
        }
    }
}
