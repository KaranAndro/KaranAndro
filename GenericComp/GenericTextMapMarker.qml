import QtQuick 2.12
import QtQuick 2.4
import QtQuick.Window 2.2
import QtQuick.Controls 1.4
import QtQuick.Controls 2.5
import QtQuick.Controls.Styles 1.4
import QtQuick.Layouts 1.1
import Qt.labs.calendar 1.0
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12

import StyleGlobalConstsLib 1.0

MapQuickItem
{
    id: indexItem
    visible: true
    property alias takeEntryptCoordcoordinate : indexItem.coordinate
    property alias mouseArea : waypointsDelegateMouseArea
    property alias text : cordinateText.text
    property string color : "green"
    property string colorActive :  StyleGlobalConsts.getGenericTextMapBoxColor()
    property bool enableDrag: false
    property string changeColor: StyleGlobalConsts.getGenricMapTxtColor()
    property real w: h
    property real h: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.035
    signal coordinateMoving(QtPositioning coordinate)
    signal coordinateMoved()
    signal landAltMarkerSignal()
    signal takeoffEntryPointSignal()
    property real factor: 1
    anchorPoint.x: indexRectangle.width/2
    anchorPoint.y: indexRectangle.height/2
    sourceItem: Rectangle{
        id: indexRectangle
        height: h
        width: w
        radius: h/2
        color : StyleGlobalConsts.getGenericTextMapBoxColor()
        border.color: StyleGlobalConsts.getGenericTextBoxColor()
        border.width:3
        Text {
            id : cordinateText
            text: "H"
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.bold: true
            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
            color: StyleGlobalConsts.getTransparentcolor()
        }
        MouseArea {
            id : waypointsDelegateMouseArea
            enabled: enableDrag
            cursorShape: waypointsDelegateMouseArea.drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            anchors.fill: parent
            propagateComposedEvents : true
            preventStealing : true
            hoverEnabled: true
            drag.target: indexItem
            onPressed: {
                indexRectangle.color = colorActive
            }
            onReleased: {
                indexRectangle.color = color
                coordinateMoved()
            }
        }
    }
    onCoordinateChanged: coordinateMoving(coordinate)
}
