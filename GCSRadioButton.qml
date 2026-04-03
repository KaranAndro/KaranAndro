import QtQuick 2.3
import StyleGlobalConstsLib 1.0
import QtQuick.Controls 1.2
import QtQuick.Controls.Styles 1.4

RadioButton {
    style: RadioButtonStyle {
        indicator: Rectangle {
            implicitWidth: 16
            implicitHeight: 16
            radius: 9
            border.color: control.activeFocus ? StyleGlobalConsts.getThemeColor() : StyleGlobalConsts.getTextSecondaryColor()
            border.width: 1
            Rectangle {
                anchors.fill: parent
                visible: control.checked
                color: StyleGlobalConsts.getThemeColor()
                radius: 9
                anchors.margins: 4
            }
        }
    }
}
