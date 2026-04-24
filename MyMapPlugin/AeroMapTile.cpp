#include "AeroMapEngine.h"
#include "AeroMapTile.h"
#include "AeroMapEngineController.h"
//#include "QGCFileDownload.h"
#include "TerrainTile.h"
#include "../common/SecurityConstants.h"

#include <QSettings>
#include <math.h>

#define TILE_BATCH_SIZE      256

//-----------------------------------------------------------------------------
AeroTileCache::AeroTileCache(const QString& name)
    : _name(name)
    , _topleftLat(0.0)
    , _topleftLon(0.0)
    , _bottomRightLat(0.0)
    , _bottomRightLon(0.0)
    , _totalTileCount(0)
    , _totalTileSize(0)
    , _uniqueTileCount(0)
    , _uniqueTileSize(0)
    , _savedTileCount(0)
    , _savedTileSize(0)
    , _minZoom(3)
    , _maxZoom(3)
    , _defaultSet(false)
    , _deleting(false)
    , _downloading(false)
    , _id(0)
    , _type("Invalid")
    , _networkManager(nullptr)
    , _errorCount(0)
    , _noMoreTiles(false)
    , _batchRequested(false)
    , _manager(nullptr)
    , _selected(false)
{

}

//-----------------------------------------------------------------------------
AeroTileCache::~AeroTileCache()
{
    delete _networkManager;
    _networkManager = nullptr;
}

//-----------------------------------------------------------------------------
QString
AeroTileCache::errorCountStr() const
{
    return AeroMapEngine::numberToString(_errorCount);
}

//-----------------------------------------------------------------------------
QString
AeroTileCache::totalTileCountStr() const
{
    return AeroMapEngine::numberToString(_totalTileCount);
}

//-----------------------------------------------------------------------------
QString
AeroTileCache::totalTilesSizeStr() const
{
    return AeroMapEngine::bigSizeToString(_totalTileSize);
}

//-----------------------------------------------------------------------------
QString
AeroTileCache::uniqueTileSizeStr() const
{
    return AeroMapEngine::bigSizeToString(_uniqueTileSize);
}

//-----------------------------------------------------------------------------
QString
AeroTileCache::uniqueTileCountStr() const
{
    return AeroMapEngine::numberToString(_uniqueTileCount);
}

//-----------------------------------------------------------------------------
QString
AeroTileCache::savedTileCountStr() const
{
    return AeroMapEngine::numberToString(_savedTileCount);
}

//-----------------------------------------------------------------------------
QString
AeroTileCache::savedTileSizeStr() const
{
    return AeroMapEngine::bigSizeToString(_savedTileSize);
}

//-----------------------------------------------------------------------------
QString
AeroTileCache::downloadStatus()
{
    if(_defaultSet) {
        return totalTilesSizeStr();
    }
    if(_totalTileCount <= _savedTileCount) {
        return savedTileSizeStr();
    } else {
        return savedTileSizeStr() + " / " + totalTilesSizeStr();
    }
}

//-----------------------------------------------------------------------------
void
AeroTileCache::createDownloadTask()
{
    if(!_downloading) {
        _errorCount   = 0;
        _downloading  = true;
        _noMoreTiles  = false;
        emit downloadingChanged();
        emit errorCountChanged();
    }
    QGCGetTileDownloadListTask* task = new QGCGetTileDownloadListTask(_id, TILE_BATCH_SIZE);
    connect(task, &QGCGetTileDownloadListTask::tileListFetched, this, &AeroTileCache::_tileListFetched);
    if(_manager)
        connect(task, &AeroMapProcess::error, _manager, &AeroMapEngineController::taskError);
    getAeroMapEngine()->addTask(task);
    emit totalTileCountChanged();
    emit totalTilesSizeChanged();
    _batchRequested = true;
}

//-----------------------------------------------------------------------------
void
AeroTileCache::resumeDownloadTask()
{
    //-- Reset and download error flag (for all tiles)
    QGCUpdateTileDownloadStateTask* task = new QGCUpdateTileDownloadStateTask(_id, AeroMapTile::StatePending, "*");
    getAeroMapEngine()->addTask(task);
    //-- Start download
    createDownloadTask();
}

//-----------------------------------------------------------------------------
void
AeroTileCache::cancelDownloadTask()
{
    if(_downloading) {
        _downloading = false;
        emit downloadingChanged();
    }
}

//-----------------------------------------------------------------------------
void
AeroTileCache::_tileListFetched(QList<AeroMapTile *> tiles)
{
    _batchRequested = false;
    //-- Done?
    if(tiles.size() < TILE_BATCH_SIZE) {
        _noMoreTiles = true;
    }
    if(!tiles.size()) {
        _doneWithDownload();
        return;
    }
    //-- If this is the first time, create Network Manager
    if (!_networkManager) {
        _networkManager = new QNetworkAccessManager(this);
    }
    //-- Add tiles to the list
    _tilesToDownload += tiles;
    //-- Kick downloads
    _prepareDownload();
}

//-----------------------------------------------------------------------------
void AeroTileCache::_doneWithDownload()
{
    if(!_errorCount) {
        _totalTileCount = _savedTileCount;
        _totalTileSize  = _savedTileSize;
        //-- Too expensive to compute the real size now. Estimate it for the time being.
        quint32 avg;
        if(_savedTileSize != 0){
            avg = _savedTileSize / _savedTileCount;
        }
        else{
            qWarning() << "AeroMapEngineController::_doneWithDownload _savedTileSize=0 !";
            avg = 0;
        }

        _uniqueTileSize = _uniqueTileCount * avg;
    }
    emit totalTileCountChanged();
    emit totalTilesSizeChanged();
    emit savedTileSizeChanged();
    emit savedTileCountChanged();
    emit uniqueTileSizeChanged();
    _downloading = false;
    emit downloadingChanged();
    emit completeChanged();
}

//-----------------------------------------------------------------------------
void AeroTileCache::_prepareDownload()
{
    if(!_tilesToDownload.count()) {
        //-- Are we done?
        if(_noMoreTiles) {
            _doneWithDownload();
        } else {
            if(!_batchRequested)
                createDownloadTask();
        }
        return;
    }
    //-- Prepare queue (QNetworkAccessManager has a limit for concurrent downloads)
    for(int i = _replies.count(); i < AeroMapEngine::concurrentDownloads(_type); i++) {
        if(_tilesToDownload.count()) {
            AeroMapTile* tile = _tilesToDownload.first();
            _tilesToDownload.removeFirst();
            QNetworkRequest request = getAeroMapEngine()->urlFactory()->getTileURL(tile->type(), tile->x(), tile->y(), tile->z(), _networkManager);
            request.setAttribute(QNetworkRequest::User, tile->hash());
#if !defined(__mobile__)
            QNetworkProxy proxy = _networkManager->proxy();
            QNetworkProxy tProxy;
            tProxy.setType(QNetworkProxy::DefaultProxy);
            _networkManager->setProxy(tProxy);
#endif
            QNetworkReply* reply = _networkManager->get(request);
            reply->setParent(0);
            //            QGCFileDownload::setIgnoreSSLErrorsIfNeeded(*reply);
            connect(reply, &QNetworkReply::finished, this, &AeroTileCache::_networkReplyFinished);
            connect(reply, QOverload<QNetworkReply::NetworkError>::of(&QNetworkReply::error), this, &AeroTileCache::_networkReplyError);
            _replies.insert(tile->hash(), reply);
#if !defined(__mobile__)
            _networkManager->setProxy(proxy);
#endif
            delete tile;
            //-- Refill queue if running low
            if(!_batchRequested && !_noMoreTiles && _tilesToDownload.count() < (AeroMapEngine::concurrentDownloads(_type) * 10)) {
                //-- Request new batch of tiles
                createDownloadTask();
            }
        }
    }
}

//-----------------------------------------------------------------------------
void
AeroTileCache::_networkReplyFinished()
{
    //-- Figure out which reply this is
    QNetworkReply* reply = qobject_cast<QNetworkReply*>(QObject::sender());
    if(!reply) {
        qWarning() << "AeroMapEngineController::networkReplyFinished() NULL Reply";
        return;
    }
    if (reply->error() == QNetworkReply::NoError) {
        //-- Get tile hash
        const QString hash = reply->request().attribute(QNetworkRequest::User).toString();
        if(!hash.isEmpty()) {
            if(_replies.contains(hash)) {
                _replies.remove(hash);
            } else {
                qWarning() << "AeroMapEngineController::networkReplyFinished() Reply not in list: " << hash;
}
            // qDebug() << "Tile fetched" << hash;
             QByteArray image = reply->readAll();
             
             // DA9 FIX: Verify downloaded data integrity
             if (!NetworkSecurityUtils::verifyMinimumSize(image, 100)) {
                 qWarning() << "Integrity check failed for tile:" << hash << "- data too small or empty";
                 return;
             }
             
             QString type = getAeroMapEngine()->hashToType(hash);
            if (type == AeroMapLinkProcessor::kCopernicusElevationProviderKey) {
                image = TerrainTile::serializeFromAirMapJson(image);
            }
            QString format = getAeroMapEngine()->urlFactory()->getImageFormat(type, image);
            if(!format.isEmpty()) {
                //-- Cache tile
                getAeroMapEngine()->cacheTile(type, hash, image, format, _id);
                QGCUpdateTileDownloadStateTask* task = new QGCUpdateTileDownloadStateTask(_id, AeroMapTile::StateComplete, hash);
                getAeroMapEngine()->addTask(task);
                //-- Updated cached (downloaded) data
                _savedTileSize += image.size();
                _savedTileCount++;
                emit savedTileSizeChanged();
                emit savedTileCountChanged();
                //-- Update estimate
                if(_savedTileCount % 10 == 0) {
                    quint32 avg = _savedTileSize / _savedTileCount;
                    _totalTileSize  = avg * _totalTileCount;
                    _uniqueTileSize = avg * _uniqueTileCount;
                    emit totalTilesSizeChanged();
                    emit uniqueTileSizeChanged();
                }
            }
            //-- Setup a new download
            _prepareDownload();
        } else {
            qWarning() << "AeroMapEngineController::networkReplyFinished() Empty Hash";
        }
    }
    reply->deleteLater();
}

//-----------------------------------------------------------------------------
void
AeroTileCache::_networkReplyError(QNetworkReply::NetworkError error)
{
    //-- Figure out which reply this is
    QNetworkReply* reply = qobject_cast<QNetworkReply*>(QObject::sender());
    if (!reply) {
        return;
    }
    //-- Update error count
    _errorCount++;
    emit errorCountChanged();
    //-- Get tile hash
    QString hash = reply->request().attribute(QNetworkRequest::User).toString();
    //qDebug() << "Error fetching tile" << reply->errorString();
    if(!hash.isEmpty()) {
        if(_replies.contains(hash)) {
            _replies.remove(hash);
        } else {
            qWarning() << "AeroMapEngineController::networkReplyError() Reply not in list: " << hash;
        }
        if (error != QNetworkReply::OperationCanceledError) {
            qWarning() << "AeroMapEngineController::networkReplyError() Error:" << reply->errorString();
        }
        QGCUpdateTileDownloadStateTask* task = new QGCUpdateTileDownloadStateTask(_id, AeroMapTile::StateError, hash);
        getAeroMapEngine()->addTask(task);
    } else {
        qWarning() << "AeroMapEngineController::networkReplyError() Empty Hash";
    }
    //-- Setup a new download
    _prepareDownload();
    reply->deleteLater();
}

//-----------------------------------------------------------------------------
void
AeroTileCache::setManager(AeroMapEngineController* mgr)
{
    _manager = mgr;
}

//-----------------------------------------------------------------------------
void
AeroTileCache::setSelected(bool sel)
{
    _selected = sel;
    emit selectedChanged();
    if(_manager) {
        emit _manager->selectedCountChanged();
    }
}
