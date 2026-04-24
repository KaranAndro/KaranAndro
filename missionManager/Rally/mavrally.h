#ifndef MAVRALLY_H
#define MAVRALLY_H

#include <QObject>
#include <ardupilotmega/mavlink.h>
#include <Mavlink/mavlink_helpers.h>
#include <VehicleManager/CommLink/myserialport.h>
#include <common/mavlink.h>
#include <ardupilotmega/mavlink.h>
#include <Mavlink/mavlink_helpers.h>
#include <QtDebug>
#include <QQmlProperty>
#include <QQuickItem>

class MavRally : public QObject
{
    Q_OBJECT
    static MavRally *rally_instance;
public:
    explicit MavRally(QObject *parent = nullptr);
    static MavRally *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void sendRP();

    Q_INVOKABLE void sendRallyCount();

    Q_INVOKABLE void clearRallyMission();

signals:

};

#endif // MAVRALLY_H
