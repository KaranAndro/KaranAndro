import QtQuick 5.14
import QtLocation 5.14

import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0

MapPolyline {
    line.color: StyleGlobalConsts.getMapPolygonBrdrColor()
    line.width: 2
    opacity: 0.75
    smooth: true
    autoFadeIn: false

    property string geojsonType: LocalStrings.getLocalTextValue("polylin")

    function setGeometry(anchorCoordinate){
        addCoordinate(anchorCoordinate)
    }

    function addGeometry(newCoordinate, changeLast){
        if (changeLast)
            replaceCoordinate(pathLength()-1, newCoordinate)
        else
            addCoordinate(newCoordinate)
        return false
    }

    function finishAddGeometry(){
        removeCoordinate(pathLength()-1)
    }
}
