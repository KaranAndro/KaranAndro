#include "flightlogsanalysis.h"
#include "mainwindowglobalcontext.h"


FlightLogsAnalysis::FlightLogsAnalysis(QObject *parent) : QObject(parent)
{

}

FlightLogsAnalysis* FlightLogsAnalysis::m_instance;

FlightLogsAnalysis* FlightLogsAnalysis::getInstance()
{
    if(FlightLogsAnalysis::m_instance == nullptr)
    {
        FlightLogsAnalysis::m_instance = new FlightLogsAnalysis(nullptr);
    }

    return FlightLogsAnalysis::m_instance;
}

/*************************************************************************************************************
* @brief               Parse teledata file and sets parameters List.
* @date                26/11/2021
* @author              Abhishek Handore
* @param               none
* @return              none
**************************************************************************************************************/

void FlightLogsAnalysis::parseFile(){
    count = 0;
    altListData.clear();
    speedListData.clear();
    batteryListData.clear();
    distanceListData.clear();

    QString str = FlightLogs::getInstance()->getLogsList();
    QStringList strL = str.split(',');
    if(strL.count() >= 4) {
        QFile file1(strL.at(4));

        if(file1.exists())
        {
            file1.open(QIODevice::ReadOnly);
            QByteArray encryptedData = file1.readAll();
            QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(encryptedData);
            QTextStream in(&decryptedData);
            while (!in.atEnd()) {

                QString fileLine = in.readLine();

                QStringList lineToken = fileLine.split(",", QString::SkipEmptyParts);

                QString alt = lineToken.first();
                if(alt.contains("DroneId")){
                    break;
                }

                alt.remove("\"");
                qreal val1 = alt.toDouble(); //altitude
                qreal val2 = lineToken.at(9).toDouble(); //speed
                qreal val3 = lineToken.at(1).toDouble(); //battery
                qreal val6 = lineToken.at(7).toDouble(); //roll

                qreal val7 = lineToken.at(6).toDouble(); //pitch
                qreal val10 = lineToken.at(10).toDouble(); //yaw
                qreal val11 = lineToken.at(11).toDouble(); //distance
                QString dist =  QString::number(val11, 'f', 2);
                val11 = dist.toDouble();

                altListData.append(val1);
                speedListData.append(val2);
                batteryListData.append(val3);
                rollListData.append(val6);
                pitchListData.append(val7);
                yawListData.append(val10);
                distanceListData.append(val11);
                if(count == 0)
                {
                    alt_maxY = alt_minY = val1;
                    speed_maxY = speed_minY = val2;
                    battery_maxY = battery_minY = val3;
                    roll_maxY = roll_minY = val6;
                    dist_maxY = val11;
                }
                if(count == 1)
                {
                    dt = lineToken.at(12);
                }
                if(alt_maxY < val1)
                    alt_maxY = val1;
                if(alt_minY > val1)
                    alt_minY = val1;
                if(speed_maxY < val2)
                    speed_maxY = val2;
                if(speed_minY > val2)
                    speed_minY = val2;
                if(battery_maxY < val3)
                    battery_maxY = val3;
                if(battery_minY > val3)
                    battery_minY = val3;
                if(dist_maxY < val11)
                    dist_maxY = val11;
                if(val6 > val7 && val6 > val10 && val6 > roll_maxY)
                {
                    roll_maxY = val6;
                }
                else
                {
                    if(val7 > val10 && val7 > roll_maxY){
                        roll_maxY = val7;
                    }
                    else
                    {
                        if(val10 > roll_maxY)
                            roll_maxY = val10;
                    }

                }
                if(val6 < val7 && val6 < val10 && val6 < roll_minY)
                {
                    roll_minY = val6;
                }
                else
                {
                    if(val7 < val10 && val7 < roll_minY){
                        roll_minY = val7;
                    }
                    else
                    {
                        if(val10 < roll_minY)
                            roll_minY = val10;
                    }

                }

                count++;
            }
            file1.close();
        }

    }

}

int FlightLogsAnalysis::getCount(){

    return count;
}

/*************************************************************************************************************
* @brief               Returns avg altitude.
* @date                26/11/2021
* @author              Abhishek Handore
* @param               none
* @return              QString
**************************************************************************************************************/

QString FlightLogsAnalysis::getAvgAltitude(){
    qreal altitude = 0;
    for(int i = 0 ; i< count;i++){
        altitude = altitude + altListData.at(i);
    }
    qreal val = altitude/count;

    QString v1 = QString::number(val);

    QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
    if(altUnit == "fts"){
        v1 = QString::number(SettingsHandler::getInstance()->convertMetersIntoFeets("fts",v1.toDouble()));
    }
    return v1;
}

QString FlightLogsAnalysis::getAvgSpeed(){
    qreal altitude = 0;
    for(int i = 0 ; i< count;i++){
        altitude = altitude + speedListData.at(i);
    }
    qreal val = altitude/count;

    QString v1 = QString::number(val);

    int speedUnit =  SettingsHandler::getInstance()->getSpeedUnit();
    if(speedUnit == 0)
    {
        v1 = v1;
    }
    if(speedUnit == 1)
    {
        v1 = QString::number(SettingsHandler::getInstance()->convertMPSIntoFPS(v1.toDouble()));
    }
    if(speedUnit == 2)
    {
        v1 = QString::number(SettingsHandler::getInstance()->convertMPSIntoMPH(v1.toDouble()));
    }
    if(speedUnit == 3)
    {
        v1 = QString::number(SettingsHandler::getInstance()->convertMPSIntoKMPH(v1.toDouble()));
    }
    if(speedUnit == 4)
    {
        v1 = QString::number(SettingsHandler::getInstance()->convertMPSIntoKnots(v1.toDouble()));
    }

    return v1;
}

QString FlightLogsAnalysis::getDate()
{
    QDateTime d1;
    d1.setTime_t(dt.toUInt());
    QString s = d1.toString();

    QStringList strL1 = s.split(' ');
    QString r = strL1.at(2);
    r.append(" ");
    r.append(strL1.at(1));
    r.append(" ");
    r.append(strL1.at(4));

    return r;
}

QString FlightLogsAnalysis::getTime(QString str)
{
    QDateTime d1;
    QString time;
    bool PM = false;
    d1.setTime_t(str.toUInt());
    QString s = d1.toString();
    QStringList strL1 = s.split(' ');
    QString r = strL1.at(3);
    QStringList strL2 = r.split(':');
    int hr = strL2.first().toInt();
    if(hr > 12)
    {
        hr = hr - 12;
        PM = true;
    }
    if(hr == 12)
    {
        PM = true;
    }
    time = QString::number(hr);
    time.append(":");
    time.append(strL2.at(1));
    time.append(":");
    time.append(strL2.at(2));
    if(PM == true)
    {
        time.append(" PM");
    }
    else
        time.append(" AM");
    return time;


}

QString FlightLogsAnalysis::getDuration(){
    int min = 0;
    int sec = 0;
    min = count / 60;
    sec = count % 60;
    QString val = QString::number(min) ;
    val.append(" min,");
    val.append(QString::number(sec));
    val.append(" sec");
    return val;
}

void FlightLogsAnalysis::emitAltSignal(){
    emit altDataUpdate();
}

double FlightLogsAnalysis::getAltMaxY(){

    for(int i=0;i<altListData.count();i++)
    {
        if(alt_maxY < altListData.at(i))
            alt_maxY = altListData.at(i);
    }

    QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
    if(altUnit == "fts"){
        alt_maxY = SettingsHandler::getInstance()->convertMetersIntoFeets("fts",alt_maxY);
    }
    return alt_maxY;
}

double FlightLogsAnalysis::getAltMinY(){

    for(int i=0;i<altListData.count();i++)
    {
        if(alt_minY > altListData.at(i))
            alt_minY = altListData.at(i);
    }

    QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
    if(altUnit == "fts"){
        alt_minY = SettingsHandler::getInstance()->convertMetersIntoFeets("fts",alt_minY);
    }
    return alt_minY;
}

double FlightLogsAnalysis::getSpeedMaxY(){

    for(int i=0;i<speedListData.count();i++)
    {
        if(speed_maxY < speedListData.at(i))
            speed_maxY = speedListData.at(i);
    }

    int speedUnit =  SettingsHandler::getInstance()->getSpeedUnit();
    if(speedUnit == 0)
    {
        speed_maxY = speed_maxY;
    }
    if(speedUnit == 1)
    {
        speed_maxY = SettingsHandler::getInstance()->convertMPSIntoFPS(speed_maxY);
    }
    if(speedUnit == 2)
    {
        speed_maxY = SettingsHandler::getInstance()->convertMPSIntoMPH(speed_maxY);
    }
    if(speedUnit == 3)
    {
        speed_maxY = SettingsHandler::getInstance()->convertMPSIntoKMPH(speed_maxY);
    }
    if(speedUnit == 4)
    {
        speed_maxY = SettingsHandler::getInstance()->convertMPSIntoKnots(speed_maxY);
    }

    return speed_maxY;
}

double FlightLogsAnalysis::getSpeedMinY(){

    for(int i=0;i<speedListData.count();i++)
    {
        if(speed_minY > speedListData.at(i))
            speed_minY = speedListData.at(i);
    }

    int speedUnit =  SettingsHandler::getInstance()->getSpeedUnit();
    if(speedUnit == 0)
    {
        speed_minY = speed_minY;
    }
    if(speedUnit == 1)
    {
        speed_minY = SettingsHandler::getInstance()->convertMPSIntoFPS(speed_minY);
    }
    if(speedUnit == 2)
    {
        speed_minY = SettingsHandler::getInstance()->convertMPSIntoMPH(speed_minY);
    }
    if(speedUnit == 3)
    {
        speed_minY = SettingsHandler::getInstance()->convertMPSIntoKMPH(speed_minY);
    }
    if(speedUnit == 4)
    {
        speed_minY = SettingsHandler::getInstance()->convertMPSIntoKnots(speed_minY);
    }

    return speed_minY;
}

double FlightLogsAnalysis::getBatteryMaxY(){

    for(int i=0;i<batteryListData.count();i++)
    {
        if(battery_maxY < batteryListData.at(i))
            battery_maxY = batteryListData.at(i);
    }
    return battery_maxY;
}

double FlightLogsAnalysis::getBatteryMinY(){

    for(int i=0;i<batteryListData.count();i++)
    {
        if(battery_minY > batteryListData.at(i))
            battery_minY = batteryListData.at(i);
    }
    return battery_minY;
}

double FlightLogsAnalysis::getDistMaxY(){

    for(int i=0;i<distanceListData.count();i++)
    {
        if(dist_maxY < distanceListData.at(i)){
            dist_maxY = distanceListData.at(i);
        }
    }

    return dist_maxY;
}

double FlightLogsAnalysis::getRollMaxY(){

    for(int i=0;i<rollListData.count();i++)
    {
        if(roll_maxY < rollListData.at(i))
            roll_maxY = rollListData.at(i);
        if(roll_maxY < pitchListData.at(i))
            roll_maxY = pitchListData.at(i);
        if(roll_maxY < yawListData.at(i))
            roll_maxY = yawListData.at(i);
    }
    return roll_maxY;
}

double FlightLogsAnalysis::getRollMinY(){

    for(int i=0;i<rollListData.count();i++)
    {
        if(roll_minY > rollListData.at(i))
            roll_minY = rollListData.at(i);
        if(roll_minY > pitchListData.at(i))
            roll_minY = pitchListData.at(i);
        if(roll_minY > yawListData.at(i))
            roll_minY = yawListData.at(i);
    }
    return roll_minY;
}


qreal FlightLogsAnalysis::getAltChartData(int index){
    int i = index;
    qreal val = altListData.at(i);

    return val;
}


qreal FlightLogsAnalysis::getSpeedChartData(int index){
    int i = index;
    qreal val = speedListData.at(i);

    return val;
}

qreal FlightLogsAnalysis::getBatteryChartData(int index){
    int i = index;
    qreal val = batteryListData.at(i);

    return val;
}

qreal FlightLogsAnalysis::getRollChartData(int index){
    int i = index;
    qreal val = rollListData.at(i);

    return val;
}

qreal FlightLogsAnalysis::getPitchChartData(int index){
    int i = index;
    qreal val = pitchListData.at(i);

    return val;
}

qreal FlightLogsAnalysis::getYawChartData(int index){
    int i = index;
    qreal val = yawListData.at(i);

    return val;
}

qreal FlightLogsAnalysis::getDistanceChartData(int index){
    int i = index;
    qreal val = distanceListData.at(i);

    return val;
}

QStringList FlightLogsAnalysis::dataList() {
    int line =0;
    QString folderPath =  "Flight_Log";
    QString temp = FlightLogs::getInstance()->getLogsList();
    QStringList str = temp.split(',');
    QString fID = str.at(1);
    QDir dir(folderPath);
    m_dataList.clear();

    if(dir.exists()){

        dir.setFilter(QDir::Files | QDir::Hidden | QDir::NoSymLinks);
        dir.setSorting(QDir::Time);

        QFileInfoList list = dir.entryInfoList();

        for (int i = 0; i < list.size(); i++) {

            QFileInfo fileInfo = list.at(i);
            if(fileInfo.suffix().compare("csv") == 0){

                if(fileInfo.fileName().contains("flightdata")){

                    if(fileInfo.fileName().contains(fID)){

                        QString fname = fileInfo.fileName();

                        QString fpath = folderPath;
                        fpath.append('/');
                        fpath.append(fname);
                        QFile file1(fpath);
                        if(file1.exists())
                        {
                            file1.open(QIODevice::ReadOnly);
                            QByteArray encryptedData = file1.readAll();
                            QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(encryptedData);
                            QTextStream in(&decryptedData);
                            while (!in.atEnd()) {

                                QString fileLine = in.readLine();



                                if(line!=0){
                                    QStringList lineToken = fileLine.split(",", QString::SkipEmptyParts);

                                    QString timestamp = lineToken.first();
                                    QString time = getTime(timestamp);
                                    QString temp = time;
                                    if(lineToken.count() >= 3)
                                    {
                                        temp.append(",");
                                        temp.append(lineToken.at(1));
                                        temp.append(",");
                                        temp.append(lineToken.at(2));
                                        m_dataList.append(temp);
                                    }
                                }

                                line = 1;
                            }
                            file1.close();
                        }
                    }

                }
            }
        }
    }
    else
        qDebug()<<"File not found";
    return m_dataList;
}

QStringList FlightLogsAnalysis::logsList() {
    m_logsList.clear();

    int line =0;

    QString str = FlightLogs::getInstance()->getLogsList();
    QStringList strL = str.split(',');
    QFile file1(strL.at(4));
    if(file1.exists())
    {
        file1.open(QIODevice::ReadOnly);
        QByteArray encryptedData = file1.readAll();
        QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(encryptedData);
        QTextStream in(&decryptedData);
        while (!in.atEnd()) {

            QString fileLine = in.readLine();

            QStringList lineToken = fileLine.split(",", QString::SkipEmptyParts);
            QString alt = lineToken.first();
            if(alt.contains("DroneId")){
                break;
            }
            if(line!=0){
                QString temp = lineToken.at(0);
                temp.append(",");
                temp.append(lineToken.at(1));
                temp.append(",");
                temp.append(lineToken.at(2));
                temp.append(",");
                temp.append(lineToken.at(3));
                temp.append(",");
                temp.append(lineToken.at(4));
                temp.append(",");
                temp.append(lineToken.at(5));
                temp.append(",");
                temp.append(lineToken.at(6));
                temp.append(",");
                temp.append(lineToken.at(7));
                temp.append(",");
                temp.append(lineToken.at(8));
                temp.append(",");
                temp.append(lineToken.at(9));
                temp.append(",");
                temp.append(lineToken.at(10));
                temp.append(",");
                temp.append(lineToken.at(11));
                temp.append(",");
                QString timestamp = lineToken.at(12);
                QString time = getTime(timestamp);
                temp.append(time);
                m_logsList.append(temp);
            }
            line = 1;
        }
        file1.close();
    }
    else
        qDebug()<<"File not found";
    return m_logsList;
}
