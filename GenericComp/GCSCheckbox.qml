import QtQuick 2.14
import QtQuick.Window 2.14
import QtQuick.Controls 2.14
import QtQuick.Controls.Styles 1.1
import QtQuick.Layouts 1.4

import StyleGlobalConstsLib 1.0

CheckBox {
    id: control
    width: StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.25
    height: StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.25
    text: qsTr("CheckBox")
    background: Rectangle{
        height: parent.height
        width: parent.width
        border.color: control.checked ? StyleGlobalConsts.getThemeColor() : StyleGlobalConsts.getButtonBorderColor()
        color: control.checked ? StyleGlobalConsts.getThemeColor() : StyleGlobalConsts.getTransparentColor()
        radius: control.width * 0.02
    }

    indicator: Rectangle {
        id : checkboxRect
        implicitWidth: StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.25
        implicitHeight: StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.25
        anchors.centerIn: parent
        radius: control.width * 0.02
        color: StyleGlobalConsts.getTransparentColor()

        Image {
            id: checkBoxIndicator
            height:  checkboxRect.height
            width: checkboxRect.width * 0.6
            source: "qrc:/assets/tick.png"
            anchors.centerIn: checkboxRect
            fillMode: Image.PreserveAspectFit
            visible: control.checked
        }
    }
    contentItem: Text {
        text:""
        width: 1
    }
}
