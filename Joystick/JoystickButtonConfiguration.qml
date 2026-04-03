import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2

import ReadDatabaseLib 1.0
import LocalStringsLib 1.0
import SerialPortLib 1.0
import StyleGlobalConstsLib 1.0
import FlightModesControllerLib 1.0
import UIUpdaterLib 1.0
import RCCalibrationControllerLib 1.0
import MainWindowGlobalContextLib 1.0
import "./../GenericComp"

Rectangle {
    id : joystickAxisWindow
    width: StyleGlobalConsts.getRectWidth()
    height: StyleGlobalConsts.getRectHeight() * 0.65
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    Rectangle {
        id : calibrationMainRect
        height: joystickAxisWindow.height
        width: joystickAxisWindow.width
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        GenericComboBox{
            id: serial1BaudrateCombobox
            anchors.left: parent.left
            anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
            anchors.top: calibrationMainRect.top
            width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.7
            titleTopMargin: (serial1BaudrateCombobox.width * 0.25)
            model: [  LocalStrings.getLocalTextValue("noAction"),
                LocalStrings.getLocalTextValue("baud1200"),
                LocalStrings.getLocalTextValue("baud2400"),
                LocalStrings.getLocalTextValue("baud4800"),
                LocalStrings.getLocalTextValue("baud9600"),
                LocalStrings.getLocalTextValue("baud19200"),
                LocalStrings.getLocalTextValue("baud38400"),
                LocalStrings.getLocalTextValue("baud57600"),
                LocalStrings.getLocalTextValue("baud111100"),
                LocalStrings.getLocalTextValue("baud115200"),
                LocalStrings.getLocalTextValue("baud460800"),
                LocalStrings.getLocalTextValue("baud500000"),
                LocalStrings.getLocalTextValue("baud921600"),
                LocalStrings.getLocalTextValue("baud1500000")]
        }

        GenericComboBox{
            id: serial1ProtocolCombobox
            anchors.verticalCenter: serial1BaudrateCombobox.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: StyleGlobalConsts.windowHeight() * 0.06
            width: StyleGlobalConsts.rpaSettingsTextEditWidth() * 0.7
            model: [  LocalStrings.getLocalTextValue("noAction"),
                LocalStrings.getLocalTextValue("none"),
                LocalStrings.getLocalTextValue("mav1"),
                LocalStrings.getLocalTextValue("mav2"),
                LocalStrings.getLocalTextValue("frskyd"),
                LocalStrings.getLocalTextValue("frskysport"),
                LocalStrings.getLocalTextValue("gps"),
                LocalStrings.getLocalTextValue("alexGimbal"),
                LocalStrings.getLocalTextValue("storm32Gimbal"),
                LocalStrings.getLocalTextValue("rangefinder"),
                LocalStrings.getLocalTextValue("frskySport"),
                LocalStrings.getLocalTextValue("lidar360"),
                LocalStrings.getLocalTextValue("beacon"),
                LocalStrings.getLocalTextValue("volzservoout"),
                LocalStrings.getLocalTextValue("sbusServout"),
                LocalStrings.getLocalTextValue("escTele"),
                LocalStrings.getLocalTextValue("devoTele"),
                LocalStrings.getLocalTextValue("opticlFlow"),
                LocalStrings.getLocalTextValue("robotservo"),
                LocalStrings.getLocalTextValue("o/pNMEA")]
        }

    }
}





