import QtQuick.Controls         2.14
import QtQuick.Dialogs          1.3
import QtQuick.Controls.Styles  1.4
import QtLocation               5.14
import QtPositioning 5.5
import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtGraphicalEffects  1.12

import StyleGlobalConstsLib 1.0
import LocalStringsLib 1.0
import "../MissionManager/Mission/MapPlugin"
import "../GenericComp"
import "../"
import AeroMapEngineControllerLib   1.0
import GCSLogsLib 1.0

Dialog{
    id: offlineMapView
    modal: true
    focus: true
    parent: ApplicationWindow.overlay
    closePolicy:Dialog.NoAutoClose
    width: StyleGlobalConsts.windowWidth()*0.425
    height: StyleGlobalConsts.windowHeight()*0.65
    background: Rectangle
    {
        color : StyleGlobalConsts.getTransparentColor()
        radius: 7
    }
    property string t:"AreaInfoDialogue"
    property string messageDetails
    property string messageTitle: LocalStrings.getLocalTextValue("gcs_title")
    property string messageDescription: ''
    property double okButtonWidth
    property double okButtonHeight
    property bool msgSelectByMouse: false
    signal okButtonClickSignal();
    signal cancelButtonClickSignal();
    signal onCancelButtonClickSignal();
    anchors.centerIn: ApplicationWindow.overlay

    property var    _currentSelection:  null

    property string mapKey:             "lastMapType"

    property var mapEngineManager: AeroMapEngineController
    property int defaultFontPixelHeight: 12
    property int defaultFontPixelWidth:parent.width*0.005168
    property int defaultFontPointSize: 13
    property int mediumFontPointSize: 13
    property int smallFontPointSize: 10

    //    property var    _settingsManager:   QGroundControl.settingsManager
    //    property var    _settings:        mapEngineManager.offlineMapsSettings
    //    property var    _fmSettings:        mapEngineManager.flightMapSettings
    property string   _mapboxFact:        mapEngineManager.mapboxToken
    property string   _mapboxAccountFact: mapEngineManager.mapboxAccount
    property string   _mapboxStyleFact:   mapEngineManager.mapboxStyle
    property string   _esriFact:          mapEngineManager.esriToken
    property string   _customURLFact:     mapEngineManager.customURL
    property string   _vworldFact:        mapEngineManager.vworldToken

    property bool   isMapInteractive:   false
    property var    savedCenter:        undefined
    property real   savedZoom:          3
    property string savedMapType:       ""
    property bool   _showPreview:       false
    property bool   _defaultSet:        offlineMapView && offlineMapView._currentSelection && offlineMapView._currentSelection.defaultSet
    property real   _margins:           defaultFontPixelWidth * 0.5
    property real   _buttonSize:        defaultFontPixelWidth * 12
    property real   _bigButtonSize:     defaultFontPixelWidth * 16

    property bool   _saveRealEstate:          true//ScreenTools.isTinyScreen || ScreenTools.isShortScreen
    property real   _adjustableFontPointSize: defaultFontPixelHeight*0.8//_saveRealEstate ? smallFontPointSize : defaultFontPointSize

    property var    _mapAdjustedColor:  _map.isSatelliteMap ? "white" : "black"
    property bool   _tooManyTiles:      mapEngineManager.tileCount > _maxTilesForDownload

    readonly property real minZoomLevel:    1
    readonly property real maxZoomLevel:    20
    readonly property real sliderTouchArea: defaultFontPixelWidth * 3

    readonly property int _maxTilesForDownload: 100000

    onFocusChanged: {
        if(focus)
        {
            updateMap()
            _map.updateActiveMapType()
        }
    }

    AeroGCSMapPlugins{
        id: aeroGCSMapPlugins
    }


    Component.onCompleted: {
        mapEngineManager.loadTileSets()
        updateMap()
        savedCenter = _map.toCoordinate(Qt.point(_map.width / 2, _map.height / 2), false /* clipToViewPort */)
    }

    Connections {
        target: mapEngineManager
        onTileSetsChanged: {
            //            setName.text = mapEngineManager.getUniqueName()
        }
        onErrorMessageChanged: {
            errorDialog.visible = true
        }
    }

    function handleChanges() {
        if(isMapInteractive) {
            var xl = 0
            var yl = 0
            var xr = _map.width.toFixed(0) - 1
            var yr = _map.height.toFixed(0) - 1
            var c0 = _map.toCoordinate(Qt.point(xl, yl), false)
            var c1 = _map.toCoordinate(Qt.point(xr, yr), false)
            mapEngineManager.updateForCurrentView(mapBoundary.topLeft.longitude, mapBoundary.topLeft.latitude, mapBoundary.bottomRight.longitude, mapBoundary.bottomRight.latitude, sliderMinZoom.value, sliderMaxZoom.value, mapEngineManager.mapType)
        }
    }

    function updateMap() {
        for (var i = 0; i < _map.supportedMapTypes.length; i++) {
            if (mapEngineManager.mapType === _map.supportedMapTypes[i].name) {
                handleChanges()
                _map.activeMapType =  _map.supportedMapTypes[i]
                return
            }
        }
    }

    function addNewSet() {
        isMapInteractive = true
        resetMapToDefaults()
        handleChanges()
        _map.visible = true
        infoView.visible = false
    }

    function showExport() {
        isMapInteractive = false
        _map.visible = false
        infoView.visible = false
    }

    function showInfo() {
        isMapInteractive = false
        if(_currentSelection && !offlineMapView._currentSelection.deleting) {
            enterInfoView()
        }
    }

    function showInfoObject(obj) {
        _currentSelection = obj
        isMapInteractive = false
        _map.visible = false
        if(_currentSelection && !offlineMapView._currentSelection.deleting) {
            enterInfoView()
        }
    }

    function toRadian(deg) {
        return deg * Math.PI / 180
    }

    function toDegree(rad) {
        return rad * 180 / Math.PI
    }

    function midPoint(lat1, lat2, lon1, lon2) {
        var dLon = toRadian(lon2 - lon1);
        lat1 = toRadian(lat1);
        lat2 = toRadian(lat2);
        lon1 = toRadian(lon1);
        var Bx = Math.cos(lat2) * Math.cos(dLon);
        var By = Math.cos(lat2) * Math.sin(dLon);
        var lat3 = Math.atan2(Math.sin(lat1) + Math.sin(lat2), Math.sqrt((Math.cos(lat1) + Bx) * (Math.cos(lat1) + Bx) + By * By));
        var lon3 = lon1 + Math.atan2(By, Math.cos(lat1) + Bx);
        return QtPositioning.coordinate(toDegree(lat3), toDegree(lon3))
    }

    function enterInfoView() {
        _map.visible = true
        isMapInteractive = false
        savedCenter = _map.toCoordinate(Qt.point(_map.width / 2, _map.height / 2), false /* clipToViewPort */)
        savedZoom = _map.zoomLevel
        savedMapType = mapEngineManager.mapType
        if(!offlineMapView._currentSelection.defaultSet) {
            mapEngineManager.mapType = offlineMapView._currentSelection.mapTypeStr
            _map.center = midPoint(offlineMapView._currentSelection.topleftLat, offlineMapView._currentSelection.bottomRightLat, offlineMapView._currentSelection.topleftLon, offlineMapView._currentSelection.bottomRightLon)
            //-- Delineate Set Region
            var x0 = offlineMapView._currentSelection.topleftLon
            var x1 = offlineMapView._currentSelection.bottomRightLon
            var y0 = offlineMapView._currentSelection.topleftLat
            var y1 = offlineMapView._currentSelection.bottomRightLat
            mapBoundary.topLeft     = QtPositioning.coordinate(y0, x0)
            mapBoundary.bottomRight = QtPositioning.coordinate(y1, x1)
            mapBoundary.visible = true

            // Some times, for whatever reason, the bounding box is correct (around ETH for instance), but the rectangle is drawn across the planet.
            // When that happens, the "_map.fitViewportToMapItems()" below makes the map to zoom to the entire earth.
            _map.fitViewportToMapItems()
        }
        else if(offlineMapView._currentSelection.defaultSet)
        {
            mapBoundary.visible = false
        }

        infoView.visible = true
        updateMap()
    }

    function leaveInfoView() {
        offlineMapView.close()
    }

    function resetMapToDefaults() {
        _map.center = QtPositioning.coordinate(19.970331, 73.661819)
        _map.zoomLevel = 20
    }

    ProgressBarCustom{
        id: commonProgressBar
        visible: false
        anchors.centerIn: parent
        description:  LocalStrings.getLocalTextValue("waitdownmaparea")
        width: Qt.platform.os == "android" ?  StyleGlobalConsts.windowWidth() * 0.45 : StyleGlobalConsts.windowWidth() * 0.28
        height: Qt.platform.os == "android" ?  StyleGlobalConsts.windowHeight() * 0.34 : StyleGlobalConsts.windowHeight() * 0.2
        callAfterComplete: progressFinish
        updateProgress: getDownloadProgress
        cancelButton: progressFinish
    }

    function progressFinish()
    {
        showInfo()
        planUploadProgressBar.end()
    }

    function getDownloadProgress(){
        if(offlineMapView._currentSelection)
        {
            if(offlineMapView._currentSelection.downloading)
            {
                return (offlineMapView._currentSelection.savedTileSize/ offlineMapView._currentSelection.totalTilesSize)*100
            }
        }
        commonProgressBar.end()
        showInfo()
        return 100
    }


    MessageDialog {
        id:         errorDialog
        visible:    false
        text:       mapEngineManager.errorMessage
        icon:       StandardIcon.Critical
        standardButtons: StandardButton.Ok
        title:      LocalStrings.getLocalTextValue("errMsg")
        onYes: {
            errorDialog.visible = false
        }
    }

    MessageBox{
        id: deletAreaMsgBox
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription:  offlineMapView._currentSelection ? offlineMapView._currentSelection.defaultSet ?
                                                                    LocalStrings.getLocalTextValue("deleteTilesetMsg") :
                                                                    LocalStrings.getLocalTextValue("doYWDeleteTileMSg").arg(offlineMapView._currentSelection.name) : ""

        onOkButtonClickSignal: {
            mapEngineManager.deleteTileSet(offlineMapView._currentSelection)
            leaveInfoView()
            deletAreaMsgBox.close()
        }
        onCancelButtonClickSignal:
        {
            deletAreaMsgBox.close()
        }
    }

    MessageBox{
        id:renameMessageBox
        messageTitle:LocalStrings.getLocalTextValue("renTile")
        titleLeftMargin:rec1.width*0.05
        Rectangle{
            id:rec1
            width: parent.width
            height: parent.height*0.5
            anchors.centerIn: parent
            color: StyleGlobalConsts.getTransparentColor()

            GenericRectangle{
                id:renameBox
                anchors.left:parent.left
                anchors.leftMargin: parent.width*0.07
                anchors.top: parent.top
                anchors.topMargin: parent.height*0.45
                text:editSetName.text
                maximumLength : 100
                validator: RegExpValidator {
                    regExp: /^[a-zA-Z0-9!@#$%^&*()_+{}\[\]:;<>,.?~\\-=\\/]+$/
                }
            }
        }

        onOkButtonClickSignal: {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkonRenmBtnOffMp")+" "+offlineMapView._currentSelection.name+LocalStrings.getLocalLogsTextValue("inOfMapPop"))
            if(renameBox.text !== _currentSelection.name) {
                mapEngineManager.renameTileSet(_currentSelection, renameBox.text)
                GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("remdTtlNm")+" "+renameBox.text+LocalStrings.getLocalLogsTextValue("inOfMapPop"))
                mapEngineManager.loadTileSets()
            }
            renameMessageBox.close()
        }
    }

    Rectangle {
        id: messageBoxRectangle
        width: parent.width
        height: parent.height
        radius: 9
        color : StyleGlobalConsts.getBackgroundPrimaryColor()

        Rectangle{
            id: messageTitleRect
            height: parent.height * 0.06
            width: parent.width * 0.95
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            color : StyleGlobalConsts.getTransparentColor()
            Text {
                id: messageTitleText
                text: messageTitle
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getRPASettingsLabelPixelSize()
                anchors.left: messageTitleRect.left
                anchors.leftMargin: messageTitleRect.height * 0.3
                anchors.verticalCenter: parent.verticalCenter
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
        }

        GCSSeperator{
            id : dividerLineRectangle
            width: parent.width
            opacity: 0.6
            color: StyleGlobalConsts.getThemeColor()
            anchors.top: messageTitleRect.bottom
            anchors.horizontalCenter: parent.horizontalCenter
        }

        FlightMap {
            id: _map
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width *0.908
            anchors.top: dividerLineRectangle.bottom
            anchors.topMargin: parent.height * 0.0432
            height: parent.height *0.585
            visible:                    false
            allowGCSLocationCenter:     true
            allowVehicleLocationCenter: false
            mapName:                    LocalStrings.getLocalTextValue("offlnMp")
            activeMapType: mapEngineManager.mapType

            property bool isSatelliteMap: activeMapType.name.indexOf("Satellite") > -1 || activeMapType.name.indexOf("Hybrid") > -1

            Component.onCompleted: resetMapToDefaults()

            onCenterChanged:    handleChanges()
            onZoomLevelChanged: handleChanges()
            onWidthChanged:     handleChanges()
            onHeightChanged:    handleChanges()

            // Used to make pinch zoom work
            MouseArea {
                anchors.fill: parent
            }
            MapRectangle {
                id: mapBoundary
                color: StyleGlobalConsts.getTextFieldDisable()
                border.width: 4
                border.color: StyleGlobalConsts.getTextFieldDisable()
            }
        }

        //-- Show Set Info
        Rectangle {
            id:infoView
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: _map.bottom
            anchors.topMargin: parent.height * 0.022
            anchors.bottom: parent.bottom
            color:StyleGlobalConsts.getBackgroundPrimaryColor()

            radius:             defaultFontPixelWidth * 0.5
            visible:            true

            property bool       _extraButton: {
                if(!offlineMapView._currentSelection)
                    return false;
                var curSel = offlineMapView._currentSelection;
                return !_defaultSet && ((!curSel.complete && !curSel.downloading) || (!curSel.complete && curSel.downloading));
            }

            property real       _labelWidth:    defaultFontPixelWidth * 20
            property real       _valueWidth:    defaultFontPixelWidth * 20

            Label {
                wrapMode:       Text.WordWrap
                text:           offlineMapView._currentSelection ? offlineMapView._currentSelection.name : ""
                visible:        _defaultSet
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.8
                color: StyleGlobalConsts.getThemeColor()
            }

            Image{
                id:renameImg
                width: parent.width*0.025
                height: parent.width*0.025
                source: "qrc:/assets/renamePNG.png"
                fillMode: Image.PreserveAspectFit
                anchors.top: parent.top
                anchors.topMargin: parent.height*0.07
                anchors.right: parent.right
                anchors.rightMargin: parent.width*0.05

                MouseArea{
                    anchors.fill: parent
                    onClicked: {
                        renameMessageBox.open()

                    }
                }
            }


            GenericRectangle{
                id: editSetName
                enabled: false
                opacity: 0.7
                anchors.right:renameImg.left
                textBoxwidth: parent.width*0.35
                anchors.rightMargin: parent.width*0.03
                anchors.verticalCenter: renameImg.verticalCenter
                visible:        !_defaultSet
                maximumLength : 100
                text: offlineMapView._currentSelection ? offlineMapView._currentSelection.name : ""
                validator: RegExpValidator {
                    regExp: /^[a-zA-Z0-9!@#$%^&*()_+{}\[\]:;<>,.?~\\-=\\/]+$/
                }
            }

            Label {
                id:mapTypLable
                text: LocalStrings.getLocalTextValue("mtyp")
                visible:    !_defaultSet && mapEngineManager.mapType !== "Copernicus Elevation"
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                color: StyleGlobalConsts.getThemeColor()
                anchors.top: editSetName.top
                anchors.left: parent.left
                anchors.leftMargin: parent.width*0.05
            }

            Label {
                text: {
                    if(offlineMapView._currentSelection) {
                        if(offlineMapView._currentSelection.defaultSet)
                            return LocalStrings.getLocalTextValue("sstmWideCache");
                        else
                            return offlineMapView._currentSelection.mapTypeStr
                    } else
                        return "";
                }
                visible:    !_defaultSet && mapEngineManager.mapType !== "Copernicus Elevation"
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize:StyleGlobalConsts.getTextEditLabelPixelSize()
                color: StyleGlobalConsts.getTextSecondaryColor()
                anchors.top: mapTypLable.top
                anchors.topMargin: parent.height*0.13
                anchors.left: parent.left
                anchors.leftMargin: parent.width*0.05
            }

                Label {
                    id:zoomLevelLbl
                    visible:    !_defaultSet && mapEngineManager.mapType !== "Copernicus Elevation"
                    text: LocalStrings.getLocalTextValue("zmlvl")
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.top: editSetName.top
                    anchors.left: mapTypLable.left
                    anchors.leftMargin: parent.width*0.17
                }
                Label {
                    visible:    !_defaultSet && mapEngineManager.mapType !== "Copernicus Elevation"
                    text: offlineMapView._currentSelection ? (offlineMapView._currentSelection.minZoom + " - " + offlineMapView._currentSelection.maxZoom) : ""
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize:StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    anchors.top: zoomLevelLbl.top
                    anchors.topMargin: parent.height*0.13
                    anchors.left: zoomLevelLbl.left
                }

                Label {
                    id:sizeLbl
                    visible:    !_defaultSet
                    text: LocalStrings.getLocalTextValue("size:")
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getThemeColor()
                    anchors.top: editSetName.top
                    anchors.left: zoomLevelLbl.left
                    anchors.leftMargin: parent.width*0.17
                }
                Label {
                    visible:    !_defaultSet
                    text:(offlineMapView._currentSelection ? offlineMapView._currentSelection.totalTilesSizeStr : "")  //(offlineMapView._currentSelection ? offlineMapView._currentSelection.totalTileCountStr : "")
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize:StyleGlobalConsts.getTextEditLabelPixelSize()
                    color: StyleGlobalConsts.getTextSecondaryColor()
                    anchors.top: sizeLbl.top
                    anchors.topMargin: parent.height*0.13
                    anchors.left: sizeLbl.left
                }

            //-- Default Tile Set
            Row {
                spacing:    defaultFontPixelWidth
                visible:    _defaultSet

                Label { text: LocalStrings.getLocalTextValue("size:")
                    width: infoView._labelWidth
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.7
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
                Label { text: offlineMapView._currentSelection ? offlineMapView._currentSelection.savedTileSizeStr  : ""
                    horizontalAlignment: Text.AlignRight
                    width: infoView._valueWidth
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.7
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Row {
                spacing:    defaultFontPixelWidth
                visible:    _defaultSet

                Label { text: LocalStrings.getLocalTextValue("tilecnt")
                    width: infoView._labelWidth
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.7
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
                Label { text: offlineMapView._currentSelection ? offlineMapView._currentSelection.savedTileCountStr : ""
                    horizontalAlignment: Text.AlignRight
                    width: infoView._valueWidth
                    clip: true
                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                    font.pixelSize: StyleGlobalConsts.getMainLabelPixelSixe() * 0.7
                    color: StyleGlobalConsts.getTextPrimaryColor()
                }
            }

            Row {
                spacing:    defaultFontPixelWidth
                GenericRoundButton {
                    textBtn:     LocalStrings.getLocalTextValue("cnldnld")
                    visible:    offlineMapView._currentSelection && offlineMapView._currentSelection && !_defaultSet && (!offlineMapView._currentSelection.complete && offlineMapView._currentSelection.downloading)
                    onClicked: {
                        if(offlineMapView._currentSelection)
                            offlineMapView._currentSelection.cancelDownloadTask()
                    }
                }
            }

            GenericRoundButton{
                id:resumeBtn
                visible: false
                anchors.right:closeBtn.left
                anchors.rightMargin: parent.width*0.03
                anchors.bottom: parent.bottom
                anchors.bottomMargin: parent.height*0.2
                textBtn:       LocalStrings.getLocalTextValue("resume")
               // visible:    offlineMapView._currentSelection && offlineMapView._currentSelection && !_defaultSet && (!offlineMapView._currentSelection.complete && !offlineMapView._currentSelection.downloading)
                onClicked: {
                    if(offlineMapView._currentSelection)
                    {
                        offlineMapView._currentSelection.resumeDownloadTask()
                        commonProgressBar.start()
                    }
                }
            }

            GenericRoundButton{
                id:deleteBtn
                anchors.right:parent.right
                anchors.rightMargin: parent.width*0.038
                anchors.bottom: parent.bottom
                anchors.bottomMargin: parent.height*0.2
                textBtn:   LocalStrings.getLocalTextValue("delete")
                enabled:    offlineMapView._currentSelection
                onClicked:  {
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkOnDltBtnMpMgr")+" "+offlineMapView._currentSelection.name+" "+LocalStrings.getLocalLogsTextValue("inOfMapPop"))
                    deletAreaMsgBox.show()
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("doYWDeleteTileMSg")+" "+offlineMapView._currentSelection.name)
                }
            }

            GenericRoundButton {
                id:closeBtn
                anchors.right:deleteBtn.left
                anchors.rightMargin: parent.width*0.03
                anchors.bottom: parent.bottom
                anchors.bottomMargin: parent.height*0.2
                textBtn:        LocalStrings.getLocalTextValue("cancel")
                isActive:true
                onClicked: {
                    leaveInfoView()
                    GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkCloseBtnOffMp")+" "+offlineMapView._currentSelection.name+LocalStrings.getLocalLogsTextValue("inOfMapPop"))
                }
            }

        }
    }

    function show()
    {
        offlineMapView.open()
        closeBtn.setActive(false)
      // resumeBtn.setActive(false)
        deleteBtn.setActive(true)
    }
}
