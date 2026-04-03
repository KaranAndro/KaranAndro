import QtQuick 2.12
import QtQuick.Window 2.2
import QtQuick.Controls 2.5
import QtQuick.Controls.Styles 1.4
import QtQuick.Layouts 1.1
import Qt.labs.calendar 1.0
import QtLocation 5.6
import QtPositioning 5.5
import QtGraphicalEffects 1.12

import VehicleTypeManagerLib 1.0
import StyleGlobalConstsLib 1.0


Component{
    id: mapCircleComp
    MapCircle {
        id: mapCircle

        property var mapCenterCoord: mapCircle.center
        property double circleRadius: mapCircle.radius

        center {
            latitude: model.latitude
            longitude: model.longitude
        }
        radius: VehicleTypeManager.getWPRadius()
        border.width: 3.5
        border.color:StyleGlobalConsts.getGenericTextMapBoxColor()
        opacity: 0.7
    }
}
