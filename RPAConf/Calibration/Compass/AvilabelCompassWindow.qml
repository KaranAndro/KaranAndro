import QtQuick 2.0
import QtQuick.Controls 2.5
import StyleGlobalConstsLib 1.0
import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Dialogs 1.2
import QtGraphicalEffects 1.12
import "../../../GenericComp"
import "../../"
import LocalStringsLib 1.0

Rectangle {
    id: availabelSelectionItem
    width: StyleGlobalConsts.getRectWidth() * 1.4
    height: StyleGlobalConsts.getRectHeight() * 1.05
    color: StyleGlobalConsts.getBackgroundPrimaryColor()

    property string currentCompassString: LocalStrings.getLocalTextValue("availableCompass")

    function refresh(){
        calibrateValRect.getparameters()
    }


    Rectangle{
        id: calibrateRect
        visible: true
        width: parent.width * 1.4
        height: parent.height * 1
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        CompassSelectionWindow{
            id: calibrateValRect
            visible: true
            width: StyleGlobalConsts.getRectWidth() * 1.4
            height:  StyleGlobalConsts.getRectHeight() * 1
            anchors.top: parent.top
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            z:1
        }
    }
}
