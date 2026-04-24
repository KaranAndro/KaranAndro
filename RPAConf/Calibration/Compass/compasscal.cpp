#include "compasscal.h"

CompassCal::CompassCal(QObject *parent):
    QObject (parent),
    m_serialPort(MySerialPort::getInstance()),
   m_compassCalWorkerThread(nullptr)
{

}

CompassCal::~CompassCal()
{
    if (m_compassCalWorkerThread) {
        m_compassCalWorkerThread->terminate();
        // deleteLater so it happens on correct thread
        m_compassCalWorkerThread->deleteLater();
    }
}

void CompassCal::startCalibration(void)
{
    setSensorTransmissionSpeed(true /* fast */);
    connect(m_serialPort, &MySerialPort::mavlinkRawImu,
            this, &CompassCal::handleMavlinkRawImu,Qt::UniqueConnection);
    connect(m_serialPort, &MySerialPort::mavlinkScaledImu2,
            this, &CompassCal::handleMavlinkScaledImu2,Qt::UniqueConnection);

    // Simulate a start message
    emitVehicleTextCompassMessage(QStringLiteral("[cal] calibration started: mag"));
    m_compassCalWorkerThread = new CompassCalWorkerThread;
    connect(m_compassCalWorkerThread, &CompassCalWorkerThread::vehicleTextThreadMessage,
            this, &CompassCal::vehicleTextCompassMessage);

    float compassDevId;
    float compassDevId2;
    float compassDevId3;

    m_readParameters.readFromDatabase("COMPASS_DEV_ID");
    compassDevId = m_readParameters.getParamValue();
    m_readParameters.readFromDatabase("COMPASS_DEV_ID2");
    compassDevId2 = m_readParameters.getParamValue();
    m_readParameters.readFromDatabase("COMPASS_DEV_ID3");
    compassDevId3 = m_readParameters.getParamValue();

    if(compassDevId > 0)
    {
        m_compassCalWorkerThread->rgCompassAvailable[0] = true;
        m_readParameters.readFromDatabase("COMPASS_OFS_X");
        compassOfsX = m_readParameters.getParamValue();
        m_readParameters.readFromDatabase("COMPASS_OFS_Y");
        compassOfsY = m_readParameters.getParamValue();
        m_readParameters.readFromDatabase("COMPASS_OFS_Z");
        compassOfsZ = m_readParameters.getParamValue();
    }
    if(compassDevId2 > 0)
    {
        m_compassCalWorkerThread->rgCompassAvailable[1] = true;
        m_readParameters.readFromDatabase("COMPASS_OFS2_X");
        compassOfsX = m_readParameters.getParamValue();
        m_readParameters.readFromDatabase("COMPASS_OFS2_Y");
        compassOfsY = m_readParameters.getParamValue();
        m_readParameters.readFromDatabase("COMPASS_OFS2_Z");
        compassOfsZ = m_readParameters.getParamValue();
    }
    if(compassDevId3 > 0)
    {
        m_compassCalWorkerThread->rgCompassAvailable[2] = true;
        m_readParameters.readFromDatabase("COMPASS_OFS3_X");
        compassOfsX = m_readParameters.getParamValue();
        m_readParameters.readFromDatabase("COMPASS_OFS3_Y");
        compassOfsY = m_readParameters.getParamValue();
        m_readParameters.readFromDatabase("COMPASS_OFS3_Z");
        compassOfsZ = m_readParameters.getParamValue();
    }
    m_compassCalWorkerThread->start();
}

void CompassCal::cancelCalibration(void)
{
    stopCalibration();

    // Put the original offsets back
    for (int i=0; i<3; i++) {
        for (int j=0; j<3; j++) {
          //  const char* offsetParam = CompassCalWorkerThread::rgCompassParams[i][j];
            //m_mavlinkAdapter.sendMavlinkMessage(offsetParam, m_rgSavedCompassOffsets[i][j]);
//            if (_vehicle->parameterManager()->parameterExists(-1, offsetParam)) {
//                _vehicle->parameterManager()->getParameter(-1, offsetParam)-> setRawValue(_rgSavedCompassOffsets[i][j]);
//            }
        }
    }

    // Simulate a cancelled message
    emitVehicleTextCompassMessage(QStringLiteral("[cal] calibration cancelled"));
}

void CompassCal::handleMavlinkRawImu(mavlink_message_t message)
{
    m_compassCalWorkerThread->lastScaledImuMutex.lock();
    mavlink_msg_raw_imu_decode(&message, &m_compassCalWorkerThread->lastRawImu);
    m_compassCalWorkerThread->rgLastScaledImu[0].xacc = m_compassCalWorkerThread->lastRawImu.xacc;
    m_compassCalWorkerThread->rgLastScaledImu[0].yacc = m_compassCalWorkerThread->lastRawImu.yacc;
    m_compassCalWorkerThread->rgLastScaledImu[0].zacc = m_compassCalWorkerThread->lastRawImu.zacc;
    m_compassCalWorkerThread->rgLastScaledImu[0].xgyro = m_compassCalWorkerThread->lastRawImu.xgyro;
    m_compassCalWorkerThread->rgLastScaledImu[0].ygyro = m_compassCalWorkerThread->lastRawImu.ygyro;
    m_compassCalWorkerThread->rgLastScaledImu[0].zgyro = m_compassCalWorkerThread->lastRawImu.zgyro;
    m_compassCalWorkerThread->rgLastScaledImu[0].xmag = m_compassCalWorkerThread->lastRawImu.xmag;
    m_compassCalWorkerThread->rgLastScaledImu[0].ymag = m_compassCalWorkerThread->lastRawImu.ymag;
    m_compassCalWorkerThread->rgLastScaledImu[0].zmag = m_compassCalWorkerThread->lastRawImu.zmag;
    m_compassCalWorkerThread->lastScaledImuMutex.unlock();
}

void CompassCal::handleMavlinkScaledImu2(mavlink_message_t message)
{
    m_compassCalWorkerThread->lastScaledImuMutex.lock();
    mavlink_msg_scaled_imu2_decode(&message, (mavlink_scaled_imu2_t*)&m_compassCalWorkerThread->rgLastScaledImu[1]);
    m_compassCalWorkerThread->lastScaledImuMutex.unlock();
}

void CompassCal::handleMavlinkScaledImu3(mavlink_message_t message)
{
    m_compassCalWorkerThread->lastScaledImuMutex.lock();
    mavlink_msg_scaled_imu3_decode(&message, (mavlink_scaled_imu3_t*)&m_compassCalWorkerThread->rgLastScaledImu[2]);
    m_compassCalWorkerThread->lastScaledImuMutex.unlock();
}

void CompassCal::requestDataStream(MAV_DATA_STREAM stream, uint16_t rate, bool sendMultiple)
{
    Q_UNUSED(sendMultiple);
    mavlink_message_t               msg;
    mavlink_request_data_stream_t   dataStream;
    uint16_t len;
    uint8_t buf[MAVLINK_MAX_PACKET_LEN];

    memset(&dataStream, 0, sizeof(dataStream));

    dataStream.req_stream_id = stream;
    dataStream.req_message_rate = rate;
    dataStream.start_stop = 1;  // start
    dataStream.target_system = 9;
    dataStream.target_component = 9;

    mavlink_msg_request_data_stream_encode_chan(MySerialPort::getInstance()->m_MSID,
                                                9,
                                                MySerialPort::getInstance()->getMavLinkChannel(),
                                                &msg,
                                                &dataStream);

    len = mavlink_msg_to_send_buffer(buf, &msg);
    MySerialPort::getInstance()->write((char *)buf, len);


}

void CompassCal::setSensorTransmissionSpeed(bool fast)
{
    requestDataStream(MAV_DATA_STREAM_RAW_SENSORS, fast ? 10 : 2, true);
}

void CompassCal::stopCalibration(void)
{
    m_compassCalWorkerThread->cancel();
    disconnect(m_serialPort, SIGNAL(mavlinkRawImu(mavlink_message_t)),this, SLOT(handleMavlinkRawImu(mavlink_message_t)));
    disconnect(m_serialPort, SIGNAL(mavlinkScaledImu2(mavlink_message_t)),this, SLOT(handleMavlinkScaledImu2(mavlink_message_t)));
    disconnect(m_serialPort, SIGNAL(mavlinkScaledImu3(mavlink_message_t)),this, SLOT(handleMavlinkScaledImu3(mavlink_message_t)));
    setSensorTransmissionSpeed(false /* fast */);
}

void CompassCal::emitVehicleTextCompassMessage(const QString& message)
{
    emit vehicleTextCompassMessage(MAV_SEVERITY_INFO, message);
}


