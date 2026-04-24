import QtQuick 2.12
import QtQuick.Window 2.12
import QtGraphicalEffects 1.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Dialogs 1.2
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3

import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import FileHandlerLib 1.0
import GCSLogsLib 1.0
import "../../../GenericComp"
import "../../../"

Rectangle{
    id: mapTypesListRect
    width: StyleGlobalConsts.windowWidth()*0.86
    height:StyleGlobalConsts.windowHeight()*0.85
    color: StyleGlobalConsts.getBackgroundPrimaryColor()
    objectName:qsTr("CustomMaps")
    property int indexNew: 0
    property int totalFiels: 6
    property int labelRectWidth : StyleGlobalConsts.getRectWidth()*1.5/totalFiels
    property string filter
    property string nameFilter
    property var modelName : ""
    property var modelType : ""
    property string t : LocalStrings.getLocalTextValue("mapSlctn")
    property string currentMapType: ""

    FileListModel {
        id: fileModel
        property int checkedItemCount: 0
        onFileAlreadyExists: {
            alreadyPresent.messageDescription="File with the same name " + fileName + " already exists.";
            alreadyPresent.show()
        }
    }

    MessageBox{
        id: alreadyPresent
        messageDescription: ""
        onOkButtonClickSignal: {
            alreadyPresent.hide()
        }
    }

    onFocusChanged: {
        gotoMapLyeBtn.setActive(false)
        gotoMapLyeBtn1.setActive(false)
    }

    function setParam(filterStr)
    {
        fileModel.loadFromJsonFile("mapPath.json","vector")
        filter = filterStr
        if(filter === LocalStrings.getLocalTextValue("rastrMaps"))
        {
            nameFilter = "*.tif"
            fileModel.filterByType("tif")
            mapCount.text=fileModel.getFilterDataCount()
            currentMapType = "raster"
        }
        else if(filter === LocalStrings.getLocalTextValue("vectrMaps"))
        {
            nameFilter = "*.geojson *.json *.shape *.shp"
            fileModel.filterByType("shp")
            mapCount.text=fileModel.getFilterDataCount()
            currentMapType = "vector"

        }
    }

    FileDialog {
        id: fileDialog
        title: LocalStrings.getLocalTextValue("sltFile")
        folder: shortcuts.home
        nameFilters: ["Map files ("+ nameFilter+")"]

        onAccepted: {
            var selectedFile = fileDialog.fileUrl
            fileModel.processSelectedFileListModel(selectedFile)
            mapCount.text=fileModel.getFilterDataCount()

        }

        onRejected: {
        }
    }

    Rectangle {
        id:mainMapWnd
        visible:true
        width: StyleGlobalConsts.windowWidth()*0.86
        height:StyleGlobalConsts.windowHeight()*0.85
        anchors.top: mapTypesListRect.top
        color: StyleGlobalConsts.getBackgroundPrimaryColor()

        Rectangle{
            id: mapControlsRectId
            height: StyleGlobalConsts.windowHeight() * 0.095
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.0299
            anchors.rightMargin: mainMapWnd.width * 0.02
            color: StyleGlobalConsts.getBackgroundPrimaryColor()

            Label {
                id: mapCountLabel
                visible: true
                text: LocalStrings.getLocalTextValue("ttlCount")
                anchors.left: parent.left
                anchors.leftMargin: parent.width * 0.03
                anchors.top: parent.top
                anchors.topMargin: parent.width * 0.03
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }

            Label {
                id: mapCount
                anchors.left: mapCountLabel.right
                anchors.leftMargin: parent.width * 0.005
                anchors.top: parent.top
                anchors.topMargin: parent.width * 0.03
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }

            GenericRoundButton {
                id: gotoMapLyeBtn
                anchors.verticalCenter: addImageRec.verticalCenter
                anchors.right: addImageRec.left
                anchors.rightMargin: parent.width * 0.02
                textBtn:LocalStrings.getLocalTextValue("gtMapLyr")
                visible: currentMapType === "raster"
              //  enabled: currentMapType === "raster" && fileModel.checkedItemCount > 0 ? true:false
             //   opacity: currentMapType === "raster" && fileModel.checkedItemCount > 0 ? 1.0 : 0.5
                onClicked: {
                    mainStackView.pop()
                    mainStackView.push(mainStackView.mainWaypointsStackView)
                }
            }

            GenericRoundButton {
                id: gotoMapLyeBtn1
                anchors.verticalCenter: addImageRec.verticalCenter
                anchors.right: addImageRec.left
                anchors.rightMargin: parent.width * 0.02
                textBtn:LocalStrings.getLocalTextValue("gtMapLyr")
                visible: currentMapType === "vector"
                //enabled: currentMapType === "vector" && fileModel.checkedItemCount > 0 ? true : false
                //opacity: currentMapType === "vector" && fileModel.checkedItemCount > 0 ? 1.0 : 0.5
                onClicked: {
                    mainStackView.pop()
                    mainStackView.push(mainStackView.mainWaypointsStackView)
                }
            }




            Rectangle {
                id: addImageRec
                width: parent.width * 0.07
                height: StyleGlobalConsts.rpaSettingsTextEditHeight() * 0.477
                anchors.verticalCenter: mapCountLabel.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: parent.width * 0.007
                color: StyleGlobalConsts.getThemeColor()
                radius: 4

                Image {
                    id: addImage
                    width: parent.width * 0.12
                    height: parent.width * 0.12
                    source: "qrc:/assets/AddNewSet.png"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: parent.width * 0.1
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
                    anchors.fill: addImageRec
                    onClicked: {
                        GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkOnAdBtnMpMgr"))
                        fileDialog.open()
                    }
                    onPressed: {
                        addImageRec.opacity = 0.6
                    }
                    onHoveredChanged: {
                        addImageRec.color = StyleGlobalConsts.getButtonHoverColor()
                    }
                    onReleased: {
                        addImageRec.color = StyleGlobalConsts.getThemeColor()
                        addImageRec.opacity = 1.0
                    }
                    onEntered: {
                        addImageRec.color = StyleGlobalConsts.getButtonHoverColor()
                    }
                    onExited: {
                        addImageRec.color = StyleGlobalConsts.getThemeColor()
                    }
                }
            }
        }


        Rectangle{
            id: mapListRectId
            width: parent.width
            height: parent.height
            anchors.top: mapControlsRectId.bottom
            anchors.topMargin: StyleGlobalConsts.windowHeight() * 0.007
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.03
            color: StyleGlobalConsts.getTransparentColor()

            GridView{
                id: projectListView
                anchors.fill: parent
                cellWidth: parent.width * 0.2415
                cellHeight: parent.height * 0.17
                model: fileModel
                clip: true
                delegate: Rectangle {
                    id: listViewListRect
                    width: projectListView.cellWidth * 0.923
                    height: projectListView.cellHeight * 0.75
                    color: StyleGlobalConsts.getBackgroundSecondaryColor()
                    radius: 5

                    property int i: index
                    property bool current: GridView.isCurrentItem
                    property bool focused: GridView.view.activeFocus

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
                            width:filter === LocalStrings.getLocalTextValue("rastrMaps")? parent.width * 0.6 : parent.width*0.93
                            height:filter === LocalStrings.getLocalTextValue("rastrMaps")? parent.height * 0.6 : parent.width*93
                            fillMode: Image.PreserveAspectFit
                            source: filter === LocalStrings.getLocalTextValue("rastrMaps")?"qrc:/assets/tiffImage.png":"qrc:/assets/shpImage.png"
                            anchors.centerIn: parent
                        }
                    }


                    Label{
                        id: mapNameText
                        text: model.name
                        anchors.top: imgRec.top
                        anchors.left: imgRec.right
                        anchors.leftMargin: parent.width * 0.071
                        color: StyleGlobalConsts.getTextPrimaryColor()
                        font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                        wrapMode: Text.Wrap
                    }

                    Label{
                        id: mapSizeText
                        text:  model.size + LocalStrings.getLocalTextValue("btys") +"    ."+model.type+LocalStrings.getLocalTextValue("file")
                        clip: true
                        anchors.left: imgRec.right
                        anchors.leftMargin: parent.width * 0.071
                        anchors.verticalCenter: imgRec.verticalCenter
                        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                        color: StyleGlobalConsts.getMsgBoxColor()
                    }

                    Label{
                        id: mapDateText
                        text: model.date
                        clip: true
                        anchors.left: imgRec.right
                        anchors.leftMargin: parent.width * 0.071
                        anchors.bottom: imgRec.bottom
                        anchors.bottomMargin: parent.width * 0.018
                        font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                    }

                    Rectangle{
                        id: moreOption
                        width: listViewListRect.width * 0.06
                        height: listViewListRect.height * 0.3
                        anchors.top: parent.top
                        anchors.topMargin: parent.height *0.05
                        anchors.right: parent.right
                        anchors.rightMargin:parent.width * 0.045
                        color: StyleGlobalConsts.getTransparentColor()
                        Image {
                            id: moreMenuIcon
                            source: "qrc:/assets/MenuItemImage.png"
                            height: parent.height * 0.59
                            width: parent.width * 0.6
                            anchors.centerIn: parent
                            smooth: true
                            fillMode: Image.PreserveAspectFit
                        }
                        MouseArea{
                            id: projectMenuMouseArea
                            height: moreOption.height
                            width: moreOption.width
                            onClicked: {
                                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkOnMnuBtnMpMgr"))
                                modelName = model.name
                                modelType = model.type
                                var pos = mapToItem(projectListView, 0, height)
                                contextMenu.open(pos.x + moreOption.height * 1.8  ,pos.y-moreOption.height*0.46)
                            }
                        }
                    }

                    GCSCheckbox{
                        id: mapSelectCheckboxModel
                        visible:false// currentMapType==="raster"
                        enabled: false
                        opacity: 0.7
                        checked: model.enabled && currentMapType==="raster"
                        anchors.verticalCenter: moreOption.verticalCenter
                        anchors.right: moreOption.left
                        anchors.rightMargin: parent.width*0.02
                        onCheckedChanged: {
                            if (checked) {
                                fileModel.updateEnableStatusByName(model.name, true)
                                fileModel.checkedItemCount += 1
                            } else {
                                fileModel.updateEnableStatusByName(model.name, false)
                                fileModel.checkedItemCount -= 1
                            }
                        }
                    }

                    GCSCheckbox{
                        id: mapSelectCheckboxModel1
                        enabled: false
                        opacity: 0.7
                        visible: false//currentMapType==="vector"
                        checked: model.enabled && currentMapType==="vector"
                        anchors.verticalCenter: moreOption.verticalCenter
                        anchors.right: moreOption.left
                        anchors.rightMargin: parent.width*0.02
                        onCheckedChanged: {
                            if (checked) {
                                fileModel.updateEnableStatusByName(model.name, true)
                                fileModel.checkedItemCount += 1
                            } else {
                                fileModel.updateEnableStatusByName(model.name, false)
                               fileModel.checkedItemCount -= 1
                            }
                        }
                    }

                }

                ContextMenu {
                    id: contextMenu
                    visible: false
                    contextMenuWidth  : parent.width*0.06
                    contextMenuHeight :  parent.height * 0.033
                    menuItems: ["Delete"]
                    contextMenuItemHeight : contextMenuHeight
                    contextMenuBorder: 2
                    contextMenuRadius : 5
                    leftMargin: parent.width*0.0135
                    contextMenuBorderColor: StyleGlobalConsts.getThemeColor()
                    onItemOpened: {
                        if (menuItem === menuItems[0]) {
                            fileModel.removeFileByNameAndType(modelName,modelType)
                            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("delete")+": "+modelName+" "+modelType)
                            contextMenu.close()
                            mapCount.text=fileModel.getFilterDataCount()
                            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkdltbtnMpMgr"))
                        }
                    }
                }
            }
        }
    }
}
