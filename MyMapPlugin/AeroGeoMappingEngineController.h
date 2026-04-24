#pragma once
#include <QtLocation/QGeoServiceProvider>
#include <QtLocation/private/qgeotiledmappingmanagerengine_p.h>

QT_BEGIN_NAMESPACE

/**
 * @brief 提供瓦片地图服务
 * @author 龚建波
 * @date 2021-07-03
 */
class AeroGeoMappingEngineController : public QGeoTiledMappingManagerEngine
{
    Q_OBJECT
public:
    AeroGeoMappingEngineController(
            const QVariantMap &parameters,
            QGeoServiceProvider::Error *error,
            QString *errorString);
    ~AeroGeoMappingEngineController();

    QGeoMap *createMap() override;
private:
    void _setCache(const QVariantMap &parameters);
};
QT_END_NAMESPACE

