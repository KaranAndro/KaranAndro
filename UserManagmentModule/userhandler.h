#ifndef USERHANDLER_H
#define USERHANDLER_H

#include <QObject>
#include <QUuid>
#include <QDateTime>
typedef enum USER_ROLE{
    MANUFACTURER_ADMIN,
    ADMIN,
    USER
}USER_ROLE;

typedef enum USER_ACCESS{
    ACCESS_READ,
    ACCESS_WRITE,
    ACCESS_READ_WRITE,
    ACCESS_MODIFY,
    ACCESS_OPEN,
    ACCESS_CLOSE,
    ACCESS_NONE,
}USER_ACCESS;

typedef enum USER_CONFIG_PERMISSIONS{
    ALLOWED,
    NOT_ALLOWED
}USER_CONFIG_PERMISSIONS;

typedef enum USER_FIELD_ACCESS_SPECIFIER{
    FRAME_TYPE,
    MAX_FIELD_ACCESS_SPECIFIER = 21
}USER_FIELD_ACCESS_SPECIFIER;


class UserHandler:public QObject
{
    Q_OBJECT
    Q_DISABLE_COPY(UserHandler)
    QString userName;
    QUuid userUUID;
    QString userFullName;
    QString passwordHash;
    QString createdTime;
    QString role;
    QString access;
    QString permissions;
    QStringList fieldAccessSpecifier;
    QString ownerUUID;
public:
    Q_PROPERTY(QString name READ getUserName WRITE setUserName NOTIFY userNameChanged)
    Q_PROPERTY(QString fullname READ getUserFullName WRITE setUserFullName NOTIFY fullNameChanged)
    Q_PROPERTY(QString role READ getRole WRITE setRole NOTIFY userRoleChanged)

    explicit UserHandler(QObject *parent = nullptr,
            QString m_userName = "",
            QString m_userUUID = "",
            QString m_userFullName = "",
            QString m_passwordHash = "",
            QString m_createdTime = "",
            QString m_role = "",
            QString m_access = "",
            QString m_permissions = "",
            QString m_fieldAccessSpecifier = "",
            QString m_ownerUUID = ""
            );

    Q_INVOKABLE const QString &getUserName() const;
    void setUserName(const QString &newUserName);
    Q_INVOKABLE QString getRole() const;
    void setRole(QString newRole);
    QString getAccess() const;
    void setAccess(QString newAccess);
    QString getPermissions() const;
    void setPermissions(QString newPermissions);
    const QString &getPasswordHash() const;
    void setPasswordHash(const QString &newPasswordHash);
    void setFiendAccessSpecifieer(QString mfieldAccessStr);
    QStringList getFielddAccessSpecifier();
    const QUuid &getUserUUID() const;
    void setUserUUID(const QUuid &newUserUUID);
    Q_INVOKABLE const QString &getUserFullName() const;
    void setUserFullName(const QString &newUserFullName);

    const QString &getOwnerUUID() const;
    void setOwnerUUID(const QString &newOwnerUUID);

signals:
    void userNameChanged();
    void fullNameChanged();
    void userRoleChanged();
};

#endif // USERHANDLER_H
