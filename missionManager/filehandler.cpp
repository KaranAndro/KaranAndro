#include "filehandler.h"
#include <QObject>
#include <QDir>
#include <QTimer>
#include <QQueue>
#include "ardupilotmega/mavlink.h"
#include "Mavlink/mavlink_helpers.h"
#include <QQmlProperty>
#include <QQuickItem>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QDebug>
#include <QQmlListProperty>
#include <QString>
#include <QDateTime>
#include "RPAConf/settingshandler.h"

FileListModel::FileListModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

int FileListModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;

    return m_files.size();
}

QVariant FileListModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid())
        return QVariant();

    const FileData &file = m_files[index.row()];

    switch (role) {
    case IdRole:
        return file.id;
    case NameRole:
        return file.name;
    case SizeRole:
        return file.size;
    case DateRole:
        return file.date;
    case PathRole:
        return file.path;
    case EnableRole:
        return file.enabled;
    case TypeRole:
        return file.type;
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> FileListModel::roleNames() const
{
    QHash<int, QByteArray> roles;
    roles[IdRole] = "id";
    roles[NameRole] = "name";
    roles[TypeRole] = "type";
    roles[SizeRole] = "size";
    roles[DateRole] = "date";
    roles[EnableRole] = "enabled";
    roles[PathRole] = "path";
    return roles;
}

// void FileListModel::addListFile(const FileData &file)
// {
//     beginInsertRows(QModelIndex(), rowCount(), rowCount());
//     //    m_originalFiles.append(file);
//     m_files.append(file);
//     m_originalFiles.append(file);
//     saveToJsonFile("mapPath.json");
//     endInsertRows();
//     filterByType(file.type);
// }

void FileListModel::addListFile(const FileData &file)
{
    // Check if a file with the same name already exists
    for (const FileData &existingFile : m_files) {
        if (existingFile.name == file.name) {
            // Emit a signal to notify that the file already exists
            emit fileAlreadyExists(file.name);
            return; // Do not add the file
        }
    }

    beginInsertRows(QModelIndex(), rowCount(), rowCount());
    m_files.append(file);
    m_originalFiles.append(file);
    saveToJsonFile("mapPath.json");
    endInsertRows();
    filterByType(file.type);
}

void FileListModel::processSelectedFileListModel(const QUrl& fileUrl)
{
    QFileInfo fileInfo(fileUrl.toLocalFile());

    // Log file details
    GCSLog::getInstance()->i("filehandler",
                             "File Name : " + fileInfo.baseName() + " " +
                                 "Last Modified : " + fileInfo.lastModified().toString() + " " +
                                 "Size : " + QString::number(fileInfo.size()) + " " +
                                 "File Type : " + fileInfo.suffix());

    FileData file1;
    file1.id = 1;
    file1.name = fileInfo.baseName();
    file1.size = fileInfo.size();
    file1.date = fileInfo.lastModified().toString();
    file1.path = fileInfo.filePath();
    file1.type = fileInfo.suffix();
    file1.enabled = false;  // Set default as disabled

    // Add the file to the list
    addListFile(file1);
}

bool FileListModel::saveToJsonFile(const QString &fileName) const
{
    QJsonArray jsonArray;

    for (const FileData &file : m_originalFiles) {
        jsonArray.append(file.toJson());
    }

    QJsonDocument jsonDocument(jsonArray);

    QFile file(fileName);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        // Handle the error (e.g., emit a signal or log a message)
        return false;
    }

    file.write(jsonDocument.toJson());
    file.close();
    SettingsHandler::getInstance()->loadMapSettFile();
    return true;
}


void FileListModel::filterByType(const QString &type)
{
    // Create a temporary list to hold filtered files
    QVector<FileData> filteredFiles;

    // Iterate through the original files and add matching ones to the filtered list
    for (const FileData &file : m_originalFiles) {
        if (file.type == type) {
            filteredFiles.append(file);
        }
        if (type == "shp" && file.type.contains("json")) {
            filteredFiles.append(file);
        }
    }

    // Update the model with the filtered list
    beginResetModel();
    m_files = filteredFiles;
    setFilterDataCount(m_files.count());
    endResetModel();
}


bool FileListModel::loadFromJsonFile (QString fileName,QString objFilter)
{
    Q_UNUSED(objFilter);
    QFile file(fileName);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        // Handle the error (e.g., emit a signal or log a message)
        return false;
    }

    QByteArray jsonData = file.readAll();
    file.close();

    QJsonParseError parseError;
    QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData, &parseError);
    if (parseError.error != QJsonParseError::NoError) {
        return false;
    }
    if (jsonDocument.isArray()) {
        beginResetModel();
        m_files.clear();
        m_originalFiles.clear();

        QJsonArray jsonArray = jsonDocument.array();
        for (const QJsonValue &value : jsonArray) {
            if (value.isObject()) {
                QJsonObject jsonObject = value.toObject();
                addListFile(FileData::fromJson(jsonObject));
            }
        }
        endResetModel();
        return true;
    }
    return false;
}

void FileListModel::updateName(int index, const QString &newName)
{
    if (index < 0 || index >= m_files.size())
        return;

    // Update the name of the file at the specified index
    m_files[index].name = newName;

    // Emit the dataChanged signal to notify any views that the data has changed
    emit dataChanged(createIndex(index, 0), createIndex(index, 0), {NameRole});
}

void FileListModel::updateEnableStatusByName(const QString &name, bool newEnableStatus)
{
    // Step 1: Clear any previously enabled maps of the same type
    for (int i = 0; i < m_originalFiles.size(); ++i) {
        if (m_originalFiles[i].enabled && m_originalFiles[i].type == "tif") {
            m_originalFiles[i].enabled = false;
        }
    }
    // Step 2: Enable the newly selected map by name
    for (int i = 0; i < m_originalFiles.size(); ++i) {
        qDebug()<<"m_originalFiles[i].name == name" <<m_originalFiles[i].name << name;
        if (m_originalFiles[i].name == name) {
            m_originalFiles[i].enabled = newEnableStatus;
            break; // Exit loop after finding and enabling the matching file
        }
    }
    // Save the updated model to the JSON file
    saveToJsonFile("mapPath.json");
    //     // Emit a signal or refresh the model as needed to reflect changes in the UI
    //    // emit dataChanged(index(0, 0), index(m_files.size() - 1), {EnableRole});
}

void FileListModel::removeFileByNameAndType(const QString &name, const QString &type)
{
    for (int i = 0; i < m_originalFiles.size(); ++i) {
        if (m_originalFiles[i].name == name && m_originalFiles[i].type == type) {
            beginRemoveRows(QModelIndex(), i, -1);
            m_originalFiles.removeAt(i);
            saveToJsonFile("mapPath.json"); // Save the updated model to the JSON file
            endRemoveRows();
            filterByType(type);
            return; // Assuming that each file name is unique, so we can stop after finding the first match
        }
    }
}

void FileListModel::setFilterDataCount(int count) {
    if (m_dataCount != count) {
        m_dataCount = count;
        emit filterDataCountChanged(); // Notify QML of the change
    }
}

int FileListModel::getFilterDataCount(){
    return m_dataCount;
}
