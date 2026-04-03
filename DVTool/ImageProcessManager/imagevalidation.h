#ifndef IMAGEVALIDATION_H
#define IMAGEVALIDATION_H

#include <QObject>
#include<QDebug>
#include <QProcess>
#include<QFile>
#include<QDir>
#include<QJsonDocument>
#include<QJsonObject>
#include<QJsonArray>
#include<QUrl>
#include <QPointF>
#include <math.h>
#include <QQmlApplicationEngine>
#include <QAbstractListModel>
#include <QGeoCoordinate>
#include <QtMath>
#include "../camerafootprinthlpr.h"
#include "../VehicleManager/CommLink/myserialport.h"
#define EARTH_RADIUS  6371.0 / 0.001           /* Earth radius  in km */
enum MyRole {
    Latitude = Qt::UserRole + 1,
    Longitude,
    Altitude,
    gmRoll,
    gmPitch,
    gmYaw,
    flightGmRoll,
    flightGmPitch,
    flightgmYaw,
    Index,
};

class ImageValidation : public QAbstractListModel
{
    Q_OBJECT
    Q_ENUMS(MyRole)
public:
    explicit ImageValidation(QObject *parent = nullptr);
//    QList<GeotaggedImageList> myList;
    QList<double> dist, wList, hList;
    QList<double> alt;
    QList<int> m_list;
    QList<double>imgYaw;

    int m_globalIndex = 0, missingImageCount=0,
    fOverlap=0, sOverlap=0, up=0, down=0,count=0,Fover=0,Sover=0;
    bool isdown = false;
    double imgHeight = 0,imgWidth = 0,altFromImage = 0,imageAlt = 0 ,focalLenght = 0, m_heightOfImageFootprint = 0, m_widthOfImageFootprint = 0,focalLngFromImage = 0;
    QString folderPath,camMaker,camModel;

    QHash<int,QByteArray> roleNames() const override {
        return { { Latitude, "latitude" },
            { Longitude, "longitude" },
            { Altitude, "altitude" },
            { Index, "indexData" }
        };
    }


    static ImageValidation *m_instance;
    static ImageValidation *getInstance();

    Q_INVOKABLE int missingPoints();
    Q_INVOKABLE void addDistinList(double newDist);
    Q_INVOKABLE bool isPresentInList(int num);
    void rejectImage(QString image_path);
    double calculateFootPrint(double xCameraSensor,double yCameraSensor, double frontOverlap, double sideOverlap, double focalLenght, double surveyAltitude);
    double calculateDiagonal(double width, double height);
    Q_INVOKABLE QGeoCoordinate calcDestinationGeocoordFromHeading(QGeoCoordinate sourceCoord, double distanceToTravel, double bearingAngle);
    Q_INVOKABLE void calculateWHList(QGeoCoordinate cord1, QGeoCoordinate cord2, QGeoCoordinate cord3);

    Q_INVOKABLE int getFOverlap();
    Q_INVOKABLE int getSOverlap();


    Q_INVOKABLE QJsonArray readCameraConfigData();
    Q_INVOKABLE void setCameraConfig(double h, double w, double Flenght, double);

    Q_INVOKABLE void setfocalLng(double focal);
    Q_INVOKABLE double getfocalLng();
    Q_INVOKABLE double getImgAlt();
    Q_INVOKABLE void setImgAlt(double alt);

signals:

};

class Quaternion
{
public:
    double w = 0;
    double x = 0;
    double y = 0;
    double z = 0;

    Quaternion(void)
    {

    }
    Quaternion( double mx, double my, double mz, double mw)
    {
        w = mw;
        x = mx;
        y = my;
        z = mz;
    }

    Quaternion(double roll, double pitch, double yaw, bool isDegrees)
    {
        if (isDegrees)
        {
            roll = Radians(roll);
            pitch = Radians(pitch);
            yaw = Radians(yaw);
        }
        double cy = cos(-yaw * 0.5);
        double sy = sin(-yaw * 0.5);
        double cr = cos(-roll * 0.5);
        double sr = sin(-roll * 0.5);
        double cp = cos(pitch * 0.5);
        double sp = sin(pitch * 0.5);

        w = cy * cr * cp + sy * sr * sp;
        x = cy * sr * cp - sy * cr * sp;
        y = cy * cr * sp + sy * sr * cp;
        z = sy * cr * cp - cy * sr * sp;
    }

    void ConvertToEuler(double &roll,double &pitch,double &yaw, bool returnDegrees)
    {
        // roll (x-axis rotation)
        double sinr = +2.0 * (w * x + y * z);
        double cosr = +1.0 - 2.0 * (x * x + y * y);
        roll = atan2(sinr, cosr);

        // pitch (y-axis rotation)
        double sinp = +2.0 * (w * y - z * x);
        if (abs(sinp) >= 1)
            pitch = CopySign(M_PI / 2, sinp); // use 90 degrees if out of range
        else
            pitch = asin(sinp);

        // yaw (z-axis rotation)
        double siny = +2.0 * (w * z + x * y);
        double cosy = +1.0 - 2.0 * (y * y + z * z);
        yaw = atan2(siny, cosy);

        if (returnDegrees)
        {
            roll = Degrees(roll);
            pitch = Degrees(pitch);
            yaw = Degrees(yaw);
        }
    }

    Quaternion Multiply(Quaternion q2)
    {
        double tx,ty,tz,tw;
        if(x==0 && y==0 && z==0 && w==1)
        {
            tx = q2.x;ty = q2.y;tz = q2.z;tw = q2.w;
        }
        else
        {
            tx = x * q2.w + y * q2.z - z * q2.y + w * q2.x;
            ty = -x * q2.z + y * q2.w + z * q2.x + w * q2.y;
            tz = x * q2.y - y * q2.x + z * q2.w + w * q2.z;
            tw = -x * q2.x - y * q2.y - z * q2.z + w * q2.w;
        }
        return Quaternion(tx,ty,tz,tw);
    }

    int sign(double num)
    {
        if (num >= 0)
            return 1;
        return -1;
    }

    double CopySign(double x, double y)
    {
        return abs(x) * sign(y);
    }

    double Radians(double deg)
    {
        return deg * M_PI / 180.0;
    }

    double Degrees(double rad)
    {
        return rad * 180.0 / M_PI;
    }

    bool isXYZNonZero()
    {
        return (x || y || z);
    }

};


#include "DVTool/utm.h"

class FootprintHlpr
{
public:
    typedef enum DefaultCamFace{
        EM_CAM_FRONT_FACE = 90,
        EM_CAM_DOWN_FACE = 0,
        EM_CAM_UP_FACE = 180,
        EM_CAM_BACK_FACE = -90
    }DefaultCamFace;

    typedef struct cameraModel
    {
        double senW;
        double senH;
        double vfv;
        double hfv;
        double focalLenght;
        DefaultCamFace defCamFaceDir;
    }cameraModel;

    float acHeight = 0;
    float vfv = 0;
    float hfv = 0;
    QList<QPointF> footprint;
    float anglelimit = 65;
    cameraModel currentCamera;

    float gimRoll = 0, gimPitch = 0, gimYaw = 0;
    float acRoll = 0,acPitch = 0,acYaw = 0;

    QGeoCoordinate bboxGps[4];
    QGeoCoordinate imageCord;
    char   Zone[5];
    char   Hemisphere;
    double Easting;
    double Northing;

    FootprintHlpr(cameraModel camModel, QGeoCoordinate imgCord,float maltitude,
                  float mgimRoll,float mgimPitch,float mgimYaw,
                  float macRoll,float macPitch,float macYaw,float mvfv=0,float mhfv=0)
    {
        currentCamera = camModel;
        acHeight = maltitude;
        //gimRoll = mgimRoll;
        gimPitch = mgimPitch;
        ///        gimYaw = -mgimYaw;
        //acRoll = macRoll;
        ///        acPitch = macPitch;
        acYaw = -macYaw; ///
        imageCord = imgCord;
        //detectCamera(cameraMake,cameraModel);
        //fix pitch angle, downword is zero in calculation
        gimPitch += currentCamera.defCamFaceDir;
        //TODO fix if angle goes beyond 360 gimPitch  = gimPitch % 360;
        LLtoUTM(imageCord.latitude(),
                imageCord.longitude(),
                Northing,
                Easting,
                Zone);

        if(mvfv!=0 && mhfv!=0)
        {
            vfv = mvfv;
            hfv = mhfv;
        }
        else
        {
            hfv = 2 * ( atan(currentCamera.senW / (2 * currentCamera.focalLenght)));
            vfv =  2 * atan(currentCamera.senH / (2 * currentCamera.focalLenght));

            hfv =  qRadiansToDegrees(hfv);
            vfv=  qRadiansToDegrees(vfv);
        }


        double roll = 0, pitch = MySerialPort::m_gimPitch, yaw =  MySerialPort::m_gimYaw/*+270*/;
        if(yaw >= 360)
            yaw = yaw-360;
        double vFOV = 60, hFOV = 60;
        double altitude = 100;
        Vec3 cameraPosition(Northing,Easting,acHeight);

        footprint = CameraFootprintHlpr::getInstance()->getFrustumCorners(yaw, pitch, roll, vfv, hfv, acHeight,cameraPosition);
        for(int i = 0 ; i < 4 ;i++)
        {
            double lat,lng;
            UTMtoLL(footprint[i].y(),footprint[i].x(),Zone,lat,lng);
            bboxGps[i].setLatitude(lat);
            bboxGps[i].setLongitude(lng);
            bboxGps[i].setAltitude(acHeight);
        }

//        genNewFootprint();
    }

    FootprintHlpr(void)
    {
        acHeight = 50.0;
        vfv = 30;
        hfv = 60;
        genNewFootprint();
    }

    void detectCamera(QString cameraMake,QString cameraModel)
    {
        if(cameraMake == "DJI")
        {
            currentCamera.defCamFaceDir = EM_CAM_FRONT_FACE;
            if(cameraModel == "FC300X")
            {
                currentCamera.senH = 4.62;
                currentCamera.senW = 6.16;
                currentCamera.focalLenght = 3.6;
                currentCamera.hfv = 84.0;
                currentCamera.vfv = 84.0;
            }
            else if(cameraModel == "FC330")
            {
                currentCamera.senH = 4.0;
                currentCamera.senW = 6.16;
                currentCamera.focalLenght = 6.17;
                currentCamera.hfv = 84.0;
                currentCamera.vfv = 84.0;
            }
        }
    }

    void genNewFootprint()
    {

        Quaternion TR(-hfv / 2,  vfv / 2, 0, true);
        Quaternion TL( hfv / 2,  vfv / 2, 0, true);
        Quaternion BR(-hfv / 2, -vfv / 2, 0, true);
        Quaternion BL( hfv / 2, -vfv / 2, 0, true);

        Quaternion gimRot(gimRoll, gimPitch, gimYaw, true);
        Quaternion acRot(acRoll, acPitch, acYaw, true);
        if(acRot.isXYZNonZero())
        {
            //            double r, p, y;

            Quaternion TR1 = acRot.Multiply(gimRot.Multiply(TR));
            Quaternion TL1 = acRot.Multiply(gimRot.Multiply(TL));
            Quaternion BR1 = acRot.Multiply(gimRot.Multiply(BR));
            Quaternion BL1 = acRot.Multiply(gimRot.Multiply(BL));

            QList<QPointF> pc;
            pc.append(getPointOnGround(TR1));
            pc.append(getPointOnGround(TL1));
            pc.append(getPointOnGround(BL1));
            pc.append(getPointOnGround(BR1));
            QList<QPointF> boundPc = bindToViewerDimensions(pc);
            footprint = pc;
        }
        else
        {
            /*
         *  TL=1   (x1,y1)---- TR=0
         *         |         |
         *         |    img  |
         *         |         |
         *         |         |
         *  BL=3   ----------(x2,y2)BR=2
         *
         *
        */
            Quaternion TR1 = gimRot.Multiply(TR);
            Quaternion TL1 = gimRot.Multiply(TL);
            Quaternion BR1 = gimRot.Multiply(BR);
            Quaternion BL1 = gimRot.Multiply(BL);

            QList<QPointF> pc;
            pc.append(getPointOnGround(TR1));
            pc.append(getPointOnGround(TL1));
            pc.append(getPointOnGround(BL1));
            pc.append(getPointOnGround(BR1));
            QList<QPointF> boundPc = bindToViewerDimensions(pc);
            footprint = pc;
        }

        for(int i = 0 ; i < 4 ;i++)
        {
            double lat,lng;
            UTMtoLL(footprint[i].y(),footprint[i].x(),Zone,lat,lng);
            bboxGps[i].setLatitude(lat);
            bboxGps[i].setLongitude(lng);
            bboxGps[i].setAltitude(acHeight);
        }


//                Canvas.SetLeft(toprightcorner, boundPc[0].X - (toprightcorner.Width / 2));
//                Canvas.SetTop(toprightcorner, boundPc[0].Y - (toprightcorner.Height / 2));

//                Canvas.SetLeft(topleftcorner, boundPc[1].X - (topleftcorner.Width / 2));
//                Canvas.SetTop(topleftcorner, boundPc[1].Y - (topleftcorner.Height / 2));

    }

    QPointF getPointOnGround(Quaternion q)
    {
        double r;
        double p;
        double y;
        q.ConvertToEuler(r, p, y, true);

        r = limit(r, -anglelimit, anglelimit);
        p = limit(p, -anglelimit, anglelimit);

        double dx = acHeight * tan(q.Radians(r));
        double dy = acHeight * tan(q.Radians(p));

        double utmx =  dx * cos(q.Radians(y)) - dy * sin(q.Radians(y)) + Easting; // 150 is the centre of viewer. (-) sign is required on dy due to viewer
        double utmy = -dx * sin(q.Radians(y)) - dy * cos(q.Radians(y)) + Northing; /// double utmy = -dx * sin(q.Radians(y)) - dy * cos(q.Radians(y)) + Northing;// 150 is the centre of viewer. (-) sign is required on dx due to viewer

        return QPoint(utmx , utmy );
    }

    QList<QPointF> bindToViewerDimensions(QList<QPointF> pc)
    {
        QList<QPointF> outpc;
        foreach(const QPointF &p,pc)
        {
            outpc.append(QPointF(limit(p.x(), 0, 10000000), limit(p.y(), 0, 10000000))); //max limits of UTM
        }
        return outpc;
    }

    double limit(double value, double min, double max)
    {
        if (value < min) { return min; }
        if (value > max) { return max; }
        return value;
    }
};
#endif // IMAGEVALIDATION_H
