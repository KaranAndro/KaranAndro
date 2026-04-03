#ifndef SELECTPLANMODEL_H
#define SELECTPLANMODEL_H

#include <QObject>

class SelectPlanModel : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged)
    Q_PROPERTY(QString updateTime READ updateTime WRITE setUpdateTime NOTIFY updateTimeChanged)
    Q_PROPERTY(QString duration READ duration WRITE setDuration NOTIFY durationChanged)
    Q_PROPERTY(double altitude READ altitude WRITE setAltitude NOTIFY altitudeChanged)
    Q_PROPERTY(QString filePath READ filePath WRITE setFilePath NOTIFY filePathChanged)
    Q_PROPERTY(QString planType READ planType WRITE setPlanType NOTIFY planTypeChanged)
    Q_PROPERTY(QString vehicleType READ vehicleType WRITE setVehicleType NOTIFY vehicleTypeChanged)
    Q_PROPERTY(QString remarkStatus READ remarkStatus WRITE setRemarkStatus NOTIFY remarkStatusChanged)


public:

    QString m_planName;
    QString m_updattime;
    QString m_duration1;
    double m_altitude1;
    QString m_type;
    QString m_vehicleType;
    QString m_remark;

    QString m_filePath1;
    QString name();
    QString updateTime();
    QString duration();
    double altitude();
    QString filePath();
    QString planType();
    QString vehicleType();
    QString remarkStatus();

    explicit SelectPlanModel(QString name,QString updateTime,QString duration,QString vehicleType,QString filePath, QString planType,QString remarkStatus);
    void setName(QString name);
    void setUpdateTime(QString updateTime);
    void setDuration(QString duration);
    void setAltitude(double altitude);
    void setFilePath(QString filePath);
    void setPlanType(QString planType);
    void setVehicleType(QString vehicleType);
    void setRemarkStatus(QString remarkStatus);

signals:
    void nameChanged();
    void updateTimeChanged();
    void durationChanged();
    void altitudeChanged();
    void filePathChanged();
    void planTypeChanged();
    void vehicleTypeChanged();
    void remarkStatusChanged();

public slots:
};

#endif // SELECTPLANMODEL_H
