import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.6
import QtPositioning 5.5

import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0

MapCircle {
    color: StyleGlobalConsts.getMapPolygonColor()
    border.color: StyleGlobalConsts.getMapPolygonBrdrColor()
    border.width: 2
    smooth: true
    opacity: 0.75
    property string geojsonType: LocalStrings.getLocalTextValue("point")

    function setGeometry(anchorCoordinate) {
        center = anchorCoordinate
    }

    function addGeometry(newCoordinate, changeLast){
        radius = center.distanceTo(newCoordinate)
        return true
    }

    function finishAddGeometry(){
    }
}
