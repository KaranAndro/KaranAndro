#if !defined(__mobile__)
//-- TODO: #include "QGCQFileDialog.h"
#endif
#include <QQmlEngine>
#include <QRegularExpression>
//#include "QmlObjectListModel.h"
#include "AeroMapEngineController.h"
#include "AeroMapEngine.h"
#include "AeroMapTile.h"
#include "AeroMapLinkProcessor.h"

#include <QSettings>
#include <QStorageInfo>
#include <stdio.h>

static const char* kQmlOfflineMapKeyName = "QGCOfflineMap";

static const auto kElevationMapType = AeroMapLinkProcessor::kCopernicusElevationProviderKey;

AeroMapEngineController* AeroMapEngineController::instance = nullptr;
//-----------------------------------------------------------------------------
AeroMapEngineController::AeroMapEngineController(QObject* parent):
    _topleftLat(0.0)
  , _topleftLon(0.0)
  , _bottomRightLat(0.0)
  , _bottomRightLon(0.0)
  , _minZoom(0)
  , _maxZoom(0)
  , _setID(UINT64_MAX)
  , _freeDiskSpace(0)
  , _diskSpace(0)
  , _fetchElevation(true)
  , _actionProgress(0)
  , _importAction(ActionNone)
  , _importReplace(false)
{
    setToolbox();
}

//-----------------------------------------------------------------------------
AeroMapEngineController::~AeroMapEngineController()
{
    _tileSets.clear();
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::setToolbox()
{
    connect(getAeroMapEngine(), &AeroMapEngine::updateTotals, this, &AeroMapEngineController::_updateTotals);
    _updateDiskFreeSpace();
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::updateForCurrentView(double lon0, double lat0, double lon1, double lat1, int minZoom, int maxZoom, const QString& mapName)
{
    _topleftLat     = lat0;
    _topleftLon     = lon0;
    _bottomRightLat = lat1;
    _bottomRightLon = lon1;
    _minZoom        = minZoom;
    _maxZoom        = maxZoom;

    _imageSet.clear();
    _elevationSet.clear();

    for(int z = minZoom; z <= maxZoom; z++) {
        AeroTileCollection set = AeroMapEngine::getTileCount(z, lon0, lat0, lon1, lat1, mapName);
        _imageSet += set;
    }
    if (_fetchElevation) {
        AeroTileCollection set = AeroMapEngine::getTileCount(1, lon0, lat0, lon1, lat1, kElevationMapType);
        _elevationSet += set;
    }

    emit tileCountChanged();
    emit tileSizeChanged();

   // qDebug() << "updateForCurrentView" << lat0 << lon0 << lat1 << lon1 << minZoom << maxZoom;
}

//-----------------------------------------------------------------------------
QString
AeroMapEngineController::tileCountStr() const
{
    return AeroMapEngine::numberToString(_imageSet.tileCount + _elevationSet.tileCount);
}

//-----------------------------------------------------------------------------
QString
AeroMapEngineController::tileSizeStr() const
{
    return AeroMapEngine::bigSizeToString(_imageSet.tileSize + _elevationSet.tileSize);
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::loadTileSets()
{
    if(_tileSets.count()) {
        _tileSets.clear();
        emit tileSetsChanged();
    }
    QGCFetchTileSetTask* task = new QGCFetchTileSetTask();
    connect(task, &QGCFetchTileSetTask::tileSetFetched, this, &AeroMapEngineController::_tileSetFetched);
    connect(task, &AeroMapProcess::error, this, &AeroMapEngineController::taskError);
    getAeroMapEngine()->addTask(task);
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::_tileSetFetched(AeroTileCache* tileSet)
{
    //-- A blank (default) type means it uses various types and not just one
    if(tileSet->type() == "Invalid") {
        tileSet->setMapTypeStr("Various");
    }
    _tileSets.append(tileSet);
    tileSet->setManager(this);
    emit tileSetsChanged();
}

//-----------------------------------------------------------------------------
QObject*
AeroMapEngineController::startDownload(const QString& name, const QString& mapType)
{
    if(_imageSet.tileSize) {
        AeroTileCache* set = new AeroTileCache(name);
        set->setMapTypeStr(mapType);
        set->setTopleftLat(_topleftLat);
        set->setTopleftLon(_topleftLon);
        set->setBottomRightLat(_bottomRightLat);
        set->setBottomRightLon(_bottomRightLon);
        set->setMinZoom(_minZoom);
        set->setMaxZoom(_maxZoom);
        set->setTotalTileSize(_imageSet.tileSize);
        set->setTotalTileCount(static_cast<quint32>(_imageSet.tileCount));
        set->setType(mapType);
        QGCCreateTileSetTask* task = new QGCCreateTileSetTask(set);
        //-- Create Tile Set (it will also create a list of tiles to download)
        connect(task, &QGCCreateTileSetTask::tileSetSaved, this, &AeroMapEngineController::_tileSetSaved);
        connect(task, &AeroMapProcess::error, this, &AeroMapEngineController::taskError);
        getAeroMapEngine()->addTask(task);
        return set;
    } else {
        qWarning() <<  "AeroMapEngineController::startDownload() No Tiles to save";
    }
    if (mapType != kElevationMapType && _fetchElevation) {
        AeroTileCache* set = new AeroTileCache(name + " Elevation");
        set->setMapTypeStr(kElevationMapType);
        set->setTopleftLat(_topleftLat);
        set->setTopleftLon(_topleftLon);
        set->setBottomRightLat(_bottomRightLat);
        set->setBottomRightLon(_bottomRightLon);
        set->setMinZoom(1);
        set->setMaxZoom(1);
        set->setTotalTileSize(_elevationSet.tileSize);
        set->setTotalTileCount(static_cast<quint32>(_elevationSet.tileCount));
        set->setType(kElevationMapType);
        QGCCreateTileSetTask* task = new QGCCreateTileSetTask(set);
        //-- Create Tile Set (it will also create a list of tiles to download)
        connect(task, &QGCCreateTileSetTask::tileSetSaved, this, &AeroMapEngineController::_tileSetSaved);
        connect(task, &AeroMapProcess::error, this, &AeroMapEngineController::taskError);
        getAeroMapEngine()->addTask(task);
        return set;
    } else {
        qWarning() <<  "AeroMapEngineController::startDownload() No Tiles to save";
    }
    return nullptr;
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::_tileSetSaved(AeroTileCache *set)
{
    //qDebug() << "New tile set saved (" << set->name() << "). Starting download...";
    _tileSets.append(set);
    emit tileSetsChanged();
    //-- Start downloading tiles
    set->createDownloadTask();
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::saveSetting (const QString& key, const QString& value)
{
    QSettings settings;
    settings.beginGroup(kQmlOfflineMapKeyName);
    settings.setValue(key, value);
}

//-----------------------------------------------------------------------------
QString
AeroMapEngineController::loadSetting (const QString& key, const QString& defaultValue)
{
    QSettings settings;
    settings.beginGroup(kQmlOfflineMapKeyName);
    return settings.value(key, defaultValue).toString();
}

//-----------------------------------------------------------------------------
QStringList
AeroMapEngineController::mapList()
{
    QStringList mapList = getAeroMapEngine()->getMapNameList();
    mapList.removeAll("Copernicus Elevation");
    mapList.removeAll("CustomURL Custom");
    return mapList;
}
//-----------------------------------------------------------------------------
QStringList
AeroMapEngineController::mapProviderList()
{
    // Extract Provider name from MapName ( format : "Provider Type")
    QStringList mapList = getAeroMapEngine()->getMapNameList();
    mapList.replaceInStrings(QRegExp("^([^\\ ]*) (.*)$"),"\\1");
    mapList.removeDuplicates();
    return mapList;
}

//-----------------------------------------------------------------------------
QStringList
AeroMapEngineController::mapTypeList(QString provider)
{
    // Extract type name from MapName ( format : "Provider Type")
    QStringList mapList = getAeroMapEngine()->getMapNameList();
    mapList = mapList.filter(QRegularExpression(provider));
    mapList.replaceInStrings(QRegExp("^([^\\ ]*) (.*)$"),"\\2");
    mapList.removeDuplicates();
    return mapList;
}

//-----------------------------------------------------------------------------
quint32
AeroMapEngineController::maxMemCache()
{
    return getAeroMapEngine()->getMaxMemCache();
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::setMaxMemCache(quint32 size)
{
    getAeroMapEngine()->setMaxMemCache(size);
}

//-----------------------------------------------------------------------------
quint32
AeroMapEngineController::maxDiskCache()
{
    return getAeroMapEngine()->getMaxDiskCache();
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::setMaxDiskCache(quint32 size)
{
    getAeroMapEngine()->setMaxDiskCache(size);
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::deleteTileSet(AeroTileCache* tileSet)
{
   // qDebug() << "Deleting tile set " << tileSet->name();
    //-- If deleting default set, delete it all
    if(tileSet->defaultSet()) {
        for(int i = 0; i < _tileSets.count(); i++ ) {
            AeroTileCache* set = qobject_cast<AeroTileCache*>(_tileSets.get(i));
            if(set) {
                set->setDeleting(true);
            }
        }
        QGCResetTask* task = new QGCResetTask();
        connect(task, &QGCResetTask::resetCompleted, this, &AeroMapEngineController::_resetCompleted);
        connect(task, &AeroMapProcess::error, this, &AeroMapEngineController::taskError);
        getAeroMapEngine()->addTask(task);
    } else {
        tileSet->setDeleting(true);
        QGCDeleteTileSetTask* task = new QGCDeleteTileSetTask(tileSet->setID());
        connect(task, &QGCDeleteTileSetTask::tileSetDeleted, this, &AeroMapEngineController::_tileSetDeleted);
        connect(task, &AeroMapProcess::error, this, &AeroMapEngineController::taskError);
        getAeroMapEngine()->addTask(task);
    }
}


void
AeroMapEngineController::deleteMapTypeSet(QString mapType)
{
   // qDebug() << "Deleting tile set ";

        QGCDeleteMapTypeSetTask* task = new QGCDeleteMapTypeSetTask(mapType);
        connect(task, &QGCDeleteMapTypeSetTask::tileTypeSetDeleted, this, &AeroMapEngineController::_tileTypesDeleted);
        connect(task, &AeroMapProcess::error, this, &AeroMapEngineController::taskError);
        getAeroMapEngine()->addTask(task);

}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::renameTileSet(AeroTileCache* tileSet, QString newName)
{
    //-- Name must be unique
    int idx = 1;
    QString name = newName;
    while(findName(name)) {
        name = QString("%1 (%2)").arg(newName).arg(idx++);
    }
   // qDebug() << "Renaming tile set " << tileSet->name() << "to" << name;
    tileSet->setName(name);
    QGCRenameTileSetTask* task = new QGCRenameTileSetTask(tileSet->setID(), name);
    connect(task, &AeroMapProcess::error, this, &AeroMapEngineController::taskError);
    getAeroMapEngine()->addTask(task);
    emit tileSet->nameChanged();
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::_resetCompleted()
{
    //-- Reload sets
    loadTileSets();
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::_tileSetDeleted(quint64 setID)
{
    //-- Tile Set successfully deleted
    AeroTileCache* setToDelete = nullptr;
    int i = 0;
    for(i = 0; i < _tileSets.count(); i++ ) {
        AeroTileCache* set = qobject_cast<AeroTileCache*>(_tileSets.get(i));
        if (set && set->setID() == setID) {
            setToDelete = set;
            break;
        }
    }
    if(setToDelete) {
        _tileSets.removeAt(i);
        delete setToDelete;
    }
    emit tileSetsChanged();
}
//-----------------------------------------------------------------------------
void
AeroMapEngineController::_tileTypesDeleted(QString setType)
{
    emit tileSetsChanged();
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::taskError(AeroMapProcess::TaskType type, QString error)
{
    QString task;
    switch(type) {
    case AeroMapProcess::taskFetchTileSets:
        task = "Fetch Tile Set";
        break;
    case AeroMapProcess::taskCreateTileSet:
        task = "Create Tile Set";
        break;
    case AeroMapProcess::taskGetTileDownloadList:
        task = "Get Tile Download List";
        break;
    case AeroMapProcess::taskUpdateTileDownloadState:
        task = "Update Tile Download Status";
        break;
    case AeroMapProcess::taskDeleteTileSet:
        task = "Delete Tile Set";
        break;
    case AeroMapProcess::taskReset:
        task = "Reset Tile Sets";
        break;
    case AeroMapProcess::taskExport:
        task = "Export Tile Sets";
        break;
    case AeroMapProcess::taskDeleteMapTypeSet:
        task = "Delete Provoider Map Tile";
        break;
    default:
        task = "Database Error";
        break;
    }
    QString serror = "Error in task: " + task;
    serror += "\nError description:\n";
    serror += error;
    qWarning() << "AeroMapEngineController::_taskError()" << serror;
    setErrorMessage(serror);
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::_updateTotals(quint32 totaltiles, quint64 totalsize, quint32 defaulttiles, quint64 defaultsize)
{
    for(int i = 0; i < _tileSets.count(); i++ ) {
        AeroTileCache* set = qobject_cast<AeroTileCache*>(_tileSets.get(i));
        if (set && set->defaultSet()) {
            if(set->type() == "")
                set->setType(m_mapType);
            set->setSavedTileSize(totalsize);
            set->setSavedTileCount(totaltiles);
            set->setTotalTileCount(defaulttiles);
            set->setTotalTileSize(defaultsize);
            return;
        }
    }
    _updateDiskFreeSpace();
}

//-----------------------------------------------------------------------------
bool
AeroMapEngineController::findName(const QString& name)
{
    for(int i = 0; i < _tileSets.count(); i++ ) {
        AeroTileCache* set = qobject_cast<AeroTileCache*>(_tileSets.get(i));
        if (set && set->name() == name) {
            return true;
        }
    }
    return false;
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::selectAll() {
    for(int i = 0; i < _tileSets.count(); i++ ) {
        AeroTileCache* set = qobject_cast<AeroTileCache*>(_tileSets.get(i));
        if(set) {
            set->setSelected(true);
        }
    }
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::selectNone() {
    for(int i = 0; i < _tileSets.count(); i++ ) {
        AeroTileCache* set = qobject_cast<AeroTileCache*>(_tileSets.get(i));
        if(set) {
            set->setSelected(false);
        }
    }
}

//-----------------------------------------------------------------------------
int
AeroMapEngineController::selectedCount() {
    int count = 0;
    for(int i = 0; i < _tileSets.count(); i++ ) {
        AeroTileCache* set = qobject_cast<AeroTileCache*>(_tileSets.get(i));
        if(set && set->selected()) {
            count++;
        }
    }
    return count;
}

//-----------------------------------------------------------------------------
bool
AeroMapEngineController::importSets(QString path) {
    _importAction = ActionNone;
    emit importActionChanged();
    QString dir = path;
    if(dir.isEmpty()) {
#if defined(__mobile__)
        //-- TODO: This has to be something fixed
        dir = QDir(QDir::homePath()).filePath(QString("export_%1.db").arg(QDateTime::currentDateTime().toSecsSinceEpoch()));
#else
        dir = QString(); //-- TODO: QGCQFileDialog::getOpenFileName(
        //    nullptr,
        //    "Import Tile Set",
        //    QDir::homePath(),
        //    "Tile Sets (*.qgctiledb)");
#endif
    }
    if(!dir.isEmpty()) {
        _importAction = ActionImporting;
        emit importActionChanged();
        QGCImportTileTask* task = new QGCImportTileTask(dir, _importReplace);
        connect(task, &QGCImportTileTask::actionCompleted, this, &AeroMapEngineController::_actionCompleted);
        connect(task, &QGCImportTileTask::actionProgress, this, &AeroMapEngineController::_actionProgressHandler);
        connect(task, &AeroMapProcess::error, this, &AeroMapEngineController::taskError);
        getAeroMapEngine()->addTask(task);
        return true;
    }
    return false;
}

//-----------------------------------------------------------------------------
bool
AeroMapEngineController::exportSets(QString path) {
    _importAction = ActionNone;
    emit importActionChanged();
    QString dir = path;
    if(dir.isEmpty()) {
#if defined(__mobile__)
        dir = QDir(QDir::homePath()).filePath(QString("export_%1.db").arg(QDateTime::currentDateTime().toSecsSinceEpoch()));
#else
        dir = QString(); //-- TODO: QGCQFileDialog::getSaveFileName(
        //    MainWindow::instance(),
        //    "Export Tile Set",
        //    QDir::homePath(),
        //    "Tile Sets (*.qgctiledb)",
        //    "qgctiledb",
        //    true);
#endif
    }
    if(!dir.isEmpty()) {
        QVector<AeroTileCache*> sets;
        for(int i = 0; i < _tileSets.count(); i++ ) {
            AeroTileCache* set = qobject_cast<AeroTileCache*>(_tileSets.get(i));
            if(set->selected()) {
                sets.append(set);
            }
        }
        if(sets.count()) {
            _importAction = ActionExporting;
            emit importActionChanged();
            QGCExportTileTask* task = new QGCExportTileTask(sets, dir);
            connect(task, &QGCExportTileTask::actionCompleted, this, &AeroMapEngineController::_actionCompleted);
            connect(task, &QGCExportTileTask::actionProgress, this, &AeroMapEngineController::_actionProgressHandler);
            connect(task, &AeroMapProcess::error, this, &AeroMapEngineController::taskError);
            getAeroMapEngine()->addTask(task);
            return true;
        }
    }
    return false;
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::_actionProgressHandler(int percentage)
{
    _actionProgress = percentage;
    emit actionProgressChanged();
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::_actionCompleted()
{
    ImportAction oldState = _importAction;
    _importAction = ActionDone;
    emit importActionChanged();
    //-- If we just imported, reload it all
    if(oldState == ActionImporting) {
        loadTileSets();
    }
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::resetAction()
{
    _importAction = ActionNone;
    emit importActionChanged();
}

//-----------------------------------------------------------------------------
QString
AeroMapEngineController::getUniqueName()
{
    QString test = "Tile Set ";
    QString name;
    int count = 1;
    while (true) {
        name = test;
        name += QString::asprintf("%03d", count++);
        if(!findName(name))
            return name;
    }
}

//-----------------------------------------------------------------------------
void
AeroMapEngineController::_updateDiskFreeSpace()
{
    QString path = getAeroMapEngine()->getCachePath();
    if(!path.isEmpty()) {
        QStorageInfo info(path);
        quint32 total = static_cast<quint32>(info.bytesTotal() / 1024);
        quint32 free  = static_cast<quint32>(info.bytesFree()  / 1024);
        // qDebug() << info.rootPath() << "has" << free << "Mbytes available.";
        if(_freeDiskSpace != free) {
            _freeDiskSpace = free;
            _diskSpace = total;
            emit freeDiskSpaceChanged();
        }
    }
}
