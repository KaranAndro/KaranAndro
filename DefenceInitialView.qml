import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12
import QtQuick 2.0
import QtQuick.Dialogs 1.3
import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Dialogs 1.2

import UIUpdaterLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import SettingsHandlerLib 1.0
import MissionStatisticsLib 1.0
import UserManagementHandlerLib 1.0
import "./MissionManager/Mission/MapPlugin"
import "./GenericComp"
import "./MissionManager/Mission/MissionType"
import "./MissionManager"
import "./UserManagmentModule"


Rectangle {
    id : defenceInitialView
    objectName:qsTr(LocalStrings.getLocalTextValue("defenceInitialView"))
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    visible: true
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    signal sendPushNext()
    property int indexNew: 0

    property double homeLatitude : 0;
    property double homeLongitude : 0;
    property double homeAltitude : 0;
    property double aeroMaplat :aeroGCSMap.center.latitude
    property double aeroMaplon :aeroGCSMap.center.longitude
    property string placeholderText: LocalStrings.getLocalTextValue("searchLoc")

    UserLogin{
        id: userLogin
    }
    AddNewUser{
        id : addNewUser
    }

    onFocusChanged: {
        if(focus)
        {
            if(!UserManagementHandler.getGCSLoginFlag()){
                //userLogin.loadLogIn()
                addNewUser.loadNewUser()
                UserManagementHandler.setGCSLoginFlag(true)
            }
            mainWindowWithStackView.navBar.onUpdateNavBar(objectName, "Home")
            if(UIUpdater.getGPSLatitudeValue() === 00 || UIUpdater.getGPSLongitudeValue() === 00)
            {
                SettingsHandler.setHomeLatLongAlt(homeLatitude,homeLongitude,homeAltitude)
                aeroGCSMap.center =  QtPositioning.coordinate(19.9488493,73.8665468)
                homeLatitude = 19.9488493
                homeLongitude = 73.8665468
                homeAltitude = 580
            }
            else{
                aeroGCSMap.center =  QtPositioning.coordinate(UIUpdater.getGPSLatitudeValue(),UIUpdater.getGPSLongitudeValue())
                SettingsHandler.setHomeLatLongAlt(UIUpdater.getGPSLatitudeValue(),UIUpdater.getGPSLongitudeValue(),UIUpdater.getGPSAltitudeValue())
            }
        }
    }

    AeroGCSMapPlugins{
        id: aeroGCSMapPlugins
    }

    AeroGCSMap {
        id: aeroGCSMap
        anchors.fill: defenceInitialView
        anchors.centerIn: defenceInitialView
        plugin: aeroGCSMapPlugins.myMapsPlugin
        activeMapType: supportedMapTypes[supportedMapTypes.lenght-1]
        zoomLevel:19
        onMapReadyChanged: {
            for (var k = 0; k < aeroGCSMap.supportedMapTypes.length; k++) {
                if ("Google Satellite" === aeroGCSMap.supportedMapTypes[k].name) {
                    aeroGCSMap.activeMapType = aeroGCSMap.supportedMapTypes[k]
                    return
                }
            }
        }
    }
}
