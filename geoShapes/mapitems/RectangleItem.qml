import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Controls 2.4
import QtLocation 5.14

import QtPositioning 5.5
import StyleGlobalConstsLib 1.0

MapRectangle {
    color:StyleGlobalConsts.getMapPolygonColor()
    border.color: StyleGlobalConsts.getMapPolygonBrdrColor()
    border.width: 2
    smooth: true
    opacity: 0.75
    autoFadeIn: false

    function setGeometry(anchorCoordinate) {
        topLeft = anchorCoordinate
    }

    function addGeometry(newCoordinate, changeLast){
        bottomRight = newCoordinate
        return true //finished
    }

    function finishAddGeometry(){
    }
}
