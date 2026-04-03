import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import SensorComponentControllerLib 1.0
import ReadDatabaseLib 1.0
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import SetFlightParametersLib 1.0
import SerialPortLib 1.0
import "../../../GenericComp"
import RCCalibrationControllerLib 1.0
import MainWindowGlobalContextLib 1.0
import "../../../"


Rectangle {
    id: rcCalibrationSetupWindow
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundSecondaryColor()
    SensorComponentController{
        id: controller
    }

    ReadDatabase
    {
        id: readdata
    }

    onFocusChanged: {
        if(focus){   tab1.initialTabView("qrc:/RPAConf/Calibration/Rc/RcChannelMonitor.qml")
            tab1.tabRecHeight = StyleGlobalConsts.getRectHeight() * 1.04
        }
    }

    GenericTabBar {
        id: tab1
        anchors.fill: parent
        tabRecHeight: StyleGlobalConsts.getRectHeight() * 0.5
        tabWidth: Math.max(100, StyleGlobalConsts.getRectHeight() * 1.3 / 4)
        modelData: [
            {name: LocalStrings.getLocalTextValue("rcCalLabel"), qmlUri: "qrc:/RPAConf/Calibration/Rc/RcChannelMonitor.qml"},
            {name: LocalStrings.getLocalTextValue("attitudechanSett"), qmlUri: "qrc:/RPAConf/Calibration/Rc/AttitudeChannelSettings.qml"},
            {name: LocalStrings.getLocalTextValue("RcChanMonitor"), qmlUri: "qrc:/RPAConf/Calibration/Rc/RcCalibration.qml"},
            {name: LocalStrings.getLocalTextValue("rcCalSettLabel"), qmlUri: "qrc:/RPAConf/Calibration/Rc/RcSafetySwitch.qml"}
        ]

        onValChanged: {
            if (tab1.selectedIndex === 0) {
                tab1.tabRecHeight =StyleGlobalConsts.getRectHeight() * 1.04
            }
            else if (tab1.selectedIndex === 1) {
                tab1.tabRecHeight = StyleGlobalConsts.getRectHeight() *0.59
            }
            else if (tab1.selectedIndex === 2) {
                tab1.tabRecHeight =StyleGlobalConsts.getRectHeight() *0.36
            }
            else if (tab1.selectedIndex === 3) {
                tab1.tabRecHeight =StyleGlobalConsts.getRectHeight() *0.41
            }
            else{
                tab1.tabRecHeight = StyleGlobalConsts.getRectHeight() *0.4

            }
        }
    }
}
