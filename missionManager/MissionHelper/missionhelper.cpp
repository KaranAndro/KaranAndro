#include "missionhelper.h"
#include "mainwindowglobalcontext.h"
#include <QtMath>
#include "RPAConf/settingshandler.h"
#include "../../DVTool/ImageProcessManager/imagevalidation.h"
#include "../../DVTool/ImageProcessManager/imagerectangle.h"


MissionHelper::MissionHelper(QObject *parent) : QObject(parent)
{

}

MissionHelper* MissionHelper::m_instance;

MissionHelper* MissionHelper::getInstance()
{
    if (MissionHelper::m_instance == nullptr)
    {
        MissionHelper::m_instance = new MissionHelper(nullptr);
    }

    return MissionHelper::m_instance;
}


/*************************************************************************************************************
* @brief               Calculate distance between two coordinates.
* @date                25/03/2020
* @author              Sujata Sirsat
* @param               QGeoCoordinate, QGeoCoordinate
* @return              double
**************************************************************************************************************/
double MissionHelper :: calcDistanceBetweenTwoWaypoint(QGeoCoordinate sourceCoord, QGeoCoordinate destinationCoord)
{

    double latitudeStart, latitudeEnd, longitudeStart, longitudeEnd,
        calcLatitude, calcLongitude;

    latitudeStart = qDegreesToRadians(sourceCoord.latitude());
    latitudeEnd = qDegreesToRadians(destinationCoord.latitude());
    longitudeStart = qDegreesToRadians(sourceCoord.longitude());
    longitudeEnd = qDegreesToRadians(destinationCoord.longitude());

    calcLatitude = latitudeEnd - latitudeStart;
    calcLongitude = longitudeEnd - longitudeStart;

    /* Get distance in meters */
    double a = (double) (sin(calcLatitude * 0.5f) * sin(calcLatitude * 0.5f)
                         + cos(latitudeStart) * cos(latitudeEnd) * sin(calcLongitude * 0.5f)
                               * sin(calcLongitude * 0.5f));

    double points = (2.0f * atan2(sqrt(a), sqrt(1 - a)));

    double coordDistance = (double) (EARTH_RADIUS * points);

    QString altUnit = SettingsHandler::getInstance()->getUnitDistance();
    if(altUnit == "fts"){
        coordDistance = SettingsHandler::getInstance()->convertMetersIntoFeets("fts",coordDistance);
    }

    return coordDistance;
}

/*************************************************************************************************************
* @brief               Calculate heading between two points.
* @date                28/03/2020
* @author              Sujata Sirsat
* @param               QGeoCoordinate sourceCoord, QGeoCoordinate destinationCoord
* @return              double
**************************************************************************************************************/
double MissionHelper :: calcHeadingBetweenTwoGeocoordinates(QGeoCoordinate sourceCoord, QGeoCoordinate destinationCoord)
{


    double latitudeStart, latitudeEnd, longitudeStart, longitudeEnd,calcLatitude, calcLongitude;

    latitudeStart = qDegreesToRadians(sourceCoord.latitude());
    latitudeEnd = qDegreesToRadians(destinationCoord.latitude());
    longitudeStart = qDegreesToRadians(sourceCoord.longitude());
    longitudeEnd = qDegreesToRadians(destinationCoord.longitude());

    calcLatitude = latitudeEnd - latitudeStart;
    calcLongitude = longitudeEnd - longitudeStart;

    //* Calculate bearing between two points from point1 to point2 */
    calcLatitude = (double) (sin(longitudeEnd - longitudeStart)
                             * cos(latitudeEnd));
    calcLongitude = (double) (cos(latitudeStart) * sin(latitudeEnd)
                              - sin(latitudeStart) * cos(latitudeEnd)
                                    * cos(longitudeEnd - longitudeStart));
    double  bearing = (double) (qRadiansToDegrees(
        atan2(calcLatitude, calcLongitude)));

    /* Make bearing always positive from 0 - 360 degrees instead of -180 to 180 */
    if (bearing < 0) {
        bearing += 360;
    }
    return bearing;
}

/*************************************************************************************************************
* @brief               Calculate Destination latitude, longitude from source location and being travlled distance .
* @date                20/03/2020
* @author              Sujata Sirsat
* @param               QGeoCoordinate sourceCoord, double distanceToTravel, double bearingAngle
* @return              QGeoCoordinate
**************************************************************************************************************/
QGeoCoordinate MissionHelper :: calcDestinationGeocoordFromHeading(QGeoCoordinate sourceCoord, double distanceToTravel, double bearingAngle)
{

    double distanceToEarthRad = (distanceToTravel / (EARTH_RADIUS ));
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


/*************************************************************************************************************
* @brief               Calculate midpoint latitude longitude from source and destination latitude longitude.
* @date                21/03/2020
* @author              Sujata Sirsat
* @param               QGeoCoordinate, QGeoCoordinate
* @return              QGeoCoordinate
**************************************************************************************************************/
QGeoCoordinate MissionHelper :: calcMidpointGeocoordinate(QGeoCoordinate source, QGeoCoordinate destination)
{

    double sourceLatitude, sourceLongitude, destinationLatitude,
        destinationLongitude,calcLatitude, calcLongitude;
    Q_UNUSED(calcLatitude);


    sourceLatitude = qDegreesToRadians(source.latitude());
    sourceLongitude = qDegreesToRadians(destination.latitude());
    destinationLatitude = qDegreesToRadians(source.longitude());
    destinationLongitude = qDegreesToRadians(destination.longitude());

    calcLatitude = sourceLongitude - sourceLatitude;
    calcLongitude = destinationLongitude - destinationLatitude;

    double Bx = cos(sourceLongitude) * cos(calcLongitude);
    double By = cos (sourceLongitude) * sin(calcLongitude);
    double  midpointLatitude = atan2(sin(sourceLatitude) + sin(sourceLongitude), sqrt((cos(sourceLatitude) + (Bx)) * (cos(sourceLatitude) + (Bx))) + (By*By));
    midpointLatitude = qRadiansToDegrees(midpointLatitude);

    double  midpointLongitude = destinationLatitude + atan2(By, cos(sourceLatitude) + (Bx));
    midpointLongitude = qRadiansToDegrees(midpointLongitude);

    QGeoCoordinate coord(midpointLatitude,midpointLongitude);
    return coord;
}

void MissionHelper::calcOverlapFootprint() {
    QList<QGeoCoordinate> cord_list1;
    cord_list1.clear();

    QGeoCoordinate droneLocation(
        UIUpdater::getInstance()->getGPSLatitudeValue(),
        UIUpdater::getInstance()->getGPSLongitudeValue()
        );

    FootprintHlpr::cameraModel camModel;
    camModel.senW = m_sensorWidth;
    camModel.senH = m_sensorHeight;
    camModel.focalLenght = m_sensorFocalLength;

    FootprintHlpr calcFootPrint(camModel,
                                droneLocation,
                                FlightStatestics::getInstance()->getFlightCurrentAltitude(),
                                0,
                                0,
                                0,
                                0,
                                0,
                                UIUpdater::getInstance()->getVFRHeadingValue(),
                                0,
                                0);


    for (int i = 0; i < 4; i++) {

        QGeoCoordinate cord1 = calcFootPrint.bboxGps[i];
        cord_list1.append(cord1);
    }

    QGeoCoordinate center;
    if (cord_list1.size() == 4) {
        double lat1 = (cord_list1[0].isValid() && cord_list1[2].isValid()) ? (cord_list1[0].latitude() + cord_list1[2].latitude()) / 2.0 : 0.0;
        double lon1 = (cord_list1[0].isValid() && cord_list1[2].isValid()) ? (cord_list1[0].longitude() + cord_list1[2].longitude()) / 2.0 : 0.0;
        double lat2 = (cord_list1[1].isValid() && cord_list1[3].isValid()) ? (cord_list1[1].latitude() + cord_list1[3].latitude()) / 2.0 : 0.0;
        double lon2 = (cord_list1[1].isValid() && cord_list1[3].isValid()) ? (cord_list1[1].longitude() + cord_list1[3].longitude()) / 2.0 : 0.0;

        double lat = (lat1 + lat2) / 2.0;
        double lon = (lon1 + lon2) / 2.0;

        if (!std::isnan(lat) && !std::isnan(lon)) {
            center = QGeoCoordinate(lat, lon);
        } else {
            center = droneLocation;
        }
    } else {
        center = droneLocation;
    }

    MainWindowGlobalContext::getInstance()->recList.clearDataMarkers();
    MainWindowGlobalContext::getInstance()->recList.addAsset(cord_list1.at(0), cord_list1.at(1),
                                                             cord_list1.at(2), cord_list1.at(3),
                                                             center,
                                                             0,
                                                             0,0);
    emit footprintDataChanged();
}


static float mapInt(float x, float in_min, float in_max, float out_min, float out_max) {
    return (x - in_min) * (out_max - out_min) / (in_max - in_min) + out_min;
}

void MissionHelper :: getImageBB()
{
    getImageBB(0,0,0,0);
}

void MissionHelper :: getImageBB(float frameClkX , float frameClkY,float frameWidth , float frameHeight)
{
    /*
         *   (x1,y1)---------
         *         |         |
         *         |    img  |
         *         |         |
         *         |         |
         *          ----------(x2,y2)
         *
         *
        */

    QList<QGeoCoordinate> cord_list1;
    cord_list1.clear();

    QGeoCoordinate droneLocation(
        UIUpdater::getInstance()->getGPSLatitudeValue(),
        UIUpdater::getInstance()->getGPSLongitudeValue(),
        FlightStatestics::getInstance()->getFlightCurrentAltitude()
        );

    if(FlightStatestics::getInstance()->getFlightCurrentAltitude()<=0)
    {
        MainWindowGlobalContext::getInstance()->recList.addAsset(droneLocation, droneLocation,
                                                                 droneLocation, droneLocation,
                                                                 droneLocation,
                                                                 0,
                                                                 0,0);
    }

    FootprintHlpr::cameraModel currentCamera;
    currentCamera.senW =SettingsHandler::getInstance()->getSWValue("sensor_width").toDouble(); //m_sensorWidth;
    currentCamera.senH =SettingsHandler::getInstance()->getSHValue("sensor_height").toDouble();
    currentCamera.focalLenght = SettingsHandler::getInstance()->getFLValue("focal_length").toDouble();
    //qDebug()<<"sensor_width"<<"sensor_height"<<"focal_length"<<currentCamera.senW <<currentCamera.senH<<currentCamera.focalLenght;
    currentCamera.defCamFaceDir = FootprintHlpr::EM_CAM_DOWN_FACE;
  //  qDebug() << "D lat :" <<QString::number(droneLocation.latitude(), 'g', 10)<<","<<QString::number(droneLocation.longitude(), 'g', 10);
    FootprintHlpr calcFootPrint(currentCamera,
                                droneLocation,
                                FlightStatestics::getInstance()->getFlightCurrentAltitude(),
                                0,
                                0,
                                0,
                                0,
                                0,
                                UIUpdater::getInstance()->getVFRHeadingValue(),
                                0,
                                0);

//    qDebug()<<"BB Cords : ";
    for (int i = 0; i < 4; i++) {

        QGeoCoordinate cord1 = calcFootPrint.bboxGps[i];
        cord_list1.append(cord1);
      //  qDebug()<<QString::number(cord1.latitude(), 'g', 10)<<","<<QString::number(cord1.longitude(), 'g', 10);
    }

    std::vector<cv::Point2f> src_rect = {
        cv::Point2f(0, 0),    //tl
        cv::Point2f(frameWidth, 0), //tr
        cv::Point2f(frameWidth, frameHeight), //br
        cv::Point2f(0, frameHeight)  //bl
    };
    // Destination rectangle (tilted)
    std::vector<cv::Point2f> dst_pts = {
        cv::Point2f(calcFootPrint.footprint[2].x(),calcFootPrint.footprint[2].y()), //tl
        cv::Point2f(calcFootPrint.footprint[3].x(),calcFootPrint.footprint[3].y()), //tr
        cv::Point2f(calcFootPrint.footprint[0].x(),calcFootPrint.footprint[0].y()), //br
        cv::Point2f(calcFootPrint.footprint[1].x(),calcFootPrint.footprint[1].y()) //bl

    };
    // Compute perspective transform
    cv::Mat M = cv::getPerspectiveTransform(src_rect, dst_pts);

    // Define a single point from the source rectangle
    cv::Point2f src_point(frameClkX, frameClkY);  // Adjust this point as needed

    // Convert the single point to a matrix
    std::vector<cv::Point2f> src_points_vec, dst_points_vec;
    src_points_vec.push_back(src_point);

    // Apply the perspective transformation
    cv::perspectiveTransform(src_points_vec, dst_points_vec, M);

    // Extract the mapped point from the result
    cv::Point2f dst_point = dst_points_vec[0];

    // Print the mapped point
    double lat,lng;
    UTMtoLL(dst_point.y ,dst_point.x,calcFootPrint.Zone,lat,lng);
    x =lat;
    y = lng;
   // qDebug() << "Calculated Lat,LNG : "+ QString::number(lat, 'g', 10)+","+QString::number(lng, 'g', 10);

    MainWindowGlobalContext::getInstance()->recList.clearDataMarkers();
    MainWindowGlobalContext::getInstance()->recList.addAsset(cord_list1.at(3), cord_list1.at(2),
                                                             cord_list1.at(1), cord_list1.at(0),
                                                             QGeoCoordinate(lat,lng),
                                                             0,
                                                             0,0);
    emit footprintDataChangedMarker();

}

double MissionHelper :: getImageMapPointToUTMX(){
    return x;

}

double MissionHelper :: getImageMapPointToUTMY(){
    return y ;
}



