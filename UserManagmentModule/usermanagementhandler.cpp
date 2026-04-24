#include "usermanagementhandler.h"
#include <QRegularExpression>
#include <openssl/evp.h>
#include <openssl/rand.h>
#include <openssl/crypto.h>

UserManagementHandler* UserManagementHandler::m_instance = nullptr;

namespace {
static constexpr int kPbkdf2Iterations = 200000;
static constexpr int kSaltBytes = 16;
static constexpr int kDerivedKeyBytes = 32;

static bool isLegacyMd5Hex(const QString& s) {
    static const QRegularExpression re(QStringLiteral("^[0-9a-fA-F]{32}$"));
    return re.match(s).hasMatch();
}


static QString pbkdf2Sha256Encode(const QString& password) {
    QByteArray salt(kSaltBytes, 0);
    if (RAND_bytes(reinterpret_cast<unsigned char*>(salt.data()), salt.size()) != 1) {
        return QString();
    }

    const QByteArray pw = password.toUtf8();
    QByteArray derived(kDerivedKeyBytes, 0);
    int ok = PKCS5_PBKDF2_HMAC(
        pw.constData(), pw.size(),
        reinterpret_cast<const unsigned char*>(salt.constData()), salt.size(),
        kPbkdf2Iterations,
        EVP_sha256(),
        kDerivedKeyBytes,
        reinterpret_cast<unsigned char*>(derived.data())
    );
    if (ok != 1) {
        return QString();
    }

    const QString saltHex = QString::fromLatin1(salt.toHex());
    const QString derivedHex = QString::fromLatin1(derived.toHex());
    return QStringLiteral("pbkdf2_sha256$%1$%2$%3").arg(kPbkdf2Iterations).arg(saltHex).arg(derivedHex);
}

static bool verifyPbkdf2Sha256(const QString& password, const QString& stored) {
    const QStringList parts = stored.split('$');
    if (parts.size() != 4 || parts.at(0) != QLatin1String("pbkdf2_sha256")) {
        return false;
    }

    bool itOk = false;
    const int iterations = parts.at(1).toInt(&itOk);
    if (!itOk || iterations <= 0) {
        return false;
    }

    const QByteArray salt = QByteArray::fromHex(parts.at(2).toLatin1());
    const QByteArray expected = QByteArray::fromHex(parts.at(3).toLatin1());
    if (salt.size() != kSaltBytes || expected.size() != kDerivedKeyBytes) {
        return false;
    }

    const QByteArray pw = password.toUtf8();
    QByteArray derived(kDerivedKeyBytes, 0);
    int ok = PKCS5_PBKDF2_HMAC(
        pw.constData(), pw.size(),
        reinterpret_cast<const unsigned char*>(salt.constData()), salt.size(),
        iterations,
        EVP_sha256(),
        kDerivedKeyBytes,
        reinterpret_cast<unsigned char*>(derived.data())
    );
    if (ok != 1) {
        return false;
    }

    return CRYPTO_memcmp(derived.constData(), expected.constData(), kDerivedKeyBytes) == 0;
}
} // namespace

QString UserManagementHandler::getUserName()
{
    return userName;
}

void UserManagementHandler::setUserName(QString newUserName1)
{
    userName = newUserName1;
}

QString UserManagementHandler::getFullName()
{
    return fullName;
}

void UserManagementHandler::setFullName(QString newFullName1)
{
    fullName = newFullName1;
}

QString UserManagementHandler::getUserRole()
{
    return userRole;
}

void UserManagementHandler::setUserRole(QString newUserRole1)
{
    userRole = newUserRole1;
}

UserManagementHandler::UserManagementHandler(QObject *parent) :
    QObject(parent)
{
    callDB();
}

void UserManagementHandler::setCurrentUser(QString mUser)
{
    user = mUser;
    userName = mUser;
}

QString UserManagementHandler::getCurrentUserName()
{
    return user;
}

QList<UserHandler*> UserManagementHandler::allUserList()
{
    return _allUserList;
}

void UserManagementHandler::callDB()
{
    dbHandler.initDb();
    getAllUsers();
    // dbNoFlyHandler.initDb();
}

void UserManagementHandler::noFlyDB(){
    dbNoFlyHandler.initDb();
}

void UserManagementHandler::getAllUsers()
{
    QList<QStringList> mlistAllUsers;
    mlistAllUsers.clear();

    qDebug()<<"getLoginUser"<<getLoginUser();
    mlistAllUsers  = dbHandler.getAllUsersWithoutManf(getLoginUser());
    clearUserList();

    if(mlistAllUsers.count()>0){
        for(int i = 0 ; i < mlistAllUsers.count() ; i++)
        {
            UserHandler* mNewUser = new UserHandler(nullptr,
                                                    mlistAllUsers[i].at(0),
                                                    mlistAllUsers[i].at(1),
                                                    mlistAllUsers[i].at(2),
                                                    mlistAllUsers[i].at(3),
                                                    mlistAllUsers[i].at(4),
                                                    mlistAllUsers[i].at(5),
                                                    mlistAllUsers[i].at(6),
                                                    mlistAllUsers[i].at(7),
                                                    mlistAllUsers[i].at(8),
                                                    mlistAllUsers[i].at(9));
            _allUserList.append(mNewUser);
        }
    }
    QList<QStringList> mlistAllUsers1 = dbHandler.getAllUsers();

    if(mlistAllUsers1.count()>0){
        for(int i = 0 ; i < mlistAllUsers1.count() ; i++)
        {
            UserHandler* mNewUser = new UserHandler(nullptr,
                                                    mlistAllUsers1[i].at(0),
                                                    mlistAllUsers1[i].at(1),
                                                    mlistAllUsers1[i].at(2),
                                                    mlistAllUsers1[i].at(3),
                                                    mlistAllUsers1[i].at(4),
                                                    mlistAllUsers1[i].at(5),
                                                    mlistAllUsers1[i].at(6),
                                                    mlistAllUsers1[i].at(7),
                                                    mlistAllUsers1[i].at(8),
                                                    mlistAllUsers1[i].at(9));
            _list.append(mNewUser);
        }
        emit allUserListChanged();
    }
    qDebug()<<"mlistAllUsers1"<<mlistAllUsers1.size();
}

UserHandler* UserManagementHandler::getUserByUserName(QString m_userName)
{
    UserHandler* m_userObj = nullptr;
    if(_allUserList.count()>0){
        for(int i = 0 ; i < _allUserList.count() ; i++)
        {
            if(_allUserList.at(i)->getUserName() == m_userName)
            {
                m_userObj = _allUserList.at(i);
                setUserName(m_userObj->getUserName());
                setFullName(m_userObj->getUserFullName());
                setUserRole(m_userObj->getRole());
                setPassword(m_userObj->getPasswordHash());
                emit clickedOnEditUser();
                break;
            }
        }
    }
    return m_userObj;
}

void UserManagementHandler::deleteByUserName(QString m_userName)
{
    if(_allUserList.count()>0){
        for(int i = 0 ; i < _allUserList.count() ; i++)
        {
            if(_allUserList.at(i)->getUserName() == m_userName)
            {
                dbHandler.removeUser(m_userName);
                if(_allUserList.at(i) != nullptr)
                    delete(_allUserList.at(i));
                _allUserList.removeAt(i);
                emit allUserListChanged();
                break;
            }
        }
    }
    getAllUsers();
}

void UserManagementHandler::addNewUser(QString userName,
                                       QString userFullName,
                                       QString passwordHash,
                                       QString role,
                                       QString access,
                                       QString permissions,
                                       QString fieldAccessSpecifier, //"FRAME_TYPE,FENCE,RPA_CONFIG" then user only have access to this fields
                                       QString ownerUUID)
{


    QUuid userUUID = QUuid::createUuid();
    QDateTime UTC(QDateTime::currentDateTimeUtc());
    QDateTime local(UTC.toLocalTime());
    QString createdTime(local.toString("yyyy-MM-dd hh:mm:ss"));
    if(role=="ADMIN"){
        QStringList list =  dbHandler.getFieldAccesforUser(userName);
        fieldAccessSpecifier = "";
        fieldAccessSpecifier = list.join(',');
        dbHandler.addNewUser(userName,
                             userFullName,
                             passwordHash,
                             role,
                             access,
                             permissions,
                             fieldAccessSpecifier,
                             ownerUUID);
    }
    else {
        dbHandler.addNewUser(userName,
                             userFullName,
                             passwordHash,
                             role,
                             access,
                             permissions,
                             fieldAccessSpecifier,
                             ownerUUID);
    }
    getAllUsers();
}


void UserManagementHandler::updateUser(QString userName,
                                       QString userFullName,
                                       QString passwordHash,
                                       QString role,
                                       QString access,
                                       QString permissions,
                                       QString fieldAccessSpecifier,
                                       QString ownerUUID)
{
    QUuid userUUID = QUuid::createUuid();
    QDateTime UTC(QDateTime::currentDateTimeUtc());
    QDateTime local(UTC.toLocalTime());
    QString createdTime(local.toString("yyyy-MM-dd hh:mm:ss"));
    dbHandler.updateUserDetails(userName,
                                userUUID,
                                userFullName,
                                passwordHash,
                                createdTime,
                                role,
                                access,
                                permissions,
                                fieldAccessSpecifier,
                                ownerUUID);
    getAllUsers();
}


void UserManagementHandler::updateUserDetails(QString userName, QString userFullName, QString role, QString pass)
{
    if(!pass.isEmpty()){
        const QString newPasswordHash = pbkdf2Sha256Encode(pass);
        if (!newPasswordHash.isEmpty()) {
            dbHandler.updateUser(userName, userFullName, role, getCurrentUserName(), newPasswordHash);
        }
    }
    else {
        dbHandler.updateUser(userName, userFullName, role, getCurrentUserName(),pass);
    }
    if(role == "ADMIN"){
        setLoginUser(userName);
        setFullName(userFullName);
    }
    getAllUsers();
}

void UserManagementHandler::updateAdminDetails(QString userName, QString userFullName, QString role, QString pass)
{
    if(!pass.isEmpty()){
        const QString newPasswordHash = pbkdf2Sha256Encode(pass);
        if (!newPasswordHash.isEmpty()) {
            dbHandler.updateAdmin(userName, userFullName, role, getCurrentUserName(), newPasswordHash);
        }
    }
    else{
        dbHandler.updateAdmin(userName, userFullName, role, getCurrentUserName(),pass);
    }
    setLoginUser(userName);
    setFullName(userFullName);
    setAdmin(userName);
    setAdminFullName(userFullName);
}




void UserManagementHandler::clearUserList()
{
    if(_allUserList.count()>0){
        for(int i = 0 ; i < _allUserList.count() ; i++)
        {
            if(_allUserList.at(0) != nullptr)
                delete(_allUserList.at(0));
            _allUserList.removeAt(0);
        }
    }
    _allUserList.clear();
    _list.clear();
    m_searchedDataList.clear();
    emit allUserListChanged();
}


UserHandler* UserManagementHandler::getCurrentUserPtr()
{
    if(_currentSelectedUser != nullptr ) return _currentSelectedUser;
    _currentSelectedUser  = new UserHandler();
    return _currentSelectedUser;
}

QStringList UserManagementHandler::getCurrentUserFieldAccessSpecifier()
{
    getCurrentUserPtr()->getFielddAccessSpecifier();

}

void UserManagementHandler::loadSearchedUser(QString text)
{
    m_searchedDataList.clear();
    QList<UserHandler*> _allUserListCopy = _allUserList;
    if(text != "")
    {

        for(int i = 0; i< _allUserListCopy.count(); i++){

            UserHandler *userHandlerPtr = qobject_cast<UserHandler*>(_allUserListCopy.at(i));
            QString searchedProjText = userHandlerPtr->getUserName();

            QString searchedFullName = userHandlerPtr->getUserFullName();
            QString searchedRole = userHandlerPtr->getRole();
            //qDebug()<<searchedProjText.contains(text,Qt::CaseInsensitive);
            if(searchedProjText.contains(text,Qt::CaseInsensitive) || searchedFullName.contains(text,Qt::CaseInsensitive)){
                addSearchedUserIntoList(userHandlerPtr->getUserName(),
                                        userHandlerPtr->getUserFullName(),
                                        userHandlerPtr->getPasswordHash(),
                                        userHandlerPtr->getRole(),
                                        userHandlerPtr->getAccess(),
                                        userHandlerPtr->getPermissions(),
                                        userHandlerPtr->getOwnerUUID());
            }

        }

        for(int i = 0; i< m_searchedDataList.count(); i++){

            UserHandler *userHandlerPtr = qobject_cast<UserHandler*>(m_searchedDataList.at(i));
            QString searchedProjText = userHandlerPtr->getUserName();

        }
        if(m_searchedDataList.count() <= 0)
        {
            clearUserList();
            emit textNotFound();
        }
    }
    else{
    }
}

void UserManagementHandler:: addSearchedUserIntoList(QString userName,
                                                     QString userFullName,
                                                     QString passwordHash,
                                                     QString role,
                                                     QString access,
                                                     QString permissions,
                                                     QString ownerUUID)
{
   // qDebug()<<userName<<" "<<userFullName<<" "<<role;
    QUuid userUUID = QUuid::createUuid();
    QDateTime UTC(QDateTime::currentDateTimeUtc());
    QDateTime local(UTC.toLocalTime());
    QString createdTime(local.toString("yyyy-MM-dd hh:mm:ss"));
    UserHandler* mNewUser = new UserHandler(nullptr,
                                            userName,
                                            userUUID.toString(),
                                            userFullName,
                                            passwordHash,
                                            createdTime,
                                            role,
                                            access,
                                            permissions,
                                            "ssdf",
                                            ownerUUID);
    m_searchedDataList.append(mNewUser);
    for(int i=0; i<m_searchedDataList.count(); i++){
        UserHandler *userHandlerPtr = qobject_cast<UserHandler*>(m_searchedDataList.at(i));
       // qDebug()<<"list contains="<<userHandlerPtr->getUserName()<<userHandlerPtr->getUserFullName()<<userHandlerPtr->getRole();
    }
    _allUserList = m_searchedDataList;
    emit allUserListChanged();
}

void UserManagementHandler::addRPAcongInList(QString name)
{
    rpaConfList.append(name);
}

void UserManagementHandler::storeRPAInList()
{
    rpaConfList = getFieldAccess(getCurrentUserName());
}

void UserManagementHandler::clearRPAConfList()
{
    rpaConfList.clear();
}

void UserManagementHandler::updateFieldAccess()
{
    rpaConfList.removeDuplicates();

    if(getCurrentRole()=="MANUFACTURER_ADMIN"){
        dbHandler.updateFieldAccessSpecifier(rpaConfList,getCurrentUserName(), "MANUFACTURER_ADMIN");
    }
    else {
        dbHandler.updateFieldAccessSpecifier(rpaConfList, getCurrentUserName(), getCurrentRole());
    }
    getAllUsers();
}

bool UserManagementHandler::isFieldListEmpty()
{
    QStringList fieldList;
    UserHandler* m_userObj = nullptr;
    for(int i = 0 ; i < _list.count() ; i++)
    {
        if(_list.at(i)->getUserName() == getLoginUser())
        {
            m_userObj = _list.at(i);
            fieldList = m_userObj->getFielddAccessSpecifier();
            if(fieldList.isEmpty())
                return true;
        }
    }
    return false;
}

bool UserManagementHandler::validateUserPass(QString userName, QString password)
{
    // DA8 FIX: Check if account is locked due to failed login attempts
    qDebug()<<"_lockedAccounts"<<_lockedAccounts.size();
    if (_lockedAccounts.contains(userName)) {
        QDateTime lockTime = _lockedAccounts.value(userName);
        // Check if lockout duration has expired
        if (lockTime.addSecs(LOCKOUT_DURATION_MINUTES * 60) > QDateTime::currentDateTime()) {
            qDebug() << "Account locked due to multiple failed login attempts:" << userName;
            return false;
        } else {
            // Lockout expired, reset the counters
           qDebug()<<"Lockout expired";
            _lockedAccounts.remove(userName);
            _failedLoginAttempts.remove(userName);
        }
    }

    UserHandler* m_userObj = nullptr;
    getAllUsers();
    qDebug()<<"the list : "<<_list.count();
    for(int i = 0 ; i < _list.count() ; i++)
    {
        qDebug()<<"for loop......."<<i;
        if(_list.at(i)->getUserName() == userName)
        {

            m_userObj = _list.at(i);
            const QString storedHash = m_userObj->getPasswordHash();

            bool verified = false;
            QString migratedHash;
            if (storedHash.startsWith(QLatin1String("pbkdf2_sha256$"))) {
                verified = verifyPbkdf2Sha256(password, storedHash);
                qDebug()<<"verified 1"<<verified;
            } else {
                return false;
            }

            if (verified) {
                // DA8 FIX: Reset failed login attempts on successful login
                _failedLoginAttempts.remove(userName);
                _lockedAccounts.remove(userName);

                UserHandler *mloginUser = _list.at(i);
                setCurrentUser(mloginUser->getUserName());
                _currentSelectedUser = _list.at(i); 

                if (!migratedHash.isEmpty()) {
                    dbHandler.updateUser(
                        mloginUser->getUserName(),
                        mloginUser->getUserFullName(),
                        mloginUser->getRole(),
                        mloginUser->getUserName(),
                        migratedHash
                    );
                }

                return true;
            } else {
                // DA8 FIX: Track failed login attempts and lock account if threshold exceeded
                int attempts = _failedLoginAttempts.value(userName, 0) + 1;
                _failedLoginAttempts.insert(userName, attempts);

                qWarning() << "Failed login attempt" << attempts << "of" << MAX_FAILED_ATTEMPTS << "for user:" << userName;

                // Lock account after MAX_FAILED_ATTEMPTS
                if (attempts >= MAX_FAILED_ATTEMPTS) {
                    _lockedAccounts.insert(userName, QDateTime::currentDateTime());
                    qWarning() << "Account locked due to multiple failed login attempts:"<< userName<< " duration_minutes="<<LOCKOUT_DURATION_MINUTES;
                }

                return false;
            }
        }
    }
    return false;
}

bool UserManagementHandler::isManufactuer(QString userName)
{
    UserHandler* m_userObj = nullptr;
    for(int i = 0 ; i < _list.count() ; i++)
    {
        if(_list.at(i)->getUserName() == userName)
        {
            m_userObj = _list.at(i);
            if(m_userObj->getRole() == "MANUFACTURER_ADMIN"){
                setCurrentRole("MANUFACTURER_ADMIN");
                return true;
            }
            else {
                return false;
            }
        }
    }
    return false;
}

bool UserManagementHandler::isAdmin(QString muserName)
{
    if(muserName == "")
        muserName = userName;
    UserHandler* m_userObj = nullptr;
    for(int i = 0 ; i < _list.count() ; i++)
    {
        if(_list.at(i)->getUserName() == muserName)
        {
            m_userObj = _list.at(i);
            if(m_userObj->getRole() == "ADMIN"){
                setFullName(m_userObj->getUserFullName());
                setAdmin(m_userObj->getUserName());
                setAdminFullName(m_userObj->getUserFullName());
                return true;
            }
            else {
                return false;
            }
        }
    }
    return false;
}

bool UserManagementHandler::isUser(QString muserName)
{
    if(muserName == "")
        muserName = userName;
    UserHandler* m_userObj = nullptr;
    for(int i = 0 ; i < _list.count() ; i++)
    {
        if(_list.at(i)->getUserName() == muserName)
        {
            m_userObj = _list.at(i);
            if(m_userObj->getRole() == "USER"){
                return true;
            }
            else {
                return false;
            }
        }
    }
    return false;
}


QStringList UserManagementHandler::getFieldAccess(QString userName)
{
    fieldList.clear();
    QStringList list;
    UserHandler* m_userObj = nullptr;
    for(int i = 0 ; i < _list.count() ; i++)
    {
        if(_list.at(i)->getUserName() == userName)
        {
            m_userObj = _list.at(i);
            list = m_userObj->getFielddAccessSpecifier();
        }
    }
    fieldList = list;
    return list;
}

bool UserManagementHandler::isFieldPresent(QString fieldName)
{
    fieldList.clear();
    if(getLoginUserRole()=="MANUFACTURER_ADMIN"){
        return true;
    }
    else {
        UserHandler* m_userObj = nullptr;
        for(int i = 0 ; i < _list.count() ; i++)
        {
            if(_list.at(i)->getUserName() == getCurrentUserName())
            {
                m_userObj = _list.at(i);
                fieldList = m_userObj->getFielddAccessSpecifier();
            }
        }
        if(fieldList.contains(fieldName)){
//            qDebug()<<"field name="<<fieldName;
//            qDebug()<<"is field present=true";
            return true;
        }
    }
   // qDebug()<<"is field present=false";
    return false;
}

bool UserManagementHandler::isFieldPresentinDefConfig(QString fieldName)
{
    QStringList list = dbHandler.getFieldAccesforUser(getLoginUser());
    if(list.contains(fieldName)){
        return true;
    }
    return false;
}

int UserManagementHandler::getAccesFieldCount()
{
    return getCurrentUserPtr()->getFielddAccessSpecifier().count();
}



void UserManagementHandler::removeConfigFromList(QString field)
{
    rpaConfList.removeDuplicates();
    int i = rpaConfList.indexOf(field);
    rpaConfList.removeAt(i);
}

bool UserManagementHandler::isEnableRPASetting(QString field)
{
    UserHandler* m_userObj = nullptr;
    for(int i = 0 ; i < _list.count() ; i++)
    {
        if(_list.at(i)->getUserName() == getLoginUser())
        {
            m_userObj = _list.at(i);
          //  qDebug()<<"user info:"<<m_userObj->getUserName();
            fieldList = m_userObj->getFielddAccessSpecifier();
        }
    }
    if(fieldList.contains(field)){
        return true;
    }
    return false;

}


void UserManagementHandler::addUserLog(QString flightId, QString projectName, QString missionName, QString logType, QString logData,QString userName)
{
    if(userName == "")
        userName = getCurrentUserPtr()->getUserName();
    dbHandler.addPilotLog(userName,flightId,projectName,missionName,logType,logData);

}

QList<QStringList>  UserManagementHandler::getAllUsersLog()
{
    QList<QStringList> logList = dbHandler.getAllLog();
    return logList;

}


QString UserManagementHandler::getLoginUserRole()
{
    return loginUserRole;
}

void UserManagementHandler::setLoginUserRole(QString role)
{
    loginUserRole = role;
}

QString UserManagementHandler::getLoginUser()
{
    return loginUser;
}

void UserManagementHandler::setLoginUser(QString user)
{
    loginUser = user;
}

QString UserManagementHandler::getPassword()
{
    return passHash;
}

void UserManagementHandler::setPassword(QString password)
{
    passHash = password;
}

QString UserManagementHandler::getCurrentRole()
{
    return currentRole;
}

void UserManagementHandler::setCurrentRole(QString role)
{
    currentRole = role;
}

void UserManagementHandler::setGCSLoginFlag(bool gcsFlag)
{
    m_gcsLoginFlag = gcsFlag;
}

bool UserManagementHandler::getGCSLoginFlag()
{
    return m_gcsLoginFlag;
}

int UserManagementHandler::getUserListCount(){
    m_userCount = 0;
    UserHandler* m_userObj = nullptr;
    if(_list.count()>0){
        for(int i = 0 ; i < _list.count() ; i++)
        {
            m_userObj = _list.at(i);
            if(m_userObj->getRole() == "USER"){
                m_userCount = m_userCount + 1;
            }
            else {
            }
        }
        return m_userCount;
    }
    return m_userCount;
}


bool UserManagementHandler::isUserExists(QString userName){

    UserHandler* m_userObj = nullptr;
    if(_list.count()>0){
        for(int i = 0 ; i < _list.count() ; i++)
        {
            m_userObj = _list.at(i);
            if(m_userObj->getUserName() == userName){
                return true;
                break;
            }
        }
        return false;
    }
    return false;
}

QString UserManagementHandler::getAdmin(){
    return m_admin;
}

QString UserManagementHandler::getAdminFullName(){
    return m_adminFullName;
}

void UserManagementHandler::setAdmin(QString admin){
    m_admin  = admin;
}
void UserManagementHandler::setAdminFullName(QString adminFullName){
    m_adminFullName = adminFullName;
}
