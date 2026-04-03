import QtQuick 2.0
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.2

import SettingsHandlerLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import GCSLogsLib 1.0
import "GenericComp"

Rectangle {
    id: generalSettingsItem
    objectName: LocalStrings.getLocalTextValue("generalSettings")
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    property string t: LocalStrings.getLocalTextValue("generalSettings")

    onFocusChanged: {
        SettingsHandler.readGeneralSettingsData();
        distanceSelector.currentIndex = SettingsHandler.getDistanceUnit();
        areaSelector.currentIndex = SettingsHandler.getAreaUnit();
        speedSelector.currentIndex = SettingsHandler.getSpeedUnit();
        temperatureSelector.currentIndex = SettingsHandler.getTemperatureUnit();
        updateButton.focus = true
    }

    function refresh() {
        SettingsHandler.readGeneralSettingsData();
        distanceSelector.currentIndex = SettingsHandler.getDistanceUnit();
        areaSelector.currentIndex = SettingsHandler.getAreaUnit();
        speedSelector.currentIndex = SettingsHandler.getSpeedUnit();
        temperatureSelector.currentIndex = SettingsHandler.getTemperatureUnit();
        updateButton.focus = true
    }

    MessageBox{
        id: generalSettingsMessage
        messageDescription: LocalStrings.getLocalTextValue("paramUpdate")
        onOkButtonClickSignal: {
            generalSettingsMessage.hide()
        }
    }

    GenericTabBar {
        id: flightModesRect1
        modelData: [{name:LocalStrings.getLocalTextValue("unitSetting"),qmlUri:""}]
        tabRecHeight: StyleGlobalConsts.getRectHeight() *0.62

        Rectangle{
            id: generalSettingsRect
            width: StyleGlobalConsts.getRectWidth()  * 1.4
            height: StyleGlobalConsts.getRectHeight() *0.528
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.top: flightModesRect1.top
            anchors.topMargin: parent.height *0.11
            anchors.left: parent.left
            anchors.leftMargin: parent.width *0.177

            GenericComboBox {
                id : distanceSelector
                anchors.left: parent.left
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
                anchors.top: parent.top
                anchors.topMargin: parent.width *0.08
                titleText: LocalStrings.getLocalTextValue("distance")
                model: [
                    LocalStrings.getLocalTextValue("meters"),
                    LocalStrings.getLocalTextValue("feets")
                ]
                focus: true
            }

            GenericComboBox {
                id : areaSelector
                anchors.left: distanceSelector.right
                anchors.leftMargin: parent.width*0.08
                anchors.top: parent.top
                anchors.topMargin: parent.width *0.08
                titleText:LocalStrings.getLocalTextValue("area")
                model:[
                    LocalStrings.getLocalTextValue("sqrfeet"),
                    LocalStrings.getLocalTextValue("sqrMeter"),
                    LocalStrings.getLocalTextValue("sqrKm"),
                ]
            }


            GenericComboBox {
                id : speedSelector
                anchors.left: parent.left
                anchors.leftMargin: StyleGlobalConsts.windowHeight() * 0.07
                anchors.top: distanceSelector.bottom
                anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.07
                titleText:LocalStrings.getLocalTextValue("speed")
                model:
                    [
                    LocalStrings.getLocalTextValue("mpers"),
                    LocalStrings.getLocalTextValue("feetpersec"),
                    LocalStrings.getLocalTextValue("milesperhour"),
                    LocalStrings.getLocalTextValue("kmperhour"),
                    LocalStrings.getLocalTextValue("knots")
                ]
            }


            GenericComboBox {
                id : temperatureSelector
                anchors.left: speedSelector.right
                anchors.leftMargin: parent.width*0.08
                anchors.top: areaSelector.bottom
                anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.07
                titleText: LocalStrings.getLocalTextValue("tem")
                model: [
                    LocalStrings.getLocalTextValue("celsi"),
                    LocalStrings.getLocalTextValue("fahr")
                ]
            }



            GenericRoundButton{
                id: updateButton
                anchors.bottom: parent.bottom
                anchors.bottomMargin: StyleGlobalConsts.windowHeight() * 0.05//25
                anchors.right: parent.right
                anchors.rightMargin: parent.width * 0.05
                isActive: true
                textBtn: LocalStrings.getLocalTextValue("update")
                onClicked: {
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("updtBtClk"))
                    SettingsHandler.saveGeneralSettingsData(distanceSelector.currentText,
                                                            areaSelector.currentText,
                                                            speedSelector.currentText,
                                                            temperatureSelector.currentText)
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("uptParMtrs")+" "
                              +LocalStrings.getLocalTextValue("distance")+" : "+distanceSelector.currentText+" "
                              + LocalStrings.getLocalTextValue("area")+" : "+areaSelector.currentText+" "
                              +LocalStrings.getLocalTextValue("speed")+" : "+speedSelector.currentText+" "
                              +LocalStrings.getLocalTextValue("tem")+" : "+temperatureSelector.currentText)
                    SettingsHandler.readGeneralSettingsData()
                    generalSettingsMessage.open()
                    GCSLogs.i(t,LocalStrings.getLocalTextValue("paramUpdate"))
                }
            }
        }
    }
}
