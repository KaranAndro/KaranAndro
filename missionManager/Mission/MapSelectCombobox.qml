import QtQuick 2.12
import QtQuick.Window 2.12
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQml 2.2
import QtQuick.Dialogs 1.3
import Qt.labs.platform 1.0
import QtQuick.Dialogs 1.2
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick.Dialogs 1.1
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import SettingsHandlerLib 1.0
import TileServerHelperLib 1.0
import GCSLogsLib 1.0
import FileHandlerLib 1.0
import "../../GenericComp"
import "../../"

Dialog {
        id:mapselectionDialog
        modal: true
        focus: true
        visible: false
        parent: ApplicationWindow.overlay
        closePolicy:Dialog.NoAutoClose
        width:StyleGlobalConsts.windowWidth()
        height:StyleGlobalConsts.windowHeight()
        anchors.centerIn:parent
        background: Rectangle{
            anchors.fill: parent
            color: StyleGlobalConsts.getTransparentColor()
        }

    property var mapTypeModel: []
    property bool baseMapFlag: false
    property bool vectorMapFlag: false
    property bool rasterMapFlag: false
    property string t: LocalStrings.getLocalTextValue("mpSlctCombx")


        FileListModel {
            id: fileModel
            property int checkedItemCount: 0
        }

    function saveComboBoxSelections() {
        SettingsHandler.setSavedComboBox("rasterIndex", rasterMapCombo.currentIndex)
        SettingsHandler.setSavedComboBox("rasterText", rasterMapCombo.currentComboboxText)
        SettingsHandler.setSavedComboBox("vectorIndex", vectorMapCombo.currentIndex)
        SettingsHandler.setSavedComboBox("vectorText", vectorMapCombo.currentComboboxText)
    }

    function loadComboBoxSelections() {
        var savedRasterText = SettingsHandler.getSavedComboBox("rasterText")
        var savedVectorText = SettingsHandler.getSavedComboBox("vectorText")

        setComboBoxSelection(rasterMapCombo, savedRasterText)
        setComboBoxSelection(vectorMapCombo, savedVectorText)
    }

    function setComboBoxSelection(comboBox, savedText) {
        var index = comboBox.model.indexOf(savedText)
        comboBox.currentIndex = (index !== -1) ? index : 0
    }

    onVisibleChanged: {
        if (visible) loadComboBoxSelections()
    }

    Rectangle {
        id: mapselectionDialogRec
        height: StyleGlobalConsts.windowHeight() * 0.34
        width: StyleGlobalConsts.windowWidth() * 0.42
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.138
        anchors.right: parent.right
        anchors.rightMargin: parent.width * 0.017
        color: StyleGlobalConsts.getBackgroundPrimaryColor()
        radius: parent.width * 0.003
        z: 10

        Rectangle {
            id: labelrec
            height: parent.height * 0.125
            width: parent.width * 0.89
            color: StyleGlobalConsts.getBackgroundPrimaryColor()
            anchors.horizontalCenter: parent.horizontalCenter

            Label {
                id: mapselectionDialoLabel
                text: LocalStrings.getLocalTextValue("selcmaptyp")
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.weight: "DemiBold"
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        GCSSeperator {
            id: seperator
            width: parent.width
            anchors.top: labelrec.bottom
        }

        GenericComboBox {
            id: baseMapCombo
            anchors.top: seperator.bottom
            anchors.topMargin: parent.height * 0.165
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.053
            model: ""
            titleText: LocalStrings.getLocalTextValue("bsMap")
            onCurrentIndexChanged: {
                baseMapFlag = true
            }
        }

        GenericComboBox {
            id: rasterMapCombo
            anchors.top: seperator.bottom
            anchors.topMargin: parent.height * 0.165
            anchors.right: parent.right
            anchors.rightMargin: parent.width * 0.053
            titleText: LocalStrings.getLocalTextValue("rstrMap")
            model:""
            onCurrentIndexChanged: {
                rasterMapFlag = true
            }
        }

        GenericComboBox {
            id: vectorMapCombo
            anchors.top: baseMapCombo.bottom
            anchors.topMargin: parent.height * 0.155
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.053
            model: ""
            titleText: LocalStrings.getLocalTextValue("vctrMap")
            onCurrentIndexChanged: {
                vectorMapFlag = true
            }
        }

        Connections {
            target: SettingsHandler
            onSelectedMapsLoaded: {
                rasterMapCombo.model = SettingsHandler.getRasterMaps()
                vectorMapCombo.model = SettingsHandler.getVectorMaps()
            }
        }

        GenericRoundButton {
            id: applyButton
            width: cancelButton.width
            height: cancelButton.height
            anchors.right: parent.right
            anchors.rightMargin: parent.width * 0.053
            anchors.bottom: parent.bottom
            anchors.bottomMargin: parent.height * 0.12
            isActive: true
            textBtn: LocalStrings.getLocalTextValue("apply")
            onClicked: {
                GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("clkAplyBtnMpSlct"))
                if (baseMapFlag === true) {
                    baseMapFlag = false
                    for (var i = 0; i < aeroGCSMap.supportedMapTypes.length; i++) {
                        if (mapTypeModel[baseMapCombo.currentIndex] === aeroGCSMap.supportedMapTypes[i].name) {
                            aeroGCSMap.activeMapType = aeroGCSMap.supportedMapTypes[i]
                        }
                    }
                }
                if (rasterMapFlag === true) {
                    rasterMapFlag = false
                    if (rasterMapCombo.currentComboboxText === LocalStrings.getLocalTextValue("none")) {
                        aeroGCSMap1.visible = false
                        moveAlltoMap()
                    } else {
                         SettingsHandler.updateMapEnabledStatus(rasterMapCombo.currentComboboxText)
                        mapEngineManager.deleteMapTypeSet("CustomURL Custom")
                        aeroGCSMap1.clearData()
                        TileServerHelper.makeApiCall()
                        moveAlltoMap1()
                        aeroGCSMap1.visible = true
                        selectedRasterMap = rasterMapCombo.currentComboboxText;
                    }
                }
                if (vectorMapFlag === true) {
                    vectorMapFlag = false
                    if (vectorMapCombo.currentIndex === 0) {
                        geoJsoner.clear()
                    }
                     SettingsHandler.updateMapEnabledStatus(vectorMapCombo.currentComboboxText)
                    SettingsHandler.getMapPath(vectorMapCombo.currentComboboxText)
                }
                saveComboBoxSelections()
                GCSLogs.i(t, "Base Map: " + mapTypeModel[baseMapCombo.currentIndex] +
                              " Raster Map: " + selectedRasterMap +
                              " Vector Map: " + vectorMapCombo.currentComboboxText)
                mapselectionDialog.close()
            }
        }

        GenericRoundButton {
            id: cancelButton
            anchors.top: applyButton.top
            anchors.right: applyButton.left
            anchors.rightMargin: parent.width * 0.04
            isActive: true
            textBtn: LocalStrings.getLocalTextValue("cancel")
            onClicked: {
                hide()
                GCSLogs.i(t, LocalStrings.getLocalTextValue("clsMpLyr"))
            }
        }
    }

    function show() {
        mapselectionDialog.visible = true
        cancelButton.setActive(false)
        applyButton.setActive(true)
        mapTypeModel = []
        for (var i = 0; i < aeroGCSMap.supportedMapTypes.length; i++) {
            if (aeroGCSMap.supportedMapTypes[i].name !== "CustomURL Custom") {
                mapTypeModel.push(aeroGCSMap.supportedMapTypes[i].name)
            }
        }
        mapTypeModel.sort()
        baseMapCombo.model = mapTypeModel
        for (var k = 0; k < mapTypeModel.length; k++) {
            if (aeroGCSMap.activeMapType.name === mapTypeModel[k]) {
                baseMapCombo.currentIndex = k
                return
            }
        }
    }

    function hide() {
        mapselectionDialog.visible = false
    }
}
