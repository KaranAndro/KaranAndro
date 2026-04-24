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

import SettingsHandlerLib 1.0
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0

Component{
    id: mapIndexMarker
    MapQuickItem
    {
        id: indexItem
        coordinate: QtPositioning.coordinate(model.rallyLatitude,model.rallyLongitude);
        property real factor: 1
        property string indexName: index + 1
        visible: true
        anchorPoint.x: indexRectangle.width/2
        anchorPoint.y: indexRectangle.height/2
        sourceItem:
            Rectangle{
            id: indexRectangle
            height: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
            width: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
            radius: Qt.platform.os == "android" ? StyleGlobalConsts.windowHeight() * 0.032 : StyleGlobalConsts.windowHeight() * 0.025
            color: StyleGlobalConsts.getRallyDelegteClr()
            border.color: StyleGlobalConsts.getTransparentcolor()
            border.width: 3
            onXChanged: {
                indexItem.x += x
            }
            onYChanged: {
                indexItem.y += y
            }
            Text {
                text: indexName
                anchors.verticalCenter: indexRectangle.verticalCenter
                anchors.horizontalCenter: indexRectangle.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.bold: true
                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                color: StyleGlobalConsts.getTransparentcolor()
                MouseArea {
                    id : waypointsDelegateMouseArea
                    drag.target: {
                        if(rallySwitchStatus === true){
                            indexItem
                        }
                    }
                    cursorShape: waypointsDelegateMouseArea.drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    anchors.fill: parent
                    propagateComposedEvents : true
                    preventStealing : true
                    hoverEnabled: true
                    onPressed: {
                        if (rallySwitchStatus === true){
                            rallyPointIndex = indexName - 1
                            indexRectangle.color = StyleGlobalConsts.getGenericTextMapActivColor()
                        }
                    }
                    onClicked: {
                        if (rallySwitchStatus === true){
                            rallyPointIndex = indexName - 1
                        }
                    }
                    onReleased: {
                        if (rallySwitchStatus === true){
                            indexRectangle.color = StyleGlobalConsts.getRallyDelegteClr()
                        }
                    }
                }
            }
        }


        onCoordinateChanged: {
            if(getCurrentViewName() === LocalStrings.getLocalTextValue("navbarFLyViewTitle") && rallySwitchStatus === true){
                var cordinate =  QtPositioning.coordinate(coordinate.latitude,coordinate.longitude);
                var alt = SettingsHandler.getFlightAltitude();
                RallyPoint.refreshRallyPointModule(cordinate, alt, index, "Rally")
            }
        }
    }
}
