#include "srtfile.h"
#include "mainwindowglobalcontext.h"

SrtFile::SrtFile(QObject *parent) : QObject(parent)
{
    timer = new QTimer(this);
    time = new QTime(0,0,0);

        // setup signal and slot
    connect(timer, SIGNAL(timeout()),this, SLOT(MyTimerSlot()),Qt::UniqueConnection);

//        // msec
//        timer->start(1000);

}
SrtFile* SrtFile::s_instance;

SrtFile* SrtFile::getInstance()
{
    if (SrtFile::s_instance == nullptr)
    {
        SrtFile::s_instance = new SrtFile(nullptr);
    }

    return SrtFile::s_instance;
}


void SrtFile::generateFile()
{
    j=0;
    QString name = ProjectStructure::getInstance()->getFlightId();
    QString planName = SelectPlanBackend::getInstance()->getPlanName();
    fileName = "";
    if(planName == "")
    {
        qDebug() << "SRT file will not save. not selected plan";
        return;
    }

    fileName = planName +"/"+ name+".srt";
//    fileName = "FLTID1625203712705.srt";
    if(QFileInfo(fileName).exists()){
        QFile myFile(fileName);
        if (myFile.open(QIODevice::ReadOnly))
        {
                        qDebug()<<"in srt.cpp";
                       QStringList array;
                       QTextStream in(&myFile);
                       while (!in.atEnd())
                       {
                          QString line = in.readLine();
                          array.append(line);
                       }
                       myFile.close();
                       qDebug()<<"array size===="<<array.size();
                       i = array.at(array.size()-3).toInt() + 1;
                       qDebug()<<"i="<<i;
                    }

                }
                else{
                    qDebug()<<"file does not exist";
                    i=1;
                }
//    i=0;
    timer->start(1000);
//    i++;

}

void SrtFile::stopTimer()
{
    timer->stop();
}

void SrtFile::MyTimerSlot()
{
    if(fileName == "")
    {
        qDebug() << "Cant add srt data no plan selected";
        return;
    }
    QFile file(fileName);
    if (file.open(QIODevice::ReadWrite| QIODevice::Append))
    {
        double lat = SettingsHandler::getInstance()->getHomeLatitude();
        double longi = SettingsHandler::getInstance()->getHomeLongitude();
        QDateTime current = QDateTime::currentDateTime();
        QString date = current.toString("yyyy.MM.dd hh:mm:ss");

        qDebug()<<"Opened srt file";
        QTextStream stream(&file);
        stream <<i<<endl;
        stream<<time->addSecs(j).toString("hh:mm:ss,zzz")<<" "<<"-->"<<" "
             <<time->addSecs(j+1).toString("hh:mm:ss,zzz")<<endl;
        stream << "HOME("<<lat<<", "<<longi<<") "<<date<<endl;
        stream<<"GPS("<<UIUpdater::getInstance()->getGPSLatitudeValue()<<", "<<
                UIUpdater::getInstance()->getGPSLongitudeValue()<<", "<<
                FlightStatestics::getInstance()->getFlightCurrentAltitude()<<")"<<endl;
//        emit sendAltitude();
//        stream<<"GPS("<<12.2345<<", "<<
//                13.2345<<", "<<
//                10<<")"<<endl;
    }
    else {
        qDebug()<<"unable to open srt file";
    }
    i++;
    j++;
}
