#ifndef FILEENCRYPTOR_H
#define FILEENCRYPTOR_H

#include <QObject>
#include <QByteArray>
#include <QQmlEngine>
#include <QString>
#include <QQuickItem>
#include <openssl/rand.h>
#include <openssl/evp.h>
#include <openssl/aes.h>
#include <QFile>
#include <qdir.h>


class FileEncryptor : public QObject
{
    Q_OBJECT

public:
    QByteArray databaseDecryKey;
    static FileEncryptor* getInstance();
    explicit FileEncryptor(QObject *parent = nullptr);
    ~FileEncryptor();
    static QObject *getInstance(QQmlEngine *engine, QJSEngine *scriptEngine) { Q_UNUSED(engine); Q_UNUSED(scriptEngine); return getInstance(); }

   // QByteArray passwordToAesKey(QString password);
    QByteArray passwordToAesKey(const QString& password, const QByteArray& salt = QByteArray("default_salt"));
    QByteArray generateRandomKey();
    Q_INVOKABLE bool getAdminDetails();
   bool getAdminDetails(const QString& adminPassword);
    bool saveKeyToFile(QString fileName, QByteArray encryptedKey);
    Q_INVOKABLE QByteArray decryptUserKey(QString userID, QString enteredPassword);
    Q_INVOKABLE QByteArray decryptEncryptedKey(QString userID, QString enteredPassword);
    Q_INVOKABLE QByteArray encryptFile(QByteArray plaintextData);
    Q_INVOKABLE QByteArray decryptFile(QByteArray ciphertextData);

    Q_INVOKABLE bool getUserDetails(QString userID, QString password);
    void createKeysDirectory();
    Q_INVOKABLE void deleteFile(QString userID);
    Q_INVOKABLE bool encryptKeyWithNewDetails(QString userID, QString password);
    Q_INVOKABLE bool renameFile(QString oldUserID, QString newUserID);
    void deleteSpecificDirectories();

private:
    QByteArray m_decryptedKey;
    static FileEncryptor* instance;
};

#endif // FILEENCRYPTOR_H
