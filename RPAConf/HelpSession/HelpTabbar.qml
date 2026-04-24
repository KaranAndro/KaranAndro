import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import "../../GenericComp"
import "../../"

Rectangle {
    id: helpWindow
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    onFocusChanged: {
        if(focus){
            helpTabbarComponent.initialTabView("qrc:/RPAConf/HelpSession/Help.qml")
        }
    }

    GenericTabBar {
        id: helpTabbarComponent
        modelData: [{name:LocalStrings.getLocalTextValue("userManual"),qmlUri:"qrc:/RPAConf/HelpSession/Help.qml"},
            {name:LocalStrings.getLocalTextValue("fAQs"),qmlUri:"qrc:/RPAConf/HelpSession/FAQs.qml"}]

        onValChanged: {
            if(helpTabbarComponent.selectedIndex === 1){
                helpTabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() * 1.07
            }
            else{
                helpTabbarComponent.tabRecHeight = StyleGlobalConsts.getRectHeight() *0.68
            }
        }
    }
}
