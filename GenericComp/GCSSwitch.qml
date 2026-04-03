import QtQuick 2.12
import QtQuick.Controls 2.12

import StyleGlobalConstsLib 1.0

Switch {
    id: control
    indicator: Rectangle {
        id: indiRect
        implicitWidth: StyleGlobalConsts.getSwitchWidth() * 1.1
        implicitHeight: StyleGlobalConsts.getSwitchHeight() * 1.1
        x: control.leftPadding
        y: parent.height / 2 - height / 2
        radius: StyleGlobalConsts.getSwitchRadius()
        color: control.checked ? StyleGlobalConsts.getThemeColor() : StyleGlobalConsts.getGenericComponentColor()
        border.color: control.checked ? StyleGlobalConsts.getThemeColor() : StyleGlobalConsts.getTransparentColor()
        border.width: 1.2
        Rectangle {
            x: control.checked ? parent.width - width : 0
            anchors.verticalCenter: indiRect.verticalCenter
            width: StyleGlobalConsts.getSwitchHeight()
            height: StyleGlobalConsts.getSwitchHeight()
            radius: 20
            anchors.leftMargin: 0.1
            color: control.down ? StyleGlobalConsts.getTextSecondaryColor() : StyleGlobalConsts.whiteColor()
            border.color: control.checked ? (control.down ? StyleGlobalConsts.getThemeColor() : StyleGlobalConsts.getThemeColor()) : StyleGlobalConsts.getTextSecondaryColor()
        }
    }
}
