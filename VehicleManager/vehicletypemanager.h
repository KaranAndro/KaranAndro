#ifndef VEHICLETYPEMANAGER_H
#define VEHICLETYPEMANAGER_H

#include <QObject>
#include <qdebug.h>
#include <QQmlProperty>
#include <QQuickItem>
#include <QGeoCoordinate>
#include "VehicleManager/CommLink/readdatabase.h"


#define ArduCopter 1
#define ArduPlane 1
#define ArduVTOL 1


class VehicleTypeManager : public QObject
{
    Q_OBJECT
    uint16_t m_takeOffCmd;
    uint16_t m_landCmd;

    Q_PROPERTY(QString currentVehicleType MEMBER m_vehicleType NOTIFY vehicleTypeChanged)

public:

    ReadDatabase m_readData;
    static VehicleTypeManager *m_instance;

    QString m_vehicleType = "";

    QString m_firmwareType = "";

    double m_wpRadius = 0;

    int m_initialIndex = 0;

    QGeoCoordinate m_calcLandAltCoord;
    QGeoCoordinate m_calcTakeoffEntryptCoord;

    Q_INVOKABLE void setVTOLEnableParam(int paramValue);

    Q_INVOKABLE void setVehicleType(QString );

    Q_INVOKABLE void setVehicleTypeFromMissionStat(QString );

    Q_INVOKABLE void setVehicleType();


    Q_INVOKABLE void setWPRadiusParam(double paramValue);

    Q_INVOKABLE void sendWPRadius();

    Q_INVOKABLE double getWPRadius();

    Q_INVOKABLE QString getVehicleType();

    Q_INVOKABLE uint16_t vehicleTakeOffCommand();

    Q_INVOKABLE uint16_t vehicleLandCommand();

    Q_INVOKABLE void setRTLModeValue(int paramValue);

    Q_INVOKABLE void setPlaneSpeed();

    Q_INVOKABLE void  setVehicleTypeFromUI(int index);


    Q_INVOKABLE void setInitialIndex(int);

    Q_INVOKABLE int getInitialIndex();

    Q_INVOKABLE QGeoCoordinate calcLandAltCoord();

    Q_INVOKABLE QGeoCoordinate calcWPFirstCoord();

    explicit VehicleTypeManager(QObject *parent = nullptr);
    static VehicleTypeManager *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}



    Q_INVOKABLE QGeoCoordinate calcTakeoffEntryptCoord();
signals:
    void vehicleTypeNotSupported();
    void vehicleTypeChanged();
    void vehicleChanged();

};

#endif // VEHICLETYPEMANAGER_H
