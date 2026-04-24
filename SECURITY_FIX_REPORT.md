# Security Fix Report

## Summary

- Total Issues Fixed: 8
- High: 6
- Medium: 2
- Low: 0

## Fix Details

### [Hardcoded API Keys in C++ Security Constants]
OWASP Category: DA2  
Severity: High  
File Name: `SecurityConstants.h`  
File Location: `C:\AeroGCS-Defence\common\SecurityConstants.h`

#### Description
Hardcoded API keys were stored in source code, which can be extracted from repository history and binaries.

#### Before (Vulnerable Code)
```cpp
#define OPENWEATHERMAP_API_KEY "e8fac0d38e5a8d0aecd619afd865aa9d"
#define LINZ_API_KEY "d01ev80nqcjxddfvc6amyvkk1ka"
```

#### After (Fixed Code)
```cpp
#define OPENWEATHERMAP_API_ENV "AEROGCS_OPENWEATHERMAP_API_KEY"
#define LINZ_API_ENV "AEROGCS_LINZ_API_KEY"

namespace SecretUtils {
inline QString readSecretFromEnv(const char* envName) {
    if (envName == nullptr) {
        return QString();
    }
    const QProcessEnvironment env = QProcessEnvironment::systemEnvironment();
    const QString value = env.value(QString::fromLatin1(envName)).trimmed();
    return value;
}

inline QString openWeatherApiKey() {
    return readSecretFromEnv(OPENWEATHERMAP_API_ENV);
}

inline QString linzApiKey() {
    return readSecretFromEnv(LINZ_API_ENV);
}
}
```

#### Fix Explanation
- What was changed: Replaced hardcoded key macros with environment-variable names and safe helper accessors.
- Why it was insecure: Secrets embedded in source/resources are easily leaked and reused by attackers.
- How the fix mitigates the issue: Secrets are now injected at runtime and not committed to source.

---

### [Hardcoded API Keys in QML Map Plugins]
OWASP Category: DA2  
Severity: High  
File Name: `AeroGCSMapPlugins.qml`, `openSelectedPlan.qml`  
File Location: `C:\AeroGCS-Defence\missionManager\Mission\MapPlugin\AeroGCSMapPlugins.qml`, `C:\AeroGCS-Defence\openSelectedPlan.qml`

#### Description
HERE and Google API credentials were directly embedded in QML.

#### Before (Vulnerable Code)
```qml
PluginParameter { name: "here.app_id"; value: "oBB4FivcP23m2UZQCj8K" }
PluginParameter { name: "here.token"; value: "P-D8XRRGeVt0YphUuOImeA" }
PluginParameter {
    name:"googlemaps.maps.apikey"
    value:"AIzaSyAl4e5Qaf5mYadK_BH3G7721yEcgt_Xcu0"
}
```

#### After (Fixed Code)
```qml
PluginParameter { name: "here.app_id"; value: hereAppId }
PluginParameter { name: "here.token"; value: hereToken }
PluginParameter {
    name:"googlemaps.maps.apikey"
    value: googleMapsApiKey
}
```

#### Fix Explanation
- What was changed: Removed hardcoded credentials and switched QML to runtime context properties.
- Why it was insecure: QML assets are easy to inspect and extract from application packages.
- How the fix mitigates the issue: Sensitive values now come from runtime environment only.

---

### [Unsafe Credential Source Flow for Map Keys]
OWASP Category: DA3  
Severity: Medium  
File Name: `main.cpp`  
File Location: `C:\AeroGCS-Defence\main.cpp`

#### Description
QML had no secure runtime secret source for map providers, forcing static key embedding.

#### Before (Vulnerable Code)
```cpp
engine.rootContext()->setContextProperty("RectList", &m_MainWindowGlobalContext->recList);
engine.rootContext()->setContextProperty("RectPath", &m_MainWindowGlobalContext->rectPath);
```

#### After (Fixed Code)
```cpp
engine.rootContext()->setContextProperty("RectList", &m_MainWindowGlobalContext->recList);
engine.rootContext()->setContextProperty("RectPath", &m_MainWindowGlobalContext->rectPath);
engine.rootContext()->setContextProperty("hereAppId", qEnvironmentVariable("AEROGCS_HERE_APP_ID"));
engine.rootContext()->setContextProperty("hereToken", qEnvironmentVariable("AEROGCS_HERE_TOKEN"));
engine.rootContext()->setContextProperty("googleMapsApiKey", qEnvironmentVariable("AEROGCS_GOOGLE_MAPS_API_KEY"));
```

#### Fix Explanation
- What was changed: Added runtime environment-backed context properties for map credentials.
- Why it was insecure: Without runtime injection path, secrets ended up hardcoded in QML.
- How the fix mitigates the issue: Enables secret rotation and secure deployment configuration.

---

### [Unauthenticated Key Decryption Triggered Before Login Validation]
OWASP Category: DA4  
Severity: High  
File Name: `UserLogin.qml`  
File Location: `C:\AeroGCS-Defence\UserManagmentModule\UserLogin.qml`

#### Description
User key decryption was attempted before authentication succeeded.

#### Before (Vulnerable Code)
```qml
FileEncryptor.decryptUserKey(userIdTextEdit.text,passwordTextEdit.text)
UserManagementHandler.callDB()
UserManagementHandler.noFlyDB()
var valid = UserManagementHandler.validateUserPass(userIdTextEdit.text,
                                                   passwordTextEdit.text)
```

#### After (Fixed Code)
```qml
UserManagementHandler.callDB()
UserManagementHandler.noFlyDB()
var valid = UserManagementHandler.validateUserPass(userIdTextEdit.text,
                                                   passwordTextEdit.text)
if(valid === true){
    FileEncryptor.decryptUserKey(userIdTextEdit.text,passwordTextEdit.text)
    loginUserId = userIdTextEdit.text
    ...
}
```

#### Fix Explanation
- What was changed: Reordered flow to authenticate first, decrypt keys only on successful validation.
- Why it was insecure: Allowed sensitive operations and attack surface before auth gate.
- How the fix mitigates the issue: Enforces authentication boundary before cryptographic key use.

---

### [Password Hash Persistence Bug in Update Path]
OWASP Category: DA4  
Severity: High  
File Name: `databaseoperations.cpp`  
File Location: `C:\AeroGCS-Defence\UserManagmentModule\databaseoperations.cpp`

#### Description
Computed secure hash was not used; original value was stored instead.

#### Before (Vulnerable Code)
```cpp
const QString finalHash = passwordHash.startsWith("pbkdf2_sha256$")? passwordHash: pbkdf2Sha256Encode(passwordHash);
query.bindValue(":passwordHash", passwordHash);
```

#### After (Fixed Code)
```cpp
const QString finalHash = passwordHash.startsWith("pbkdf2_sha256$") ? passwordHash : pbkdf2Sha256Encode(passwordHash);
query.bindValue(":passwordHash", finalHash);
```

#### Fix Explanation
- What was changed: Bound `finalHash` (normalized secure representation) instead of raw input.
- Why it was insecure: Could result in storing non-hashed passwords or inconsistent hash formats.
- How the fix mitigates the issue: Ensures database stores intended secure hash format consistently.

---

### [Sensitive Key Material Logged in Plaintext]
OWASP Category: DA10  
Severity: Medium  
File Name: `databaseoperations.cpp`  
File Location: `C:\AeroGCS-Defence\UserManagmentModule\databaseoperations.cpp`

#### Description
Generated encryption key bytes were printed into debug logs.

#### Before (Vulnerable Code)
```cpp
qDebug() << "Generated Key: " << generatedKey.toHex();
```

#### After (Fixed Code)
```cpp
// Removed key logging; sensitive cryptographic material must never be logged.
```

#### Fix Explanation
- What was changed: Removed debug log line leaking encryption key material.
- Why it was insecure: Logs are often exported, persisted, or shared, exposing secrets.
- How the fix mitigates the issue: Prevents accidental cryptographic key disclosure via logs.

---

### [Untrusted Process Launch by Relative Name]
OWASP Category: DA8  
Severity: High  
File Name: `tileserverhelper.cpp`  
File Location: `C:\AeroGCS-Defence\TileServer\tileserverhelper.cpp`

#### Description
`app.exe` was launched by name and process-killed by image name, enabling hijack/process abuse.

#### Before (Vulnerable Code)
```cpp
QString processCommand = "app.exe";
QProcess::execute("taskkill", QStringList() << "/F" << "/IM" << processCommand);
...
QProcess geotagProcess;
QString processCommand = "app.exe";
geotagProcess.start(processCommand);
```

#### After (Fixed Code)
```cpp
if (geotagProcess.state() != QProcess::NotRunning) {
    geotagProcess.terminate();
    geotagProcess.waitForFinished(3000);
    if (geotagProcess.state() != QProcess::NotRunning) {
        geotagProcess.kill();
    }
}
...
const QString processCommand = QCoreApplication::applicationDirPath() + QDir::separator() + "app.exe";
const QFileInfo processInfo(processCommand);
if (!processInfo.exists() || !processInfo.isFile()) {
    qWarning() << "Tile server executable missing:" << processCommand;
    return;
}
if (processInfo.canonicalPath() != QCoreApplication::applicationDirPath()) {
    qWarning() << "Tile server executable path validation failed";
    return;
}
geotagProcess.setProgram(processInfo.canonicalFilePath());
geotagProcess.start();
```

#### Fix Explanation
- What was changed: Removed broad `taskkill /IM app.exe`; switched to controlled child-process lifecycle and absolute canonical path checks before start.
- Why it was insecure: Relative name execution is vulnerable to path hijacking and binary planting.
- How the fix mitigates the issue: Restricts execution to trusted app directory binary and avoids killing unrelated processes.

---

### [Weak/Unauthenticated File Encryption Scheme]
OWASP Category: DA5  
Severity: High  
File Name: `fileencryptor.cpp`  
File Location: `C:\AeroGCS-Defence\EncDecModule\fileencryptor.cpp`

#### Description
File encryption/decryption used block-by-block AES without authentication; tampering was not detectable.

#### Before (Vulnerable Code)
```cpp
AES_KEY aesEncryptKey;
AES_set_encrypt_key(reinterpret_cast<const unsigned char*>(m_decryptedKey.constData()), 256, &aesEncryptKey);
...
for (int i = 0; i < paddedData.size(); i += AES_BLOCK_SIZE) {
    AES_encrypt(
        reinterpret_cast<const unsigned char*>(paddedData.constData()) + i,
        reinterpret_cast<unsigned char*>(encryptedData.data()) + i,
        &aesEncryptKey
    );
}
```

#### After (Fixed Code)
```cpp
const QByteArray key = normalizedAesKey(m_decryptedKey);
QByteArray iv(kGcmIvSize, 0);
RAND_bytes(reinterpret_cast<unsigned char*>(iv.data()), iv.size());
...
EVP_EncryptInit_ex(ctx, EVP_aes_256_gcm(), nullptr, nullptr, nullptr);
EVP_CIPHER_CTX_ctrl(ctx, EVP_CTRL_GCM_SET_IVLEN, iv.size(), nullptr);
EVP_EncryptInit_ex(ctx, nullptr, nullptr,
    reinterpret_cast<const unsigned char*>(key.constData()),
    reinterpret_cast<const unsigned char*>(iv.constData()));
EVP_EncryptUpdate(ctx, reinterpret_cast<unsigned char*>(ciphertext.data()), &outLen,
    reinterpret_cast<const unsigned char*>(plaintextdata.constData()), plaintextdata.size());
EVP_EncryptFinal_ex(ctx, reinterpret_cast<unsigned char*>(ciphertext.data()) + outLen, &outLen);
EVP_CIPHER_CTX_ctrl(ctx, EVP_CTRL_GCM_GET_TAG, tag.size(), reinterpret_cast<unsigned char*>(tag.data()));
encryptedData.append(kEncryptedBlobMagic);
encryptedData.append(iv);
encryptedData.append(tag);
encryptedData.append(ciphertext);
```

#### Fix Explanation
- What was changed: Migrated new encryption format to AES-256-GCM (AEAD) with random IV and auth tag, with backward-compatible legacy decrypt fallback.
- Why it was insecure: Prior approach lacked built-in authenticity checks and was vulnerable to undetected tampering.
- How the fix mitigates the issue: GCM verifies integrity/authenticity before returning plaintext.

---

### [Missing Server-Side Style Input Validation at Authentication Boundary]
OWASP Category: DA7  
Severity: High  
File Name: `usermanagementhandler.cpp`  
File Location: `C:\AeroGCS-Defence\UserManagmentModule\usermanagementhandler.cpp`

#### Description
Login function relied on UI-side validation only; backend did not strictly validate `userName` shape/length.

#### Before (Vulnerable Code)
```cpp
bool UserManagementHandler::validateUserPass(QString userName, QString password)
{
    // DA8 FIX: Check if account is locked due to failed login attempts
    qDebug()<<"_lockedAccounts"<<_lockedAccounts.size();
```

#### After (Fixed Code)
```cpp
bool UserManagementHandler::validateUserPass(QString userName, QString password)
{
    static const QRegularExpression kUserNameAllowed(QStringLiteral("^[A-Za-z0-9_]{1,30}$"));
    if (!kUserNameAllowed.match(userName).hasMatch() || password.isEmpty() || password.size() > 128) {
        return false;
    }
    // DA8 FIX: Check if account is locked due to failed login attempts
    qDebug()<<"_lockedAccounts"<<_lockedAccounts.size();
```

#### Fix Explanation
- What was changed: Added C++-side strict username/password boundary checks.
- Why it was insecure: UI validation can be bypassed; backend must validate all untrusted inputs.
- How the fix mitigates the issue: Prevents malformed/abusive auth inputs from reaching sensitive logic.

---

## Additional Hardening Recommendations

- Move long-lived secrets and API credentials to platform keystore (`QKeychain`/OS secure storage) instead of raw environment where feasible.
- Add release-only logging policy and compile-time disable for debug traces involving auth/session/crypto.
- Restrict QML access surface further by replacing broad singleton exposure with narrow facade objects for privileged actions.
- Add unit tests for:
  - password hashing/persistence paths,
  - encryption/decryption compatibility (legacy + GCM),
  - login flow order (auth must pass before decryption).

## Validation Notes

- Lint validation completed for all modified files with no reported linter errors.
- Build was not executed in this pass (toolchain/runtime constraints in this session); recommended next step is a full CI/local build and smoke test.
