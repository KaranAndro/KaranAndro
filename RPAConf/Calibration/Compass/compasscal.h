#ifndef COMPASSCAL_H
#define COMPASSCAL_H

#include <QObject>
#include <ardupilotmega/mavlink.h>
#include <RPAConf/Calibration/Compass/compasscalworkerthread.h>
#include <VehicleManager/CommLink/myserialport.h>
#include <MissionManager/Mission/MissionUpload/mavlinkadapter.h>

class CompassCal : public QObject
{
    Q_OBJECT
    MySerialPort* m_serialPort;
public:
    explicit CompassCal(QObject *parent = nullptr);
    ~CompassCal();
    void startCalibration(void);
    void cancelCalibration(void);

signals:
    void vehicleTextCompassMessage(int severity, QString text);

public slots:
    void handleMavlinkRawImu(mavlink_message_t message);
    void handleMavlinkScaledImu2(mavlink_message_t message);
    void handleMavlinkScaledImu3(mavlink_message_t message);

private:
    void setSensorTransmissionSpeed(bool fast);
    QString getParameter(const QString& name);
    void stopCalibration(void);

    void requestDataStream(MAV_DATA_STREAM stream, uint16_t rate, bool sendMultiple);

    //Vehicle*            _vehicle;
   // MySerialPort               m_serialPort;
    MavlinkAdapter             m_mavlinkAdapter;
    ReadDatabase               m_readParameters;
    CompassCalWorkerThread*    m_compassCalWorkerThread;
    //float                      m_rgSavedCompassOffsets[3][3];
    float                      m_rgSavedCompassOffsets[3];

    float compassOfsX;
    float compassOfsY;
    float compassOfsZ;


private slots:
    void emitVehicleTextCompassMessage(const QString& message);


};

#endif // COMPASSCAL_H
