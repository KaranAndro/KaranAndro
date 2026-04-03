import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import ReadDatabaseLib 1.0
import ParachuteSetupLib 1.0
import MainWindowGlobalContextLib 1.0
import "../../GenericComp"
import "../../"

Rectangle {
    id: safetyItem
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundSecondaryColor()

    ReadDatabase
    {
        id: readdata
    }

    onFocusChanged: {
        if(focus){
            tabbarComponent.initialTabView("qrc:/RPAConf/Safety/Battery/BatteryFailsafe.qml")
            // mainWindowWithStackView.navBar.onUpdateNavBarSubTitle(LocalStrings.getLocalTextValue("safety"))
        }
    }

    GenericTabBar {
        id: tabbarComponent
        tabRecHeight: StyleGlobalConsts.getRectHeight() * 0.91
        tabTextLeftMargin: tabWidth * 0.19
        tabWidth: (tabRecWeight / 7)
        modelData: [{name: LocalStrings.getLocalTextValue("bat"),qmlUri:"qrc:/RPAConf/Safety/Battery/BatteryFailsafe.qml"},
            {name:LocalStrings.getLocalTextValue("rtl"),qmlUri:"qrc:/RPAConf/Safety/RTL/ReturnToLaunch.qml"},
            {name:LocalStrings.getLocalTextValue("geofence"),qmlUri:"qrc:/RPAConf/Safety/Geofence/GeoFence.qml"},
            {name:LocalStrings.getLocalTextValue("armingChecks"),qmlUri:"qrc:/RPAConf/Safety/Arming/ArmingChecks.qml"},
            {name:LocalStrings.getLocalTextValue("terrainLabel"),qmlUri:"qrc:/RPAConf/Safety/Terrain/TerrainSettings.qml"},
            {name:LocalStrings.getLocalTextValue("speed"),qmlUri:"qrc:/RPAConf/Safety/SpeedCriticalSettings/SpeedCriticalSettings.qml"},
            {name:LocalStrings.getLocalTextValue("safetySwitch"),qmlUri:"qrc:/RPAConf/Safety/SafetySwitch/SafetySwitch.qml"}]

        onValChanged: {
            if(tabbarComponent.selectedIndex === 0){
                tabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() * 0.91
            }
            else if(tabbarComponent.selectedIndex === 1){
                tabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() * 0.8
            }
            else if(tabbarComponent.selectedIndex === 2){
                tabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() * 0.8
            }
            else if (tabbarComponent.selectedIndex === 3) {
                tabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight()  * 0.8
            }
            else if (tabbarComponent.selectedIndex === 4) {
                tabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() * 0.62
            }
            else if (tabbarComponent.selectedIndex === 5) {
                tabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() * 0.42
            }
            else if (tabbarComponent.selectedIndex === 6) {
                tabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() * 0.61
            }
            else{
                tabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() * 0.91
            }
        }
    }
}
