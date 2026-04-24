#include "camerafootprinthlpr.h"

CameraFootprintHlpr::CameraFootprintHlpr(QObject *parent) : QObject(parent)
{

}

CameraFootprintHlpr* CameraFootprintHlpr::m_instance;

CameraFootprintHlpr* CameraFootprintHlpr::getInstance()
{
    if (CameraFootprintHlpr::m_instance == nullptr)
    {
        CameraFootprintHlpr::m_instance = new CameraFootprintHlpr(nullptr);
    }

    return CameraFootprintHlpr::m_instance;
}

class Line {
public:
    Vec3 origin, direction;

    Line(const Vec3& origin, const Vec3& pointOnLine) : origin(origin) {
        // Calculate the direction vector of the line
        direction.x = pointOnLine.x - origin.x;
        direction.y = pointOnLine.y - origin.y;
        direction.z = pointOnLine.z - origin.z;
    }

    Vec3 intersectWithZPlane() const {
        // Calculate the scaling factor to reach the z-plane (where z = 0)
        float t = -origin.z / direction.z;

        // Calculate the intersection point
        Vec3 intersection;
        intersection.x = origin.x + t * direction.x;
        intersection.y = origin.y + t * direction.y;
        intersection.z = 0;

        return intersection;
    }
};

// Rotation matrix for a given angle around a specific axis
Vec3 rotate(const Vec3& v, const Vec3& axis, double angle) {
    double rad = angle * M_PI / 180.0;
    double cosA = cos(rad);
    double sinA = sin(rad);
    return v * cosA + axis.cross(v) * sinA + axis * axis.dot(v) * (1 - cosA);
}

QList<QPointF> CameraFootprintHlpr::getFrustumCorners(double roll, double pitch, double yaw, double vFOV, double hFOV, double altitude, const Vec3& cameraPosition) {
    std::vector<Vec3> corners;
    std::vector<Vec3> intersectPt;

    // Convert FOV angles from degrees to radians
    double vFOVRad = vFOV * M_PI / 180.0;
    double hFOVRad = hFOV * M_PI / 180.0;

    // Calculate half-angles for FOV
    double halfVFOV = vFOVRad / 2.0;
    double halfHFOV = hFOVRad / 2.0;

    // Calculate the distance from the camera to the frustum plane
    double dist = altitude / std::cos(halfVFOV);
  //  std::cout << "Ground Dist : " << dist << std::endl;

    // Define initial corner vectors (assuming camera initially aligned along -Z axis)
    Vec3 forward(0, 0, -1);
    Vec3 up(0, 1, 0);
    Vec3 right = forward.cross(up);

    // Calculate corner points
    Vec3 tl = forward - right * std::tan(halfHFOV) - up * std::tan(halfVFOV);
    Vec3 tr = forward + right * std::tan(halfHFOV) - up * std::tan(halfVFOV);
    Vec3 bl = forward - right * std::tan(halfHFOV) + up * std::tan(halfVFOV);
    Vec3 br = forward + right * std::tan(halfHFOV) + up * std::tan(halfVFOV);

    // Normalize and scale to the ground distance
    tl = tl.normalize() * dist;
    tr = tr.normalize() * dist;
    bl = bl.normalize() * dist;
    br = br.normalize() * dist;

    // Translate the corner points based on the camera position
    tl += cameraPosition;
    tr += cameraPosition;
    bl += cameraPosition;
    br += cameraPosition;

    // Rotate the corner vectors according to the camera's orientation
    Vec3 rotationAxis(0, 1, 0); // Assuming rotation around Y-axis for yaw
    tl = rotate(tl - cameraPosition, rotationAxis, yaw) + cameraPosition;
    tr = rotate(tr - cameraPosition, rotationAxis, yaw) + cameraPosition;
    bl = rotate(bl - cameraPosition, rotationAxis, yaw) + cameraPosition;
    br = rotate(br - cameraPosition, rotationAxis, yaw) + cameraPosition;

    rotationAxis = Vec3(1, 0, 0); // Assuming rotation around X-axis for pitch
    tl = rotate(tl - cameraPosition, rotationAxis, pitch) + cameraPosition;
    tr = rotate(tr - cameraPosition, rotationAxis, pitch) + cameraPosition;
    bl = rotate(bl - cameraPosition, rotationAxis, pitch) + cameraPosition;
    br = rotate(br - cameraPosition, rotationAxis, pitch) + cameraPosition;

    rotationAxis = Vec3(0, 0, 1); // Assuming rotation around Z-axis for roll
    tl = rotate(tl - cameraPosition, rotationAxis, roll) + cameraPosition;
    tr = rotate(tr - cameraPosition, rotationAxis, roll) + cameraPosition;
    bl = rotate(bl - cameraPosition, rotationAxis, roll) + cameraPosition;
    br = rotate(br - cameraPosition, rotationAxis, roll) + cameraPosition;

    // Add the transformed corners to the list
    corners.push_back(tl);
    corners.push_back(tr);
    corners.push_back(br);
    corners.push_back(bl);

    //std::cout << "On Z Plane"<< std::endl;
    for (const auto& corner : corners)
    {
        Line line(cameraPosition, corner);
        // Find the intersection point with the z-plane
        Vec3 intersectionPoint = line.intersectWithZPlane();
        intersectPt.push_back(intersectionPoint);
        intersectionPoint.print();
    }

    // Convert std::vector<Vec3> to QList<QPointF>
    QList<QPointF> qPointFList;
    for (const auto& vec3 : intersectPt) {
        QPointF qPointF(vec3.y, vec3.x);
        qPointFList.append(qPointF);
    }

    return qPointFList;
}
