import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12

import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import MainWindowGlobalContextLib 1.0
import GCSLogsLib 1.0
import "qrc:/../Weather"


Rectangle {
    id: genSettingsWindow
    objectName: LocalStrings.getLocalTextValue("themegenSettings")
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color:
        StyleGlobalConsts.getBackgroundPrimaryColor()
    property string t: LocalStrings.getLocalTextValue("themeGnrlSetng")

    function loadUserProfile(){
        systemPasswordButton.visible = false
        userprofileLoader.visible = false
        systemPasswordLabel.visible = false
        auralSettingsLink.anchors.top = generalSettingsLabel.bottom
        auralSettingsButton.anchors.top = generalSettingsLabel.bottom
        auralSettingsLabel.anchors.top = generalSettingsLabel.bottom
        auralSettingsButton.anchors.topMargin= (settingsMainWindow.width/12)*0.4
    }



    onFocusChanged: {
        if(focus)
        {
            focusOnGeneralSettings()
            mainWindowWithStackView.navBar.onUpdateNavBar(objectName, LocalStrings.getLocalTextValue("navbarGenSettingsTitle"))
        }
    }

    Rectangle{
        id: settingsMainWindow
        width: genSettingsWindow.width
        height: genSettingsWindow.height
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        Rectangle{
            id: navBar
            width: mainWindowWithStackView.navBar.width
            height: mainWindowWithStackView.navBar.height
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
        }

        Rectangle{
            id: genSetComponentWindow
            width: settingsMainWindow.width * 0.20
            height: settingsMainWindow.height * 0.8
            anchors.top: navBar.bottom
            anchors.topMargin: settingsMainWindow.height * 0.045
            anchors.left: settingsMainWindow.left
            anchors.leftMargin: settingsMainWindow.height * 0.01
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            StackView {
                id: stack
            }

            Rectangle{
                id:sidePanelRec
                height:parent.height*1.3
                width:parent.width*0.82
                color:StyleGlobalConsts.getBackgroundPrimaryColor()

                RoundButton{
                    id: generalSettingsButton
                    width:  StyleGlobalConsts.windowHeight() * 0.02
                    height: StyleGlobalConsts.windowHeight() * 0.02
                    radius: StyleGlobalConsts.windowHeight() * 0.025
                    anchors.left: sidePanelRec.left
                    anchors.leftMargin: settingsMainWindow.width * 0.016
                    anchors.top: sidePanelRec.top
                    anchors.topMargin: settingsMainWindow.width * 0.023
                    palette {
                        button: StyleGlobalConsts.getTextSecondaryColor()
                    }
                    onClicked: {
                        focusOnGeneralSettings()
                    }
                }

                Label{
                    id: generalSettingsLabel
                    anchors.left: generalSettingsButton.right
                    anchors.leftMargin: settingsMainWindow.width * 0.005
                    anchors.verticalCenter: generalSettingsButton.verticalCenter
                    text: LocalStrings.getLocalTextValue("unitSetting")
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                    font.weight: "Bold"
                    color: StyleGlobalConsts.whiteColor()

                    MouseArea{
                        id : generalSettingsLabelMousearea
                        width: parent.width
                        height: parent.height
                        onClicked: {
                            focusOnGeneralSettings()
                        }
                    }
                }

            }

        }
    }

    function focusOnGeneralSettings()
    {
        stack.push (Qt.resolvedUrl("qrc:/GeneralSettings.qml"))
        generalSettingsButton.palette.button = StyleGlobalConsts.getThemeColor()
    }


}
