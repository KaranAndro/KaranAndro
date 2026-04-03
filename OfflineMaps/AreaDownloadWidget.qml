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
import GCSLogsLib 1.0

Rectangle {
    id:offlineMapView
    width:             StyleGlobalConsts.windowWidth() * 0.19
    height:             StyleGlobalConsts.windowHeight() * 0.495
    color:              StyleGlobalConsts.getBackgroundPrimaryColor()
    radius:             defaultFontPixelWidth * 0.5
    z :10

    property var    _currentSelection:  null
    property var _map: undefined
    property var mapEngineManager: AeroMapEngineController
    property int defaultFontPixelHeight: 12
    property int defaultFontPixelWidth: 10
    property int defaultFontPointSize: 13
    property int mediumFontPointSize: 13
    property int smallFontPointSize: 10

    property var    savedCenter:        undefined
    property real   savedZoom:          3
    property var    savedMapType:       undefined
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

    readonly property int _maxTilesForDownload: 9250//_settings ? _settings.maxTilesForDownload.rawValue : 0

    property var mapBoundary: undefined

    signal close()

    function savedOldCenter()
    {
        updateMap()
        savedCenter = _map.toCoordinate(Qt.point(_map.width / 2, _map.height / 2), false /* clipToViewPort */)
    }

    Connections {
        target: mapEngineManager
        onTileSetsChanged: {
            setName.text = mapEngineManager.getUniqueName()
        }
        onErrorMessageChanged: {
            errorDialog.show()
        }
    }

    function handleChanges() {
        var xl = 0
        var yl = 0
        var xr = _map.width.toFixed(0) - 1  // Must be within boundaries of visible map
        var yr = _map.height.toFixed(0) - 1 // Must be within boundaries of visible map
        var c0 = _map.toCoordinate(Qt.point(xl, yl), false /* clipToViewPort */)
        var c1 = _map.toCoordinate(Qt.point(xr, yr), false /* clipToViewPort */)
        //            mapEngineManager.updateForCurrentView(c0.longitude, c0.latitude, c1.longitude, c1.latitude, sliderMinZoom.value, sliderMaxZoom.value, mapEngineManager.mapType)
        mapEngineManager.updateForCurrentView(mapBoundary.topLeft.longitude, mapBoundary.topLeft.latitude, mapBoundary.bottomRight.longitude, mapBoundary.bottomRight.latitude, sliderMaxZoom.first.value, sliderMaxZoom.second.value, mapEngineManager.mapType)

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
        mapEngineManager.loadTileSets()
        handleChanges()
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
        //        savedCenter = _map.toCoordinate(Qt.point(_map.width / 2, _map.height / 2), false /* clipToViewPort */)
        //        savedZoom = _map.zoomLevel
        //        savedMapType = mapEngineManager.mapType
        infoView.updateInfoField()
        addNewSetColumn.visible = false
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
            //            _map.fitViewportToMapItems()
        }

        _tileSetListvisible = false
        updateMap()
    }

    function leaveInfoView() {
        componentGrouping.allshowComponentsVisibility()
        offlineMapView.visible = false
        _map.center = savedCenter
        _map.zoomLevel = savedZoom
        mapEngineManager.mapType = savedMapType.name
        close()
    }

    function open()
    {
        offlineMapView.visible = true
        addNewSetColumn.visible = true
        cancelButton.setActive(false)
        downldButton.setActive(true)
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
        commonProgressBar.end()
        downlaodCompleteMSg.show()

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
        return 100
    }

    MessageBox{
        id: errorDialog
        messageDetails:  mapEngineManager.errorMessage
        onOkButtonClickSignal: {
            errorDialog.hide()
        }
    }


    MessageBox{
        id: downlaodCompleteMSg
        messageDescription: LocalStrings.getLocalTextValue("areadoensucs")
        onOkButtonClickSignal: {
            downlaodCompleteMSg.hide()
            leaveInfoView()
        }
    }
    Rectangle{
        id:labelRec
        height:parent.height*0.075
        width:parent.width
        color:StyleGlobalConsts.getBackgroundSecondaryColor()
        radius: parent.radius

        Rectangle{
            height:parent.height*0.7
            width:parent.width
            color:StyleGlobalConsts.getBackgroundSecondaryColor()
            anchors.bottom: parent.bottom

            Label {
                id:addNewSetLabel
                text: LocalStrings.getLocalTextValue("addnwoffarea")
                anchors.left: parent.left
                anchors.leftMargin: parent.width*0.132
                anchors.bottom:  parent.bottom
                anchors.bottomMargin: parent.height*0.335
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize:StyleGlobalConsts.getRPASettingsLabelPixelSize()
                color: StyleGlobalConsts.getTabbarSelectionColor()
            }
        }
    }

    GCSSeperator{
        id : seperator
        width: parent.width*0.7
        height: 2
        anchors.top: labelRec.bottom
        color: StyleGlobalConsts.getThemeColor()
        opacity: 1.0
    }

    Column {
        id: addNewSetColumn
        anchors.horizontalCenter : parent.horizontalCenter
        width: parent.width *0.85
        height:  parent.height *0.8
        anchors.top: seperator.bottom
        anchors.topMargin: parent.width *0.18
        spacing: offlineMapView.height * 0.092

        GenericRectangle{
            id: setName
            anchors.left: parent.left
            anchors.right: parent.right
            textBoxTitle: LocalStrings.getLocalTextValue("name")
            validator:RegExpValidator { regExp: /^[\x00-\x7F]*$/ }
            maximumLength:50
        }

        GenericComboBox {
            id : mapCombo
            anchors.left:   parent.left
            anchors.right:  parent.right
            model:mapEngineManager.mapList
            isHighlightedEnable : false
            titleText: LocalStrings.getLocalTextValue("mtyp")

            onActivated: {
                mapEngineManager.mapType = textAt(index)
                updateMap()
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
            text:  LocalStrings.getLocalTextValue("feteledata")
            checked:        mapEngineManager.fetchElevation
            onClicked: {
                mapEngineManager.fetchElevation = checked
                handleChanges()
            }
        }

        Rectangle {
            id:rec
            anchors.left:   parent.left
            anchors.right:  parent.right
            height:         zoomColumn.height + defaultFontPixelHeight * 0.5
            color:         StyleGlobalConsts.getBackgroundPrimaryColor()
            radius:         defaultFontPixelWidth * 0.5

            Text{
                id:mainlabelZoom
                text:LocalStrings.getLocalTextValue("zmlvl")
                anchors.bottom: rec.top
                anchors.bottomMargin: rec.height*0.03
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
                color:StyleGlobalConsts.getTextPrimaryColor()
            }

            Column {
                id:                 zoomColumn
                spacing:            defaultFontPixelHeight * 0.8
                anchors.topMargin: defaultFontPixelHeight-8.5
                width: rec.width
                anchors.top:        parent.top
                anchors.left:       parent.left
                anchors.right:      parent.right

                RangeSlider {
                    id: sliderMaxZoom
                    z:10
                    anchors.left: parent.left
                    anchors.right: parent.right
                    from: minZoomLevel
                    to: maxZoomLevel
                    first.value: mapEngineManager.minZoomLevelDownload
                    second.value: mapEngineManager.maxZoomLevelDownload
                    live: true
                    width: parent.width
                    background: Rectangle {
                        id: gcsSliderRectangle
                        x: sliderMaxZoom.leftPadding
                        y: sliderMaxZoom.topPadding + sliderMaxZoom.availableHeight / 2 - height / 2
                        implicitWidth: StyleGlobalConsts.getRectHeight() * 0.4
                        implicitHeight: StyleGlobalConsts.getRectHeight() * 0.014
                        width: sliderMaxZoom.availableWidth
                        height: gcsSliderRectangle.implicitHeight
                        radius: StyleGlobalConsts.defaultButtonRadius()
                        color: StyleGlobalConsts.getSliderBckGrdColor()
                        Rectangle {
                            anchors.right: parent.right
                            width:sliderMaxZoom.second.visualPosition + (sliderMaxZoom.availableWidth-handleRect2.x)
                            height: parent.height
                            color: StyleGlobalConsts.getThemeColor()
                            radius: StyleGlobalConsts.defaultButtonRadius()
                        }
                        Rectangle{
                            width: sliderMaxZoom.first.visualPosition * sliderMaxZoom.availableWidth
                            height: parent.height
                            color: StyleGlobalConsts.getThemeColor()
                            radius: StyleGlobalConsts.defaultButtonRadius()
                        }
                    }

                    property bool _updateSetting: false

                    first.onMoved: {
                        if (first.value > second.value) {
                            second.value = first.value
                        }
                        if (_updateSetting) {
                            mapEngineManager.minZoomLevelDownload = value
                        }
                        handleChanges()
                    }
                    second.onMoved: {
                        if (second.value < first.value) {
                            first.value = second.value
                        }
                        if (_updateSetting) {
                            mapEngineManager.maxZoomLevelDownload = value
                        }
                        handleChanges()
                    }
                    first.handle: Rectangle {
                        id: handleRect
                        x: sliderMaxZoom.leftPadding + sliderMaxZoom.first.visualPosition * (sliderMaxZoom.availableWidth - width)
                        y: sliderMaxZoom.topPadding + sliderMaxZoom.availableHeight / 2 - height / 2
                        implicitWidth: (gcsSliderRectangle.height * 1.15) + txt1.contentWidth
                        implicitHeight: gcsSliderRectangle.height * 1.39
                        color: StyleGlobalConsts.getTabbarSelectionColor()
                        Label {
                            id:txt1
                            anchors.centerIn: parent
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()*0.9
                            color: StyleGlobalConsts.getBackgroundPrimaryColor()
                            text: (sliderMaxZoom.first.value).toFixed(0)
                        }
                    }

                    second.handle: Rectangle {
                        id:handleRect2
                        x: sliderMaxZoom.leftPadding + sliderMaxZoom.second.visualPosition * (sliderMaxZoom.availableWidth - width)
                        y: sliderMaxZoom.topPadding + sliderMaxZoom.availableHeight / 2 - height / 2
                        implicitWidth: (gcsSliderRectangle.height * 1.15) + txt2.contentWidth
                        implicitHeight: gcsSliderRectangle.height * 1.39
                        color:StyleGlobalConsts.getTabbarSelectionColor()
                        Label {
                            id: txt2
                            anchors.centerIn: parent
                            font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                            font.pixelSize: StyleGlobalConsts.getMinMaxLabelPixelSize()*0.9
                            color: StyleGlobalConsts.getBackgroundPrimaryColor()
                            text: (sliderMaxZoom.second.value).toFixed(0)
                        }
                    }
                }
            } // Column - Zoom info
        } // Rectangle - Zoom info

    } // Column

    Label{
        id:minLabel11
        text: LocalStrings.getLocalTextValue("min1")
        clip: true
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        color:StyleGlobalConsts.getTextPrimaryColor()
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height*0.4
        anchors.left: parent.left
        anchors.leftMargin: parent.width*0.09
    }

    Label {
        id : maxlbl
        text: LocalStrings.getLocalTextValue("min20")
        clip: true
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        color:StyleGlobalConsts.getTextPrimaryColor()
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height*0.4
        anchors.right: parent.right
        anchors.rightMargin: parent.width*0.09
    }

    Label {
        id:tileCountLbl
        text: LocalStrings.getLocalTextValue("tilecnt")
        clip: true
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        color:StyleGlobalConsts.getTextPrimaryColor()
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height*0.32
        anchors.left: parent.left
        anchors.leftMargin: parent.width*0.09
    }
    Label {
        text: mapEngineManager.tileCountStr
        clip: true
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        color:StyleGlobalConsts.getTextPrimaryColor()
        anchors.left: tileCountLbl.right
        anchors.leftMargin: parent.width*0.05
        anchors.top: tileCountLbl.top
    }

    Label {
        id:sixeLbl
        text: LocalStrings.getLocalTextValue("estsz")
        clip: true
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        color:StyleGlobalConsts.getTextPrimaryColor()
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height*0.255
        anchors.left: parent.left
        anchors.leftMargin: parent.width*0.09
    }
    Label {
        text:           mapEngineManager.tileSizeStr
        clip: true
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        color:StyleGlobalConsts.getTextPrimaryColor()
        anchors.left: sixeLbl.right
        anchors.leftMargin: parent.width*0.05
        anchors.top: sixeLbl.top
    }

    GenericRoundButton{
        id:downldButton
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height*0.09
        anchors.right: parent.right
        anchors.rightMargin: parent.width*0.09
        textBtn: LocalStrings.getLocalTextValue("download")
        enabled:    !_tooManyTiles //&& setName.text.length > 0
        visible:  !_tooManyTiles
        isActive: true
        onClicked: {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkOn")+" "+LocalStrings.getLocalTextValue("download"))
            if(mapEngineManager.findName(setName.text)) {
                errorDialog.messageDescription=LocalStrings.getLocalTextValue("namAlrdyEtrAtherName")
                errorDialog.show()

            } else if(setName.text===""){
                errorDialog.messageDescription= LocalStrings.getLocalTextValue("plsEntrName")
                errorDialog.show()
            }

            else {
                offlineMapView._currentSelection = mapEngineManager.startDownload(setName.text, mapEngineManager.mapType);
                GCSLogs.i(t, LocalStrings.getLocalLogsTextValue("strtdDwnlNm") + setName.text+ LocalStrings.getLocalLogsTextValue("andMapTyp") +mapEngineManager.mapType+" "+LocalStrings.getLocalTextValue("tilecnt")+mapEngineManager.tileCountStr+" "+LocalStrings.getLocalTextValue("estsz")+" "+mapEngineManager.tileSizeStr)
                commonProgressBar.start()
            }
        }
    }

    Label {
        text: LocalStrings.getLocalTextValue("tomntls")
        visible:    _tooManyTiles
        anchors.verticalCenter: downldButton.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: parent.width*0.09
        clip: true
        font.family: mainWindowWithStackView.aeroGCSDefaultFonts
        font.pixelSize: StyleGlobalConsts.getTextEditLabelPixelSize()
        color:StyleGlobalConsts.getTextPrimaryColor()
    }

    GenericRoundButton{
        id:cancelButton
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height*0.09
        anchors.right: downldButton.left
        anchors.rightMargin: parent.width*0.07
        textBtn: LocalStrings.getLocalTextValue("cancel")
        isActive: true
        onClicked: {
            GCSLogs.i(t,LocalStrings.getLocalLogsTextValue("clkOn")+" "+LocalStrings.getLocalTextValue("cancel")+LocalStrings.getLocalLogsTextValue("btnOfflnMap"))
            leaveInfoView()
        }
    }

    Column {
        id : infoView
        visible: !addNewSetColumn.visible
        anchors.horizontalCenter : parent.horizontalCenter
        width: parent.width *0.9
        spacing:            offlineMapView.height * 0.06
        function updateInfoField()
        {
            editSetName.text = offlineMapView._currentSelection.name
            mapTypeStr.text = "(" + offlineMapView._currentSelection.mapTypeStr + ")"
            zoomLevelStr.text = offlineMapView._currentSelection ? (offlineMapView._currentSelection.minZoom + " - " + offlineMapView._currentSelection.maxZoom) : ""
            totalStr.text = (offlineMapView._currentSelection ? offlineMapView._currentSelection.totalTileCountStr : "") + " (" + (offlineMapView._currentSelection ? offlineMapView._currentSelection.totalTilesSizeStr : "") + ")"
            uniqueStr.text = (offlineMapView._currentSelection ? offlineMapView._currentSelection.uniqueTileCountStr : "") + " (" + (offlineMapView._currentSelection ? offlineMapView._currentSelection.uniqueTileSizeStr : "") + ")"
            downloadedStr.text = (offlineMapView._currentSelection ? offlineMapView._currentSelection.savedTileCountStr : "") + " (" + (offlineMapView._currentSelection ? offlineMapView._currentSelection.savedTileSizeStr : "") + ")"
            errorStr.text = offlineMapView._currentSelection ? offlineMapView._currentSelection.errorCountStr : ""
            editSetName.visible = true
            mapTypeStr.visible = true
            zoomLevelStr.visible = true
            totalStr.visible = true
            uniqueStr.visible = true
            downloadedStr.visible = true
            errorStr.visible = true
        }

        TextField {
            id:             editSetName
            anchors.left:   parent.left
            anchors.right:  parent.right
            text:           offlineMapView._currentSelection ? offlineMapView._currentSelection.name : ""
        }
        Label {
            id : mapTypeStr
            anchors.left:   parent.left
            anchors.right:  parent.right
            wrapMode:       Text.WordWrap
            text: {
                if(offlineMapView._currentSelection)
                    return "(" + offlineMapView._currentSelection.mapTypeStr + ")"
                else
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
                width: parent.width * 0.5
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            Label {
                id : zoomLevelStr
                text: offlineMapView._currentSelection ? (offlineMapView._currentSelection.minZoom + " - " + offlineMapView._currentSelection.maxZoom) : ""
                horizontalAlignment: Text.AlignRight
                width: parent.width * 0.5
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
            Label {
                text: LocalStrings.getLocalTextValue("ttl")
                width: parent.width * 0.5
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            Label {
                id : totalStr
                text: (offlineMapView._currentSelection ? offlineMapView._currentSelection.totalTileCountStr : "") + " (" + (offlineMapView._currentSelection ? offlineMapView._currentSelection.totalTilesSizeStr : "") + ")"
                horizontalAlignment: Text.AlignRight
                width: parent.width * 0.5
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
            Label {
                text: LocalStrings.getLocalTextValue("unq")
                width: parent.width * 0.5
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            Label {
                id : uniqueStr
                text: (offlineMapView._currentSelection ? offlineMapView._currentSelection.uniqueTileCountStr : "") + " (" + (offlineMapView._currentSelection ? offlineMapView._currentSelection.uniqueTileSizeStr : "") + ")"
                horizontalAlignment: Text.AlignRight
                width: parent.width * 0.5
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
            Label {  text: LocalStrings.getLocalTextValue("dnlded")
                width: parent.width * 0.5
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            Label {
                id : downloadedStr
                text: (offlineMapView._currentSelection ? offlineMapView._currentSelection.savedTileCountStr : "") + " (" + (offlineMapView._currentSelection ? offlineMapView._currentSelection.savedTileSizeStr : "") + ")"
                horizontalAlignment: Text.AlignRight
                width: parent.width * 0.5
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
        }
        Row {
            spacing:    defaultFontPixelWidth
            anchors.horizontalCenter: parent.horizontalCenter
            visible:   offlineMapView._currentSelection && !_defaultSet && !offlineMapView._currentSelection.complete && offlineMapView._currentSelection.errorCount > 0
            Label {  text: LocalStrings.getLocalTextValue("errcnt")
                width: parent.width * 0.5
                clip: true
                font.family: mainWindowWithStackView.aeroGCSDefaultFonts
                font.pixelSize: StyleGlobalConsts.getTextEditPixelSize()
                color: StyleGlobalConsts.getTextPrimaryColor()
            }
            Label {
                id : errorStr
                text: offlineMapView._currentSelection ? offlineMapView._currentSelection.errorCountStr : ""
                horizontalAlignment: Text.AlignRight
                width: parent.width * 0.5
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
                textBtn:   LocalStrings.getLocalTextValue("rsmdnl")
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
                radius:24
                textBtn: LocalStrings.getLocalTextValue("cnldnld")
                visible:    offlineMapView._currentSelection && offlineMapView._currentSelection && !_defaultSet && (!offlineMapView._currentSelection.complete && offlineMapView._currentSelection.downloading)
                onClicked: {
                    if(offlineMapView._currentSelection)
                        offlineMapView._currentSelection.cancelDownloadTask()
                }
            }
            GenericRoundButton{
                textBtn:  LocalStrings.getLocalTextValue("delete")
                onClicked:  deletAreaMsgBox.show()
                enabled:    offlineMapView._currentSelection
            }
            GenericRoundButton {
                textBtn:   LocalStrings.getLocalTextValue("ok")
                visible:    !_defaultSet
                enabled:    editSetName.text !== ""
                onClicked: {
                    if(editSetName.text !== _currentSelection.name) {
                        mapEngineManager.renameTileSet(_currentSelection, editSetName.text)
                    }
                    leaveInfoView()
                }
            }
            GenericRoundButton {
                textBtn:        _defaultSet ? LocalStrings.getLocalTextValue("close") : LocalStrings.getLocalTextValue("cancel")
                onClicked: {
                    leaveInfoView()
                }
            }
        }
    }
}
