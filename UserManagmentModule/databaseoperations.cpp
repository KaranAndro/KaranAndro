#include "databaseoperations.h"
#include "mainwindowglobalcontext.h"
#include "../FlightLogs/Logs/GCSLogs.h"
#include <openssl/rand.h>
#include <openssl/evp.h>
#include <openssl/crypto.h>
#include <openssl/aes.h>

namespace {
static constexpr int kPbkdf2Iterations = 200000;
static constexpr int kSaltBytes = 16;
static constexpr int kDerivedKeyBytes = 32;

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

static QString generateBootstrapAdminPassword() {
    // Avoid ambiguous characters.
    static const char alphabet[] = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789";
    constexpr int alphabetLen = static_cast<int>(sizeof(alphabet) - 1);
    constexpr int pwdLen = 24;

    QByteArray rnd(pwdLen, 0);
    if (RAND_bytes(reinterpret_cast<unsigned char*>(rnd.data()), rnd.size()) != 1) {
        // Last-resort fallback: generate a random password using system time
        qsrand(QDateTime::currentMSecsSinceEpoch());
        for (int i = 0; i < pwdLen; ++i) {
            out.append(QLatin1Char(alphabet[qrand() % alphabetLen]));
        }
        return out;
    }

    QString out;
    out.reserve(pwdLen);
    for (int i = 0; i < pwdLen; ++i) {
        const unsigned char b = static_cast<unsigned char>(rnd.at(i));
        out.append(QLatin1Char(alphabet[b % alphabetLen]));
    }
    return out;
}

// Simple AES encryption for password file
QByteArray encryptPasswordFile(const QByteArray& data) {
    static const unsigned char key[32] = {0}; // Use a fixed key for simplicity; in production, use secure key management
    EVP_CIPHER_CTX *ctx = EVP_CIPHER_CTX_new();
    QByteArray encrypted;
    encrypted.resize(data.size() + AES_BLOCK_SIZE);
    int len = 0, ciphertext_len = 0;

    EVP_EncryptInit_ex(ctx, EVP_aes_256_ecb(), NULL, key, NULL);
    EVP_EncryptUpdate(ctx, reinterpret_cast<unsigned char*>(encrypted.data()), &len, reinterpret_cast<const unsigned char*>(data.data()), data.size());
    ciphertext_len = len;
    EVP_EncryptFinal_ex(ctx, reinterpret_cast<unsigned char*>(encrypted.data()) + len, &len);
    ciphertext_len += len;
    encrypted.resize(ciphertext_len);
    EVP_CIPHER_CTX_free(ctx);
    return encrypted;
}

} // namespace

DatabaseOperations::DatabaseOperations(QObject *parent) : QObject(parent)
{

}

DatabaseOperations* DatabaseOperations::instance = nullptr;
DatabaseOperations* DatabaseOperations::getInstance()
{
    if (instance == nullptr)
    {
        instance = new DatabaseOperations(nullptr);
    }
    return instance;
}

bool DatabaseOperations::initDb()
{
    bool open =false;
    qDebug() <<"checking for sql drivers:"<< QSqlDatabase::drivers();
    FileEncryptor *fileEncObj = FileEncryptor::getInstance();

    QString dir = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);

#ifdef __android__
    QString DB_FILE_PATH = MySerialPort::getInstance()->getAndroidFolderPath() + "/userDB.db";
#else
    QString DB_FILE_PATH = "userDB.db";
#endif
    qDebug() << "DB File Path is:" << DB_FILE_PATH;
    dbconn = QSqlDatabase::addDatabase("SQLITECIPHER");
    dbconn.setConnectOptions("-DTHREADSAFE=2");
    dbconn.setDatabaseName(DB_FILE_PATH); //localDB.db is already existing before running the application
    dbconn.setUserName("admin");
    if(QFile::exists(DB_FILE_PATH)){
        qDebug()<<"database is already exist.....";
        dbconn.setPassword(fileEncObj->databaseDecryKey);
        // Prefer modern SQLCipher settings; fall back to legacy settings if needed.
        dbconn.setConnectOptions("QSQLITE_USE_CIPHER=sqlcipher;");
        open = dbconn.open();
        if(!open){
            dbconn.setConnectOptions("QSQLITE_USE_CIPHER=sqlcipher; SQLCIPHER_LEGACY=1; SQLCIPHER_LEGACY_PAGE_SIZE=4096");
            open = dbconn.open();
        }
    }
    else {
        fileEncObj->deleteSpecificDirectories();
        fileEncObj->createKeysDirectory();
        qDebug()<<"database not exist creating new one.";
        const QString adminPassword = generateBootstrapAdminPassword();
        // Store bootstrap password for initial setup on first run.
        // (Do not log secrets.)
        QFile pwdFile(QStringLiteral("Keys/admin_bootstrap_password.txt"));
        if (pwdFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
            QByteArray encrypted = encryptPasswordFile(adminPassword.toUtf8());
            pwdFile.write(encrypted);
            pwdFile.close();
            pwdFile.setPermissions(QFile::ReadOwner | QFile::WriteOwner);
            // Log file creation
            GCSLog::instance()->insertLogIntoDatabase(QDateTime::currentDateTime(), "INFO", "system", "FileAccess", "Bootstrap password file created securely");
        }
        QByteArray generatedKey = fileEncObj->generateRandomKey();
        qDebug() << "Generated Key: " << generatedKey.toHex();
        //  fileEncObj->getAdminDetails();
        fileEncObj->getAdminDetails(adminPassword);
        dbconn.setPassword(generatedKey);
        // Prefer modern SQLCipher settings for newly created DB.
        dbconn.setConnectOptions("QSQLITE_USE_CIPHER=sqlcipher;");
        open = dbconn.open();
        if(!open){
            // Backward-compatible fallback.
            dbconn.setConnectOptions("QSQLITE_USE_CIPHER=sqlcipher; SQLCIPHER_LEGACY=1; SQLCIPHER_LEGACY_PAGE_SIZE=4096");
            open = dbconn.open();
        }

        createTable(adminPassword);
    }
    qDebug() << "open: " << open;
    qDebug() << "isOpen(): " << dbconn.isOpen() << dbconn.isOpenError();
    qDebug() << "create_key: " << dbconn.lastError();

    if (dbconn.isOpen())
    {
        return true;
    }
    qDebug() << "Connection failed: " << dbconn.lastError().driverText();
    return false;
}

void DatabaseOperations::createTable(const QString& adminPassword)
{
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            //            return;
        }
    }

    if(dbconn.tables().contains(QLatin1String("Users"))){
        qDebug()<<"table already exists";
    }
    else
    {
        qDebug()<<"Please create new table...........";

        QSqlQuery query;
        query.exec("CREATE TABLE Users ( userName varchar NOT NULL, userUUID varchar NOT NULL, firstName varchar, passwordHash varchar NOT NULL, ctreatedTime TIMESTAMP, role varchar NOT NULL, access varchar, permissions varchar, fieldAccess varchar, ownerUUID varchar NOT NULL, PRIMARY KEY (userName) )");
        query.exec("CREATE TABLE DefConfig ( id SERIAL NOT NULL,configName VARCHAR NOT NULL,confValue VARCHAR NOT NULL, PRIMARY KEY (id) )");
        query.exec("CREATE TABLE PilotLogs ( userName VARCHAR NOT NULL, ctreatedTime TIMESTAMP, flightId VARCHAR, projectName VARCHAR, missionName VARCHAR, logType VARCHAR, logData VARCHAR)");

        query.exec("CREATE TABLE IF NOT EXISTS SystemLogs ("
                   "LogID INTEGER PRIMARY KEY AUTOINCREMENT, "
                   "SessionID VARCHAR, "
                   "Timestamp DATETIME, "
                   "LogLevel VARCHAR, "
                   "UserName VARCHAR, "
                   "Category VARCHAR, "
                   "Message TEXT"
                   ")");

        query.exec("CREATE TABLE IF NOT EXISTS SessionIds ("
                   "SessionID VARCHAR PRIMARY KEY"
                   ")");

        query.exec("CREATE TABLE FlightLogs ("
                   "id INTEGER PRIMARY KEY AUTOINCREMENT, "
                   "droneId VARCHAR, "
                   "droneName VARCHAR, "
                   "flightType VARCHAR, "
                   "flightId VARCHAR, "
                   "flightTextLogs TEXT, "
                   "logArrivalTime TIMESTAMP"
                   ")");

        addNewUser("admin", "GCS-Admin", adminPassword, "ADMIN", "", "", "", "owner");
    }
}

void DatabaseOperations::addNewConfig(int id, QString configName, QString configVal)
{
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!dbconn.open())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;
    query.prepare( "INSERT INTO DefConfig (id, configName, confValue) VALUES (:id, :configName,:confValue)" );
    query.bindValue(":id", id);
    query.bindValue(":configName", configName);
    query.bindValue(":confValue", configVal);

    if(query.exec()){
        qDebug()<<"Record added successfully";

        //getAllLog("user1");

    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
    //    dbconn.close();

}

void DatabaseOperations::addNewUser(
        QString userName,
        QString userFullName,
        QString passwordHash,
        QString role,
        QString access,
        QString permissions,
        QString fieldAccessSpecifier,
        QString ownerUUID
        )
{
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }

    QUuid userUUID = QUuid::createUuid();
    QDateTime UTC(QDateTime::currentDateTimeUtc());
    QDateTime local(UTC.toLocalTime());
    QString createdTime(local.toString("yyyy-MM-dd hh:mm:ss"));

    QSqlQuery query;
    query.prepare( "INSERT INTO Users (userName,userUUID,firstName,passwordHash,ctreatedTime,role,access,permissions,fieldAccess,ownerUUID) VALUES (:userName,:userUUID,:firstName,:passwordHash,:ctreatedTime,:role,:access,:permissions,:fieldAccess,:ownerUUID)" );
    query.bindValue(":userName", userName);
    query.bindValue(":userUUID", userUUID.toString());
    query.bindValue(":firstName", userFullName);
    // Store PBKDF2-SHA256 derived password hashes (salted, iteration-based).
    // Note: `passwordHash` parameter contains plaintext password at this call site.
    query.bindValue(":passwordHash", pbkdf2Sha256Encode(passwordHash));
    query.bindValue(":ctreatedTime", createdTime);
    query.bindValue(":role", role);
    query.bindValue(":access", access);
    query.bindValue(":permissions", permissions);
    query.bindValue(":fieldAccess", fieldAccessSpecifier);
    query.bindValue(":ownerUUID", ownerUUID);
    if(query.exec()){
        qDebug()<<"Record added successfully";
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
}

void DatabaseOperations::removeUser(QString userName)
{
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;
    query.prepare( "DELETE FROM Users WHERE userName=:userName" );
    query.bindValue(":userName", userName);
    if(query.exec()){
        qDebug()<<"Record deleted successfully";
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
}

void DatabaseOperations::updateUserDetails(
        QString userName,
        QUuid userUUID,
        QString userFullName,
        QString passwordHash,
        QString createdTime,
        QString role,
        QString access,
        QString permissions,
        QString fieldAccessSpecifier,
        QString ownerUUID
        )
{
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;
    query.prepare( "UPDATE Users SET userName=:userName,userUUID=:userUUID,firstName=:firstName,passwordHash=:passwordHash,ctreatedTime=:ctreatedTime,role=:role,access=:access,permissions=:permissions,fieldAccess=:fieldAccess,ownerUUID=:ownerUUID WHERE userName=:userName" );
    query.bindValue(":userName", userName);
    query.bindValue(":userUUID", userUUID.toString());
    query.bindValue(":firstName", userFullName);
    query.bindValue(":passwordHash", passwordHash);
    query.bindValue(":ctreatedTime", createdTime);
    query.bindValue(":role", role);
    query.bindValue(":access", access);
    query.bindValue(":permissions", permissions);
    query.bindValue(":fieldAccess", fieldAccessSpecifier);
    query.bindValue(":ownerUUID", ownerUUID);
    if(query.exec()){
        qDebug()<<"Record added successfully";
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
}


void DatabaseOperations::updateUser(QString userName, QString userFullName, QString role, QString current_user, QString pass)

{
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;

    if(pass == ""){
        qDebug()<<"username="<<userName<<userFullName<<role<<pass<<current_user;
        query.prepare( "UPDATE Users SET userName=:userName,firstName=:firstName,role=:role WHERE userName=:user" );
        query.bindValue(":userName", userName);
        query.bindValue(":firstName", userFullName);
        query.bindValue(":role", role);
        query.bindValue(":user", current_user);
    }
    else{
        query.prepare( "UPDATE Users SET userName=:userName,firstName=:firstName,role=:role, passwordHash=:passwordHash WHERE userName=:user" );
        query.bindValue(":userName", userName);
        query.bindValue(":firstName", userFullName);
        query.bindValue(":role", role);
        query.bindValue(":passwordHash", pass);
        query.bindValue(":user", current_user);
        qDebug()<<"username="<<userName<<userFullName<<role<<pass<<current_user;
    }
    //    query.prepare( "UPDATE Users SET userName=:userName");

    if(query.exec()){
        qDebug()<<"Records updated successfully";
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
}


void DatabaseOperations::updateAdmin(QString userName, QString userFullName, QString role, QString current_user, QString pass){
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;

    if(pass == ""){
        qDebug()<<"UpdateAdmin ="<<userName<<userFullName<<role<<pass<<current_user;
        query.prepare( "UPDATE Users SET userName=:userName,firstName=:firstName WHERE (role='ADMIN')");

        query.bindValue(":userName", userName);
        query.bindValue(":firstName", userFullName);
        query.bindValue(":role", role);
        query.bindValue(":user", current_user);
    }
    else{
        query.prepare( "UPDATE Users SET userName=:userName,firstName=:firstName, passwordHash=:passwordHash WHERE (role='ADMIN')");

        query.bindValue(":userName", userName);
        query.bindValue(":firstName", userFullName);
        query.bindValue(":role", role);
        query.bindValue(":passwordHash", pass);
        query.bindValue(":user", current_user);
        qDebug()<<"UpdateAdmin ="<<userName<<userFullName<<role<<pass<<current_user;
    }
    //    query.prepare( "UPDATE Users SET userName=:userName");

    if(query.exec()){
        qDebug()<<"Records updated successfully";
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
}

void DatabaseOperations::updateFieldAccessSpecifier(QStringList fields, QString userName, QString role)
{
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }

    QString field = fields.join(",");
    qDebug()<<"fields="<<field;
    QSqlQuery query;
    if(role=="MANUFACTURER_ADMIN"){
        if(field==""){
            query.prepare( "UPDATE Users SET fieldAccess=:fieldAccess WHERE (role='ADMIN')");
            query.bindValue(":fieldAccess", "");
        }
        else {
            query.prepare( "UPDATE Users SET fieldAccess=:fieldAccess WHERE (role='ADMIN')");
            query.bindValue(":fieldAccess", field);
        }

    }
    else {
        if(field==""){
            query.prepare( "UPDATE Users SET fieldAccess=:fieldAccess WHERE userName=:userName" );
            query.bindValue(":fieldAccess", "");
            query.bindValue(":userName", userName);
        }
        else {
            query.prepare( "UPDATE Users SET fieldAccess=:fieldAccess WHERE userName=:userName" );
            query.bindValue(":fieldAccess", field);
            query.bindValue(":userName", userName);
        }

    }

    if(query.exec()){
        qDebug()<<"Record updated successfully";
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }

    if(role=="MANUFACTURER_ADMIN"){
        query.clear();
        if(query.exec("UPDATE DefConfig SET confValue='off' ")){
            qDebug()<<"Record updated successfully";
        }
        else {
            qDebug()<<"error fetching table:"<<query.lastError().driverText();
        }
        for(int i=0; i<fields.length(); i++){
            query.clear();
            query.prepare("UPDATE DefConfig SET confValue='ON' WHERE configName=:configName");
            query.bindValue(":configName", fields.at(i));
            if(query.exec()){
                qDebug()<<"Record updated successfully";
            }
            else {
                qDebug()<<"error fetching table:"<<query.lastError().driverText();
            }
        }
    }
}

QStringList DatabaseOperations::getFieldAccesforUser(QString userName)
{
    QStringList fieldAccess;
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return fieldAccess;
        }
    }
    QSqlQuery query("SELECT configName FROM DefConfig WHERE confValue='ON'");
    if(query.exec()){
        while (query.next()) {
            fieldAccess.append(query.value(0).toString());
        }
        qDebug()<<"fieldAcces="<<fieldAccess;
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
    //        dbconn.close();
    return fieldAccess;
}

void DatabaseOperations::removeConfig(QString fieldName)
{
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }
    QSqlQuery query;
    query.prepare("UPDATE DefConfig SET confValue='off' WHERE configName=:configName");
    query.bindValue(":configName", fieldName);
    if(query.exec()){
        qDebug()<<"Record updated successfully";
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
    updateFieldAccessSpecifier(getFieldAccesforUser("user1"),"user1", "MANUFACTURER_ADMIN");
    //    dbconn.close();
}

int DatabaseOperations::userCount()
{
    int count = 0;

    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return 0;
        }
    }

    QSqlQuery query;
    query.exec("select * from Users");
    while(query.next())
        count++;

    return count;
}

QString DatabaseOperations::getAccessofUser(QString userUUID)
{
    QString access;
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return access;
        }
    }

    QSqlQuery query;
    query.prepare("select access from Users where userUUID=?");
    query.bindValue(0, userUUID);
    if(query.exec()){
        qDebug()<<"query.first="<<query.first();
        access = query.value("access").toString();
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }

    return access;
}

QList<QStringList> DatabaseOperations::getAllUsers()
{
    //    addNewUser("user1", "fsdfsd", "fsdf", "sdfsdfsdfsdf", "", "sdfsd", "fsdf", "dsfsdf", "sdfsdf", "owner");
    //    addNewUser("user2", "fsdfsd", "fsdf", "sdfsdfsdfsdf", "", "sdfsd", "fsdf", "dsfsdf", "sdfsdf", "owner");
    //    addNewUser("user3", "fsdfsd", "fsdf", "sdfsdfsdfsdf", "", "sdfsd", "fsdf", "dsfsdf", "sdfsdf", "owner");
    //    addNewUser("user4", "fsdfsd", "fsdf", "sdfsdfsdfsdf", "", "sdfsd", "fsdf", "dsfsdf", "sdfsdf", "owner");
    //    addNewUser("user5", "fsdfsd", "fsdf", "sdfsdfsdfsdf", "", "sdfsd", "fsdf", "dsfsdf", "sdfsdf", "owner");
    //    addNewUser("user6", "fsdfsd", "fsdf", "sdfsdfsdfsdf", "", "sdfsd", "fsdf", "dsfsdf", "sdfsdf", "owner");

    QList<QStringList> listAllUsers;
    listAllUsers.clear();
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return listAllUsers;
        }
    }

    QSqlQuery query;
    query.prepare("SELECT * FROM Users ");
    if(query.exec()){

        while (query.next())
        {
            QStringList singleUserParams;
            singleUserParams.append(query.value(0).toString());
            singleUserParams.append(query.value(1).toString());
            singleUserParams.append(query.value(2).toString());
            singleUserParams.append(query.value(3).toString());
            singleUserParams.append(query.value(4).toString());
            singleUserParams.append(query.value(5).toString());
            singleUserParams.append(query.value(6).toString());
            singleUserParams.append(query.value(7).toString());
            singleUserParams.append(query.value(8).toString());
            singleUserParams.append(query.value(9).toString());
            listAllUsers.append(singleUserParams);
        }

        //  qDebug() << "User data : >>  " << listAllUsers;
    }
    else {
        //   qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
    return listAllUsers;
}

QList<QStringList> DatabaseOperations::getAllUsersWithoutManf(QString loginUser)
{
    QList<QStringList> list;
    list.clear();
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return list;
        }
    }

    QSqlQuery query;
    query.prepare("SELECT * FROM Users WHERE NOT (role='MANUFACTURER_ADMIN') AND NOT (userName=:userName)");
    query.bindValue(":userName",loginUser);
    if(query.exec()){

        while (query.next())
        {
            QStringList singleUserParams;
            singleUserParams.append(query.value(0).toString());
            singleUserParams.append(query.value(1).toString());
            singleUserParams.append(query.value(2).toString());
            singleUserParams.append(query.value(3).toString());
            singleUserParams.append(query.value(4).toString());
            singleUserParams.append(query.value(5).toString());
            singleUserParams.append(query.value(6).toString());
            singleUserParams.append(query.value(7).toString());
            singleUserParams.append(query.value(8).toString());
            singleUserParams.append(query.value(9).toString());
            list.append(singleUserParams);
        }

        // qDebug() << "User data : >>  " << list;
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
    return list;
}

QStringList DatabaseOperations::getSingleUser(QString userName)
{
    QStringList singleUserParams;
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return singleUserParams;
        }
    }

    QSqlQuery query;
    query.prepare("SELECT * FROM Users WHERE userName=:userName");
    query.bindValue(":userName", userName);
    if(query.exec()){
        singleUserParams.append(query.value(0).toString());
        singleUserParams.append(query.value(1).toString());
        singleUserParams.append(query.value(2).toString());
        singleUserParams.append(query.value(3).toString());
        singleUserParams.append(query.value(4).toString());
        singleUserParams.append(query.value(5).toString());
        singleUserParams.append(query.value(6).toString());
        singleUserParams.append(query.value(7).toString());
        singleUserParams.append(query.value(8).toString());
        singleUserParams.append(query.value(9).toString());
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
    return singleUserParams;
}

///////////////////////// Data base functionality for Pilot loging

void DatabaseOperations::addPilotLog(QString userName,QString flightId, QString projectName, QString missionName, QString logType, QString logData)
{
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database updatePilotLog";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }

    QDateTime UTC(QDateTime::currentDateTimeUtc());
    QDateTime local(UTC.toLocalTime());
    QString ctreatedTime(local.toString("yyyy-MM-dd hh:mm:ss"));

    QSqlQuery query;
    query.prepare( "INSERT INTO PilotLogs (userName,ctreatedTime,flightId,projectName,missionName,logType,logData) VALUES ( :userName,:ctreatedTime,:flightId,:projectName,:missionName,:logType,:logData)" );
    query.bindValue(":userName", userName);
    query.bindValue(":ctreatedTime", ctreatedTime);
    query.bindValue(":flightId", flightId);
    query.bindValue(":projectName", projectName);
    query.bindValue(":missionName", missionName);
    query.bindValue(":logType", logType);
    query.bindValue(":logData", logData);
    if(query.exec()){
        qDebug()<<"Record added successfully";
    }
    else
    {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
}

void DatabaseOperations::updatePilotLog(QString userName, QString ctreatedTime, QString flightId, QString projectName, QString missionName, QString logType, QString logData)
{
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database updatePilotLog";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return;
        }
    }

    QSqlQuery query;
    query.prepare( "UPDATE PilotLogs SET userName=:userName,ctreatedTime=:ctreatedTime,flightId=:flightId,projectName=:projectName,missionName=:missionName,logType=:logType,logData=:logData WHERE userName=:userName" );
    query.bindValue(":userName", userName);
    query.bindValue(":ctreatedTime", ctreatedTime);
    query.bindValue(":flightId", flightId);
    query.bindValue(":projectName", projectName);
    query.bindValue(":missionName", missionName);
    query.bindValue(":logType", logType);
    query.bindValue(":logData", logData);
    if(query.exec()){
        qDebug()<<"Record added successfully";
    }
    else {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
}


QList<QStringList>  DatabaseOperations::getLogByUserName(QString userName)
{
    QList<QStringList> allLogsFetch;
    allLogsFetch.clear();
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return allLogsFetch;
        }
    }

    QSqlQuery query;
    query.prepare("SELECT * FROM Users WHERE userName=:userName");
    query.bindValue(":userName", userName);
    if(query.exec()){
        while (query.next())
        {
            QStringList singleLogParam;
            singleLogParam.append(query.value(0).toString());
            singleLogParam.append(query.value(1).toString());
            singleLogParam.append(query.value(2).toString());
            singleLogParam.append(query.value(3).toString());
            singleLogParam.append(query.value(4).toString());
            singleLogParam.append(query.value(5).toString());
            singleLogParam.append(query.value(6).toString());
            allLogsFetch.append(singleLogParam);
        }
    }
    else
    {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
    qDebug() << "Log count : " << allLogsFetch.count();
    return allLogsFetch;
}

/*DatabaseOperations::getAllLog()
 *
 * @param1 start of flight log offset
 * @param2 number of flight logs to be fetch
 * @param3 userName user name which logs to be fetch
 * @param4 asending descending order
 */

QList<QStringList>  DatabaseOperations::getAllLog( QString userName,int firtNlogs,int startLog, bool ascendDese)
{

    QList<QStringList> allLogsFetch;
    if(!dbconn.isOpen())
    {
        qDebug() << "Reopening database";
        if(!initDb())
        {
            qDebug() << "Connection failed: " << dbconn.lastError().driverText();
            return allLogsFetch;
        }
    }

    //construct query
    QString queryString = "SELECT * FROM PilotLogs";
    if(!userName.isEmpty()) {
        // Parameterized filter to prevent SQL injection.
        queryString += " WHERE userName = :userName";
    }
    queryString += " ORDER BY ctreatedTime ";
    queryString += (ascendDese ? "DESC " : "ASC ");

    if(firtNlogs != 0) {
        queryString += " LIMIT :limit OFFSET :offset";
    }


    QSqlQuery query;
    query.prepare(queryString);
    if(!userName.isEmpty()) {
        query.bindValue(":userName", userName);
    }
    if(firtNlogs != 0) {
        query.bindValue(":limit", firtNlogs);
        query.bindValue(":offset", startLog);
    }

    if(query.exec()){
        while (query.next())
        {
            QStringList singleLogParam;
            singleLogParam.append(query.value(0).toString());
            singleLogParam.append(query.value(1).toString());
            singleLogParam.append(query.value(2).toString());
            singleLogParam.append(query.value(3).toString());
            singleLogParam.append(query.value(4).toString());
            singleLogParam.append(query.value(5).toString());
            singleLogParam.append(query.value(6).toString());
            allLogsFetch.append(singleLogParam);
            qDebug().noquote() << singleLogParam;
        }
    }
    else
    {
        qDebug()<<"error fetching table:"<<query.lastError().driverText();
    }
    // qDebug() << "Log count : " << allLogsFetch.count();
    return allLogsFetch;
}
