#ifndef DATABASEOPERATIONS_H
#define DATABASEOPERATIONS_H

#include <QObject>
#include <QtSql>
#include <QDebug>


class DatabaseOperations : public QObject
{
    Q_OBJECT
    static DatabaseOperations* instance;

public:
    QSqlDatabase dbconn;
    static DatabaseOperations* getInstance();
    explicit DatabaseOperations(QObject *parent = nullptr);

    bool initDb();
    void createTable(const QString& adminPassword);
    void addNewUser(QString userName,
                    QString userFullName,
                    QString passwordHash,
                    QString role,
                    QString access,
                    QString permissions,
                    QString fieldAccessSpecifier,
                    QString ownerUUID);
    void removeUser(QString userName);
    int userCount();
    QString getAccessofUser(QString userId);    
    void updateUserDetails(QString userName,
                           QUuid userUUID,
                           QString userFullName,
                           QString passwordHash,
                           QString createdTime,
                           QString role,
                           QString access,
                           QString permissions,
                           QString fieldAccessSpecifier,
                           QString ownerUUID);

    void updateUser(QString userName, QString userFullName, QString role, QString current_user, QString pass);
    void updateFieldAccessSpecifier(QStringList fields, QString userName, QString role);


    QStringList getFieldAccesforUser(QString userName);
    QList<QStringList> getAllUsers();
    QList<QStringList> getAllUsersWithoutManf(QString loginUser);

    void updateAdmin(QString userName, QString userFullName, QString role, QString current_user, QString pass);

    QStringList getSingleUser(QString userName);


    void addNewConfig(int id, QString configName, QString configVal);
    void removeConfig(QString fieldName);

    void addPilotLog(QString userName,QString flightId, QString projectName, QString missionName, QString logType, QString logData);
    QList<QStringList> getLogByUserName(QString userName);
    void updatePilotLog(QString userName, QString ctreatedTime, QString flightId, QString projectName, QString missionName, QString logType, QString logData);
    QList<QStringList>  getAllLog(QString userName = "", int firtNlogs = 0, int startLog = 0,  bool ascendDese = false);
};

#endif // DATABASEOPERATIONS_H
