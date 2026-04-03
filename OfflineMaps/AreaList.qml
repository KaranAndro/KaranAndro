import QtQuick 2.12
import QtQuick.Window 2.2
import QtGraphicalEffects 1.12
import FlightNotificationsLib 1.0
import FlightNotificationListLib 1.0
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import MainWindowGlobalContextLib 1.0
import NotificationDownloadLib 1.0
import QtQuick.Dialogs 1.3
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Dialogs 1.1
import AeroMapEngineControllerLib 1.0
import GCSLogsLib 1.0
import UIUpdaterLib 1.0
import GPSUpdateLib 1.0
import SerialPortLib 1.0
import NetConnectivityLib 1.0
import "../GenericComp"
import "../"

Rectangle {
    id: sensorCalibrationWindow
    visible: true
    width: StyleGlobalConsts.windowWidth() * 0.86
    height: StyleGlobalConsts.windowHeight() * 0.85

    signal okShowClickSignal()
    signal okHideClickSignal()

    property var _currentSelection: null
    property var mapEngineManager: AeroMapEngineController
    property string t: "AreaList"
    property int ttlCount: 0

    Component.onCompleted: {
        mapEngineManager.loadTileSets()
    }

    Component {
        id: offlimeMapPage
        AreaInfoDialogue { }
    }

    MessageBox{
           id: incorrectCustomerLoginMessage
           messageDescription: "Please check your internet connection and try again";
           onOkButtonClickSignal: {
               incorrectCustomerLoginMessage.hide()
           }
       }

    Rectangle {
        id: sensorCalibrationMainRect
        width: StyleGlobalConsts.windowWidth() * 0.86
        height: StyleGlobalConsts.windowHeight() * 0.85
        anchors.top: sensorCalibrationWindow.top
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        Rectangle {
            id: notificationsWindow
            width: StyleGlobalConsts.windowWidth() * 0.86
            height: StyleGlobalConsts.windowHeight() * 0.85
            anchors.top: sensorCalibrationMainRect.top
            color: StyleGlobalConsts.getBackgroundPrimaryColor()

            Label {
                id: mapCountLabel
                visible: true
                text: LocalStrings.getLocalTextValue("ttlCount")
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
                anchors.left: mapCountLabel.right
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
                anchors.verticalCenter: mapCountLabel.verticalCenter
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
                        NetConnectivity.checkConnectivity()
                        if(NetConnectivity.getNetworkAvailableFlag()){
                            mainStackView.pop()
                            mainStackView.mainWaypointsStackView.openOfflineMapDownload()
                        }
                        else{
                            incorrectCustomerLoginMessage.show()
                        }
                    }
                    onPressed: {
                        renameRec.opacity = 0.6
                    }
                    onHoveredChanged: {
                        renameRec.color = StyleGlobalConsts.getButtonHoverColor()
                    }
                    onReleased: {
                        renameRec.color = StyleGlobalConsts.getThemeColor()
                        renameRec.opacity = 1.0
                    }
                    onEntered: {
                        renameRec.color = StyleGlobalConsts.getButtonHoverColor()
                    }
                    onExited: {
                        renameRec.color = StyleGlobalConsts.getThemeColor()
                    }
                }
            }

            MessageBox {
                id: fileSavedMessage
                messageDetails: LocalStrings.getLocalTextValue("no")
                onOkButtonClickSignal: {
                    fileSavedMessage.hide()
                }
            }

            Rectangle {
                id: listViewRect
                width: parent.width
                height: parent.height
                anchors.top: mapCountLabel.bottom
                anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.035
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.03
                color: StyleGlobalConsts.getTransparentColor()

                GridView {
                    id: _cacheList
                    model: mapEngineManager.tileSets
                    anchors.fill: parent
                    cellWidth: parent.width * 0.3
                    cellHeight: parent.height * 0.17
                    clip: true

                    delegate: Rectangle {
                        id: mapButton
                        width: _cacheList.cellWidth * 0.95
                        height: _cacheList.cellHeight * 0.75
                        color: StyleGlobalConsts.getBackgroundSecondaryColor()
                        radius: 5

                        property var currentSet: _currentSelection
                        property bool complete: object.complete
                        property int tiles: object.totalTileCount
                        property string size: object.downloadStatus

                        Rectangle {
                            id: imgRec
                            width: parent.height * 0.585
                            height: parent.height * 0.65
                            color: StyleGlobalConsts.getBackgroundPrimaryColor()
                            radius: parent.radius
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: parent.width * 0.075

                            Image {
                                id: img
                                width: parent.width * 0.5
                                height: parent.height * 0.5
                                fillMode: Image.PreserveAspectFit
                                source: "qrc:/assets/MapImage.png"
                                anchors.centerIn: parent
                            }
                        }

                        Label {
                            id: idLabl
                            text: object.name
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
                            anchors.verticalCenter: imgRec.verticalCenter
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getMsgBoxColor()
                            text: LocalStrings.getLocalTextValue("tilecnt")
                        }

                        Label {
                            id: sizeLabel
                            anchors.left: sizeLabelTxt.right
                            anchors.leftMargin: parent.width * 0.03
                            anchors.verticalCenter: imgRec.verticalCenter
                            font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                            color: StyleGlobalConsts.getMsgBoxColor()
                            text: tiles + " (" + mapButton.size + ")"
                        }

                        Label {
                            id: dateLabel
                            anchors.left: imgRec.right
                            anchors.leftMargin: parent.width * 0.071
                            font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                            anchors.bottom: imgRec.bottom
                            color: StyleGlobalConsts.getTabbarSelectionColor()
                            text: object.creationDate.toLocaleDateString()
                            anchors.bottomMargin: parent.width * 0.018
                        }

                        MouseArea {
                            anchors.fill: parent
                            property var tileSet: object
                            property var stackView: mapmanagerStackView
                            onClicked: {
                                if (offlimeMapPage.status === Component.Ready) {
                                    var offlineMapInstance = offlimeMapPage.createObject(sensorCalibrationWindow)
                                    offlineMapInstance._currentSelection = tileSet
                                    offlineMapInstance.showInfoObject(tileSet)
                                    GCSLogs.i("AreaList", LocalStrings.getLocalLogsTextValue("clkOn") + " " + idLabl.text)
                                    offlineMapInstance.show()
                                    GCSLogs.i("AreaList", idLabl.text + " " + LocalStrings.getLocalLogsTextValue("areaLstDwn"))
                                }
                            }
                        }
                    }
                }
            }

            GenericRoundButton {
                id: downloadButton
                visible: false
                anchors.top: notificationsWindow.top
                anchors.topMargin: notificationsWindow.height * 0.1169
                anchors.left: notificationsWindow.left
                anchors.leftMargin: notificationsWindow.width * 0.862
                textBtn: LocalStrings.getLocalTextValue("addNwArea")
                property var stackView: mapmanagerStackView
                onClicked: {
                    GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("clkOnDwnlBtnMpMgr"))
                    if (offlimeMapPage.status === Component.Ready) {
                        var offlineMapInstance = offlimeMapPage.createObject(sensorCalibrationWindow)
                        offlineMapInstance._currentSelection = null
                        offlineMapInstance.addNewSet()
                        offlineMapInstance.show()
                    }
                }
            }
        }
    }
}
