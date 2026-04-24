#ifndef USERMANAGEMENTHANDLER_H
#define USERMANAGEMENTHANDLER_H
#include <QObject>
#include <QtNetwork>
#include <QtWidgets>
#include <QtCore/qglobal.h>
#include <QQuickItem>
#include <QJsonArray>
#include <QJsonObject>

#include "databaseoperations.h"
#include "userhandler.h"
#include "NoFlyZone/noflyzonedatabase.h"


class UserManagementHandler:public QObject
{
    Q_OBJECT        
    UserHandler *_currentSelectedUser;
    QList<UserHandler*> _allUserList, _list;
    QList<UserHandler*> m_searchedDataList;

    QList<QString> m_userDataList;
    DatabaseOperations dbHandler;
    NoflyZoneDatabase  dbNoFlyHandler;

    bool m_gcsLoginFlag = false;
    int m_userCount = 0;
    QString m_admin;
    QString m_adminFullName;

    QString user, userName, fullName, userRole, currentRole, passHash, loginUser, loginUserRole;

    QStringList rpaConfList, fieldList;

    // DA8 FIX: Member variables for account lockout protection
    QMap<QString, int> _failedLoginAttempts;
    QMap<QString, QDateTime> _lockedAccounts;
    static const int MAX_FAILED_ATTEMPTS = 5;
    static const int LOCKOUT_DURATION_MINUTES = 30;

public:

    Q_PROPERTY(QList<UserHandler*>       allUserList     MEMBER _allUserList     NOTIFY allUserListChanged)
    Q_PROPERTY(UserHandler*       currentSelectedUser   MEMBER _currentSelectedUser )

    explicit UserManagementHandler(QObject *parent = nullptr);
    static UserManagementHandler* m_instance;
    static UserManagementHandler* getInstance()
    {
        if (UserManagementHandler::m_instance == nullptr)
        {
            UserManagementHandler::m_instance = new UserManagementHandler(nullptr);
        }
        return UserManagementHandler::m_instance;
    }
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    void setUsersMap(QMap<QString, UserHandler *> mUsersMap);
    Q_INVOKABLE void loadSearchedUser(QString text);
    void addSearchedUserIntoList(QString userName,
                                 QString userFullName,
                                 QString passwordHash,
                                 QString role,
                                 QString access,
                                 QString permissions,
                                 QString ownerUUID);
    Q_INVOKABLE void addRPAcongInList(QString name);
    Q_INVOKABLE void storeRPAInList();
    Q_INVOKABLE void clearRPAConfList();
    Q_INVOKABLE void updateFieldAccess();
    Q_INVOKABLE bool isFieldListEmpty();


    Q_INVOKABLE bool validateUserPass(QString userName, QString password);
    Q_INVOKABLE bool isManufactuer(QString userName);
    Q_INVOKABLE bool isAdmin(QString userName = "");
    Q_INVOKABLE bool isUser(QString userName = "");

    Q_INVOKABLE QStringList getFieldAccess(QString userName);
    Q_INVOKABLE bool isFieldPresent(QString fieldName);
    Q_INVOKABLE bool isFieldPresentinDefConfig(QString fieldName);
    Q_INVOKABLE int getAccesFieldCount();
    Q_INVOKABLE void removeConfigFromList(QString field);
    Q_INVOKABLE bool isEnableRPASetting(QString field);

    

    Q_INVOKABLE void addUserLog(QString flightId, QString projectName, QString missionName, QString logType, QString logData,QString userName = "");
    QList<QStringList> getAllUsersLog();

    UserHandler *getCurrentUserPtr();
    Q_INVOKABLE void noFlyDB();
public slots:
    Q_INVOKABLE QString getLoginUserRole();
    Q_INVOKABLE void setLoginUserRole(QString role);

    Q_INVOKABLE QString getLoginUser();
    Q_INVOKABLE void setLoginUser(QString user);

    Q_INVOKABLE QString getPassword();
    Q_INVOKABLE void setPassword(QString password);

    Q_INVOKABLE QString getCurrentRole();
    Q_INVOKABLE void setCurrentRole(QString role);

    Q_INVOKABLE QString getUserName();
    Q_INVOKABLE void setUserName(QString newUserName1);

    Q_INVOKABLE QString getFullName() ;
    Q_INVOKABLE void setFullName(QString newFullName1);

    Q_INVOKABLE QString getUserRole();
    Q_INVOKABLE void setUserRole(QString newUserRole1);

    Q_INVOKABLE void setCurrentUser(QString user1);
    Q_INVOKABLE QString getCurrentUserName();

    Q_INVOKABLE QList<UserHandler*> allUserList();
    Q_INVOKABLE void callDB();
    Q_INVOKABLE void getAllUsers();
    Q_INVOKABLE UserHandler* getUserByUserName(QString m_userName);
    Q_INVOKABLE void deleteByUserName(QString m_userName);
    Q_INVOKABLE void addNewUser(QString userName, QString userFullName, QString passwordHash, QString role, QString access, QString permissions, QString fieldAccessSpecifier, QString ownerUUID);
    Q_INVOKABLE void updateUser(QString userName, QString userFullName, QString passwordHash, QString role, QString access, QString permissions, QString fieldAccessSpecifier, QString ownerUUID);

    Q_INVOKABLE void updateUserDetails(QString userName, QString userFullName, QString role, QString pass);
    Q_INVOKABLE void updateAdminDetails(QString userName, QString userFullName, QString role, QString pass);


    Q_INVOKABLE void clearUserList();
    Q_INVOKABLE QStringList getCurrentUserFieldAccessSpecifier();
    Q_INVOKABLE void setGCSLoginFlag(bool gcsFlag);
    Q_INVOKABLE bool getGCSLoginFlag();
    Q_INVOKABLE int getUserListCount();
    Q_INVOKABLE bool isUserExists(QString userName);
    Q_INVOKABLE QString getAdmin();
    Q_INVOKABLE QString getAdminFullName();
    Q_INVOKABLE void setAdmin(QString);
    Q_INVOKABLE void setAdminFullName(QString);


signals:
    void allUserListChanged ();
    void clickedOnEditUser();
    void textNotFound();
    void userLogin();

};

#endif // USERMANAGEMENTHANDLER_H
