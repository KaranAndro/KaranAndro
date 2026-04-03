#ifndef QGC_TILE_CACHE_WORKER_H
#define QGC_TILE_CACHE_WORKER_H

#include <QString>
#include <QThread>
#include <QQueue>
#include <QMutex>
#include <QWaitCondition>
#include <QMutexLocker>
#include <QtSql/QSqlDatabase>
#include <QHostInfo>
#include <QTcpSocket>

class AeroMapProcess;
class AeroTileCache;

//-----------------------------------------------------------------------------
class AeroCacheProcessor : public QThread
{
    Q_OBJECT
public:
    AeroCacheProcessor  ();
    ~AeroCacheProcessor ();

    void    quit            ();
    bool    enqueueTask     (AeroMapProcess* task);
    void    setDatabaseFile (const QString& path);

protected:
    void    run             ();

private slots:
    void        _lookupReady            (QHostInfo info);

private:
    void        _runTask                (AeroMapProcess* task);

    void        _saveTile               (AeroMapProcess* mtask);
    void        _getTile                (AeroMapProcess* mtask);
    void        _getTileSets            (AeroMapProcess* mtask);
    void        _createTileSet          (AeroMapProcess* mtask);
    void        _getTileDownloadList    (AeroMapProcess* mtask);
    void        _updateTileDownloadState(AeroMapProcess* mtask);
    void        _deleteTileSet          (AeroMapProcess* mtask);
    void        _deleteMapTypeSet       (AeroMapProcess* mtask);
    void        _renameTileSet          (AeroMapProcess* mtask);
    void        _resetCacheDatabase     (AeroMapProcess* mtask);
    void        _pruneCache             (AeroMapProcess* mtask);
    void        _exportSets             (AeroMapProcess* mtask);
    void        _importSets             (AeroMapProcess* mtask);
    bool        _testTask               (AeroMapProcess* mtask);
    void        _testInternet           ();
    void        _deleteBingNoTileTiles  ();

    quint64     _findTile               (const QString hash);
    bool        _findTileSetID          (const QString name, quint64& setID);
    void        _updateSetTotals        (AeroTileCache* set);
    bool        _init                   ();
    bool        _connectDB              ();
    bool        _createDB               (QSqlDatabase& db, bool createDefault = true);
    void        _disconnectDB           ();
    quint64     _getDefaultTileSet      ();
    void        _updateTotals           ();
    void        _deleteMapTypeSet       (QString mType);
    void        _deleteTileSet          (qulonglong id);

signals:
    void        updateTotals            (quint32 totaltiles, quint64 totalsize, quint32 defaulttiles, quint64 defaultsize);
    void        internetStatus          (bool active);

private:
    QQueue<AeroMapProcess*>             _taskQueue;
    QMutex                          _taskQueueMutex;
    QWaitCondition                  _waitc;
    QString                         _databasePath;
    QScopedPointer<QSqlDatabase>    _db;
    std::atomic_bool                _valid;
    bool                            _failed;
    quint64                         _defaultSet;
    quint64                         _totalSize;
    quint32                         _totalCount;
    quint64                         _defaultSize;
    quint32                         _defaultCount;
    time_t                          _lastUpdate;
    int                             _updateTimeout;
    int                             _hostLookupID;
};

#endif // QGC_TILE_CACHE_WORKER_H
