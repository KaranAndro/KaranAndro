#include "userhandler.h"

const QString &UserHandler::getUserName() const
{
    return userName;
}

void UserHandler::setUserName(const QString &newUserName)
{
    userName = newUserName;
}

QString UserHandler::getRole() const
{
    return role;
}

void UserHandler::setRole(QString newRole)
{
    role = newRole;
}

QString UserHandler::getAccess() const
{
    return access;
}

void UserHandler::setAccess(QString newAccess)
{
    access = newAccess;
}

QString UserHandler::getPermissions() const
{
    return permissions;
}

void UserHandler::setPermissions(QString newPermissions)
{
    permissions = newPermissions;
}

const QString &UserHandler::getPasswordHash() const
{
    return passwordHash;
}

void UserHandler::setPasswordHash(const QString &newPasswordHash)
{
    passwordHash = newPasswordHash;
}

void UserHandler::setFiendAccessSpecifieer(QString mfieldAccessStr)
{    
    fieldAccessSpecifier = mfieldAccessStr.split(",");
    if(mfieldAccessStr == "")
        fieldAccessSpecifier.clear();
}

QStringList UserHandler::getFielddAccessSpecifier()
{
    return fieldAccessSpecifier;
}

const QUuid &UserHandler::getUserUUID() const
{
    return userUUID;
}

void UserHandler::setUserUUID(const QUuid &newUserUUID)
{
    userUUID = newUserUUID;
}

const QString &UserHandler::getUserFullName() const
{
    return userFullName;
}

void UserHandler::setUserFullName(const QString &newUserFullName)
{
    userFullName = newUserFullName;
}

const QString &UserHandler::getOwnerUUID() const
{
    return ownerUUID;
}

void UserHandler::setOwnerUUID(const QString &newOwnerUUID)
{
    ownerUUID = newOwnerUUID;
}

UserHandler::UserHandler(QObject *parent,
        QString m_userName,
        QString m_userUUID,
        QString m_userFullName,
        QString m_passwordHash,
        QString m_createdTime,
        QString m_role,
        QString m_access,
        QString m_permissions,
        QString m_fieldAccessSpecifier,
        QString m_ownerUUID
        ):
QObject(parent)
{
    setUserName(m_userName);
    setUserUUID(m_userUUID);
    setUserFullName(m_userFullName);
    setPasswordHash(m_passwordHash);
    setAccess(m_access);
    setRole(m_role);
    setPermissions(m_permissions);
    setFiendAccessSpecifieer(m_fieldAccessSpecifier);
    setOwnerUUID(m_ownerUUID);


}
