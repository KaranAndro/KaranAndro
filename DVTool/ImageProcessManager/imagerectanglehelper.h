#ifndef IMAGERECTANGLEHELPER_H
#define IMAGERECTANGLEHELPER_H

#include <QGeoCoordinate>

class ImageRectangleHelper
{
public:
    ImageRectangleHelper();
    QString objName,imagePath;
    QString imgLat,imgLong,imgYaw,lat1, longi1, lat2, longi2, lat3, longi3, lat4, longi4, index;

    const QString &getLat1() const;
    void setLat1(const QString &newLat1);
    const QString &getLongi1() const;
    void setLongi1(const QString &newLongi1);
    const QString &getLat2() const;
    void setLat2(const QString &newLat2);
    const QString &getLongi2() const;
    void setLongi2(const QString &newLongi2);
    const QString &getLat3() const;
    void setLat3(const QString &newLat3);
    const QString &getLongi3() const;
    void setLongi3(const QString &newLongi3);
    const QString &getLat4() const;
    void setLat4(const QString &newLat4);
    const QString &getLongi4() const;
    void setLongi4(const QString &newLongi4);

    const QString &getIndex() const;
    void setIndex(const QString &newIndex);
    QString getImgLat() const;
    void setImgLat(QString newImgLat);
    QString getImgLong() const;
    void setImgLong(QString newImgLong);
    QString getImgYaw() const;
    void setImgYaw(QString newImgYaw);
    QString getObjName() const;
    void setObjName(const QString &newObjName);
    QString getImagePath() const;
    void setImagePath(const QString &newImagePath);
};

#endif // IMAGERECTANGLEHELPER_H
