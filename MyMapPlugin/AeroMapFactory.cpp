#include "AeroMapFactory.h"
#include "AeroGeoMappingEngineController.h"
#include "AeroGeoTiledMapController.h"
#include "AeroGeoCodingProcessor.h"
#include <QtLocation/private/qgeotiledmappingmanagerengine_p.h>

#ifdef MyMapPlugin_Static
Q_EXTERN_C Q_DECL_EXPORT const char *qt_plugin_query_metadata();
Q_EXTERN_C Q_DECL_EXPORT QT_PREPEND_NAMESPACE(QObject) *qt_plugin_instance();

const QT_PREPEND_NAMESPACE(QStaticPlugin) qt_static_plugin_MyMapPlugin()
{
    QT_PREPEND_NAMESPACE(QStaticPlugin) plugin = { qt_plugin_instance, qt_plugin_query_metadata};
    return plugin;
}
#endif

QT_USE_NAMESPACE
AeroMapFactory::AeroMapFactory()
{

}

//QGeoMappingManagerEngine *
//AeroMapFactory::createMappingManagerEngine(
//    const QVariantMap &parameters, QGeoServiceProvider::Error *error, QString *errorString) const
//{
//    return new GeoTiledMappingManagerEngineMyMap(parameters, error, errorString);
//}

//-----------------------------------------------------------------------------
QGeoMappingManagerEngine*
AeroMapFactory::createMappingManagerEngine(
    const QVariantMap &parameters, QGeoServiceProvider::Error *error, QString *errorString) const
{
    return new AeroGeoTiledMapController(parameters, error, errorString);
}


//-----------------------------------------------------------------------------
QGeoCodingManagerEngine*
AeroMapFactory::createGeocodingManagerEngine(
    const QVariantMap &parameters, QGeoServiceProvider::Error *error, QString *errorString) const
{
    return new AeroGeoCodingProcessor(parameters, error, errorString);
}

//-----------------------------------------------------------------------------
QGeoRoutingManagerEngine*
AeroMapFactory::createRoutingManagerEngine(
    const QVariantMap &, QGeoServiceProvider::Error *, QString *) const
{
    // Not implemented for QGC
    return nullptr;
}

//-----------------------------------------------------------------------------
QPlaceManagerEngine*
AeroMapFactory::createPlaceManagerEngine(
    const QVariantMap &, QGeoServiceProvider::Error *, QString *) const
{
    // Not implemented for QGC
    return nullptr;
}
