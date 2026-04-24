#ifndef CAMERAFOOTPRINTHLPR_H
#define CAMERAFOOTPRINTHLPR_H

#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include <QQmlProperty>
#include <QQuickItem>
#include <iostream>
#include <vector>
#include <cmath>


struct Vec3 {
    double x, y, z;

    Vec3(double x = 0, double y = 0, double z = 0) : x(x), y(y), z(z) {}

    Vec3 operator+(const Vec3& other) const {
        return Vec3(x + other.x, y + other.y, z + other.z);
    }
    Vec3& operator+=(const Vec3& other) {
        x += other.x; y += other.y; z += other.z;
        return *this;
    }
    Vec3 operator-(const Vec3& other) const {
        return Vec3(x - other.x, y - other.y, z - other.z);
    }

    Vec3 operator*(double scalar) const {
        return Vec3(x * scalar, y * scalar, z * scalar);
    }

    Vec3 cross(const Vec3& other) const {
        return Vec3(y * other.z - z * other.y, z * other.x - x * other.z, x * other.y - y * other.x);
    }

    Vec3 normalize() const {
        double len = sqrt(x * x + y * y + z * z);
        return Vec3(x / len, y / len, z / len);
    }

    float dot(const Vec3& other) const {
        return x * other.x + y * other.y + z * other.z;
    }
    void print() const {
        //std::cout << "(" << x << ", " << y << ", " << z << ")" << std::endl;
    }
};

class CameraFootprintHlpr : public QObject
{
     static CameraFootprintHlpr *m_instance;
public:
    explicit CameraFootprintHlpr(QObject *parent = nullptr);
    static CameraFootprintHlpr *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    QList<QPointF> getFrustumCorners(double roll, double pitch, double yaw, double vFOV, double hFOV, double altitude, const Vec3 &cameraPosition);
};

#endif // CAMERAFOOTPRINTHLPR_H
