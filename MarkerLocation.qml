import QtQuick 2.12
import QtQuick.Window 2.2
import QtQuick.Controls 2.5
import QtQuick.Controls.Styles 1.4
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12

import UIUpdaterLib 1.0
import SettingsHandlerLib 1.0
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import MissionStatisticsLib 1.0
import VerticalPlanGenerationLib 1.0
import MissionHelperLib 1.0
import VehicleTypeManagerLib 1.0

Component{
    id: mapMarker
    MapQuickItem
    {
        id: locationmarker
        coordinate: QtPositioning.coordinate(model.latitude,model.longitude);
        property int modelIndex: index
        property int indexName: modelIndex + 1
        anchorPoint.x: locImg.width/2
        anchorPoint.y: locImg.height/2
        sourceItem:Image{
            id: locImg
            source: "qrc:/Assets/locmarker.png"
            width: 24
            height: 24
        }
        MouseArea{
            anchors.fill:locationmarker
            hoverEnabled: true
            onPressed: {
                markerTooltip.visible=true
            }

        }
        ToolTip {
            id: markerTooltip
            visible: true
            width: StyleGlobalConsts.windowWidth()*0.1
            height:StyleGlobalConsts.windowHeight()*0.085
            x: locImg.x-60
            y: locImg.height
            enabled: true
            Text {
                id: lattext
                text: LocalStrings.getLocalTextValue("markerLat") + locationmarker.coordinate.latitude.toFixed(8)
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.bottom: longtext.top
                anchors.bottomMargin: parent.width*0.04
                anchors.left: parent.left
                anchors.leftMargin: parent.height*0.1
                wrapMode: Text.WordWrap
            }

            Text {
                id: longtext
                text:LocalStrings.getLocalTextValue("markerLng")+ locationmarker.coordinate.longitude.toFixed(8)
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.height*0.1
                wrapMode: Text.WordWrap
            }

            Text {
                id: htmtext
                text:LocalStrings.getLocalTextValue("markerLngHDist")+QtPositioning.coordinate(locationmarker.coordinate.latitude,
                                                            locationmarker.coordinate.longitude).distanceTo(QtPositioning.coordinate(SettingsHandler.getHomeLatitude(),
                                                                                                                                     SettingsHandler.getHomeLongitude())).toFixed(4) + " m"
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.top: longtext.bottom
                anchors.topMargin: parent.width*0.04
                anchors.left: parent.left
                anchors.leftMargin: parent.height*0.1
                wrapMode: Text.WordWrap
            }

            background: Rectangle {
                id: camWidgMenubackrec
                anchors.fill: parent
                border.color: StyleGlobalConsts.getTextPrimaryColor()
                color: StyleGlobalConsts.getBlackTransparentColor()
                radius: StyleGlobalConsts.getDropshadowRadius()
                clip: true

                Rectangle{
                    id:copyImgrec
                    width:parent.height*0.15
                    height: parent.height*0.15
                    anchors.top: parent.top
                    anchors.topMargin: parent.height*0.13
                    anchors.right:parent.right
                    anchors.rightMargin: parent.width*0.04
                    color: StyleGlobalConsts.getTransparentColor()
                    z:1
                    Image{
                        id:copyImage
                        source: "qrc:/Assets/HellaGCSTheme/Copy.png"
                        width: parent.width
                        height: parent.height
                        fillMode: Image.PreserveAspectFit
                        MouseArea{
                            anchors.fill:parent
                            onPressed: {
                                copyImage.opacity=0.6
                                MissionHelper.setTextToClipboard(lattext.text+" "+longtext.text+" "+htmtext.text);
                            }
                            onReleased: {
                                copyImage.opacity=0.9
                            }
                        }
                    }
                }
            }
        }
    }
}


