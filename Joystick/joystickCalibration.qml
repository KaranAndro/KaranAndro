import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12

import SensorComponentControllerLib 1.0
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import "../GenericComp"
import "../"
import "./"


Rectangle {
    id: joystickCalibrationWindow
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()


    onFocusChanged: {
        if(focus)
        {
            calibrationButtonBgRect.color = StyleGlobalConsts.getTransparentColor()
            levelHorizonButtonBgRect.color = StyleGlobalConsts.getTransparentColor()
            pressureButtonBgRect.color = StyleGlobalConsts.getTransparentColor()
        }
    }


    Rectangle{
        id: calibrationSetupMainRect
        width: joystickCalibrationWindow.width
        height: joystickCalibrationWindow.height
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.top: joystickCalibrationWindow.top

        Rectangle {
            id: joystickSetupRect
            width: StyleGlobalConsts.getRectWidth()
            height: StyleGlobalConsts.getRectHeight()
            anchors.top: calibrationSetupMainRect.top
            anchors.horizontalCenter: calibrationSetupMainRect.horizontalCenter
            color: StyleGlobalConsts.getBackgroundSecondaryColor()

            Rectangle{
                id: stackViewRect
                anchors.top: joystickSetupMenuRect.bottom
                width: StyleGlobalConsts.getRectWidth()
                height: StyleGlobalConsts.getRectHeight() * 0.7
                StackView {
                    id: stackview
                }
            }

            Label{
                id: joystickSettingsLabel
                height: joystickSetupRect.height * 0.05
                width: joystickSetupRect.width * 0.5
                anchors.left: joystickSetupRect.left
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
                anchors.top: parent.top
                anchors.topMargin: joystickSetupRect.height * 0.05

              GenericRPAHeader{
                  id : joystickcalibtext
                  textContent: LocalStrings.getLocalTextValue("joystickSettings")
              }
            }

            Rectangle{
                id: joystickSetupMenuRect
                anchors.top: joystickSettingsLabel.bottom
                anchors.topMargin: joystickSetupMenuRect.height * 0.2
                anchors.horizontalCenter: parent.horizontalCenter
                width: joystickSetupRect.width * 0.9
                height: joystickSetupRect.height * 0.1
                radius: joystickSetupRect.height * 0.1
                color: StyleGlobalConsts.getBackgroundSecondaryColor()

                GenericRoundButton{
                    id: buttonAssignmentRect
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: 5
                    isActive: true
                    textBtn:LocalStrings.getLocalTextValue("buttonAssignment")

                    onClicked: {
                        stackview.pop(StackView.Immediate)
                        stackview.push(Qt.resolvedUrl("JoystickButtonConfiguration.qml"))
                        buttonAssignmentRect.setActive(true)
                        calibrationButtonMenu.setActive(false)
                    }
                }

                GenericRoundButton{
                    id: calibrationButtonMenu
                    anchors.left: buttonAssignmentRect.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: 5
                    isActive: true
                    textBtn:LocalStrings.getLocalTextValue("calibration")

                    onClicked: {
                        stackview.push (Qt.resolvedUrl("JoystickAxisCalibration.qml"))
                        calibrationButtonMenu.setActive(true)
                        buttonAssignmentRect.setActive(false)
                    }
                }

            }
        }

        /*-------------------------------- Vehicle Details -------------------------------*/

        VehicleDetailsComponent{
            id: vehicleDetailsComponent
            anchors.verticalCenter: joystickSetupRect.verticalCenter
            anchors.left: joystickSetupRect.right
        }

        DropShadow {
            id: dropShadowReactangleVehicle
            anchors.fill: vehicleDetailsComponent
            verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
            horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
            radius: StyleGlobalConsts.getDropshadowRadius()
            samples: StyleGlobalConsts.getDropshadowSamples()
            color: StyleGlobalConsts.getDropshadowColor()
            source: vehicleDetailsComponent
        }

        DropShadow {
            id: dropShadow1
            anchors.fill: joystickSetupRect
            verticalOffset: StyleGlobalConsts.getDropshadowVerticalOffset()
            horizontalOffset: StyleGlobalConsts.getDropshadowHorizontalOffset()
            radius: StyleGlobalConsts.getDropshadowRadius()
            samples: StyleGlobalConsts.getDropshadowSamples()
            color: StyleGlobalConsts.getDropshadowColor()
            source: joystickSetupRect
        }
    }
}

