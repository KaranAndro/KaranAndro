import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.14
import QtPositioning 5.5

import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0

MapPolygon {
    color: StyleGlobalConsts.getMapPolygonColor()
    border.color: StyleGlobalConsts.getMapPolygonBrdrColor()
    border.width: 2
    smooth: true
    opacity: 0.75
    autoFadeIn: false

    property string geojsonType:LocalStrings.getLocalTextValue("poly")

    function setGeometry(anchorCoordinate){
        addCoordinate(anchorCoordinate)
    }

    function addGeometry(newCoordinate, changeLast){
        if (changeLast && path.length > 0)
            removeCoordinate(path[path.length-1])
        addCoordinate(newCoordinate)
        return false
    }

    function finishAddGeometry(){
        if (path.length > 0)
            removeCoordinate(path[path.length-1])
    }
}
