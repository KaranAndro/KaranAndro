#ifndef QGC_MAP_ENGINE_H
#define QGC_MAP_ENGINE_H

#include <QString>
#include "AeroMapEngineController.h"
#include "AeroMapLinkProcessor.h"
#include "AeroMapInfo.h"
#include "AeroCacheProcessor.h"



//-----------------------------------------------------------------------------
class AeroMapEngine: public QObject
{
    Q_OBJECT
public:
    AeroMapEngine               ();
    ~AeroMapEngine              ();

    void                        init                ();
    void                        addTask             (AeroMapProcess *task);
    void                        cacheTile           (const QString& type, int x, int y, int z, const QByteArray& image, const QString& format, qulonglong set = UINT64_MAX);
    void                        cacheTile           (const QString& type, const QString& hash, const QByteArray& image, const QString& format, qulonglong set = UINT64_MAX);
    QGCFetchTileTask*           createFetchTileTask (const QString& type, int x, int y, int z);
    QStringList                 getMapNameList      ();
    const QString               userAgent           () { return _userAgent; }
    void                        setUserAgent        (const QString& ua) { _userAgent = ua; }
    QString                     hashToType          (const QString& hash);
    quint32                     getMaxDiskCache     ();
    void                        setMaxDiskCache     (quint32 size);
    quint32                     getMaxMemCache      ();
    void                        setMaxMemCache      (quint32 size);
    const QString               getCachePath        () { return _cachePath; }
    const QString               getCacheFilename    () { return _cacheFile; }

    void                        testInternet        ();
    bool                        wasCacheReset       () const{ return _cacheWasReset; }
    bool                        isEnableTileCache   () const{ return _enableTileCache; }
    bool                        isInternetActive    () const{ return _isInternetActive; }
    bool                        checkForInternet    () const{ return _checkForInternet; }

    AeroMapLinkProcessor*                 urlFactory          () { return _urlFactory; }

    //-- Tile Math
    static AeroTileCollection           getTileCount        (int zoom, double topleftLon, double topleftLat, double bottomRightLon, double bottomRightLat, const QString& mapType);
    static QString              getTileHash         (const QString& type, int x, int y, int z);
    static QString              getTypeFromName     (const QString& name);
    static QString              bigSizeToString     (quint64 size);
    static QString              storageFreeSizeToString(quint64 size_MB);
    static QString              numberToString      (quint64 number);
    static int                  concurrentDownloads (const QString& type);

private slots:
    void _updateTotals          (quint32 totaltiles, quint64 totalsize, quint32 defaulttiles, quint64 defaultsize);
    void _pruned                ();
    void _internetStatus        (bool active);

signals:
    void updateTotals           (quint32 totaltiles, quint64 totalsize, quint32 defaulttiles, quint64 defaultsize);
    void internetUpdated        ();

private:
    void _wipeOldCaches         ();
    void _checkWipeDirectory    (const QString& dirPath);
    bool _wipeDirectory         (const QString& dirPath);

private:
    AeroCacheProcessor          _worker;
    QString                 _cachePath;
    QString                 _cacheFile;
    AeroMapLinkProcessor*             _urlFactory;
    QString                 _userAgent;
    quint32                 _maxDiskCache;
    quint32                 _maxMemCache;
    bool                    _prunning;
    bool                    _cacheWasReset;
    bool                    _enableTileCache = true;
    bool                    _checkForInternet = false;
    bool                    _isInternetActive;
};

extern AeroMapEngine*    getAeroMapEngine();
extern void             destroyMapEngine();

#endif // QGC_MAP_ENGINE_H
