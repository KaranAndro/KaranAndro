import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtGraphicalEffects 1.12
import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import UserManagementHandlerLib 1.0
import "../GenericComp"
import "../"
import GCSLogsLib 1.0

Rectangle {
    id: settingsWindow
    objectName: LocalStrings.getLocalTextValue("navbarMapManagerTitle")
    visible: true
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    color: StyleGlobalConsts.getBackgroundSecondaryColor()
    property int selectedIndex: 0

    property real buttonHW : Qt.platform.os == "android" ? height * 0.038 : height * 0.025
    property real startViewOptionCount: 10
    property double rowSpacing: 0
    property string t:"MapManager"
    property double tabRecRadius: 8
    property double tabWidth: Math.max(100, tabbarRow.width / 4)

    property var modelData: [
        {name:LocalStrings.getLocalTextValue("rastrMaps"), qmlUri:"../MissionManager/Mission/MapPlugin/MapSelection.qml", handlr: false, isVisible : true, isActive : true},
        {name:LocalStrings.getLocalTextValue("vectrMaps"), qmlUri:"../MissionManager/Mission/MapPlugin/MapSelection.qml", handlr: false, isVisible : true, isActive : true},
        {name:"Offline Maps", qmlUri:"AreaList.qml", handlr: false, isVisible : true, isActive : true},
        {name:"No Flyzone List", qmlUri:"../OfflineMaps/NoflyViewDisplay.qml", handlr: false, isVisible : false, isActive : true}
    ]

    function updateNoFlyzoneVisibility() {
        var isAdmin = UserManagementHandler.getLoginUserRole() === LocalStrings.getLocalTextValue("admin");

        for (var i = 0; i < modelData.length; i++) {
            if (modelData[i].name === "No Flyzone List") {
                modelData[i].isVisible = isAdmin;
                break;
            }
        }
        repeatActions.model = modelData;
    }

    signal valChanged()
    property string  view: ""
    signal sendPushMyserial()

    onFocusChanged: {
        if(focus)
        {
            updateNoFlyzoneVisibility()

            mainWindowWithStackView.navBar.onUpdateNavBar(objectName, LocalStrings.getLocalTextValue("navbarMapManagerTitle"))
            mapmanagerStackView.clear()
            if(mapmanagerStackView.depth)
            {
                mapmanagerStackView.pop(null)
            }
            var page = mapmanagerStackView.push (Qt.resolvedUrl("../MissionManager/Mission/MapPlugin/MapSelection.qml"))
            page.setParam(LocalStrings.getLocalTextValue("rastrMaps"))
            selectedIndex = 0
        }
    }

    Rectangle {
        id: settingsMainWindow
        width: parent.width * 0.867
        height: parent.height * 0.85
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom

        Rectangle {
            id: tabbarRect
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            height: StyleGlobalConsts.windowHeight() * 0.0445
            color: StyleGlobalConsts.getBackgroundNavbarColor()
            Row {
                id: tabbarRow
                spacing: rowSpacing
                anchors.fill: parent
                Repeater {
                    id: repeatActions
                    model: modelData
                    anchors.verticalCenter: parent.verticalCenter
                    delegate: Rectangle {
                        id: tabButn
                        visible: modelData.isVisible
                        width: tabWidth
                        height: tabbarRow.height
                        radius: tabRecRadius
                        color: StyleGlobalConsts.getBackgroundNavbarColor()
                        Text {
                            id: name1
                            anchors.centerIn: parent
                            text: modelData.name
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                            color: index === selectedIndex ? StyleGlobalConsts.getTabbarSelectedTxtColor() : StyleGlobalConsts.getTextSecondaryColor()
                        }
                        GCSSeperator {
                            id: tabSep
                            anchors.bottom: parent.bottom
                            opacity:1.0
                            width: tabButn.width
                            height: 2.5
                            color: index === selectedIndex ? StyleGlobalConsts.getTabbarSelectionColor() : StyleGlobalConsts.getTransparentColor()
                        }
                        MouseArea {
                            anchors.fill: parent
                            property var actionHdlr: modelData.handlr
                            onClicked: {
                                selectedIndex = index
                                mapmanagerStackView.pop(StackView.Immediate)
                                if(actionHdlr === false) {
                                    var page = mapmanagerStackView.push(Qt.resolvedUrl(modelData.qmlUri))
                                    page.setParam(modelData.name)
                                } else {
                                    handleAction(modelData.name)
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: stackViewRect
            anchors.top: tabbarRect.bottom
            width: settingsMainWindow.width
            height: settingsMainWindow.height * 0.88
            color: StyleGlobalConsts.getTransparentColor()
            StackView {
                id: mapmanagerStackView
                initialItem: view
                Component {
                    id: view
                    MouseArea {
                        onClicked: mapmanagerStackView.push(view)
                    }
                }
            }
        }
    }

    function handleAction(name) {
        mapmanagerStackView.pop(StackView.Immediate)
        if(name === "Offline Maps") {
            mapManagerList.show()
        }
    }
}
