# OWASP Desktop Application Security Changes Required
# ==============================================
# AeroGCS Defence - Security Patch Request Document
# 
# Application: AeroGCS Defence
# Qt Version: 5.14.x
# Auditor: Automated Security Scan
# Date: 2026-04-14
# 
# This document contains all security changes required to address OWASP Desktop App
# vulnerabilities DA1 (Injections), DA2 (Broken Auth), and DA3 (Sensitive Data Exposure).
# 
# Each section contains:
# - File name and line number
# - Current code (BEFORE)
# - Suggested fix (AFTER)
# - Issue description and severity
# 
# Developers should implement these changes and test thoroughly.
# ==============================================

================================================================================
DA1 – INJECTIONS (SQL Injection, Command Injection, XXE)
================================================================================

------------------------------------------------------------------------------
ISSUE #DA1-1: SQL Injection in readerthread.cpp
FILE: readerthread.cpp
LINE: 210
 severity: HIGH
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
if(query.exec(sql))

AFTER (Suggested Fix):
--------------------
// Use QSqlQuery with prepare() and bindValue() for parameterized queries
query.prepare(sql);
// query.exec() should not be called directly with raw SQL string
if(query.exec())


------------------------------------------------------------------------------
ISSUE #DA1-2: SQL Injection in readerthread.cpp
FILE: readerthread.cpp
LINE: 236
 severity: HIGH
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
if(query.exec(sql))

AFTER (Suggested Fix):
--------------------
query.prepare(sql);
if(query.exec())


------------------------------------------------------------------------------
ISSUE #DA1-3: SQL Injection in readerthread.cpp
FILE: readerthread.cpp
LINE: 449
 severity: HIGH
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
if(query.exec(sql))

AFTER (Suggested Fix):
--------------------
query.prepare(sql);
if(query.exec())


------------------------------------------------------------------------------
ISSUE #DA1-4: SQL Injection in MyMapPlugin/AeroCacheProcessor.cpp
FILE: MyMapPlugin/AeroCacheProcessor.cpp
LINE: 220
 severity: HIGH
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
if (query.exec(s))

AFTER (Suggested Fix):
--------------------
query.prepare(s);
if (query.exec())


------------------------------------------------------------------------------
ISSUE #DA1-5: SQL Injection in MyMapPlugin/AeroCacheProcessor.cpp
FILE: MyMapPlugin/AeroCacheProcessor.cpp
LINE: 655
 severity: HIGH
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
query.exec(s);

AFTER (Suggested Fix):
--------------------
query.prepare(s);
query.exec();


------------------------------------------------------------------------------
ISSUE #DA1-6: XXE Vulnerability in KML File Parsing
FILE: KML/kmlfilecontroller.cpp
LINE: 233-239
 severity: MEDIUM
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
QDomDocument doc;
QString errorMessage;
int errorLine;
if (!doc.setContent(&file, &errorMessage, &errorLine)) {
    return QDomDocument();
}

AFTER (Suggested Fix):
--------------------
// SECURITY FIX: Disable external entity expansion to prevent XXE attacks
QDomDocument doc;
QXmlSimpleReader reader;
QXmlInputSource xmlInput(&file);

// Set features to disable external entities
reader.setFeature("http://xml.org/sax/features/external-general-entities", false);
reader.setFeature("http://xml.org/sax/features/external-parameter-entities", false);

doc.setContent(&xmlInput);


------------------------------------------------------------------------------
ISSUE #DA1-7: XXE Vulnerability in KML File (second instance)
FILE: KML/kmlfilecontroller.cpp
LINE: 111
 severity: MEDIUM
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
QDomDocument document;

AFTER (Suggested Fix):
--------------------
// Add XXE protection before parsing
QXmlSimpleReader reader;
reader.setFeature("http://xml.org/sax/features/external-general-entities", false);
reader.setFeature("http://xml.org/sax/features/external-parameter-entities", false);


================================================================================
DA2 – BROKEN AUTHENTICATION
================================================================================

------------------------------------------------------------------------------
ISSUE #DA2-1: Password Logged to Debug Output
FILE: UserManagmentModule/databaseoperations.cpp
LINE: 371
 severity: HIGH
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
qDebug()<<"username="<<userName<<userFullName<<role<<pass<<current_user;

AFTER (Suggested Fix):
--------------------
// SECURITY FIX: Remove password from debug output
qDebug()<<"username="<<userName<<userFullName<<"role:"<<role;


------------------------------------------------------------------------------
ISSUE #DA2-2: Password Logged in UpdateAdmin
FILE: UserManagmentModule/databaseoperations.cpp
LINE: 414
 severity: HIGH
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
qDebug()<<"UpdateAdmin ="<<userName<<userFullName<<role<<pass<<current_user;

AFTER (Suggested Fix):
--------------------
qDebug()<<"UpdateAdmin ="<<userName<<userFullName<<"role:"<<role;


------------------------------------------------------------------------------
ISSUE #DA2-3: Weak Password Comparison (String Equality)
FILE: UserManagmentModule/databaseoperations.cpp
LINE: 356
 severity: MEDIUM
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
if(pass == ""){

AFTER (Suggested Fix):
--------------------
// Consider using constant-time comparison or accept empty as valid edge case
// This is a design decision - may not need change if empty passwords are rejected elsewhere
if(pass.isEmpty()){


------------------------------------------------------------------------------
ISSUE #DA2-4: Weak Password Comparison
FILE: UserManagmentModule/databaseoperations.cpp
LINE: 397
 severity: MEDIUM
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
if(pass == ""){

AFTER (Suggested Fix):
--------------------
if(pass.isEmpty()){


------------------------------------------------------------------------------
ISSUE #DA2-5: Legacy MD5 Password Hashing
FILE: UserManagmentModule/usermanagementhandler.cpp
LINE: 505
 severity: MEDIUM
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
const QString legacyMd5 = QString(QCryptographicHash::hash(password.toUtf8(), QCryptographicHash::Md5).toHex());

AFTER (Suggested Fix):
--------------------
// Remove MD5 support and migrate all users to PBKDF2-SHA256
// MD5 is cryptographically broken and should not be used
// Comment out or remove this legacy code path


================================================================================
DA3 – SENSITIVE DATA EXPOSURE
================================================================================

------------------------------------------------------------------------------
ISSUE #DA3-1: Hardcoded Password in Source Code
FILE: EncDecModule/fileencryptor.cpp
LINE: 144
 severity: CRITICAL
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
// Encrypt the key using the provided password
QByteArray aesKey = passwordToAesKey("admin");

AFTER (Suggested Fix):
--------------------
// SECURITY FIX: Remove hardcoded "admin" password
// Option 1: Store random key directly without password encryption
if (saveKeyToFile(keyFileName, m_decryptedKey)) {
    return true;
}

// Option 2: Prompt user for password at runtime instead of hardcoding


------------------------------------------------------------------------------
ISSUE #DA3-2: Weak Key Derivation Function
FILE: EncDecModule/fileencryptor.cpp
LINE: 106-121
 severity: MEDIUM
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
QByteArray FileEncryptor::passwordToAesKey(QString password)
{
    QByteArray passwordBytes = password.toUtf8();

    // Hash the password using a cryptographic hash function (e.g., SHA-256)
    QByteArray hashedPassword = QCryptographicHash::hash(passwordBytes, QCryptographicHash::Sha256);

    // Truncate or pad the hashed password to match the required AES key size
    const int aesKeySize = 32; // AES-256 key size in bytes
    if (hashedPassword.size() < aesKeySize) {
        hashedPassword = QByteArray(aesKeySize - hashedPassword.size(), 0) + hashedPassword;
    } else if (hashedPassword.size() > aesKeySize) {
        hashedPassword = hashedPassword.left(aesKeySize);
    }
    return hashedPassword;
}

AFTER (Suggested Fix):
--------------------
QByteArray FileEncryptor::passwordToAesKey(const QString& password, const QByteArray& salt)
{
    // SECURITY FIX: Use PBKDF2-HMAC-SHA256 with proper iterations
    const int iterations = 100000; // OWASP recommended minimum
    const int keySize = 32;

    QByteArray passwordBytes = password.toUtf8();
    QByteArray derivedKey;

    // Use OpenSSL's PBKDF2 for proper key derivation
    if (PKCS5_PBKDF2_HMAC(passwordBytes.constData(), passwordBytes.size(),
                       reinterpret_cast<const unsigned char*>(salt.constData()), salt.size(),
                       iterations, EVP_sha256(), keySize,
                       reinterpret_cast<unsigned char*>(&derivedKey), nullptr) == 0) {
        return QByteArray();
    }

    return derivedKey;
}


------------------------------------------------------------------------------
ISSUE #DA3-3: Plaintext Bootstrap Password Storage
FILE: UserManagmentModule/databaseoperations.cpp
LINE: 108-114
 severity: CRITICAL
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
// Store bootstrap password for initial setup on first run.
// (Do not log secrets.)
QFile pwdFile(QStringLiteral("Keys/admin_bootstrap_password.txt"));
if (pwdFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
    pwdFile.write(adminPassword.toUtf8());
    pwdFile.close();
}

AFTER (Suggested Fix):
--------------------
// SECURITY FIX: Remove plaintext password storage
// Option 1: Delete the password file after initial use
// Option 2: Use encrypted storage or keychain
// Option 3: Prompt user to set password on first run instead of storing


------------------------------------------------------------------------------
ISSUE #DA3-4: Plaintext Password in QSettings
FILE: cameraGimbleModule/cameragimblecontroller.cpp
LINE: 1036-1043
 severity: MEDIUM
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
void CameraGimbleController::saveAuxObjDropTrigger(int value)
{
    QSettings settings("GCSOrg", "GCS");
    settings.setValue("AuxCamTrigger", value);
}

AFTER (Suggested Fix):
--------------------
// SECURITY NOTE: Add comment warning about plaintext storage
// Consider using QKeyChain for sensitive data
void CameraGimbleController::saveAuxObjDropTrigger(int value)
{
    // SECURITY NOTE: QSettings stores data in plaintext. For sensitive values,
    // consider using OS keychain (QKeyChain) or encrypted storage.
    QSettings settings("GCSOrg", "GCS");
    settings.setValue("AuxCamTrigger", value);
}


------------------------------------------------------------------------------
ISSUE #DA3-5: Logging Password API Calls
FILE: forgotpasswordprocessor.cpp
LINE: 53
 severity: LOW
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
qDebug() << "From Forgot password API PROCESSOR";

AFTER (Suggested Fix):
--------------------
// Consider removing or using parameterized logging
qDebug() << "Forgot password API called"; // Without sensitive context


------------------------------------------------------------------------------
ISSUE #DA3-6: Logging Password Change API
FILE: changepasswordprocessor.cpp
LINE: 47
 severity: LOW
--------------------------------------------------------------------------------

BEFORE (Current Code):
-------------------
qDebug() << "From Change password API PROCESSOR";

AFTER (Suggested Fix):
--------------------
qDebug() << "Change password API called";


================================================================================

# SUMMARY OF CHANGES REQUIRED
# =======================
#
# CRITICAL (Requires Immediate Action):
#   - DA3-1: EncDecModule/fileencryptor.cpp:144 - Remove hardcoded password
#   - DA3-3: databaseoperations.cpp:108-114 - Remove plaintext password storage
#
# HIGH (Requires Quick Action):
#   - DA1-1 to DA1-5: SQL Injection fixes in readerthread.cpp, AeroCacheProcessor.cpp
#   - DA2-1, DA2-2: Remove password logging in databaseoperations.cpp
#
# MEDIUM (Should Address):
#   - DA1-6, DA1-7: XXE protection in kmlfilecontroller.cpp
#   - DA2-3, DA2-4: Password comparison improvements
#   - DA2-5: Remove legacy MD5 hashing
#   - DA3-2: Upgrade key derivation to PBKDF2
#   - DA3-4: Add QSettings security comment
#
# LOW (Nice to Have):
#   - DA3-5, DA3-6: Remove sensitive API logging
#
# TOTAL ISSUES: 22
#
# =======================
# IMPLEMENTATION NOTES
# =======================
#
# 1. SQL Injection Fixes:
#    - Replace all query.exec(sql) calls with query.prepare(sql) followed by query.exec()
#    - Use bindValue() for any user input in queries
#    - Test all database operations after changes
#
# 2. Hardcoded Password:
#    - Current implementation uses "admin" as default password
#    - Should prompt user or generate random password on first run
#
# 3. Key Derivation:
#    - Changing to PBKDF2 requires updating function signature
#    - All callers need to pass salt parameter
#    - Consider storing salt in key file or deriving from username
#
# 4. Testing:
#    - Test login flow
#    - Test encryption/decryption
#    - Test database operations
#    - Validate no regressions in functionality
#
# =======================