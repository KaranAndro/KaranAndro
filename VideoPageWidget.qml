import QtQuick                  2.4
import QtPositioning            5.2
import QtQuick.Layouts          1.2
import QtQuick.Controls         1.4
import QtQuick.Dialogs          1.2
import QtGraphicalEffects       1.0
import VideoManagerLib 1.0

/// Video streaming page for Instrument Panel PageView
Column {
    width:              pageWidth
    height:             videoGrid.height + ScreenTools.defaultFontPixelWidth * 2 +
                        (cameraIdRow.visible ? cameraIdRow.height : 0)
    anchors.margins:    ScreenTools.defaultFontPixelWidth * 2
    anchors.centerIn:   parent

    property bool   _communicationLost:      false
    property var    _videoReceiver:         VideoManager.videoReceiver
    property var    _videoSettings:         VideoManager.videoSettings
    property bool   _recordingVideo:        _videoReceiver && _videoReceiver.recording
    property bool   _videoRunning:          _videoReceiver && _videoReceiver.videoRunning
    property bool   _streamingEnabled:      _videoSettings.streamConfigured

    Row {
        id:                       cameraIdRow
        visible:                  VideoManager.videoStreamControl.cameraCount > 1
        anchors.horizontalCenter: parent.horizontalCenter
        spacing:                  ScreenTools.defaultFontPixelWidth
        ExclusiveGroup { id:cameraIdGroup }
        RadioButton   {
            exclusiveGroup: cameraIdGroup
            text:           "Stream 1"
            checked:        _videoSettings.cameraId.rawValue === 0
            enabled:        !VideoManager.videoStreamControl.settingInProgress
            onClicked:      _videoSettings.cameraId.rawValue = 0
        }
        RadioButton   {
            exclusiveGroup: cameraIdGroup
            text:           "Stream 2"
            checked:        _videoSettings.cameraId.rawValue === 1
            enabled:        !VideoManager.videoStreamControl.settingInProgress
            onClicked:      _videoSettings.cameraId.rawValue = 1
        }
    }
    Item { width: 1; height: ScreenTools.defaultFontPixelHeight}
    GridLayout {
        id:                 videoGrid
        columns:            2
        columnSpacing:      ScreenTools.defaultFontPixelWidth * 2
        rowSpacing:         ScreenTools.defaultFontPixelHeight
        anchors.horizontalCenter: parent.horizontalCenter

        Connections {
            // For some reason, the normal signal is not reflected in the control below
            target: _videoSettings.streamEnabled
            onRawValueChanged: {
                enableSwitch.checked = _videoSettings.streamEnabled.rawValue
            }
        }
        // Enable/Disable Video Streaming
        Label {
           text:            qsTr("Enable Stream")
        }
        Switch {
            id:             enableSwitch
            enabled:        _streamingEnabled
            checked:        _videoSettings.streamEnabled.rawValue
            onCheckedChanged: {
                if(checked) {
                    _videoSettings.streamEnabled.rawValue = 1
                    _videoReceiver.start()
                } else {
                    _videoSettings.streamEnabled.rawValue = 0
                    _videoReceiver.stop()
                }
            }
        }
        // resolution
        Label {
           text:            qsTr("1080P video")
        }
        Switch {
            id:             fhdSwitch
            enabled:        !VideoManager.videoStreamControl.settingInProgress
            checked:        (_videoSettings.videoResolution.rawValue === 2)
                            || ((_videoSettings.videoResolution.rawValue === 0)
                                &&(VideoManager.videoStreamControl.videoResolution === "1920x1080"))
            onCheckedChanged: {
                VideoManager.videoStreamControl.fhdEnabledChanged(checked)
            }
        }
        // Grid Lines
        Label {
           text:            qsTr("Grid Lines")
           visible:         VideoManager.isGStreamer && _videoSettings.gridLines.visible
        }
        Switch {
            enabled:        _streamingEnabled
            checked:        _videoSettings.gridLines.rawValue
            visible:        VideoManager.isGStreamer && _videoSettings.gridLines.visible
            onCheckedChanged: {
                if(checked) {
                    _videoSettings.gridLines.rawValue = 1
                } else {
                    _videoSettings.gridLines.rawValue = 0
                }
            }
        }
        Label {
           text:            _recordingVideo ? qsTr("Stop Recording") : qsTr("Record Stream")
           visible:         _videoSettings.showRecControl.rawValue
        }
        // Button to start/stop video recording
        Item {
            anchors.margins:    ScreenTools.defaultFontPixelHeight / 2
            height:             ScreenTools.defaultFontPixelHeight * 2
            width:              height
            Layout.alignment:   Qt.AlignHCenter
            visible:            _videoSettings.showRecControl.rawValue
            Rectangle {
                id:                 recordBtnBackground
                anchors.top:        parent.top
                anchors.bottom:     parent.bottom
                width:              height
                radius:             _recordingVideo ? 0 : height
                color:              (_videoRunning && _streamingEnabled) ? "red" : "gray"
                SequentialAnimation on opacity {
                    running:        _recordingVideo
                    loops:          Animation.Infinite
                    PropertyAnimation { to: 0.5; duration: 500 }
                    PropertyAnimation { to: 1.0; duration: 500 }
                }
            }
            Image {
                anchors.top:                parent.top
                anchors.bottom:             parent.bottom
                anchors.horizontalCenter:   parent.horizontalCenter
                width:                      height * 0.625
                sourceSize.width:           width
                source:                     "/qmlimages/CameraIcon.svg"
                visible:                    recordBtnBackground.visible
                fillMode:                   Image.PreserveAspectFit
            }
            MouseArea {
                anchors.fill:   parent
                enabled:        _videoRunning && _streamingEnabled
                onClicked: {
                    if (_recordingVideo) {
                        _videoReceiver.stopRecording()
                        // reset blinking animation
                        recordBtnBackground.opacity = 1
                    } else {
                        _videoReceiver.startRecording()
                    }
                }
            }
        }
        Label {
            text:               qsTr("Video Streaming Not Configured")
            visible:            !_streamingEnabled
            Layout.columnSpan:  2
        }
    }
}
