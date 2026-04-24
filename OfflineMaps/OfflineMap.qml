/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick                  2.11
import QtQuick.Controls         2.4
import QtQuick.Controls         2.14
import QtQuick.Layouts          1.11
import QtQuick.Dialogs          1.3
import QtQuick.Controls.Styles  1.4
import QtLocation               5.14
import QtPositioning 5.5
import LocalStringsLib 1.0
import StyleGlobalConstsLib 1.0
import "../MissionManager/Mission/MapPlugin"
import "../GenericComp"
import "../"
import AeroMapEngineControllerLib   1.0

Dialog {
    id:offlineMapView
    width: StyleGlobalConsts.windowWidth()
    height:StyleGlobalConsts.windowHeight()
    property var    _currentSelection:  null
    property string mapKey:"lastMapType"
    property var mapEngineManager: AeroMapEngineController
    property int defaultFontPixelHeight: 12
    property int defaultFontPixelWidth: 10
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
    property bool _tileSetListvisible: false
    readonly property real minZoomLevel:    1
    readonly property real maxZoomLevel:    20
    readonly property real sliderTouchArea: defaultFontPixelWidth * 3
    readonly property int _maxTilesForDownload: 100000//_settings ? _settings.maxTilesForDownload.rawValue : 0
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
            setName.text = mapEngineManager.getUniqueName()
        }
        onErrorMessageChanged: {
            errorDialog.visible = true
        }
    }
    function handleChanges() {
        if(isMapInteractive) {
            var xl = 0
            var yl = 0
            var xr = _map.width.toFixed(0) - 1  // Must be within boundaries of visible map
            var yr = _map.height.toFixed(0) - 1 // Must be within boundaries of visible map
            var c0 = _map.toCoordinate(Qt.point(xl, yl), false /* clipToViewPort */)
            var c1 = _map.toCoordinate(Qt.point(xr, yr), false /* clipToViewPort */)
            //            mapEngineManager.updateForCurrentView(c0.longitude, c0.latitude, c1.longitude, c1.latitude, sliderMinZoom.value, sliderMaxZoom.value, mapEngineManager.mapType)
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
        _tileSetListvisible = false
        infoView.visible = false
        _exporTiles.visible = false
        addNewSetView.visible = true
    }

    function showList() {
        _exporTiles.visible = false
        isMapInteractive = false
        _map.visible = true
        _tileSetListvisible = true
        infoView.visible = false
        addNewSetView.visible = false
        mapEngineManager.resetAction();
    }

    function showExport() {
        isMapInteractive = false
        _map.visible = false
        _tileSetListvisible = false
        infoView.visible = false
        addNewSetView.visible = false
        _exporTiles.visible = true
    }

    function showInfo() {
        isMapInteractive = false
        if(_currentSelection && !offlineMapView._currentSelection.deleting) {
            enterInfoView()
        } else
            showList()
    }

    function showInfoObject(obj) {
        _currentSelection = obj
        isMapInteractive = false
        _map.visible = false
        if(_currentSelection && !offlineMapView._currentSelection.deleting) {
            enterInfoView()
        } else
            showList()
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
            tlAnchor.visible = false
            brAnchor.visible = false
            // Some times, for whatever reason, the bounding box is correct (around ETH for instance), but the rectangle is drawn across the planet.
            // When that happens, the "_map.fitViewportToMapItems()" below makes the map to zoom to the entire earth.
            _map.fitViewportToMapItems()
        }
        else if(offlineMapView._currentSelection.defaultSet)
        {
            mapBoundary.visible = false
            tlAnchor.visible = false
            brAnchor.visible = false
        }

        _tileSetListvisible = false
        addNewSetView.visible = false
        infoView.visible = true
        updateMap()
    }

    function leaveInfoView() {
        mapBoundary.visible = false
        _map.center = savedCenter
        _map.zoomLevel = savedZoom
        mapEngineManager.mapType = savedMapType
    }

    function resetMapToDefaults() {
        _map.center = QtPositioning.coordinate(19.970331, 73.661819)//QGroundControl.flightMapPosition
        _map.zoomLevel = 20//QGroundControl.flightMapZoom
    }

    ProgressBarCustom{
        id: commonProgressBar
        visible: false
        anchors.centerIn: parent
        description: LocalStrings.getLocalTextValue("waitdownmaparea")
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

    FileDialog {
        id:             fileDialog
        nameFilters:    ["Tile Sets (*.qgctiledb)"]

        onAccepted: {
            if (mapEngineManager.exportSets(file)) {
                exportToDiskProgress.open()
            } else {
                showList()
            }
            close()
        }

        onRejected: {
            if(!mapEngineManager.importSets(file)) {
                showList();
            }
            close()
        }
    }
    MessageDialog {
        id:         errorDialog
        visible:    false
        text:       mapEngineManager.errorMessage
        icon:       StandardIcon.Critical
        standardButtons: StandardButton.Ok
        title:       LocalStrings.getLocalTextValue("errMsg")
        onYes: {
            errorDialog.visible = false
        }
    }
    MessageBox{
        id: deletAreaMsgBox
        messageDetails: LocalStrings.getLocalTextValue("yes")
        messageDescription:  offlineMapView._currentSelection.defaultSet ?
                                 qsTr("This will delete all tiles INCLUDING the tile sets you have created yourself.\nIs this really what you want?") :
                                 qsTr("Delete %1 and all its tiles.\n\nIs this really what you want?").arg(offlineMapView._currentSelection.name)
        onOkButtonClickSignal: {
            mapmanagerStackView.pop(StackView.Immediate)
            mapEngineManager.deleteTileSet(offlineMapView._currentSelection)
            leaveInfoView()
            deletAreaMsgBox.close()
        }
        onCancelButtonClickSignal:
        {
            deletAreaMsgBox.close()
        }
    }
    Rectangle{
        id: navBar
        height: mainWindowWithStackView.navBar.height
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
    }
    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.top: navBar.bottom
        FlightMap {
            id:                         _map
            anchors.fill:               parent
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
                color:StyleGlobalConsts.getMapBoundryColor()
                border.width: 4
                border.color: "red"
                topLeft {
                    latitude:tlAnchor.coordinate.latitude
                    longitude: tlAnchor.coordinate.longitude
                }
                bottomRight {
                    latitude:brAnchor.coordinate.latitude
                    longitude: brAnchor.coordinate.longitude
                }
                // Add MouseArea for dragging
                MouseArea {
                    id: dragArea
                    anchors.fill: parent
                    drag.target: parent
                    enabled: tlAnchor.visible && brAnchor.visible

                    onPositionChanged: {
                        // Update the rectangle coordinates based on drag movement
                        var deltaLat = dragArea.mouseY / mapBoundary.map.pixelSize
                        var deltaLon = dragArea.mouseX / mapBoundary.map.pixelSize

                        mapBoundary.topLeft.latitude -= deltaLat
                        mapBoundary.topLeft.longitude += deltaLon

                        mapBoundary.bottomRight.latitude -= deltaLat
                        mapBoundary.bottomRight.longitude += deltaLon

                        tlAnchor.coordinate = QtPositioning.coordinate(mapBoundary.topLeft.latitude,mapBoundary.topLeft.longitude)
                        brAnchor.coordinate = QtPositioning.coordinate(mapBoundary.bottomRight.latitude,mapBoundary.bottomRight.longitude)
                    }
                    onReleased: {
                        tlAnchor.visible = true
                        brAnchor.visible = true
                        tlAnchor.coordinate = QtPositioning.coordinate(mapBoundary.topLeft.latitude,mapBoundary.topLeft.longitude)
                        brAnchor.coordinate = QtPositioning.coordinate(mapBoundary.bottomRight.latitude,mapBoundary.bottomRight.longitude)
                        handleChanges()
                    }
                }
            }

            GenericTextMapMarker{
                id: tlAnchor
                coordinate : QtPositioning.coordinate(19.971118381377,73.660852949777)
                enableDrag :true
                visible: true
                color: StyleGlobalConsts.getHomeLocMrkrClr()
                onCoordinateMoving:{
                    if(tlAnchor.x > brAnchor.x)
                        tlAnchor.x = brAnchor.x-0.01
                    if(tlAnchor.y > brAnchor.y)
                        tlAnchor.y = brAnchor.y-0.01
                }
                mouseArea.onReleased: handleChanges()
            }

            GenericTextMapMarker{
                id: brAnchor
                coordinate : QtPositioning.coordinate(19.969242521122,73.66395141997)
                enableDrag :true
                visible: true
                color: StyleGlobalConsts.getHomeLocMrkrClr()
                onCoordinateMoving:{
                    if(brAnchor.x < tlAnchor.x)
                        brAnchor.x = tlAnchor.x+0.01
                    if(brAnchor.y < tlAnchor.y)
                        brAnchor.y = tlAnchor.y+0.01
                }
                mouseArea.onReleased: handleChanges()
            }
            //            MapScale {
            //                anchors.leftMargin:     defaultFontPixelWidth / 2
            //                anchors.bottomMargin:   anchors.leftMargin
            //                anchors.left:           parent.left
            //                anchors.bottom:         parent.bottom
            //                mapControl:             _map
            //                buttonsOnLeft:          true
            //            }

            //-----------------------------------------------------------------
            //-- Show Set Info
            Rectangle {
                id:                 infoView
                anchors.margins:    defaultFontPixelHeight
                anchors.right:      parent.right
                anchors.verticalCenter: parent.verticalCenter
                width:              tileInfoColumn.width  + (defaultFontPixelWidth  * 2)
                height:             tileInfoColumn.height + (defaultFontPixelHeight * 2)
                color:              StyleGlobalConsts.getBackgroundSecondaryColor()
                radius:             defaultFontPixelWidth * 0.5
                visible:            false

                property bool       _extraButton: {
                    if(!offlineMapView._currentSelection)
                        return false;
                    var curSel = offlineMapView._currentSelection;
                    return !_defaultSet && ((!curSel.complete && !curSel.downloading) || (!curSel.complete && curSel.downloading));
                }

                property real       _labelWidth:    defaultFontPixelWidth * 10
                property real       _valueWidth:    defaultFontPixelWidth * 14
                Column {
                    id:                 tileInfoColumn
                    anchors.margins:    defaultFontPixelHeight * 0.5
                    spacing:            defaultFontPixelHeight * 0.5
                    anchors.centerIn:   parent
                    Label {
                        anchors.left:   parent.left
                        anchors.right:  parent.right
                        wrapMode:       Text.WordWrap
                        text:           offlineMapView._currentSelection ? offlineMapView._currentSelection.name : ""
                        visible:        _defaultSet
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                    TextField {
                        id:             editSetName
                        anchors.left:   parent.left
                        anchors.right:  parent.right
                        visible:        !_defaultSet
                        text:           offlineMapView._currentSelection ? offlineMapView._currentSelection.name : ""
                    }
                    Label {
                        anchors.left:   parent.left
                        anchors.right:  parent.right
                        wrapMode:       Text.WordWrap
                        text: {
                            if(offlineMapView._currentSelection) {
                                if(offlineMapView._currentSelection.defaultSet)
                                    return qsTr("System Wide Tile Cache");
                                else
                                    return "(" + offlineMapView._currentSelection.mapTypeStr + ")"
                            } else
                                return "";
                        }
                        horizontalAlignment: Text.AlignHCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }
                    //-- Tile Sets
                    Row {
                        spacing:    defaultFontPixelWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible:    !_defaultSet && mapEngineManager.mapType !== "Copernicus Elevation"
                        Label {
                            text: LocalStrings.getLocalTextValue("zmlvls")
                            width: infoView._labelWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Label {  text: offlineMapView._currentSelection ? (offlineMapView._currentSelection.minZoom + " - " + offlineMapView._currentSelection.maxZoom) : ""
                            horizontalAlignment: Text.AlignRight
                            width: infoView._valueWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                    }
                    Row {
                        spacing:    defaultFontPixelWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible:    !_defaultSet
                        Label {  text: qsTr("Total:");
                            width: infoView._labelWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Label {
                            text: (offlineMapView._currentSelection ? offlineMapView._currentSelection.totalTileCountStr : "") + " (" + (offlineMapView._currentSelection ? offlineMapView._currentSelection.totalTilesSizeStr : "") + ")"
                            horizontalAlignment: Text.AlignRight
                            width: infoView._valueWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                    }
                    Row {
                        spacing:    defaultFontPixelWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible:    offlineMapView && offlineMapView._currentSelection && !_defaultSet && offlineMapView._currentSelection.uniqueTileCount > 0
                        Label {  text: qsTr("Unique:")
                            width: infoView._labelWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Label {  text: (offlineMapView._currentSelection ? offlineMapView._currentSelection.uniqueTileCountStr : "") + " (" + (offlineMapView._currentSelection ? offlineMapView._currentSelection.uniqueTileSizeStr : "") + ")"
                            horizontalAlignment: Text.AlignRight
                            width: infoView._valueWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                    }

                    Row {
                        spacing:    defaultFontPixelWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible:    offlineMapView && offlineMapView._currentSelection && !_defaultSet && !offlineMapView._currentSelection.complete
                        Label {  text: qsTr("Downloaded:")
                            width: infoView._labelWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Label {  text: (offlineMapView._currentSelection ? offlineMapView._currentSelection.savedTileCountStr : "") + " (" + (offlineMapView._currentSelection ? offlineMapView._currentSelection.savedTileSizeStr : "") + ")"
                            horizontalAlignment: Text.AlignRight
                            width: infoView._valueWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                    }
                    Row {
                        spacing:    defaultFontPixelWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible:    offlineMapView && offlineMapView._currentSelection && !_defaultSet && !offlineMapView._currentSelection.complete && offlineMapView._currentSelection.errorCount > 0
                        Label {  text: "Error Count:"
                            width: infoView._labelWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Label {  text: offlineMapView._currentSelection ? offlineMapView._currentSelection.errorCountStr : ""
                            horizontalAlignment: Text.AlignRight
                            width: infoView._valueWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                    }
                    //-- Default Tile Set
                    Row {
                        spacing:    defaultFontPixelWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible:    _defaultSet
                        Label {
                            text: "Size:"
                            width: infoView._labelWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Label { text: offlineMapView._currentSelection ? offlineMapView._currentSelection.savedTileSizeStr  : ""
                            horizontalAlignment: Text.AlignRight
                            width: infoView._valueWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                    }
                    Row {
                        spacing:    defaultFontPixelWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible:    _defaultSet
                        Label {
                            text: "Tile Count:"
                            width: infoView._labelWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        Label { text: offlineMapView._currentSelection ? offlineMapView._currentSelection.savedTileCountStr : ""
                            horizontalAlignment: Text.AlignRight
                            width: infoView._valueWidth
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                    }
                    Row {
                        spacing:    defaultFontPixelWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        GenericRoundButton{
                            textBtn:"Resume Download"
                            visible:    offlineMapView._currentSelection && offlineMapView._currentSelection && !_defaultSet && (!offlineMapView._currentSelection.complete && !offlineMapView._currentSelection.downloading)
                            onClicked: {
                                if(offlineMapView._currentSelection)
                                {
                                    offlineMapView._currentSelection.resumeDownloadTask()
                                    commonProgressBar.start()
                                }
                            }
                        }
                        GenericRoundButton {
                            textBtn:"Cancel Download"
                            visible:    offlineMapView._currentSelection && offlineMapView._currentSelection && !_defaultSet && (!offlineMapView._currentSelection.complete && offlineMapView._currentSelection.downloading)
                            onClicked: {
                                if(offlineMapView._currentSelection)
                                    offlineMapView._currentSelection.cancelDownloadTask()
                            }
                        }
                        GenericRoundButton{
                            textBtn:"Delete"
                            onClicked:  deletAreaMsgBox.show()
                            enabled:    offlineMapView._currentSelection
                        }
                        GenericRoundButton {
                            textBtn:"Ok"
                            visible:    !_defaultSet
                            enabled:    editSetName.text !== ""
                            onClicked: {
                                if(editSetName.text !== _currentSelection.name) {
                                    mapEngineManager.renameTileSet(_currentSelection, editSetName.text)
                                }
                                leaveInfoView()
                                mapmanagerStackView.pop(StackView.Immediate)
                            }
                        }
                        GenericRoundButton {
                            textBtn:        _defaultSet ? "Close" : "Cancel"
                            onClicked: {
                                leaveInfoView()
                                showList()
                                mapmanagerStackView.pop(StackView.Immediate)
                            }
                        }
                    }
                }
            } // Rectangle - infoView

            //-----------------------------------------------------------------
            //-- Add new set
            Item {
                id:             addNewSetView
                anchors.fill:   parent
                visible:        false

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin:     _margins
                    anchors.left:           parent.left
                    spacing:                _margins

                    Button {
                        text: "Show zoom previews"
                        visible:    false//!_showPreview
                        onClicked:  _showPreview = !_showPreview
                    }

                    Map {
                        id:                 minZoomPreview
                        width:              addNewSetView.width / 4
                        height:             addNewSetView.height / 4
                        center:             _map.center
                        activeMapType:      _map.activeMapType
                        zoomLevel:          sliderMinZoom.value
                        gesture.enabled:    false
                        visible:            _showPreview

                        property bool isSatelliteMap: activeMapType.name.indexOf("Satellite") > -1 || activeMapType.name.indexOf("Hybrid") > -1

                        plugin: Plugin { name: "mymap" }

                        //                        MapScale {
                        //                            anchors.leftMargin:     defaultFontPixelWidth / 2
                        //                            anchors.bottomMargin:   anchors.leftMargin
                        //                            anchors.left:           parent.left
                        //                            anchors.bottom:         parent.bottom
                        //                            mapControl:             parent
                        //                            zoomButtonsVisible:     false
                        //                        }

                        Rectangle {
                            anchors.fill:   parent
                            border.color:   _mapAdjustedColor
                            color:         StyleGlobalConsts.getTextFieldDisable()

                            Label {
                                anchors.centerIn:   parent
                                text:               qsTr("Min Zoom: %1").arg(sliderMinZoom.value)
                                clip: true
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                                color: StyleGlobalConsts.getTextPrimaryColor()
                            }
                            MouseArea {
                                anchors.fill:   parent
                                onClicked:      _showPreview = false
                            }
                        }
                    } // Map

                    Map {
                        id:                 maxZoomPreview
                        width:              minZoomPreview.width
                        height:             minZoomPreview.height
                        center:             _map.center
                        activeMapType:      _map.activeMapType
                        zoomLevel:          sliderMaxZoom.value
                        gesture.enabled:    false
                        visible:            _showPreview

                        property bool isSatelliteMap: activeMapType.name.indexOf("Satellite") > -1 || activeMapType.name.indexOf("Hybrid") > -1

                        plugin: Plugin { name: "mymap" }

                        //                        MapScale {
                        //                            anchors.leftMargin:     defaultFontPixelWidth / 2
                        //                            anchors.bottomMargin:   anchors.leftMargin
                        //                            anchors.left:           parent.left
                        //                            anchors.bottom:         parent.bottom
                        //                            mapControl:             parent
                        //                            zoomButtonsVisible:     false
                        //                        }

                        Rectangle {
                            anchors.fill:   parent
                            border.color:   _mapAdjustedColor
                            color:         StyleGlobalConsts.getTextFieldDisable()

                            Label {
                                anchors.centerIn:   parent
                                text:               qsTr("Max Zoom: %1").arg(sliderMaxZoom.value)
                                clip: true
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                                color: StyleGlobalConsts.getTextPrimaryColor()
                            }
                            MouseArea {
                                anchors.fill:   parent
                                onClicked:      _showPreview = false
                            }
                        }
                    } // Map
                }
            } // Item - Add new set view

            //            CenterMapDropButton {
            //                topMargin:          0
            //                anchors.margins:    _margins
            //                anchors.left:       map.left
            //                anchors.top:        map.top
            //                map:                _map
            //                showMission:        false
            //                showAllItems:       false
            //                visible:            addNewSetView.visible
            //            }
        } // Map

        //-- Add new set dialog
        Rectangle {
            anchors.margins:    defaultFontPixelWidth
            anchors.verticalCenter: parent.verticalCenter
            anchors.right:      parent.right
            visible:            addNewSetView.visible
            width:              parent.width * 0.3
            height:             Math.min(parent.height - (anchors.margins * 2), addNewSetFlickable.y + addNewSetColumn.height + addNewSetLabel.anchors.margins)
            color:              StyleGlobalConsts.getBackgroundSecondaryColor()
            radius:             defaultFontPixelWidth * 0.5

            //-- Eat mouse events
            //            MouseArea {
            //                anchors.fill: parent
            //            }

            Label {
                id:                 addNewSetLabel
                anchors.margins:    defaultFontPixelHeight / 2
                anchors.top:        parent.top
                anchors.left:       parent.left
                anchors.right:      parent.right
                wrapMode:           Text.WordWrap
                text:               "Add New Set"
                horizontalAlignment: Text.AlignHCenter
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            Flickable {
                id:                     addNewSetFlickable
                anchors.leftMargin:     defaultFontPixelWidth
                anchors.rightMargin:    anchors.leftMargin
                anchors.topMargin:      defaultFontPixelWidth / 3
                anchors.bottomMargin:   anchors.topMargin
                anchors.top:            addNewSetLabel.bottom
                anchors.left:           parent.left
                anchors.right:          parent.right
                anchors.bottom:         parent.bottom
                clip:                   true
                contentHeight:          addNewSetColumn.height
                Column {
                    id:                 addNewSetColumn
                    anchors.left:       parent.left
                    anchors.right:      parent.right
                    spacing:            defaultFontPixelHeight * 0.5
                    Column {
                        spacing:            defaultFontPixelHeight * 0.25
                        anchors.left:       parent.left
                        anchors.right:      parent.right
                        Label {
                            text: "Name:"
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        TextField {
                            id:             setName
                            anchors.left:   parent.left
                            anchors.right:  parent.right
                        }
                    }

                    Column {
                        spacing:            defaultFontPixelHeight * 0.25
                        anchors.left:       parent.left
                        anchors.right:      parent.right
                        Label {
                            text:"Map type:"
                            visible:    !_saveRealEstate
                            clip: true
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                            color: StyleGlobalConsts.getTextPrimaryColor()
                        }
                        ComboBox {
                            id:             mapCombo
                            anchors.left:   parent.left
                            anchors.right:  parent.right
                            model:          mapEngineManager.mapList
                            onActivated: {
                                mapEngineManager.mapType = textAt(index)
                                //                                _map.updateActiveMapType()
                                updateMap()
                                //                                mapEngineManager.loadTileSets()
                                //                                resetMapToDefaults()
                                //                                handleChanges()
                            }
                            Component.onCompleted: {
                                var index = mapCombo.find(mapEngineManager.mapType)
                                if (index === -1) {
                                    console.warn("Active map name not in combo", mapEngineManager.mapType)
                                } else {
                                    mapCombo.currentIndex = index
                                }
                                console.warn("Active map :", mapEngineManager.mapType)
                            }
                        }
                        CheckBox {
                            visible: false
                            anchors.left:   parent.left
                            anchors.right:  parent.right
                            text:"Fetch elevation data"
                            checked:        mapEngineManager.fetchElevation
                            onClicked: {
                                mapEngineManager.fetchElevation = checked
                                handleChanges()
                            }
                        }
                    }

                    Rectangle {
                        anchors.left:   parent.left
                        anchors.right:  parent.right
                        height:         zoomColumn.height + defaultFontPixelHeight * 0.5
                        color:          StyleGlobalConsts.getBackgroundSecondaryColor()
                        border.color:   "grey"
                        radius:         defaultFontPixelWidth * 0.5

                        Column {
                            id:                 zoomColumn
                            spacing:            defaultFontPixelHeight * 0.5
                            anchors.margins:    defaultFontPixelHeight * 0.25
                            anchors.top:        parent.top
                            anchors.left:       parent.left
                            anchors.right:      parent.right

                            Label {
                                text:"Min/Max Zoom Levels"
                                anchors.horizontalCenter: parent.horizontalCenter
                                clip: true
                                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                                color: StyleGlobalConsts.getTextPrimaryColor()
                            }

                            Slider {
                                id:                         sliderMinZoom
                                anchors.left:               parent.left
                                anchors.right:              parent.right
                                height:                     sliderTouchArea * 1.25
                                from:                       minZoomLevel
                                to:                         maxZoomLevel
                                stepSize:                   1
                                live:                       true
                                property bool _updateSetting: false
                                Component.onCompleted: {
                                    sliderMinZoom.value = mapEngineManager.minZoomLevelDownload
                                    _updateSetting = true
                                }
                                onValueChanged: {
                                    if(sliderMinZoom.value > sliderMaxZoom.value) {
                                        sliderMaxZoom.value = sliderMinZoom.value
                                    }
                                    if (_updateSetting) {
                                        // Don't update setting until after Component.onCompleted since bad values come through before that
                                        mapEngineManager.minZoomLevelDownload = value
                                    }
                                    handleChanges()
                                }
                                handle: Rectangle {
                                    x: sliderMinZoom.leftPadding + sliderMinZoom.visualPosition  * (sliderMinZoom.availableWidth - width)
                                    y: sliderMinZoom.topPadding  + sliderMinZoom.availableHeight * 0.5 - height * 0.5
                                    implicitWidth:  sliderTouchArea
                                    implicitHeight: sliderTouchArea
                                    radius:         sliderTouchArea * 0.5
                                    color:          StyleGlobalConsts.getThemeColor()
                                    border.width:   1
                                    border.color:   StyleGlobalConsts.getOffineMapClr()
                                    Label {
                                        text:               sliderMinZoom.value
                                        anchors.centerIn:   parent
                                        clip: true
                                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                                        color: StyleGlobalConsts.getTextPrimaryColor()
                                    }
                                }
                            } // Slider - min zoom

                            Slider {
                                id:                         sliderMaxZoom
                                anchors.left:               parent.left
                                anchors.right:              parent.right
                                height:                     sliderTouchArea * 1.25
                                from:                       minZoomLevel
                                to:                         maxZoomLevel
                                stepSize:                   1
                                live:                       true
                                property bool _updateSetting: false
                                Component.onCompleted: {
                                    sliderMaxZoom.value = mapEngineManager.maxZoomLevelDownload
                                    _updateSetting = true
                                }
                                onValueChanged: {
                                    if(sliderMaxZoom.value < sliderMinZoom.value) {
                                        sliderMinZoom.value = sliderMaxZoom.value
                                    }
                                    if (_updateSetting) {
                                        // Don't update setting until after Component.onCompleted since bad values come through before that
                                        mapEngineManager.maxZoomLevelDownload = value
                                    }
                                    handleChanges()
                                }
                                handle: Rectangle {
                                    x: sliderMaxZoom.leftPadding + sliderMaxZoom.visualPosition  * (sliderMaxZoom.availableWidth - width)
                                    y: sliderMaxZoom.topPadding  + sliderMaxZoom.availableHeight * 0.5 - height * 0.5
                                    implicitWidth:  sliderTouchArea
                                    implicitHeight: sliderTouchArea
                                    radius:         sliderTouchArea * 0.5
                                    color:          StyleGlobalConsts.getThemeColor()
                                    border.width:   1
                                    border.color:   StyleGlobalConsts.getOffineMapClr()
                                    Label {
                                        text:               sliderMaxZoom.value
                                        anchors.centerIn:   parent
                                        clip: true
                                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                                        color: StyleGlobalConsts.getTextPrimaryColor()
                                    }
                                }
                            } // Slider - max zoom

                            GridLayout {
                                columns:    2
                                rowSpacing: defaultFontPixelHeight * 0.5
                                Label {
                                    text:"Tile Count:"
                                    clip: true
                                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                                    color: StyleGlobalConsts.getTextPrimaryColor()
                                }
                                Label {
                                    text:            mapEngineManager.tileCountStr
                                    clip: true
                                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                                    color: StyleGlobalConsts.getTextPrimaryColor()
                                }

                                Label {
                                    text:"Est Size:"
                                    clip: true
                                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                                    color: StyleGlobalConsts.getTextPrimaryColor()
                                }
                                Label {
                                    text:           mapEngineManager.tileSizeStr
                                    clip: true
                                    font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                                    font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                                    color: StyleGlobalConsts.getTextPrimaryColor()
                                }
                            }
                        } // Column - Zoom info
                    } // Rectangle - Zoom info

                    Label {
                        text:"Too many tiles"
                        visible:    _tooManyTiles
                        anchors.horizontalCenter: parent.horizontalCenter
                        clip: true
                        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                        font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                        color: StyleGlobalConsts.getTextPrimaryColor()
                    }

                    Row {
                        id: addButtonRow
                        spacing: defaultFontPixelWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        GenericRoundButton{
                            textBtn:"Download"
                            enabled:    !_tooManyTiles && setName.text.length > 0
                            onClicked: {
                                if(mapEngineManager.findName(setName.text)) {
                                    duplicateName.visible = true
                                } else {
                                    offlineMapView._currentSelection = mapEngineManager.startDownload(setName.text, mapEngineManager.mapType);
                                    commonProgressBar.start()
                                }
                            }
                        }
                        GenericRoundButton{
                            textBtn:  qsTr("Cancel")
                            onClicked: {
                                mapmanagerStackView.pop(StackView.Immediate)
                            }
                        }
                    }

                } // Column
            } // Flickable
        } // Rectangle - Add new set dialog

        Row {
            id:                 _listButtonRow
            visible:            _tileSetListvisible
            spacing:            _margins
            anchors.bottom:     parent.bottom
            anchors.margins:    defaultFontPixelWidth
            anchors.horizontalCenter: parent.horizontalCenter
            Button {
                text: "Import"
                width:          _buttonSize
                visible:        true
                onClicked: {
                    mapEngineManager.importAction = AeroMapEngineController.ActionNone
                    importDialog.open()
                }
            }
            Button {
                text:"Export"
                width:          _buttonSize
                visible:        true
                onClicked:      showExport()
            }
        }

        //-- Export Tile Sets
        Flickable {
            id:                 _exporTiles
            clip:               true
            visible:            false
            anchors.margins:    defaultFontPixelWidth
            anchors.top:        parent.top
            anchors.bottom:     _exportButtonRow.top
            anchors.left:       parent.left
            anchors.right:      parent.right
            contentHeight:      _exportList.height
            Column {
                id:         _exportList
                width:      Math.min(_exporTiles.width, (defaultFontPixelWidth  * 50).toFixed(0))
                spacing:    defaultFontPixelHeight * 0.5
                anchors.horizontalCenter: parent.horizontalCenter
                Label {
                    text:"Select Tile Sets to Export"
                    font.pointSize: mediumFontPointSize
                }
                Item { width: 1; height: defaultFontPixelHeight; }
                Repeater {
                    model: mapEngineManager.tileSets
                    delegate: CheckBox {
                        text:           object.name
                        checked:        object.selected
                        onClicked:      object.selected = checked
                        Connections {
                            // This connection should theoretically not be needed since the `checked: object.selected` binding should work.
                            // But for some reason when the user clicks the check box taht binding breaks. Which in turns causes
                            // Select All/None to update the internal state but check box visible state is out of sync
                            target:             object
                            onSelectedChanged:  checked = object.selected
                        }
                    }
                }
            }
        }
        Row {
            id:                 _exportButtonRow
            visible:            _exporTiles.visible
            spacing:            _margins
            anchors.bottom:     parent.bottom
            anchors.margins:    defaultFontPixelWidth
            anchors.horizontalCenter: parent.horizontalCenter
            Button {
                text: "Select All"
                width:          _bigButtonSize
                onClicked:      mapEngineManager.selectAll()
            }
            Button {
                text: "Select None"
                width:          _bigButtonSize
                onClicked:      mapEngineManager.selectNone()
            }
            Button {
                text:"Export"
                width:          _bigButtonSize
                enabled:        mapEngineManager.selectedCount > 0
                onClicked: {
                    fileDialog.title = "Export Tile Set"
                    fileDialog.selectExisting = false
                    fileDialog.open()
                }
            }
            Button {
                text:"Cancel"
                width:          _bigButtonSize
                onClicked:       showList()
            }
        }
    }

    Popup {
        id:exportToDiskProgress
        width:offlineMapView.width  * 0.666
        height:offlineMapView.height * 0.333
        modal:true
        focus:true
        parent:Overlay.overlay
        x:Math.round((offlineMapView.width  - width)  * 0.5)
        y:Math.round((offlineMapView.height - height) * 0.5)
        closePolicy:Popup.NoAutoClose
        background: Rectangle {
            anchors.fill:parent
            color:"grey"
            border.color:StyleGlobalConsts.getOfflinnColor()
            radius:defaultFontPixelWidth
        }
        Column {
            id: exportCol
            spacing:defaultFontPixelHeight
            width:parent.width
            anchors.centerIn:parent
            Label {
                text:mapEngineManager.importAction === AeroMapEngineController.ActionExporting ? "Tile Set Export Progress": "Tile Set Export Completed"
                font.family:mainWindowWithStackView.aeroGCSDefaultFonts
                font.pointSize:mediumFontPointSize
                anchors.horizontalCenter: parent.horizontalCenter
            }
            ProgressBar {
                width:parent.width * 0.45
                from:0
                to:100
                value:mapEngineManager.actionProgress
                anchors.horizontalCenter: parent.horizontalCenter
            }
            BusyIndicator {
                visible:mapEngineManager ? mapEngineManager.importAction === AeroMapEngineController.ActionExporting : false
                running:mapEngineManager ? mapEngineManager.importAction === AeroMapEngineController.ActionExporting : false
                width:exportCloseButton.height
                height:exportCloseButton.height
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Button {
                id:exportCloseButton
                text:"Close"
                width:_buttonSize
                visible:mapEngineManager.exporting
                anchors.horizontalCenter: parent.horizontalCenter
                onClicked: {
                    exportToDiskProgress.close()
                }
            }
        }
    }

    Popup {
        id:importDialog
        width:offlineMapView.width  * 0.666
        height:importCol.height  * 1.5
        modal:true
        focus:true
        parent:Overlay.overlay
        x:Math.round((offlineMapView.width  - width)  * 0.5)
        y:Math.round((offlineMapView.height - height) * 0.5)
        closePolicy:Popup.NoAutoClose
        background: Rectangle {
            anchors.fill:   parent
            color:          StyleGlobalConsts.getImprtDialogClr()
            border.color:   StyleGlobalConsts.getOfflinnColor()
            radius:         defaultFontPixelWidth
        }
        Column {
            id:importCol
            spacing:defaultFontPixelHeight
            width:parent.width
            anchors.centerIn:parent
            Label {
                text: {
                    if(mapEngineManager.importAction === AeroMapEngineController.ActionNone) {
                        return "Map Tile Set Import";
                    } else if(mapEngineManager.importAction === AeroMapEngineController.ActionImporting) {
                        return "Map Tile Set Import Progress";
                    } else {
                        return "Map Tile Set Import Completed";
                    }
                }
                font.family:mainWindowWithStackView.aeroGCSDefaultFonts
                font.pointSize:mediumFontPointSize
                anchors.horizontalCenter: parent.horizontalCenter
            }
            ProgressBar {
                width:parent.width * 0.45
                from:0
                to:100
                visible:mapEngineManager.importAction === AeroMapEngineController.ActionImporting
                value:mapEngineManager.actionProgress
                anchors.horizontalCenter: parent.horizontalCenter
            }
            BusyIndicator {
                visible:mapEngineManager.importAction === AeroMapEngineController.ActionImporting
                running:mapEngineManager.importAction === AeroMapEngineController.ActionImporting
                width:defaultFontPixelWidth * 2
                height:width
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Column {
                id:mapSetButtons
                spacing:defaultFontPixelHeight
                width:defaultFontPixelWidth * 24
                anchors.horizontalCenter: parent.horizontalCenter
                RadioButton {
                    text:"Append to existing set"
                    checked:!mapEngineManager.importReplace
                    onClicked:mapEngineManager.importReplace = !checked
                    visible:mapEngineManager.importAction === AeroMapEngineController.ActionNone
                }
                RadioButton {
                    text:"Replace existing set"
                    checked:mapEngineManager.importReplace
                    onClicked:mapEngineManager.importReplace = checked
                    visible:mapEngineManager.importAction === AeroMapEngineController.ActionNone
                }
            }
            Button {
                text:"Close"
                width:_bigButtonSize * 1.25
                visible:mapEngineManager.importAction === AeroMapEngineController.ActionDone
                anchors.horizontalCenter: parent.horizontalCenter
                onClicked: {
                    showList();
                    importDialog.close()
                }
            }
            Row {
                spacing:            _margins
                visible:            mapEngineManager.importAction === AeroMapEngineController.ActionNone
                anchors.horizontalCenter: parent.horizontalCenter
                Button {
                    text:"Import"
                    width:_bigButtonSize * 1.25
                    onClicked: {
                        importDialog.close()
                        fileDialog.title = "Import Tile Set"
                        fileDialog.selectExisting = true
                        fileDialog.openForLoad()
                    }
                }
                Button {
                    text:"Cancel"
                    width:_bigButtonSize * 1.25
                    onClicked: {
                        showList();
                        importDialog.close()
                    }
                }
            }
        }
    }
}
