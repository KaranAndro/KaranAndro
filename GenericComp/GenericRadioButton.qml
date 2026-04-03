import QtQuick 2.12
import QtQuick.Controls.Styles 1.4
import QtQuick.Controls 2.12

import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import MainWindowGlobalContextLib 1.0

RadioButton {
    id: control
    property string radioButtonColorChange : ""
    indicator: Rectangle {
        implicitWidth: StyleGlobalConsts.getSwitchHeight() * 0.9
        implicitHeight: StyleGlobalConsts.getSwitchHeight() * 0.9
        radius: StyleGlobalConsts.getSwitchHeight() * 0.9
        x: control.leftPadding
        y: parent.height / 2 - height / 2
        border.color: StyleGlobalConsts.getTabbarSelectionColor()
        border.width: 1
        color:StyleGlobalConsts.getTransparentColor()
        Rectangle {
            implicitWidth: StyleGlobalConsts.getSwitchHeight() * 0.6
            implicitHeight: StyleGlobalConsts.getSwitchHeight() * 0.6
            anchors.centerIn: parent
            visible: control.checked
            color: radioButtonColorChange
            radius: 9
            anchors.margins: 4
        }
    }
}
