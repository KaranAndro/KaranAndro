import QtQuick 2.12
import QtQuick.Window 2.2
import QtGraphicalEffects 1.12
import QtQuick.Dialogs 1.3
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Dialogs 1.1
import QtLocation 5.6
import QtPositioning 5.5

import AeroMapEngineControllerLib 1.0
import GCSLogsLib 1.0
import UIUpdaterLib 1.0
import GPSUpdateLib 1.0
import NoflyZoneDatabaseLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import NotificationDownloadLib 1.0
import SettingsHandlerLib 1.0

import "../GenericComp"
import "../"

Rectangle {
    id: noFlyWindow
    visible: true
    width: StyleGlobalConsts.windowWidth() * 0.86
    height: StyleGlobalConsts.windowHeight() * 0.85

    property int uptCurrentIndex: -1


    NoflyZoneDatabase{
        id: noflyObj
    }

    onFocusChanged: {
        noflyObj.populateModel();
    }

    function showAddPopup(){
        addPopup.visible=true
        latRec.textBoxText=""
        longRec.textBoxText=""
        radiusRec.textBoxText=""
        addButton.setActive(true)
        cancelButton.setActive(false)
    }

    function showupdatePopup(){
        let selectedZone = noflyObj.noFlyZones[uptCurrentIndex];
        latRec1.textBoxText = selectedZone.latitude;
        longRec1.textBoxText = selectedZone.longitude;
        radiusRec1.textBoxText = selectedZone.radius;
        updateButton.setActive(true);
        uptCancelButton.setActive(false);
        updatePopup.visible = true;
    }

    MessageBox{
        id: incorrectInputMessage
        messageDescription:LocalStrings.getLocalTextValue("invalidInputNF")
        onOkButtonClickSignal: {
            incorrectInputMessage.hide()
        }
    }

    MessageBox{
        id: warningMsg
        messageDescription:LocalStrings.getLocalTextValue("maxNFLimitmsg")
        onOkButtonClickSignal: {
            warningMsg.hide()
        }
    }

    Rectangle {
        id: noFlyWindowMainRect
        width: StyleGlobalConsts.windowWidth() * 0.86
        height: StyleGlobalConsts.windowHeight() * 0.85
        anchors.top: noFlyWindow.top
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        Rectangle {
            id: notificationsWindow
            width: StyleGlobalConsts.windowWidth() * 0.86
            height: StyleGlobalConsts.windowHeight() * 0.85
            anchors.top: noFlyWindowMainRect.top
            color: StyleGlobalConsts.getBackgroundPrimaryColor()

            Label {
                id: nfCountLabel
                visible: true
                text: LocalStrings.getLocalTextValue("ttlNFZone")
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.04
                anchors.top: parent.top
                anchors.topMargin: parent.width * 0.03
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }

            Label {
                id: mapCount
                text: _cacheList.count
                anchors.left: nfCountLabel.right
                anchors.leftMargin: parent.width * 0.005
                anchors.top: parent.top
                anchors.topMargin: parent.width * 0.03
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }

            Rectangle {
                id: renameRec
                width: parent.width * 0.07
                height: StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.477
                anchors.verticalCenter: nfCountLabel.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: parent.width * 0.04
                color: StyleGlobalConsts.getThemeColor()
                radius: 4

                Image {
                    id: addImage
                    width: parent.width * 0.12
                    height: parent.width * 0.12
                    source: "qrc:/assets/AddNewSet.png"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width * 0.12
                }

                Text {
                    id: addText
                    text: LocalStrings.getLocalTextValue("addNew")
                    font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: parent.width * 0.12
                }

                MouseArea {
                    anchors.fill: renameRec
                    onClicked: {
                        if (_cacheList.count < 10) {
                            GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("clkdltbtnMpMgrNFAddBtn"))
                            showAddPopup()
                        } else {
                            warningMsg.open()
                        }
                    }
                    onPressed: {
                        renameRec.opacity = 0.6
                    }
                    onReleased: {
                        renameRec.color = StyleGlobalConsts.getThemeColor()
                        renameRec.opacity = 1.0
                    }
                }
            }

            Dialog{
                id: addPopup
                modal: true
                focus: true
                parent: ApplicationWindow.overlay
                closePolicy:Dialog.NoAutoClose
                width: StyleGlobalConsts.windowWidth()
                height: StyleGlobalConsts.windowHeight()
                background: Rectangle
                {
                    color : StyleGlobalConsts.getTransparentColor()
                    radius: 7
                }

                Rectangle {
                    id: messageBoxRectangle
                    width: parent.width*0.42
                    height: parent.height*0.55
                    anchors.centerIn: parent
                    radius: 7
                    z:1
                    color : StyleGlobalConsts.getBackgroundPrimaryColor()

                    Rectangle{
                        id:topRec
                        width:parent.width
                        height: parent.width*0.05
                        color:StyleGlobalConsts.getTransparentColor()
                        radius: parent.radius

                        Text{
                            id:headinglbl
                            text:LocalStrings.getLocalTextValue("addNNFZ")
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width*0.08
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                            font.weight: "DemiBold"
                            color: StyleGlobalConsts.getTabbarSelectedTxtColor()
                        }
                    }

                    GCSSeperator{
                        id:seprator
                        width:parent.width
                        anchors.top:topRec.bottom
                    }


                    GenericComboBox{
                        id:areaType
                        anchors.top: seprator.bottom
                        anchors.topMargin: parent.height*0.11
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width*0.08
                        titleText:LocalStrings.getLocalTextValue("areaTyp")
                        model: [
                            LocalStrings.getLocalTextValue("circle"),
                            LocalStrings.getLocalTextValue("poly")
                        ]
                        focus: true
                    }

                    GenericComboBox{
                        id:zoneType
                        anchors.verticalCenter: areaType.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: parent.width*0.08
                        titleText:LocalStrings.getLocalTextValue("zoneTyp")
                        model: [
                            LocalStrings.getLocalTextValue("rdZone"),
                            LocalStrings.getLocalTextValue("ylwZone")
                        ]
                        focus: true
                    }

                    GenericRectangle{
                        id:altitudeText
                        anchors.top: areaType.bottom
                        anchors.topMargin: parent.height*0.11
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width*0.08
                        textBoxText: ""
                        textBoxTitle:LocalStrings.getLocalTextValue("mxAlti")
                        textBoxUnit: "cm"
                        maximumLength:12
                    }

                    GenericRectangle{
                        id:radiusRec
                        visible: areaType.currentIndex===0 ? true :false
                        anchors.verticalCenter: altitudeText.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: parent.width*0.08
                        textBoxText: ""
                        textBoxUnit: "km"
                        textBoxTitle:LocalStrings.getLocalTextValue("radius")
                    }

                    GenericRectangle {
                        id: polyPoints
                        visible: areaType.currentIndex === 1
                        anchors.verticalCenter: altitudeText.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: parent.width * 0.08
                        textBoxText: ""
                        textBoxTitle: LocalStrings.getLocalTextValue("Noofpoly")

                        onTextBoxTextChanged: {
                            latLongModel.clear()
                            let count = parseInt(textBoxText)
                            if (!isNaN(count)) {
                                for (let i = 0; i < count; ++i) {
                                    latLongModel.append({ index: i + 1 })
                                }
                            }
                        }
                    }

                    ListModel {
                        id: latLongModel
                    }

                    Rectangle {
                        id: latLongContainer
                        visible: areaType.currentIndex === 1
                        anchors.top: polyPoints.bottom
                        anchors.topMargin: parent.width * 0.01
                        width: parent.width
                        height: parent.height * 0.395
                        color: "transparent"

                        ScrollView {
                            id: scrollView
                            anchors.fill: parent
                            clip: true

                            Column {
                                id: latLongFieldsColumn
                                width: parent.width * 0.82
                                anchors.horizontalCenter: parent.horizontalCenter
                                spacing: parent.width * 0.05
                                anchors.top: parent.top
                                anchors.topMargin: parent.width * 0.06

                                Repeater {
                                    model: latLongModel

                                    Row {
                                        spacing: parent.width * 0.13

                                        GenericRectangle {
                                            textBoxText: ""
                                            textBoxTitle: "Latitude " + (model.index)
                                            maximumLength: 12
                                        }

                                        GenericRectangle {
                                            textBoxText: ""
                                            textBoxTitle: "Longitude " + (model.index)
                                            maximumLength: 12
                                        }
                                    }
                                }

                                // Add spacing at bottom so last item is not clipped
                                Rectangle {
                                    width: 1
                                    height: parent.width * 0.08
                                    color: "transparent"
                                }
                            }
                        }
                    }



                    GenericRectangle{
                        id:latRec
                        visible: areaType.currentIndex === 0
                        anchors.top: radiusRec.bottom
                        anchors.topMargin: parent.height*0.11
                        anchors.left: parent.left
                        anchors.leftMargin: parent.width*0.08
                        textBoxText: ""
                        textBoxTitle:LocalStrings.getLocalTextValue("lat")
                        maximumLength:12
                    }

                    GenericRectangle{
                        id:longRec
                        visible: areaType.currentIndex === 0
                        anchors.verticalCenter: latRec.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: parent.width*0.08
                        textBoxText: ""
                        textBoxTitle:LocalStrings.getLocalTextValue("long")
                        maximumLength:12
                    }






                    GenericRoundButton{
                        id: addButton
                        anchors.right: parent.right
                        anchors.rightMargin: parent.width * 0.08
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: parent.height * 0.08
                        isActive: true
                        textBtn:LocalStrings.getLocalTextValue("addUser")
                        onClicked: {
                            var polygonPoints = []
                            if (areaType.currentIndex === 0) {
                                // Circle zone
                                noflyObj.addNoFlyZone(
                                            latRec.textBoxText,
                                            longRec.textBoxText,
                                            radiusRec.textBoxText,
                                            0,  // type 0 = circular
                                            zoneType.currentIndex,
                                            altitudeText.textBoxText,
                                            []
                                            )
                            } else {
                                // Polygon zone
                                for (var i = 0; i < latLongFieldsColumn.children.length; ++i) {
                                    var rowItem = latLongFieldsColumn.children[i]
                                    if (rowItem.children.length >= 2) {
                                        var latField = rowItem.children[0]
                                        var longField = rowItem.children[1]

                                        var lat = parseFloat(latField.textBoxText)
                                        var lon = parseFloat(longField.textBoxText)

                                        if (!isNaN(lat) && !isNaN(lon)) {
                                            polygonPoints.push(QtPositioning.coordinate(lat, lon))
                                        }

                                        console.log("Polygon points ::",polygonPoints[i])
                                    }
                                }

                                noflyObj.addNoFlyZone(
                                            "", "", "",                     // Lat, Long, Radius not needed for polygon
                                            1,                              // type 1 = polygon
                                            zoneType.currentIndex,
                                            altitudeText.textBoxText,
                                            polygonPoints
                                            )
                            }
                            noflyObj.populateModel()
                            nearbyZones = noflyObj.getFilteredZones(SettingsHandler.getHomeLatitude(), SettingsHandler.getHomeLongitude())
                            GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("nFZoneDataAdded"))
                            addPopup.visible = false
                        }

                    }

                    GenericRoundButton{
                        id: cancelButton
                        anchors.right: addButton.left
                        anchors.rightMargin: addButton.height * 0.7
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: messageBoxRectangle.height * 0.08
                        textBtn: LocalStrings.getLocalTextValue("cancel")
                        onClicked: {
                            addPopup.visible = false
                        }
                    }
                }
            }

            Rectangle {
                id: listViewRect
                width: parent.width * 0.94
                height: parent.height
                anchors.top: nfCountLabel.bottom
                anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.035
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.04
                color: StyleGlobalConsts.getTransparentColor()

                GridView {
                    id: _cacheList
                    model:noflyObj.noFlyZones
                    anchors.fill: parent
                    cellWidth: parent.width * 0.1995
                    cellHeight: parent.height * 0.17
                    clip: true

                    delegate: Rectangle {
                        id: mapButton
                        width: _cacheList.cellWidth * 0.937
                        height: _cacheList.cellHeight * 0.82
                        color: StyleGlobalConsts.getBackgroundSecondaryColor()
                        radius: 5

                        Rectangle {
                            id: imgRec
                            width: parent.height * 0.585
                            height: parent.height * 0.72
                            color: StyleGlobalConsts.getBackgroundPrimaryColor()
                            radius: parent.radius
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width * 0.075

                            Image {
                                id: img
                                width: parent.width * 0.55
                                height: parent.height * 0.55
                                source: "qrc:/assets/NoFlyImage.png"
                                anchors.centerIn: parent
                            }
                        }

                        Label {
                            id: idLabl
                            text:LocalStrings.getLocalTextValue("loctn") + (index + 1)
                            anchors.top: imgRec.top
                            anchors.left: imgRec.right
                            anchors.leftMargin: parent.width * 0.071
                            color: StyleGlobalConsts.getTextPrimaryColor()
                            font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                            wrapMode: Text.Wrap
                        }

                        Label {
                            id: sizeLabelTxt
                            anchors.left: imgRec.right
                            anchors.leftMargin: parent.width * 0.071
                            anchors.top: idLabl.bottom
                            anchors.topMargin: imgRec.height*0.115
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                            text:"Area Type: "//LocalStrings.getLocalTextValue("lt")
                        }

                        Label {
                            id: sizeLabel
                            anchors.left: sizeLabelTxt.right
                            anchors.leftMargin: parent.width * 0.03
                            anchors.top: idLabl.bottom
                            anchors.topMargin: imgRec.height*0.115
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getMsgBoxColor()
                            text:modelData.area_type=== 0 ? "Circle":"Polygon"
                        }

                        Label {
                            id: dateLabel
                            anchors.left: imgRec.right
                            anchors.leftMargin: parent.width * 0.071
                            anchors.top: sizeLabelTxt.bottom
                            anchors.topMargin: imgRec.height*0.07
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                            text:"Zone Type: "//LocalStrings.getLocalTextValue("lng")
                        }

                        Label {
                            id: dateLabelText
                            anchors.left: dateLabel.right
                            anchors.leftMargin: parent.width * 0.03
                            anchors.top: sizeLabelTxt.bottom
                            anchors.topMargin: imgRec.height*0.07
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getMsgBoxColor()
                            text:modelData.zone_type === 0 ? "Red":"Yellow"
                        }

                        Label {
                            id: radiusLable
                            anchors.left: imgRec.right
                            anchors.leftMargin: parent.width * 0.071
                            anchors.top: dateLabel.bottom
                            anchors.topMargin: imgRec.height*0.07
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                            text:"Altitude: "//LocalStrings.getLocalTextValue("rads")
                        }

                        Label {
                            id: radiusLableText
                            anchors.left: radiusLable.right
                            anchors.leftMargin: parent.width * 0.03
                            anchors.top: dateLabel.bottom
                            anchors.topMargin: imgRec.height*0.07
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getMsgBoxColor()
                            text:modelData.altitude_max
                        }

                        Rectangle{
                            id: moreOption
                            width: mapButton.width * 0.05
                            height: mapButton.height * 0.28
                            anchors.top: parent.top
                            anchors.topMargin: parent.height *0.05
                            anchors.right: parent.right
                            anchors.rightMargin:parent.width * 0.045
                            color: StyleGlobalConsts.getTransparentColor()
                            Image {
                                id: moreMenuIcon
                                source: "qrc:/assets/MenuItemImage.png"
                                height: parent.height * 0.58
                                width: parent.width * 0.58
                                anchors.centerIn: parent
                                smooth: true
                                fillMode: Image.PreserveAspectFit
                            }
                            MouseArea{
                                id: menuMouseArea
                                height: moreOption.height
                                width: moreOption.width
                                onClicked: {
                                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkOnMnuBtnMpMgrNF"))
                                    var pos = mapToItem(_cacheList, 0, height)
                                    contextMenu.open(pos.x + moreOption.height*1.8  ,pos.y-contextMenu.height-5)
                                    contextMenu.currentIndex = index
                                }
                            }
                        }
                    }
                }

                ContextMenu {
                    id: contextMenu
                    visible: false
                    contextMenuWidth  : parent.width*0.06
                    contextMenuHeight :  parent.height * 0.04
                    menuItems: [/*LocalStrings.getLocalTextValue("update"),*/
                        LocalStrings.getLocalTextValue("delete")]
                    contextMenuItemHeight : contextMenuHeight/1
                    contextMenuBorder: 2
                    contextMenuRadius : 5
                    leftMargin: parent.width*0.0135
                    contextMenuBorderColor: StyleGlobalConsts.getThemeColor()
                    property int currentIndex: -1
                    onItemOpened: {
                        // if (menuItem === menuItems[0]) {
                        //     noFlyWindow.uptCurrentIndex = currentIndex
                        //     showupdatePopup()
                        //     contextMenu.close()
                        //     GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkudtbtnMpMgrNF"))
                        // }
                        // else{
                        noflyObj.deleteNoFlyZone(currentIndex)
                        nearbyZones = noflyObj.getFilteredZones(SettingsHandler.getHomeLatitude(), SettingsHandler.getHomeLongitude());
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkdltbtnMpMgrNF"))
                        contextMenu.close()
                        // }
                    }
                }

                Dialog{
                    id: updatePopup
                    modal: true
                    focus: true
                    parent: ApplicationWindow.overlay
                    closePolicy:Dialog.NoAutoClose
                    width: StyleGlobalConsts.windowWidth()
                    height: StyleGlobalConsts.windowHeight()
                    background: Rectangle
                    {
                        color : StyleGlobalConsts.getTransparentColor()
                        radius: 7
                    }

                    Rectangle {
                        id: messageBoxRectangle1
                        width: parent.width*0.42
                        height: parent.height*0.32
                        anchors.centerIn: parent
                        radius: 7
                        z:1
                        color : StyleGlobalConsts.getBackgroundPrimaryColor()

                        Rectangle{
                            id:topRec1
                            width:parent.width
                            height: parent.height*0.12
                            color:StyleGlobalConsts.getTransparentColor()
                            radius: parent.radius

                            Text{
                                id:headinglbl1
                                text:LocalStrings.getLocalTextValue("uptLcn") + (noFlyWindow.uptCurrentIndex + 1)
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: parent.width*0.08
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getSmallLabelPixelSize()
                                font.weight: "DemiBold"
                                color: StyleGlobalConsts.getTabbarSelectedTxtColor()
                            }
                        }

                        GCSSeperator{
                            id:seprator1
                            width:parent.width
                            anchors.top:topRec1.bottom
                        }

                        GenericRectangle{
                            id:latRec1
                            anchors.top: seprator1.bottom
                            anchors.topMargin: parent.height*0.15
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width*0.08
                            textBoxText: ""
                            textBoxTitle:LocalStrings.getLocalTextValue("lat")
                            maximumLength:12
                        }

                        GenericRectangle{
                            id:longRec1
                            anchors.top: latRec1.bottom
                            anchors.topMargin: parent.height*0.14
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width*0.08
                            textBoxText: ""
                            textBoxTitle:LocalStrings.getLocalTextValue("long")
                            maximumLength:12
                        }

                        GenericRectangle{
                            id:radiusRec1
                            anchors.verticalCenter: longRec1.verticalCenter
                            anchors.right: parent.right
                            anchors.rightMargin: parent.width*0.08
                            textBoxText: ""
                            textBoxTitle:LocalStrings.getLocalTextValue("radius")
                        }

                        GenericRoundButton{
                            id: updateButton
                            anchors.right: parent.right
                            anchors.rightMargin: parent.width * 0.08
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: parent.height * 0.12
                            isActive: true
                            textBtn:LocalStrings.getLocalTextValue("update")
                            onClicked: {
                                let polygonPoints = [
                                        { lat: 19.0001, lon: 73.0001 },
                                        { lat: 19.0005, lon: 73.0005 },
                                        { lat: 19.0003, lon: 73.0008 }
                                    ]
                                // if((latRec1.textBoxText===" "|| latRec1.textBoxText > 0) &&  (longRec1.textBoxText===" "|| longRec1.textBoxText > 0) && (radiusRec1.textBoxText===" "|| radiusRec1.textBoxText > 0)){
                                noflyObj.updateNoFlyZone(noFlyWindow.uptCurrentIndex,latRec1.textBoxText, longRec1.textBoxText,radiusRec1.textBoxText,1,1,1200,polygonPoints)
                                noflyObj.populateModel()
                                nearbyZones = noflyObj.getFilteredZones(SettingsHandler.getHomeLatitude(), SettingsHandler.getHomeLongitude());
                                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("nFZoneDataUpdate"))
                                updatePopup.visible = false
                                // }else{
                                // incorrectInputMessage.open()
                                // }
                            }
                        }

                        GenericRoundButton{
                            id: uptCancelButton
                            anchors.right: updateButton.left
                            anchors.rightMargin: updateButton.height * 0.7
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: messageBoxRectangle1.height * 0.12
                            textBtn: LocalStrings.getLocalTextValue("cancel")
                            onClicked: {
                                updatePopup.visible = false
                            }
                        }
                    }
                }
            }
        }
    }
}

// var polygonPoints= [
//             QtPositioning.coordinate(-35.363001, 149.165326),
//             QtPositioning.coordinate(-35.363388, 149.165034),
//             QtPositioning.coordinate(-35.362842, 149.164918),
//             QtPositioning.coordinate(-35.362452, 149.165299),
//             QtPositioning.coordinate(-35.362900, 149.165851),
//             QtPositioning.coordinate(-35.363291, 149.165672),
//             QtPositioning.coordinate(-35.363022, 149.165498)
//         ]

// var polygonPoints= [
//             QtPositioning.coordinate(19.962078, 73.671928),
//             QtPositioning.coordinate(19.962302, 73.672776),
//             QtPositioning.coordinate(19.961820, 73.672800),
//             QtPositioning.coordinate(19.961455, 73.672483),
//             QtPositioning.coordinate(19.961744, 73.671798)

