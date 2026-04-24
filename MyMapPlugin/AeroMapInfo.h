#ifndef QGC_MAP_ENGINE_DATA_H
#define QGC_MAP_ENGINE_DATA_H

#include <QObject>
#include <QString>
#include <QHash>
#include <QDateTime>

#include "AeroMapLinkProcessor.h"

class AeroTileCache;

//-----------------------------------------------------------------------------
class AeroMapTile
{
public:
    AeroMapTile()
        : _x(0)
        , _y(0)
        , _z(0)
        , _set(UINT64_MAX)
        , _type("Invalid")
    {
    }

    enum TyleState {
        StatePending = 0,
        StateDownloading,
        StateError,
        StateComplete
    };

    int                 x           () const { return _x; }
    int                 y           () const { return _y; }
    int                 z           () const { return _z; }
    qulonglong          set         () const { return _set;  }
    const QString       hash        () const { return _hash; }
    QString type        () const { return _type; }

    void                setX        (int x) { _x = x; }
    void                setY        (int y) { _y = y; }
    void                setZ        (int z) { _z = z; }
    void                setTileSet  (qulonglong set) { _set = set;  }
    void                setHash     (const QString& hash) { _hash = hash; }
    void                setType     (QString type) { _type = type; }

private:
    int         _x;
    int         _y;
    int         _z;
    qulonglong  _set;
    QString     _hash;
    QString _type;
};

//-----------------------------------------------------------------------------
class AeroMapTileCache : public QObject
{
    Q_OBJECT
public:
    AeroMapTileCache    (const QString& hash, const QByteArray& img, const QString& format, const QString& type, qulonglong set = UINT64_MAX)
        : _set(set)
        , _hash(hash)
        , _img(img)
        , _format(format)
        , _type(type)
    {
    }
    AeroMapTileCache    (const QString hash, qulonglong set)
        : _set(set)
        , _hash(hash)
    {
    }
    qulonglong          set     () const{ return _set;   }
    QString             hash    () { return _hash;  }
    QByteArray          img     () { return _img;   }
    QString             format  () { return _format;}
    QString type    () { return _type; }
private:
    qulonglong  _set;
    QString     _hash;
    QByteArray  _img;
    QString     _format;
    QString _type;
};

//-----------------------------------------------------------------------------
class AeroMapProcess : public QObject
{
    Q_OBJECT
public:

    enum TaskType {
        taskInit,
        taskTestInternet,
        taskCacheTile,
        taskFetchTile,
        taskFetchTileSets,
        taskCreateTileSet,
        taskGetTileDownloadList,
        taskUpdateTileDownloadState,
        taskDeleteTileSet,
        taskRenameTileSet,
        taskPruneCache,
        taskReset,
        taskExport,
        taskImport,
        taskDeleteMapTypeSet
    };

    AeroMapProcess(TaskType type)
        : _type(type)
    {}
    virtual ~AeroMapProcess()
    {}

    virtual TaskType    type            () { return _type; }

    void setError(QString errorString = QString())
    {
        emit error(_type, errorString);
    }

signals:
    void error          (AeroMapProcess::TaskType type, QString errorString);

private:
    TaskType    _type;
};

//-----------------------------------------------------------------------------
class QGCTestInternetTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCTestInternetTask()
        : AeroMapProcess(AeroMapProcess::taskTestInternet)
    {}
};

//-----------------------------------------------------------------------------
class QGCFetchTileSetTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCFetchTileSetTask()
        : AeroMapProcess(AeroMapProcess::taskFetchTileSets)
    {}

    void setTileSetFetched(AeroTileCache* tileSet)
    {
        emit tileSetFetched(tileSet);
    }

signals:
    void            tileSetFetched  (AeroTileCache* tileSet);
};

//-----------------------------------------------------------------------------
class QGCCreateTileSetTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCCreateTileSetTask(AeroTileCache* tileSet)
        : AeroMapProcess(AeroMapProcess::taskCreateTileSet)
        , _tileSet(tileSet)
        , _saved(false)
    {}

    ~QGCCreateTileSetTask();

    AeroTileCache*   tileSet () { return _tileSet; }

    void setTileSetSaved()
    {
        //-- Flag as saved. Signalee wll maintain it.
        _saved = true;
        emit tileSetSaved(_tileSet);
    }

signals:
    void tileSetSaved   (AeroTileCache* tileSet);

private:
    AeroTileCache* _tileSet;
    bool              _saved;
};

//-----------------------------------------------------------------------------
class QGCFetchTileTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCFetchTileTask(const QString hash)
        : AeroMapProcess(AeroMapProcess::taskFetchTile)
        , _hash(hash)
    {}

    ~QGCFetchTileTask()
    {
    }

    void setTileFetched(AeroMapTileCache* tile)
    {
        emit tileFetched(tile);
    }

    QString         hash() { return _hash; }

signals:
    void            tileFetched     (AeroMapTileCache* tile);

private:
    QString         _hash;
};

//-----------------------------------------------------------------------------
class QGCSaveTileTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCSaveTileTask(AeroMapTileCache* tile)
        : AeroMapProcess(AeroMapProcess::taskCacheTile)
        , _tile(tile)
    {}

    ~QGCSaveTileTask()
    {
        delete _tile;
        _tile = nullptr;
    }

    AeroMapTileCache*   tile() { return _tile; }

private:
    AeroMapTileCache*   _tile;
};

//-----------------------------------------------------------------------------
class QGCGetTileDownloadListTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCGetTileDownloadListTask(qulonglong setID, int count)
        : AeroMapProcess(AeroMapProcess::taskGetTileDownloadList)
        , _setID(setID)
        , _count(count)
    {}

    qulonglong  setID() const{ return _setID; }
    int         count() const{ return _count; }

    void setTileListFetched(QList<AeroMapTile*> tiles)
    {
        emit tileListFetched(tiles);
    }

signals:
    void            tileListFetched  (QList<AeroMapTile*> tiles);

private:
    qulonglong  _setID;
    int         _count;
};

//-----------------------------------------------------------------------------
class QGCUpdateTileDownloadStateTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCUpdateTileDownloadStateTask(qulonglong setID, AeroMapTile::TyleState state, const QString& hash)
        : AeroMapProcess(AeroMapProcess::taskUpdateTileDownloadState)
        , _setID(setID)
        , _state(state)
        , _hash(hash)
    {}

    QString             hash    () { return _hash; }
    qulonglong          setID   () const{ return _setID; }
    AeroMapTile::TyleState  state   () { return _state; }

private:
    qulonglong          _setID;
    AeroMapTile::TyleState  _state;
    QString             _hash;
};

//-----------------------------------------------------------------------------
class QGCDeleteTileSetTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCDeleteTileSetTask(qulonglong setID)
        : AeroMapProcess(AeroMapProcess::taskDeleteTileSet)
        , _setID(setID)
    {}

    qulonglong  setID() const{ return _setID; }

    void setTileSetDeleted()
    {
        emit tileSetDeleted(_setID);
    }

signals:
    void tileSetDeleted(qulonglong setID);

private:
    qulonglong  _setID;
};


//-----------------------------------------------------------------------------
class QGCDeleteMapTypeSetTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCDeleteMapTypeSetTask(QString mapType)
        : AeroMapProcess(AeroMapProcess::taskDeleteMapTypeSet)
        , _setType(mapType)
    {}

    QString  mapType() const{ return _setType; }

    void setMapTypeTileSetDeleted()
    {
        emit tileTypeSetDeleted(_setType);
    }

signals:
    void tileTypeSetDeleted(QString mapType);

private:
    QString  _setType;
};

//-----------------------------------------------------------------------------
class QGCRenameTileSetTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCRenameTileSetTask(qulonglong setID, QString newName)
        : AeroMapProcess(AeroMapProcess::taskRenameTileSet)
        , _setID(setID)
        , _newName(newName)
    {}

    qulonglong  setID   () const{ return _setID; }
    QString     newName () { return _newName; }

private:
    qulonglong  _setID;
    QString     _newName;
};

//-----------------------------------------------------------------------------
class QGCPruneCacheTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCPruneCacheTask(quint64 amount)
        : AeroMapProcess(AeroMapProcess::taskPruneCache)
        , _amount(amount)
    {}

    quint64  amount() const{ return _amount; }

    void setPruned()
    {
        emit pruned();
    }

signals:
    void pruned();

private:
    quint64  _amount;
};

//-----------------------------------------------------------------------------
class QGCResetTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCResetTask()
        : AeroMapProcess(AeroMapProcess::taskReset)
    {}

    void setResetCompleted()
    {
        emit resetCompleted();
    }

signals:
    void resetCompleted();
};

//-----------------------------------------------------------------------------
class QGCExportTileTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCExportTileTask(QVector<AeroTileCache*> sets, QString path)
        : AeroMapProcess(AeroMapProcess::taskExport)
        , _sets(sets)
        , _path(path)
    {}

    ~QGCExportTileTask()
    {
    }

    QVector<AeroTileCache*> sets() { return _sets; }
    QString                    path() { return _path; }

    void setExportCompleted()
    {
        emit actionCompleted();
    }

    void setProgress(int percentage)
    {
        emit actionProgress(percentage);
    }

private:
    QVector<AeroTileCache*>  _sets;
    QString                     _path;

signals:
    void actionCompleted        ();
    void actionProgress         (int percentage);

};

//-----------------------------------------------------------------------------
class QGCImportTileTask : public AeroMapProcess
{
    Q_OBJECT
public:
    QGCImportTileTask(QString path, bool replace)
        : AeroMapProcess(AeroMapProcess::taskImport)
        , _path(path)
        , _replace(replace)
    {}

    ~QGCImportTileTask()
    {
    }

    QString                    path     () { return _path; }
    bool                       replace  () const{ return _replace; }

    void setImportCompleted()
    {
        emit actionCompleted();
    }

    void setProgress(int percentage)
    {
        emit actionProgress(percentage);
    }

private:
    QString                     _path;
    bool                        _replace;

signals:
    void actionCompleted        ();
    void actionProgress         (int percentage);

};

#endif // QGC_MAP_ENGINE_DATA_H
