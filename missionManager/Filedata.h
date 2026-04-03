// filedata.h
#pragma once

#include <QString>
#include <QDateTime>
#include <QJsonObject>
#include <QObject>
#include <QDir>
#include <QTimer>
#include <QQueue>
#include "ardupilotmega/mavlink.h"
#include "Mavlink/mavlink_helpers.h"
#include <QQmlProperty>
#include <QQuickItem>
#include <QQmlListProperty>

struct FileData
{
    Q_GADGET // Required for QML

    Q_PROPERTY(int id MEMBER id)
    Q_PROPERTY(QString name MEMBER name)
    Q_PROPERTY(qint64 size MEMBER size)
    Q_PROPERTY(QString date MEMBER date)
    Q_PROPERTY(QString path MEMBER path)
    Q_PROPERTY(bool enabled MEMBER enabled)
    Q_PROPERTY(QString type MEMBER type)
public:

    int id;
    QString name;
    QString type;
    qint64 size;
    QString date;
    bool enabled;
    QString path;


    QJsonObject toJson() const
    {
        QJsonObject json;
        json["id"] = id;
        json["name"] = name;
        json["size"] = size;
        json["date"] = date;
        json["path"] = path;
        json["type"] = type;
        json["enabled"] = enabled;
        return json;
    }

    static FileData fromJson(const QJsonObject& json)
    {
        FileData fileData;
        fileData.id = json["id"].toInt();
        fileData.name = json["name"].toString();
        fileData.size = json["size"].toVariant().toLongLong();
        fileData.date = json["date"].toString();
        fileData.path = json["path"].toString();
        fileData.type = json["type"].toString();
        fileData.enabled = json["enabled"].toBool();
        return fileData;
    }
};
