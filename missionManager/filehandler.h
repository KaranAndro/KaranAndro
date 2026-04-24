#ifndef FILEHANDLER_H
#define FILEHANDLER_H

#include <QObject>
#include <QDir>
#include <QTimer>
#include <QQueue>
#include "ardupilotmega/mavlink.h"
#include "Mavlink/mavlink_helpers.h"
#include <QQmlProperty>
#include <QQuickItem>
#include "Filedata.h"
#include <QQmlListProperty>
#include <QJsonObject>
#include <QObject>
#include <QAbstractListModel>
#include <QVector>
#include "FlightLogs/Logs/GCSLogs.h"


class FileListModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int filterDataCount READ getFilterDataCount NOTIFY filterDataCountChanged);

public:
    enum FileRoles {
        IdRole = Qt::UserRole + 1,
        NameRole,
        SizeRole,
        DateRole,
        PathRole,
        TypeRole,
        EnableRole
    };

    explicit FileListModel(QObject *parent = nullptr);

    // Basic functionality:
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;

    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;

    // Roles
    QHash<int, QByteArray> roleNames() const override;

    // Add a file to the model
    void addListFile(const FileData &file);

    Q_INVOKABLE void processSelectedFileListModel(const QUrl &fileUrl);
    bool saveToJsonFile(const QString &fileName) const;
    Q_INVOKABLE bool loadFromJsonFile(QString,QString);

    Q_INVOKABLE void filterByType(const QString &type);
    Q_INVOKABLE void removeFileByNameAndType(const QString &name, const QString &type);
    Q_INVOKABLE void updateEnableStatusByName(const QString &name, bool newEnableStatus);
    Q_INVOKABLE void setFilterDataCount(int count);
    Q_INVOKABLE int  getFilterDataCount();

    void refresh();
    void refreshModel();
public slots:
    void updateName(int index, const QString &newName);

signals:
    void fileAlreadyExists(const QString &fileName);
    void filterDataCountChanged();

private:
    QVector<FileData> m_files;
    QVector<FileData> m_originalFiles;
    int m_dataCount;

};

#endif // FILEHANDLER_H
