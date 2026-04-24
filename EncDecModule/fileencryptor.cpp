#include "fileencryptor.h"
#include <QFile>
#include <QQmlEngine>
#include <QCryptographicHash>
#include <openssl/rand.h>
#include <openssl/evp.h>
#include <openssl/aes.h>
#include "mainwindowglobalcontext.h"
#include "GCSStyleControl/GlobalStyle/styleglobalsconsts.h"
#include <QTextStream>
#include <QSettings>
#include <QMessageBox>
#include "SecurityConstants.h"

FileEncryptor* FileEncryptor::instance = nullptr;

namespace {
QByteArray deriveLegacyAesKey(const QString& password)
{
    QByteArray hashedPassword = QCryptographicHash::hash(password.toUtf8(), QCryptographicHash::Sha256);
    const int aesKeySize = 32;
    if (hashedPassword.size() < aesKeySize) {
        hashedPassword = QByteArray(aesKeySize - hashedPassword.size(), 0) + hashedPassword;
    } else if (hashedPassword.size() > aesKeySize) {
        hashedPassword = hashedPassword.left(aesKeySize);
    } 
    return hashedPassword;
}

QByteArray decryptUserKeyWithAesKey(const QByteArray& encryptedKey, const QByteArray& aesKey)
{
    if (aesKey.size() != 32 || encryptedKey.isEmpty() || (encryptedKey.size() % AES_BLOCK_SIZE) != 0) {
        return QByteArray();
    }

    AES_KEY aesDecryptKey;
    if (AES_set_decrypt_key(reinterpret_cast<const unsigned char*>(aesKey.constData()), 256, &aesDecryptKey) != 0) {
        return QByteArray();
    }

    QByteArray decryptedKey(encryptedKey.size(), 0);
    for (int i = 0; i < encryptedKey.size(); i += AES_BLOCK_SIZE) {
        AES_decrypt(
            reinterpret_cast<const unsigned char*>(encryptedKey.constData()) + i,
            reinterpret_cast<unsigned char*>(decryptedKey.data()) + i,
            &aesDecryptKey
        );
    }

    int padding = static_cast<unsigned char>(decryptedKey.at(decryptedKey.size() - 1));
    if (padding < 1 || padding > AES_BLOCK_SIZE || padding > decryptedKey.size()) {
        return QByteArray();
    }

    for (int i = decryptedKey.size() - padding; i < decryptedKey.size(); ++i) {
        if (static_cast<unsigned char>(decryptedKey.at(i)) != static_cast<unsigned char>(padding)) {
            return QByteArray();
        }
    }

    decryptedKey.resize(decryptedKey.size() - padding);
    return decryptedKey;
}

QByteArray deriveSaltedAesKeyForUser(const QString& password, const QString& userID)
{
    const QByteArray userSalt = userID.toUtf8();
    if (!userSalt.isEmpty()) {
        return FileEncryptor::getInstance()->passwordToAesKey(password, userSalt);
    }
    return FileEncryptor::getInstance()->passwordToAesKey(password);
}
}

FileEncryptor::FileEncryptor(QObject *parent) : QObject(parent)
{
    // createKeysDirectory();
}

FileEncryptor::~FileEncryptor()
{
    // Destructor implementation
}

FileEncryptor* FileEncryptor::getInstance()
{
    if (instance == nullptr)
    {
        instance = new FileEncryptor(nullptr);
    }
    return instance;
}

void FileEncryptor::createKeysDirectory()
{
#ifdef __android__
    QString aergcsLogs = MySerialPort::getInstance()->getAndroidFolderPath() + "/Logs";
    if(QDir(Keys).exists())
    {
        return;
    }
    else
    {
        QDir().mkdir(Keys);
        if((QDir(Keys).exists()))
        {
        }
    }
#else
    if(QDir("Keys").exists())
    {
        return;
    }
    else
    {
        QDir().mkdir("Keys");

        if((QDir("Keys").exists()))
        {
            //qDebug() << "root WorkSpace created at " << QDir("Keys").absolutePath();
        }
    }
#endif
}

void FileEncryptor::deleteSpecificDirectories() {
#ifdef __android__
    QString basePath = MySerialPort::getInstance()->getAndroidFolderPath() + "/Logs/";
    QString dbFilePath = MySerialPort::getInstance()->getAndroidFolderPath() + "/noflyzoneDB.db";
#else
    QString basePath = "";  // For non-Android, assume relative path
    QString dbFilePath = "noflyzoneDB.db";  // Path to the database file
#endif

    QStringList directories = { "Keys", "AeroGCSWorkspace", "Flight_Log" };

    for (const QString& dirName : directories) {
        QString fullPath = basePath + dirName;
        QDir dir(fullPath);
        if (dir.exists()) {
            if (dir.removeRecursively()) {
                qDebug() << "Directory deleted at" << dir.absolutePath();
            } else {
                qDebug() << "Failed to delete directory at" << dir.absolutePath();
            }
        } else {
            qDebug() << "Directory does not exist at" << dir.absolutePath();
        }
    }

    // Logic to delete the noflyzoneDB.db file
    QFile dbFile(dbFilePath);
    if (dbFile.exists()) {
        if (dbFile.remove()) {
            qDebug() << "Database file deleted at" << dbFilePath;
        } else {
            qDebug() << "Failed to delete database file at" << dbFilePath;
        }
    } else {
        qDebug() << "Database file does not exist at" << dbFilePath;
    }
}


QByteArray FileEncryptor::passwordToAesKey(const QString& password, const QByteArray& salt)
{
    const int iterations = 200000;
    QByteArray out(32, 0);
    const QByteArray pw = password.toUtf8();
    int ok = PKCS5_PBKDF2_HMAC(
        pw.constData(), pw.size(),
        reinterpret_cast<const unsigned char*>(salt.constData()), salt.size(),
        iterations, EVP_sha256(), out.size(),
        reinterpret_cast<unsigned char*>(out.data()));
    return ok == 1 ? out : QByteArray();
}


QByteArray FileEncryptor::generateRandomKey()
{
    QByteArray randomKey(EVP_MAX_BLOCK_LENGTH, 0);
    RAND_bytes(reinterpret_cast<unsigned char*>(randomKey.data()), randomKey.size());
    m_decryptedKey = randomKey;
    return randomKey;
}

bool FileEncryptor::getAdminDetails() {
    QString userID = ADMIN_VAL;
    QString keyFileName = "Keys/"+ userID + "_key.dat";
    QFile keyFile(keyFileName); 

    if (!keyFile.exists()) {
        // Add padding to the key before encryption
        int padding = AES_BLOCK_SIZE - (m_decryptedKey.size() % AES_BLOCK_SIZE);
        QByteArray paddedrandomKey = m_decryptedKey;
        paddedrandomKey.append(padding, static_cast<char>(padding));
        // Encrypt the key using the provided password
        QByteArray aesKey = deriveSaltedAesKeyForUser(userID, userID);
        AES_KEY aesEncryptKey;
        if (AES_set_encrypt_key(reinterpret_cast<const unsigned char*>(aesKey.constData()), 256, &aesEncryptKey) != 0) {
            return false;  // Error setting encryption key
        }
        QByteArray encryptedKey(paddedrandomKey.size(), 0);
        for (int i = 0; i < paddedrandomKey.size(); i += AES_BLOCK_SIZE) {
            AES_encrypt(
                reinterpret_cast<const unsigned char*>(paddedrandomKey.constData()) + i,
                reinterpret_cast<unsigned char*>(encryptedKey.data()) + i,
                &aesEncryptKey
                );
        } 

        if (saveKeyToFile(keyFileName, encryptedKey)) {
            return true;
        } else {
            return false;
        }
    } else {
        return false;
    } 
}



bool FileEncryptor::getAdminDetails(const QString& adminPassword) {
    if (adminPassword.isEmpty()) {
        return false;
    }

    // Check if the key file for the user exists
    const QString userID = QStringLiteral(ADMIN_VAL);
    const QString keyFileName = QStringLiteral("Keys/") + userID + QStringLiteral("_key.dat");
    QFile keyFile(keyFileName);

    if (keyFile.exists()) {
        return false;
    }

    // Add padding to the key before encryption
    const int padding = AES_BLOCK_SIZE - (m_decryptedKey.size() % AES_BLOCK_SIZE);
    QByteArray paddedrandomKey = m_decryptedKey;
    paddedrandomKey.append(padding, static_cast<char>(padding));

    // Encrypt the key using the provided password
    const QByteArray aesKey = deriveSaltedAesKeyForUser(adminPassword, userID);

    AES_KEY aesEncryptKey;
    if (AES_set_encrypt_key(reinterpret_cast<const unsigned char*>(aesKey.constData()), 256, &aesEncryptKey) != 0) {
        return false;  // Error setting encryption key
    }

    QByteArray encryptedKey(paddedrandomKey.size(), 0);

    for (int i = 0; i < paddedrandomKey.size(); i += AES_BLOCK_SIZE) {
        AES_encrypt(
            reinterpret_cast<const unsigned char*>(paddedrandomKey.constData()) + i,
            reinterpret_cast<unsigned char*>(encryptedKey.data()) + i,
            &aesEncryptKey
        );
    }

    // Save the encrypted key to the user's key file
    return saveKeyToFile(keyFileName, encryptedKey);
}


bool FileEncryptor::saveKeyToFile(QString fileName, QByteArray encryptedKey) {
    QFile keyFile(fileName);

    if (keyFile.open(QIODevice::WriteOnly)) {
        keyFile.write(encryptedKey);
        keyFile.close();
        return true;
    }
    return false;
}

QByteArray FileEncryptor::decryptEncryptedKey(QString userID, QString enteredPassword) {
    // Construct the filename based on the userID
    QString keyFileName = "Keys/"+ userID + "_key.dat";

    // Retrieve the encrypted key from the user's key file
    QFile keyFile(keyFileName);
    if (keyFile.open(QIODevice::ReadOnly)) {
        QByteArray encryptedKey = keyFile.readAll();
        keyFile.close();
        // Try deterministic per-user salt first, then older defaults for backward compatibility.
        QByteArray decryptedKey = decryptUserKeyWithAesKey(encryptedKey, deriveSaltedAesKeyForUser(enteredPassword, userID));
        if (decryptedKey.isEmpty()) {
            decryptedKey = decryptUserKeyWithAesKey(encryptedKey, passwordToAesKey(enteredPassword));
        }
        if (decryptedKey.isEmpty()) {
            decryptedKey = decryptUserKeyWithAesKey(encryptedKey, deriveLegacyAesKey(enteredPassword));
        }
        if (decryptedKey.isEmpty()) {
            return QByteArray();
        }

        // The decrypted key
        m_decryptedKey = decryptedKey;
        return m_decryptedKey;
    }
    return QByteArray();
}

QByteArray FileEncryptor::decryptUserKey(QString userID, QString enteredPassword) {
    // Construct the filename based on the userID
    QString keyFileName = "Keys/"+ userID + "_key.dat";

    // Retrieve the encrypted key from the user's key file
    QFile keyFile(keyFileName);
    if (keyFile.open(QIODevice::ReadOnly)) {
        QByteArray encryptedKey = keyFile.readAll();
        keyFile.close();
        // Try deterministic per-user salt first, then older defaults for backward compatibility.
        QByteArray decryptedKey = decryptUserKeyWithAesKey(encryptedKey, deriveSaltedAesKeyForUser(enteredPassword, userID));
        if (decryptedKey.isEmpty()) {
            decryptedKey = decryptUserKeyWithAesKey(encryptedKey, passwordToAesKey(enteredPassword));
        }
        if (decryptedKey.isEmpty()) {
            decryptedKey = decryptUserKeyWithAesKey(encryptedKey, deriveLegacyAesKey(enteredPassword));
        }
        if (decryptedKey.isEmpty()) {
            return QByteArray();
        }
        // The decrypted key
        databaseDecryKey = decryptedKey;
        return databaseDecryKey;
    }
    return QByteArray();
}


bool FileEncryptor::getUserDetails(QString userID, QString password) {
    // Check if the key file for the user exists
    QString keyFileName = "Keys/"+ userID + "_key.dat";
    QFile keyFile(keyFileName);

    if (!keyFile.exists()) {
        // Add padding to the key before encryption
        int padding = AES_BLOCK_SIZE - (m_decryptedKey.size() % AES_BLOCK_SIZE);
        QByteArray paddedDecryptedKey = m_decryptedKey;
        paddedDecryptedKey.append(padding, static_cast<char>(padding));

        // Encrypt the key using the provided password
        QByteArray aesKey = deriveSaltedAesKeyForUser(password, userID);

        AES_KEY aesEncryptKey;
        if (AES_set_encrypt_key(reinterpret_cast<const unsigned char*>(aesKey.constData()), 256, &aesEncryptKey) != 0) {
            return false;  // Error setting encryption key
        }

        QByteArray encryptedKey(paddedDecryptedKey.size(), 0);

        for (int i = 0; i < paddedDecryptedKey.size(); i += AES_BLOCK_SIZE) {
            AES_encrypt(
                reinterpret_cast<const unsigned char*>(paddedDecryptedKey.constData()) + i,
                reinterpret_cast<unsigned char*>(encryptedKey.data()) + i,
                &aesEncryptKey
                );
        }

        // Save the encrypted key to the user's key file
        if (saveKeyToFile(keyFileName, encryptedKey)) {
            return true;
        } else {
            return false;
        }
    } else {
        return false;
    }
}

bool FileEncryptor::encryptKeyWithNewDetails(QString userID, QString password) {
    // Check if the key file for the user exists
    QString keyFileName = "Keys/" + userID + "_key.dat";
    QFile keyFile(keyFileName);

    if (keyFile.exists()) {
        // Open the file for reading and writing
        if (keyFile.open(QIODevice::ReadWrite)) {
            // Clear the existing content
            keyFile.resize(0);
            // Add padding to the key before encryption
            int padding = AES_BLOCK_SIZE - (m_decryptedKey.size() % AES_BLOCK_SIZE);
            QByteArray paddedDecryKey = m_decryptedKey;
            paddedDecryKey.append(padding, static_cast<char>(padding));
            // Encrypt the key using the provided password
            QByteArray aesKey = deriveSaltedAesKeyForUser(password, userID);

            AES_KEY aesEncryptKey;
            if (AES_set_encrypt_key(reinterpret_cast<const unsigned char*>(aesKey.constData()), 256, &aesEncryptKey) != 0) {
                return false;  // Error setting encryption key
            }

            QByteArray encryptedKey(paddedDecryKey.size(), 0);

            for (int i = 0; i < paddedDecryKey.size(); i += AES_BLOCK_SIZE) {
                AES_encrypt(
                    reinterpret_cast<const unsigned char*>(paddedDecryKey.constData()) + i,
                    reinterpret_cast<unsigned char*>(encryptedKey.data()) + i,
                    &aesEncryptKey
                    );
            }
            // Save the encrypted key to the user's key file
            QDataStream out(&keyFile);
            if (out.writeRawData(encryptedKey.constData(), encryptedKey.size()) == -1) {
                return false;
            }

            keyFile.close();
            return true;
        } else {
            return false;
        }
    } else {
        return true;
    }
}

void FileEncryptor::deleteFile(QString userID) {
    // Construct the filename based on the userID
    QString keyFileName = "Keys/" + userID + "_key.dat";
    // Attempt to delete the file
    QFile file(keyFileName);
    if (file.remove()) {
    } else {
        //QMessageBox::warning(nullptr, "Error", "Error deleting file: " + file.errorString());
    }
}

bool FileEncryptor::renameFile(QString oldUserID, QString newUserID) {
    // Construct the old and new filenames based on the userIDs
    QString oldKeyFileName = "Keys/" + oldUserID + "_key.dat";
    QString newKeyFileName = "Keys/" + newUserID + "_key.dat";
    // Check if the old file exists
    if (QFile::exists(oldKeyFileName)) {
        // Attempt to rename the file
        QFile file(oldKeyFileName);  // Declare QFile object
        if (file.rename(newKeyFileName)) {
            return true;
        } else {
            QMessageBox::warning(nullptr, "Error", "Error renaming file: " + file.errorString());
        }
    } else {
        QMessageBox::warning(nullptr, "Error", "File not found: " + oldKeyFileName);
    }

    return false;  // Return false in case of any errors or if the file doesn't exist
}



QByteArray FileEncryptor::encryptFile(QByteArray plaintextdata) {

    if (!m_decryptedKey.isEmpty()) {
        AES_KEY aesEncryptKey;
        if (AES_set_encrypt_key(reinterpret_cast<const unsigned char*>(m_decryptedKey.constData()), 256, &aesEncryptKey) != 0) {
            return QByteArray();  // Error setting encryption key
        }

        int padding = AES_BLOCK_SIZE - (plaintextdata.size() % AES_BLOCK_SIZE);
        QByteArray paddedData = plaintextdata;
        paddedData.append(padding, static_cast<char>(padding));
        QByteArray encryptedData(paddedData.size(), 0);

        for (int i = 0; i < paddedData.size(); i += AES_BLOCK_SIZE) {
            AES_encrypt(
                reinterpret_cast<const unsigned char*>(paddedData.constData()) + i,
                reinterpret_cast<unsigned char*>(encryptedData.data()) + i,
                &aesEncryptKey
                );
        }
        return encryptedData;

    }
    else{
        return QByteArray();  // Encryption not performed
    }
}

QByteArray FileEncryptor::decryptFile(QByteArray ciphertextData) {
    if (!m_decryptedKey.isEmpty()) {
        AES_KEY aesDecryptKey;
        if (AES_set_decrypt_key(reinterpret_cast<const unsigned char*>(m_decryptedKey.constData()), 256, &aesDecryptKey) != 0) {
            return QByteArray();  // Error setting decryption key
        }

        QByteArray decryptedData(ciphertextData.size(), 0);

        for (int i = 0; i < ciphertextData.size(); i += AES_BLOCK_SIZE) {
            AES_decrypt(
                reinterpret_cast<const unsigned char*>(ciphertextData.constData()) + i,
                reinterpret_cast<unsigned char*>(decryptedData.data()) + i,
                &aesDecryptKey
                );
        }

        // Verify and remove padding
        int padding = decryptedData.at(decryptedData.size() - 1);
        if (padding >= 1 && padding <= AES_BLOCK_SIZE) {
            decryptedData.resize(decryptedData.size() - padding);
        } else {
            return QByteArray();  // Invalid padding
        }
        return decryptedData;
    }
    else{
        return QByteArray();  // Decryption not performed
    }
}

 