import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12

import StyleGlobalConstsLib 1.0

Item {
    id : aeroGCSMapPlugins
    objectName:qsTr("AeroGCSMapPlugins")
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    visible: true

    property var hereMapPlugin: hereMaps
    property var googleMapPlugin: googleMaps
    property var myMapsPlugin: myMaps

    Plugin{
        id: hereMaps
        name: "here"
        PluginParameter { name: "here.app_id"; value: "oBB4FivcP23m2UZQCj8K" }
        PluginParameter { name: "here.token"; value: "P-D8XRRGeVt0YphUuOImeA" }
    }

    Plugin {
        id: googleMaps
        name: "googlemaps"
        PluginParameter {
            name:"googlemaps.maps.apikey"
            value:"AIzaSyAl4e5Qaf5mYadK_BH3G7721yEcgt_Xcu0"
        }
    }

    Plugin {
        id: myMaps
        name: "mymap"
        PluginParameter {
            name:"googlemaps.maps.apikey"
            value:"AIzaSyAl4e5Qaf5mYadK_BH3G7721yEcgt_Xcu0"
        }
    }

}
