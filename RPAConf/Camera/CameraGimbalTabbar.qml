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
    id: cameraGimbalTab
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color:  StyleGlobalConsts.getBackgroundSecondaryColor()


    SensorComponentController{
        id: controller
    }

    ReadDatabase
    {
        id: readdata
    }

    onFocusChanged: {
        if(focus){
        tab1.initialTabView("qrc:/RPAConf/Camera/CameraSettings.qml")
    }}

    GenericTabBar{
        id:tab1
        anchors.fill: parent
        tabRecHeight : StyleGlobalConsts.getRectHeight()  * 0.72
        modelData: [{name:"Camera Settings",qmlUri:"qrc:/RPAConf/Camera/CameraSettings.qml"},
            {name:"Add Camera",qmlUri:"qrc:/RPAConf/Camera/AddCamera.qml"},
            {name:"Camera Video",qmlUri:"qrc:/RPAConf/Camera/CameraStream.qml"},
            {name:"Gimbal Settings",qmlUri:"qrc:/RPAConf/Camera/GimbalSettings.qml"}
        ]


        onValChanged: {
            if(tab1.selectedIndex === 0) {
                tab1.tabRecHeight = StyleGlobalConsts.getRectHeight() *0.72
            }else if(tab1.selectedIndex === 1){
                tab1.tabRecHeight = StyleGlobalConsts.getRectHeight() *0.54
            }else if(tab1.selectedIndex === 2){
                tab1.tabRecHeight = StyleGlobalConsts.getRectHeight() *0.42
            }else if(tab1.selectedIndex === 3){
                tab1.tabRecHeight = StyleGlobalConsts.getRectHeight() *1.1
            }
        }
    }
}

