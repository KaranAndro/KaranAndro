import QtQuick 2.12
import QtQuick.Controls 2.4
import QtQuick.Layouts 1.3
import QtGraphicalEffects 1.12

import StyleGlobalConstsLib 1.0

Column {
    id: genericContextMenu
    property string menuText: ""
    property string menuTextColor: StyleGlobalConsts.getTextSecondaryColor()
    property var menuItems: []
    property string imgSrc : ""
    property double contextMenuRadius
    property double contextMenuWidth
    property double contextMenuHeight
    property double contextMenuItemHeight
    property double contextRadius
    property real contextMenuBorder: 0
    property string contextMenuBorderColor
    property bool contextMenuHoverEnable: true
    property var leftMargin
    property real selectedIndex: 0
    property string selectedText: ""
    signal menuItemClicked(string menuItem)
    signal itemOpened(string menuItem)
    property bool textalign
    Menu {
        id: contextMenu
        width: contextMenuWidth
        height:contextMenuHeight
        clip: true
        anchors.centerIn: parent
        spacing: 0
        background: Rectangle{
            id : menuBackRect
            height : parent.height
            width : parent.width*1.02
            radius : contextMenuRadius
            anchors.centerIn: parent
            color:StyleGlobalConsts.getBackgroundPrimaryColor()
        }

        Repeater {
            model: menuItems
            delegate:MenuItem {
                id : menuItem
                height: contextMenuItemHeight
                background: Rectangle{
                    width:contextMenuWidth
                    height: contextMenuItemHeight
                    radius: contextMenuRadius
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                }

                Rectangle{
                    id: texBackRect
                    height: menuItem.height
                    width: menuItem.width
                    anchors.centerIn: parent
                    radius:contextMenuRadius
                    border.color:StyleGlobalConsts.getTextPrimaryColor()
                    border.width: 0
                    color:  StyleGlobalConsts.getBackgroundPrimaryColor()
                    Text {
                        id :data
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: leftMargin
                        text: modelData
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        font.weight: "DemiBold"
                    }
                }
                hoverEnabled: {
                    genericContextMenu.contextMenuHoverEnable
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        selectedIndex = index
                        selectedText = data.text
                        genericContextMenu.menuItemClicked(modelData)
                        texBackRect.color = StyleGlobalConsts.getBackgroundPrimaryColor()

                    }
                    hoverEnabled: {
                        genericContextMenu.contextMenuHoverEnable
                        texBackRect.color = StyleGlobalConsts.getBackgroundPrimaryColor()
                        data.color = StyleGlobalConsts.getTextPrimaryColor()
                    }
                    onEntered: {
                        texBackRect.color = StyleGlobalConsts.getThemeColor()
                        data.color = StyleGlobalConsts.getButtonTextColor()
                    }
                    onExited: {
                        texBackRect.color =StyleGlobalConsts.getBackgroundPrimaryColor()
                        data.color = StyleGlobalConsts.getTextPrimaryColor()
                    }
                }
                onTriggered: genericContextMenu.menuItemClicked(modelData)
            }
        }

        onClosed: {
            genericContextMenu.visible = false
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: contextMenu.enabled && genericContextMenu.contextMenuHoverEnable
        onClicked: {
            genericContextMenu.close()
        }
        onEntered: {
            if (contextMenu.enabled) {
                contextMenu.open()
            }
        }
    }
    onMenuItemClicked: {
        genericContextMenu.itemOpened(menuItem)
    }
    function open(x, y) {
        genericContextMenu.x = x
        genericContextMenu.y = y
        genericContextMenu.visible = true
        contextMenu.open()
    }

    function openContext() {
        genericContextMenu.visible = true
        contextMenu.open()
    }

    function close() {
        genericContextMenu.visible = false
        contextMenu.close()
    }
}
