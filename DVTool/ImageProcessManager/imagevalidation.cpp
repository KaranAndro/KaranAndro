#include "imagevalidation.h"
#include "mainwindowglobalcontext.h"
#include <QtMath>
#include <iostream>

ImageValidation::ImageValidation(QObject *parent) : QAbstractListModel(parent)
{

}
int ImageValidation::getSOverlap()
{
    return Sover;
}

int ImageValidation::getFOverlap()
{
    return Fover;
}

ImageValidation* ImageValidation::m_instance;

int ImageValidation::missingPoints()
{
    double sum=0, mean=0;
    for(int i=0; i<dist.count(); i++){
        sum = sum + dist.at(i);
    }
    mean = sum/dist.count();
    sum=0;
    for(int j=0; j<dist.count(); j++){
        sum = sum + ((dist.at(j)-mean)*(dist.at(j)-mean));
    }
    sum = sum/dist.count();
    double deviation=0;
    deviation = sqrt(sum);
    double min=0, max=0;
    int count=0;
    min = mean-deviation;
    max = mean+deviation;
    for(int k=0; k<dist.count(); k++){
        if(dist.at(k)>max){
            m_list.append(k+1);
            m_list.append(k+2);
            count = count+1;
        }
    }
    return count;
}

void ImageValidation::addDistinList(double newDist)
{
    dist<< newDist;
}

bool ImageValidation::isPresentInList(int num)
{
    if(m_list.contains(num))
        return true;
    return false;
}

void ImageValidation::rejectImage(QString image_path)
{

    QDir directory(image_path);

    QStringList images = directory.entryList(QStringList() << "*.jpeg" << "*.jpg" << "*.png" << "*.JPEG, *.JPG, *.PNG", QDir::Files);
    QStringList final;
    foreach(QString image, images) {
        final.append(image_path+image);

    }

    double sum=0.0, average=2.0;

    QDir dir(image_path);
    dir.mkdir("Rejected");

    for(int i = 0; i < alt.count(); i++){
        if(qRound(alt.at(i)) <qRound(average)){
            QFile::copy(final.at(i), image_path+"Rejected/"+images[i]);
            QFile::remove(final.at(i));
        }
    }
}

double ImageValidation::calculateFootPrint(double xCameraSensor, double yCameraSensor, double frontOverlap, double sideOverlap, double focalLenght, double surveyAltitude)
{

    double wideViewOfField, tallViewOfField, bottomOfImageFootprint, topOfImageFootprint, rightOfImageFootprint,
        leftOfImageFootprint;

    wideViewOfField = 2 * ( atan(xCameraSensor / (2 * focalLenght)));
    tallViewOfField =  2 * atan(yCameraSensor / (2 * focalLenght));

    double wideViewOfFieldRad =  qRadiansToDegrees(wideViewOfField);
    double tallViewOfFieldRad =  qRadiansToDegrees(tallViewOfField);

    bottomOfImageFootprint = ( surveyAltitude * tan(qDegreesToRadians((0-((wideViewOfFieldRad * 0.5 ))))));
    topOfImageFootprint = ( surveyAltitude * tan(qDegreesToRadians((0 + ((wideViewOfFieldRad * 0.5 ))))));
    leftOfImageFootprint = ( surveyAltitude * tan(qDegreesToRadians((0 - ((tallViewOfFieldRad * 0.5 ))))));
    rightOfImageFootprint =  ( surveyAltitude * tan(qDegreesToRadians((0 + ((tallViewOfFieldRad * 0.5 ))))));

    m_heightOfImageFootprint = rightOfImageFootprint - leftOfImageFootprint;  // in meters
    m_widthOfImageFootprint = topOfImageFootprint - bottomOfImageFootprint;   // in meters
    double diag = calculateDiagonal(m_widthOfImageFootprint, m_heightOfImageFootprint);
    return diag;
    double frontOverlapValue = double(m_heightOfImageFootprint * (frontOverlap/100.0));
    m_heightOfImageFootprint = m_heightOfImageFootprint - frontOverlapValue;

    double sideOverlapValue = double(m_widthOfImageFootprint * (sideOverlap / 100.0));
    m_widthOfImageFootprint = m_widthOfImageFootprint - sideOverlapValue;
}

double ImageValidation::calculateDiagonal(double width, double height)
{
    double diag_dist = sqrt((width*width)+(height*height));
    return diag_dist;
}

QGeoCoordinate ImageValidation::calcDestinationGeocoordFromHeading(QGeoCoordinate sourceCoord, double distanceToTravel, double bearingAngle)
{
    double distanceToEarthRad = (distanceToTravel  / (EARTH_RADIUS  ));
    double sourceLatitude  = qDegreesToRadians(sourceCoord.latitude());
    double sourceLongitude  = qDegreesToRadians(sourceCoord.longitude());
    double lat1 =  (sin(sourceLatitude) * cos((distanceToEarthRad)));
    double lat2 = (cos(sourceLatitude) * sin(((distanceToEarthRad))) * cos( qDegreesToRadians(bearingAngle)));
    double m_destinationLatitude = asin(lat1 + lat2 );
    double destlon = (sin(qDegreesToRadians(bearingAngle)) * sin(distanceToEarthRad) * cos(sourceLatitude));
    double destlon2 =((cos(distanceToEarthRad)) - (sin(sourceLatitude) * sin(m_destinationLatitude)));
    double atanValue = (atan2(destlon, destlon2));
    double m_destinationLongitude = ((sourceLongitude) + (atanValue));
    return QGeoCoordinate(qRadiansToDegrees(m_destinationLatitude),qRadiansToDegrees(m_destinationLongitude));
}
void ImageValidation::calculateWHList(QGeoCoordinate cord1, QGeoCoordinate cord2, QGeoCoordinate cord3)
{
    double width = MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(cord1, cord2);
    double height = MissionHelper::getInstance()->calcDistanceBetweenTwoWaypoint(cord2, cord3);
    wList<<width;
    hList<<height;
}

void ImageValidation::setCameraConfig(double h,double w,double Fln,double alt)
{
    imgHeight = h;
    imgWidth = w;
    focalLenght = focalLngFromImage = Fln;
    imageAlt = altFromImage = alt;
    calculateFootPrint(h,w,0,0,Fln,alt);
}

double ImageValidation::getImgAlt()
{
    return altFromImage;
}

double ImageValidation::getfocalLng()
{
    return focalLngFromImage;
}

void ImageValidation::setfocalLng(double focal)
{
    focalLngFromImage = focal;
}
void ImageValidation::setImgAlt(double alt)
{
    altFromImage = alt;
}

QJsonArray ImageValidation::readCameraConfigData(){
    QByteArray val;
    QJsonObject jsonRootObj;
    QString fileName = ":/LocalFiles/camera_Sensor.json";
    if(QFile::exists(fileName))
    {
        QFile file(fileName);
        file.open(QIODevice::ReadOnly | QIODevice::Text);
        val = file.readAll();
        file.close();
        QJsonParseError jspe{};
        const QJsonDocument doc = QJsonDocument::fromJson(val, &jspe);
        if (doc.isNull())
        {
            qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
        }
        jsonRootObj = doc.object();
        QJsonArray tempArray = jsonRootObj.value("cameras").toArray();
        return tempArray;
    }
    else
    return {};
}

