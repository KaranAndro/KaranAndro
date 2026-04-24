#include "flightlogs.h"
#include "mainwindowglobalcontext.h"

FlightLogs::FlightLogs(QObject *parent) : QObject(parent)
{

}

FlightLogs* FlightLogs::m_instance;

FlightLogs* FlightLogs::getInstance()
{
    if(FlightLogs::m_instance == nullptr)
    {
        FlightLogs::m_instance = new FlightLogs(nullptr);
    }

    return FlightLogs::m_instance;
}

/*************************************************************************************************************
* @brief               Returns clicked record's log details.
* @date                26/11/2021
* @author              Abhishek Handore
* @param               none
* @return              QString
**************************************************************************************************************/

QString FlightLogs::getLogsList(){
    return m_logsList.at(m_fileIndex);
}

/*************************************************************************************************************
* @brief               Returns folder path of flight record.
* @date                26/11/2021
* @author              Abhishek Handore
* @param               none
* @return              QString
**************************************************************************************************************/

QString FlightLogs::getFolderPath(){
#ifdef __android__
    QString csvPath;
#else
    QString csvPath = "./";
#endif
    csvPath.append(SelectPlanBackend::getInstance()->getPlanName());
    csvPath.append("/Flight_Log/");
    return csvPath;
}

/*************************************************************************************************************
* @brief               Returns all record's log details.
* @date                26/11/2021
* @author              Abhishek Handore
* @param               none
* @return              QStringList
**************************************************************************************************************/

QStringList FlightLogs::logsList()
{
    file_count = 0;
    QString tempDate = "";
    m_flightLogsFlag = false;
#ifdef __android__
    QString csvPath;
#else
    QString csvPath = "./";
#endif


    QString path = "Flight_Log";
    csvPath.append(path);
    m_folderPath = csvPath;
    path.append("/");
    QString filePath;
    QString currentPlanName = SelectPlanBackend::getInstance()->getPlanName();
    currentPlanName = currentPlanName.replace("AeroGCSWorkspace/","");

    QString planName;
    QDir dir(m_folderPath);
    m_logsList.clear();

    if(dir.exists()){
        dir.setFilter(QDir::Files | QDir::Hidden | QDir::NoSymLinks);
        dir.setSorting(QDir::Time);

        QFileInfoList list = dir.entryInfoList();

        for (int i = 0; i < list.size(); i++) {
            QFileInfo fileInfo = list.at(i);
            if(fileInfo.suffix().compare("csv") == 0){
                if(fileInfo.fileName().contains("teledata")){
                    QString fName = path;
                    fName.append(fileInfo.fileName());
                    QFile file1(fName);
                    QString planName =  fName;
                    planName = planName.replace("Flight_Log/teledata_","");
                    QStringList planNameArray = planName.split("_");
                    qDebug()<<"planNameArray logsList ........."<<planNameArray[0]<<currentPlanName;
                    if(m_isFlightLogsGetByPlan){
                        if(currentPlanName == planNameArray[0]){
                            m_flightLogsFlag = true;
                        }
                        else{
                            m_flightLogsFlag = false;
                        }
                    }else{
                        m_flightLogsFlag = true;
                    }
                    if(m_flightLogsFlag){
                        if(file1.exists())
                        {
                            file1.open(QIODevice::ReadOnly);
                            QByteArray encryptedData = file1.readAll();
                            QByteArray decryptedData = FileEncryptor::getInstance()->decryptFile(encryptedData);
                            QString temp; //for storing drone,flight,start,end
                            QTextStream in(&decryptedData);

                            while (!in.atEnd()) {

                                QString fileLine = in.readLine();
                                QStringList lineToken = fileLine.split(",", QString::SkipEmptyParts);
                                QString firstToken = lineToken.first();

                                if(firstToken.contains("DroneId")){
                                    if(lineToken.count()>1)
                                        temp.append(lineToken.at(1));
                                    else
                                        temp.append("");
                                }

                                if(firstToken.contains("FlightId")){
                                    temp.append(",");
                                    if(lineToken.count()>1)
                                        temp.append(lineToken.at(1));
                                    else
                                        temp.append("");
                                }

                                if(firstToken.contains("StartTime")){

                                    temp.append(",");
                                    if(lineToken.count()>1)
                                        tempDate = getDateTime(lineToken.at(1));
                                    else
                                        tempDate = "";
                                    temp.append(tempDate);
                                }

                                if(firstToken.contains("EndTime")){

                                    temp.append(",");
                                    tempDate = getDateTime(lineToken.at(1));
                                    temp.append(tempDate);
                                    temp.append(",");
                                    temp.append(fName);
                                    temp.append(",");
                                    temp.append(planNameArray[0]);
                                    file_count++;
                                    break;
                                }
                            }
                            if(!temp.isEmpty()) //to append only non empty values
                                m_logsList.append(temp);
                            file1.close();
                        }
                    }
                }
            }
        }
    }
  //  qDebug()<<"m_logsList "<<m_logsList;
    return m_logsList;
}


/*************************************************************************************************************
* @brief               Sets index for every file record.
* @date                26/11/2021
* @author              Abhishek Handore
* @param               int
* @return              none
**************************************************************************************************************/

void FlightLogs::setFileIndex(int i){
    m_fileIndex = i;
}


QString FlightLogs::getFileCount(){
    QString temp = "Total Flights: ";
    QString lc = QString::number(file_count);
    temp.append(lc);
    return temp;
}

QString FlightLogs::getDateTime(QString str)
{
    QDateTime d1;
    QString time;
    bool PM = false;
    d1.setTime_t(str.toUInt());
    QString s = d1.toString();
    QStringList strL1 = s.split(' ');
    QString r = strL1.at(2);
    r.append(" ");
    r.append(strL1.at(1));
    r.append(" ");
    r.append(strL1.at(4));
    r.append(" ");
    QStringList strL2 = strL1.at(3).split(':');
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
    r.append(time);

    return r;
}

QString FlightLogs::getTime(QString str)
{

    QStringList strL1 = str.split(' ');
    QString time = strL1.at(3);
    time.append(" ");
    time.append(strL1.at(4));

    return time;
}


bool  FlightLogs:: getFlightLogsByPlanName(){
    return m_isFlightLogsGetByPlan;
}
void  FlightLogs:: setFlightLogsByPlanName(bool flightLogFlag){
    m_isFlightLogsGetByPlan = flightLogFlag;
}

// Delete FlightLogs File by Plan Name
void FlightLogs::deleteFilesByPlanName(QString planNameToDelete)
{
    QString path = "Flight_Log";
    QString csvPath;
#ifdef __android__
    // Adjust the path for Android if needed
#else
    csvPath = "./";
#endif
    csvPath.append(path);

    QStringList fileExtensionsToDelete = {"teledata", "flightdata"};

    for (const QString& extension : fileExtensionsToDelete) {
        QDir dir(csvPath);
        dir.setFilter(QDir::Files | QDir::Hidden | QDir::NoSymLinks);
        dir.setSorting(QDir::Time);

        if (dir.exists()) {
            QFileInfoList list = dir.entryInfoList();
            for (int i = 0; i < list.size(); ++i) {
                QFileInfo fileInfo = list.at(i);
                if (fileInfo.suffix().compare("csv") == 0 && fileInfo.fileName().contains(extension)) {
                    QString fName = path + "/" + fileInfo.fileName();
                    QString currentPlanName = fileInfo.fileName().replace(extension + "_", "").section("_", 0, 0);

                    if (currentPlanName == planNameToDelete) {
                        QFile file(fName);
                        if (file.exists()) {
                            if (file.remove()) {
                               // qDebug() << "File deleted: " << fName;
                            } else {
                               // qDebug() << "Failed to delete file: " << fName;
                            }
                        }
                    }
                }
            }
        }
    }
}
