import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import SensorComponentControllerLib 1.0
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import "../../GenericComp"
import "../../"
import GCSLogsLib 1.0
import ReadDatabaseLib 1.0


Rectangle {
    id: sensorCalibrationWindow
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color:  StyleGlobalConsts.getBackgroundSecondaryColor()
    onFocusChanged: {
        if(focus){
        tabbarComponent.initialTabView("qrc:/RPAConf/Calibration/Accelerometer/AccelerometerCalibrationWindow.qml")
       // mainWindowWithStackView.navBar.onUpdateNavBarSubTitle(LocalStrings.getLocalTextValue("sensor"))
      }
    }

    SensorComponentController{
        id: controller
    }

    ReadDatabase
    {
        id: readdata
    }
    GenericTabBar{
        id: tabbarComponent
        tabRecHeight : StyleGlobalConsts.getRectHeight() * 0.565
        modelData: [
            { name: "Accelerometer", qmlUri: "qrc:/RPAConf/Calibration/Accelerometer/AccelerometerCalibrationWindow.qml"},
            { name: "Compass", qmlUri: "qrc:/RPAConf/Calibration/Compass/AvilabelCompassWindow.qml"},
            { name: "Level Horizon", qmlUri: "qrc:/RPAConf/Calibration/Level/LevelCalSetup.qml"},
            { name: "Pressure", qmlUri: "qrc:/RPAConf/Calibration/Pressure/PressureCalliSetup.qml"},
            { name: "Flow", qmlUri: "qrc:/RPAConf/Calibration/Flow/FlowSettings.qml"}
        ]
        onValChanged: {
            if (tabbarComponent.selectedIndex === 0) {
                tabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() * 0.565
            }
            else if (tabbarComponent.selectedIndex === 1) {
                tabbarComponent.tabRecHeight =  StyleGlobalConsts.getRectHeight() * 1.07
            }
            else if(tabbarComponent.selectedIndex === 2){
                tabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() * 0.57
            }
            else if(tabbarComponent.selectedIndex === 3){
                tabbarComponent.tabRecHeight =  StyleGlobalConsts.getRectHeight() * 0.57
            }
            else if(tabbarComponent.selectedIndex === 4){
                tabbarComponent.tabRecHeight =  StyleGlobalConsts.getRectHeight() * 0.565
            }           

        }
    }
}
