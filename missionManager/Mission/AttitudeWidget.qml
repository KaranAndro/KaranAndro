import QtQuick 2.12
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import QtGraphicalEffects   1.0
import QtQuick.Layouts 1.1
import QtQuick.Dialogs 1.2

import UIUpdaterLib 1.0
import SerialPortLib 1.0
import FlightflyplanningLib 1.0
import FileOpenWrapperLib 1.0
import SelectPlanBackendLib 1.0
import FlightStatesticsLib 1.0
import SettingsHandlerLib 1.0
import HandleMavlinkResponseLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MavlinkAdapterLib 1.0
import AudioModuleLib 1.0

Item {
    id : mianWidgetBox
    height: showAltDialog ? isHorizontal ? width*0.5 : width*1.9 : width*0.5
    state: "ON"
    z: 10
    property bool isHorizontal: true
    property real radiusW: 10
    property real _rollAngle:   0
    property real _pitchAngle:  0
    property real _heading:             0
    property real _headingToHome:       0
    property real _groundSpeed:         0
    property real _headingToNextWP:     0
    property real _courseOverGround:    0
    property string _dirStr:""
    property real sizeW:             isHorizontal ? (width/2)-(width*0.1) :width*0.8
    property real sizeH:             sizeW
    property real size:             70
    property real _reticleHeight:   1.2
    property real _reticleSpacing:  size * 0.15
    property real _reticleSlot:     _reticleSpacing + _reticleHeight
    property real _longDash:        size * 0.35
    property real _shortDash:       size * 0.25
    property real _fontSize:        parent.width*0.004
    property bool _isCollapsed: false

    property var plusMinus : 1

    property bool showAltDialog: true
    readonly property bool _showAdditionalIndicatorsCompass:     true
    readonly property bool _lockNoseUpCompass:        false

    FontLoader {
        id:openSansRegular
        source:'/Fonts/Open_Sans_Regular.ttf'
    }
    MouseArea {
        anchors.fill:parent
    }

    states: [
        State {
            name: "ON"
            PropertyChanges { target: button; anchors.rightMargin: mianWidgetBox.width*0.07; anchors.right: bgRoundRect.left}
            PropertyChanges { target: bgRoundRect; width: mianWidgetBox.width}
            PropertyChanges { target: attitudeRoot; width: sizeW}
            PropertyChanges { target: compassWidgetMain; width: sizeW}
        },
        State {
            name: "OFF"
            PropertyChanges { target: button;anchors.right: mianWidgetBox.right}
            PropertyChanges { target: bgRoundRect; width: 0}
            PropertyChanges { target: attitudeRoot; width: 0}
            PropertyChanges { target: compassWidgetMain; width: 0}
        }
    ]

    transitions: [
        Transition {
            from: "ON"
            to: "OFF"
            ColorAnimation { target: button; duration: 100}
            NumberAnimation {
                target: bgRoundRect;
                easing.type: Easing.Linear;
                properties: "width";
                duration: 250;
            }
        },
        Transition {
            from: "OFF"
            to: "ON"
            ColorAnimation { target: button; duration: 100}
            NumberAnimation {
                target: bgRoundRect;
                easing.type: Easing.Linear;
                properties: "width";
                duration: 250;
            }
        }
    ]

    Rectangle {
        id: button
        width: Qt.platform.os == "android" ? (isHorizontal ? parent.width*0.14:parent.height*0.14) : (isHorizontal ? parent.width*0.10 :parent.height*0.1)
        height:Qt.platform.os == "android" ? width : width
        anchors.right: bgRoundRect.left
        anchors.top: parent.top
        anchors.rightMargin: 0
        anchors.topMargin: parent.height*0.08
        radius: width/2
        color: "red"
        visible: false
        Image {
            id : buttonImage
            width:  Qt.platform.os == "android" ? parent.width * 0.5 : parent.width*0.6
            height: Qt.platform.os == "android" ? parent.height * 0.5 : parent.height * 0.5
            anchors.centerIn: parent
            fillMode: Image.PreserveAspectFit
            source: StyleGlobalConsts.getThemeAssetPath("asset") + "closeBtn.png"
        }
        MouseArea {
            anchors.fill: parent
            onPressed:
            {
                if(mianWidgetBox.state == "ON")
                {
                    button.width = Qt.platform.os == "android" ? mianWidgetBox.height * 0.34 : mianWidgetBox.height * 0.23
                    button.height =Qt.platform.os == "android" ?button.width : button.width
                    buttonImage.width =  Qt.platform.os == "android" ?button.width * 0.67 :button.width * 0.6
                    buttonImage.height =  Qt.platform.os == "android" ?button.height * 0.67 :button.height * 0.6
                    buttonImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "compass.png"
                    mianWidgetBox.state = "OFF"
                    _isCollapsed = true

                }
                else if(mianWidgetBox.state == "OFF")
                {
                     button.width =Qt.platform.os == "android" ?  mianWidgetBox.height * 0.29 : mianWidgetBox.height * 0.2
                    button.height = Qt.platform.os == "android" ?button.width : button.width
                    buttonImage.width =  Qt.platform.os == "android" ?button.width * 0.5: button.width * 0.6
                    buttonImage.height =  Qt.platform.os == "android" ?button.height * 0.5: button.height * 0.5
                    button.anchors.right = bgRoundRect.left
                    buttonImage.source = StyleGlobalConsts.getThemeAssetPath("asset") + "closeBtn.png"
                    mianWidgetBox.state = "ON"
                    _isCollapsed = false

                }
            }
        }
    }
    Rectangle
    {
        id : bgRoundRect
        visible: showAltDialog
        color:StyleGlobalConsts.getTextFieldDisable()
        width: parent.width
        height: parent.height
        anchors.verticalCenter: parent.verticalCenter
        radius:radiusW
        anchors.right: parent.right
        anchors.rightMargin: 0
    }
    Rectangle{
        id: attitudeRoot
        width: sizeW
        height: sizeH
        radius: height/2
        anchors.bottom : parent.bottom
        visible: showAltDialog
        anchors.left:  isHorizontal ? parent.left : parent.left
        anchors.horizontalCenter : isHorizontal ? undefined :parent.horizontalCenter
        anchors.verticalCenter:  isHorizontal ? parent.verticalCenter : undefined
        anchors.topMargin: isHorizontal ? parent.width*0.05 : parent.width*0.1
        anchors.leftMargin: isHorizontal ? parent.width*0.1 : parent.width*0.1
        anchors.bottomMargin: isHorizontal ? parent.width*0.05 : parent.width*0.1
        Rectangle {
            id:             maskHide
            anchors.fill:   parent
            radius:         width / 2
            color:          "black"
            visible:        false
        }

        Item {
            id: artificialHorizonRoot
            visible:        true
            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: maskHide
            }
            clip:           true
            anchors.fill:   parent

            Rectangle {
                id: artificialHorizon
                width:  artificialHorizonRoot.width  * 4
                height: artificialHorizonRoot.height * 8
                anchors.centerIn: parent
                Rectangle {
                    id: sky
                    anchors.fill: parent
                    smooth: true
                    antialiasing: true
                    gradient: Gradient {
                        GradientStop { position: 0.25; color: StyleGlobalConsts.getAttitudeWigtGrad();}
                        GradientStop { position: 0.5;  color: StyleGlobalConsts.getAttitudeWigtGrad();}
                    }
                }
                Rectangle {
                    id: ground
                    height: sky.height / 2
                    anchors {
                        left:   sky.left;
                        right:  sky.right;
                        bottom: sky.bottom
                    }
                    smooth: true
                    antialiasing: true
                    gradient: Gradient {
                        GradientStop { position: 0; color: StyleGlobalConsts.getAttitudeGroundGrad();}
                        GradientStop { position: 1; color: StyleGlobalConsts.getAttitudeGrdGradint();}
                    }
                }
                transform: [
                    Translate {
                        property var _angle: _pitchAngle * artificialHorizonRoot.height / 45
                        y:  _angle
                    },
                    Rotation {
                        id: rotation
                        property var _angle: -_rollAngle
                        origin.x: artificialHorizon.width/2
                        origin.y: artificialHorizon.height/2
                        angle:_angle
                    }
                ]
            }
        }
        //----------------------------------------------------
        //-- Pointer
        Image {
            id:                 pointer
            source:             "../../Assets/attitudeWidgetPointer.svg"
            fillMode:           Image.PreserveAspectFit
            anchors.fill:       parent
            sourceSize.height:  parent.height
        }
        //----------------------------------------------------
        //-- Instrument Dial
        Image {
            id:                 instrumentDial
            source:             "../../Assets/attitudeWidgetDial.svg"
            fillMode:           Image.PreserveAspectFit
            anchors.fill:       parent
            sourceSize.height:  parent.height
            transform: Rotation {
                property var _angle:  -_rollAngle
                origin.x:       instrumentDial.width  / 2
                origin.y:       instrumentDial.height / 2
                angle:      _angle
            }
        }
        //----------------------------------------------------
        //-- Pitch
        Rectangle {
            id:pitchDial
            height: parent.height * 0.5
            color: StyleGlobalConsts.getPitchDialClr()
            width:  parent.width * 0.5
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter:   parent.verticalCenter
            clip: true
            Item {
                id: element
                height: parent.height
                width:  parent.width
                Column{
                    id: column
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter:   parent.verticalCenter
                    spacing: _reticleSpacing
                    Repeater {
                        model: 36
                        Rectangle {
                            property int _pitch: -(modelData * 5 - 90)
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: (_pitch % 10) === 0 ? _longDash : _shortDash
                            height: _reticleHeight
                            color: "white"
                            antialiasing: true
                            smooth: true
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.horizontalCenterOffset: -(_longDash*1.2)
                                anchors.verticalCenter: parent.verticalCenter
                                smooth: true
                                font.family: openSansRegular.name
                                font.pointSize: _fontSize
                                text: _pitch
                                color: "white"
                                visible: (_pitch != 0) && ((_pitch % 10) === 0)
                            }
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.horizontalCenterOffset: (_longDash*1.2)
                                anchors.verticalCenter: parent.verticalCenter
                                smooth: true
                                font.family: openSansRegular.name
                                font.pointSize: _fontSize
                                text: _pitch
                                color: "white"
                                visible: (_pitch != 0) && ((_pitch % 10) === 0)
                            }
                        }
                    }
                }
                transform:  Translate {
                    property var _angle:  (_pitchAngle * _reticleSlot / 5) - (_reticleSlot / 2)
                    y: _angle
                }
            }
            transform:Rotation {
                property var _angle: -_rollAngle
                origin.x: pitchDial.width  / 2
                origin.y: pitchDial.height / 2
                angle:   _angle
            }

            //----------------------------------------------------
            //-- Cross Hair
            Image {
                id:                 attitudeCrossHair
                anchors.centerIn:   parent
                source:             "../../Assets/attitudeCrossHair.svg"
                width:              sizeW * 0.75
                sourceSize.width:   width
                fillMode:           Image.PreserveAspectFit
            }
        }

        Rectangle {
            id:             borderRect
            anchors.fill:   parent
            radius:         width / 2
            color:          Qt.rgba(0,0,0,0)
            border.color:   "black"
            border.width:   1
        }

        Label {
            anchors.bottomMargin:       Math.round(_fontSize* .75)
            anchors.bottom:             parent.bottom
            anchors.horizontalCenter:   parent.horizontalCenter
            text:                       _headingString3
            color:                      "white"
            visible: attitudeRoot.width ? true : false
            font.pointSize: _fontSize
            property string _headingString3: _dirStr
        }
    }

    /////-----------------------------------------------Comapss widget-----------------------------

    Rectangle {
        id:     compassWidgetMain
        anchors.bottom : bgRoundRect.bottom
        width:  sizeW
        height: sizeH
        radius: height/2

        anchors.right: showAltDialog ? isHorizontal ? parent.right :parent.left : undefined
        anchors.left: showAltDialog ? isHorizontal ? undefined :parent.left :parent.left
        anchors.rightMargin: showAltDialog ?  isHorizontal ? parent.width*0.05 : undefined :undefined

        anchors.horizontalCenter : isHorizontal ? undefined :parent.horizontalCenter
        anchors.verticalCenter:  isHorizontal ? parent.verticalCenter : undefined


        anchors.leftMargin: showAltDialog ?  isHorizontal ? undefined : parent.width*0.1 :parent.width*0.01

        anchors.bottomMargin: isHorizontal ? parent.width*0.05 : parent.width*0.1

        Rectangle {
            id:             borderRectComp
            anchors.fill:   parent
            radius:         width / 2
            clip: true
            visible: true
            color:          StyleGlobalConsts.getAttitudeBorderRecClr()
            border.color:   "black"
            border.width:   1
        }

        Item {
            id:             instrumentComp
            anchors.fill:   parent
            visible:        true


            Image {
                id:                 compassZeroPointer
                source:             "../../Assets/compassZeroPointer.svg"
                fillMode:           Image.PreserveAspectFit
                anchors.fill:       parent
                sourceSize.height:  parent.height

                transform: Rotation {
                    property var _angle:isNoseUpLocked()?_courseOverGround-_heading:_courseOverGround
                    origin.x:       compassZeroPointer.width  / 2
                    origin.y:       compassZeroPointer.height / 2
                    angle:         _angle
                }
            }

            Image {
                id:                 nextWPPointer
                source:             "../../Assets/compassZeroLine.svg"
                fillMode:           Image.PreserveAspectFit
                anchors.fill:       parent
                sourceSize.height:  parent.height

                transform: Rotation {
                    property var _angle: isNoseUpLocked()?_headingToNextWP-_heading:_headingToNextWP
                    origin.x:       compassZeroPointer.width  / 2
                    origin.y:       compassZeroPointer.height / 2
                    angle:         _angle
                }
            }

            Image {
                id:                     homePointer
                width:                  parent.width * 0.1
                source:                 "../../Assets/Home.svg"
                fillMode:               Image.PreserveAspectFit
                anchors.centerIn:   	parent
                sourceSize.width:       width
                visible: false

                transform: Translate {
                    property double _angle: isNoseUpLocked()?-_heading+_headingToHome:_headingToHome
                    x: compassWidgetMain.height/2.3 * Math.sin((_angle)*(3.14/180))
                    y: - compassWidgetMain.height/2.3 * Math.cos((_angle)*(3.14/180))
                }
            }

            Image {
                id:                 pointerComp
                width:              parent.width * 0.55
                source:             "../../Assets/compassWidgetArrow.svg"
                sourceSize.width:   width
                fillMode:           Image.PreserveAspectFit
                anchors.centerIn:   parent
                transform: Rotation {
                    origin.x:       pointerComp.width  / 2
                    origin.y:       pointerComp.height / 2
                    angle:          isNoseUpLocked()?0:_heading
                }
            }


            Image {
                id:                 compassDial
                source:             "../../Assets/compassWidgetDial.svg"
                fillMode:           Image.PreserveAspectFit
                anchors.fill:       parent
                sourceSize.height:  parent.height
                transform: Rotation {
                    origin.x:       compassDial.width  / 2
                    origin.y:       compassDial.height / 2
                    angle:          isNoseUpLocked()?-_heading:0
                }
            }

            Rectangle {
                anchors.centerIn:   parent
                width:              sizeW * 0.35
                height:             sizeH * 0.2
                border.color:       "black"
                color:              "white"
                opacity:            0.65
                visible: compassWidgetMain.width ? true : false
                Label {
                    text:               _headingString3
                    font.pixelSize:     StyleGlobalConsts.getRPASettingsLabelPixelSize()
                    color:              "black"
                    anchors.centerIn:   parent
                    property string _headingString3: _heading.toFixed(0)
                    visible: compassWidgetMain.width ? true : false
                }
            }
        }

        Rectangle {
            id:             maskCompass
            anchors.fill:   instrumentComp
            radius:         width / 2
            color:          "black"
            visible:        false
        }

        OpacityMask {
            anchors.fill:   instrumentComp
            source:         instrumentComp
            maskSource:     maskCompass
        }
    }


    function isCOGAngleOK(){
        if(_groundSpeed < 0.5){
            return false
        }
        else{
            return _showAdditionalIndicatorsCompass
        }
    }

    function isHeadingHomeOK(){
        return _showAdditionalIndicatorsCompass
    }

    function isHeadingToNextWPOK(){
        return _showAdditionalIndicatorsCompass
    }

    function isNoseUpLocked(){
        return _lockNoseUpCompass
    }

}
