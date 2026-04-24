# OWASP Remediation Plan (Targeted Scope)

Date: 2026-04-17  
Project: AeroGCS Defence  
Scope requested:  
1) JSON parse/schema validation rollout  
2) Integrity checks on downloads + API rate limiting

## File-wise Changes with Line Numbers and Before/After

Note: line numbers below refer to the **current file versions**.

---

### 1) `Weather/weatherforcast.h`
- **Line(s):** 19, 87-88  
- **Change Type:** API rate limiting support fields
- **Before:**
```cpp
#include <QGeoPositionInfoSource>
...
QNetworkAccessManager *manager;
QNetworkRequest request;
```
- **After:**
```cpp
#include <QGeoPositionInfoSource>
#include <QElapsedTimer>
...
QNetworkAccessManager *manager;
QNetworkRequest request;
QElapsedTimer _weatherRateLimiter;
QElapsedTimer _cityRateLimiter;
```

### 2) `Weather/weatherforcast.cpp`
- **Line(s):** 22-24, 94-97, 162-164, 195-198, 221-224  
- **Change Type:** JSON parse validation + API rate limiting
- **Before:**
```cpp
QJsonDocument jsonResponse = QJsonDocument::fromJson(bytes);
...
QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8());
```
- **After:**
```cpp
static const qint64 kWeatherMinIntervalMs = 1500;
if (_weatherRateLimiter.isValid() && _weatherRateLimiter.elapsed() < kWeatherMinIntervalMs) { return; }

QJsonParseError parseError;
QJsonDocument jsonResponse = QJsonDocument::fromJson(bytes, &parseError);
if (parseError.error != QJsonParseError::NoError) { return; }
```

### 3) `MyMapPlugin/AeroGeoCodingProcessor.h`
- **Line(s):** 7, 32  
- **Change Type:** Geocoding rate limiter state
- **Before:**
```cpp
#include <QtLocation/QGeoCodeReply>
...
QByteArray m_userAgent;
```
- **After:**
```cpp
#include <QtLocation/QGeoCodeReply>
#include <QElapsedTimer>
...
QByteArray m_userAgent;
QElapsedTimer m_rateLimiter;
```

### 4) `MyMapPlugin/AeroGeoCodingProcessor.cpp`
- **Line(s):** 45, 62-68, 101-107  
- **Change Type:** Geocode/reverse-geocode API throttling
- **Before:**
```cpp
QGeoCodeReply *AeroGeoCodingProcessor::geocode(...)
{
    QNetworkRequest request;
```
- **After:**
```cpp
static const qint64 kGeoCodingMinIntervalMs = 1000;
if (m_rateLimiter.isValid() && m_rateLimiter.elapsed() < kGeoCodingMinIntervalMs) {
    AeroGeoCodeResponse *rateLimitedReply = new AeroGeoCodeResponse(nullptr);
    rateLimitedReply->setError(QGeoCodeReply::CombinationError, QStringLiteral("Geocode request rate limited"));
    return rateLimitedReply;
}
m_rateLimiter.restart();
```

### 5) `MyMapPlugin/AeroGeoCodeResponse.cpp`
- **Line(s):** 115, 150-153  
- **Change Type:** Safe null-reply handling + JSON parse/schema guard
- **Before:**
```cpp
connect(m_reply, &QNetworkReply::finished, this, &AeroGeoCodeResponse::networkReplyFinished);
QJsonDocument document = QJsonDocument::fromJson(m_reply->readAll());
```
- **After:**
```cpp
if (m_reply) {
    connect(m_reply, &QNetworkReply::finished, this, &AeroGeoCodeResponse::networkReplyFinished);
}
QJsonParseError parseError;
QJsonDocument document = QJsonDocument::fromJson(m_reply->readAll(), &parseError);
if (parseError.error != QJsonParseError::NoError || !document.isObject()) {
    setError(QGeoCodeReply::ParseError, QStringLiteral("Invalid geocode JSON response"));
    return;
}
```

### 6) `MyMapPlugin/AeroMapTileResponse.cpp`
- **Line(s):** 2, 32-37, 42  
- **Change Type:** Download integrity check (SHA-256)
- **Before:**
```cpp
setMapImageData(reply->readAll());
setFinished(true);
```
- **After:**
```cpp
const QByteArray payload = reply->readAll();
const QByteArray expectedSha256 = reply->rawHeader("X-Content-SHA256").trimmed().toLower();
if (!expectedSha256.isEmpty()) {
    const QByteArray actualSha256 = QCryptographicHash::hash(payload, QCryptographicHash::Sha256).toHex().toLower();
    if (actualSha256 != expectedSha256) {
        setError(QGeoTiledMapReply::CommunicationError, QStringLiteral("Tile integrity check failed"));
        return;
    }
}
setMapImageData(payload);
```

### 7) `TileServer/tileserverhelper.h`
- **Line(s):** 15, 25  
- **Change Type:** Rate limiter state
- **Before:**
```cpp
#include <QNetworkReply>
...
QTimer *delayStart;
```
- **After:**
```cpp
#include <QNetworkReply>
#include <QElapsedTimer>
...
QTimer *delayStart;
QElapsedTimer _updateApiRateLimiter;
```

### 8) `TileServer/tileserverhelper.cpp`
- **Line(s):** 9, 67-72  
- **Change Type:** Tile update API throttling
- **Before:**
```cpp
void TileServerHelper::makeApiCall()
{
    QUrl targateUlr(QUrl("http://127.0.0.1:5000/update"));
```
- **After:**
```cpp
static const qint64 kUpdateApiMinIntervalMs = 2000;
if (_updateApiRateLimiter.isValid() && _updateApiRateLimiter.elapsed() < kUpdateApiMinIntervalMs) {
    qWarning() << "Tile server update API rate limited";
    return;
}
_updateApiRateLimiter.restart();
```

### 9) `forgotpasswordprocessor.cpp`
- **Line(s):** 42  
- **Change Type:** JSON parse validation
- **Before:**
```cpp
QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8());
QJsonObject jsonObjResponse = jsonResponse.object();
```
- **After:**
```cpp
QJsonParseError parseError;
QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8(), &parseError);
if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) {
    qWarning() << "ForgotPasswordProcessor JSON parse error:" << parseError.errorString();
    return;
}
```

### 10) `changepasswordprocessor.cpp`
- **Line(s):** 51  
- **Change Type:** JSON parse validation
- **Before:**
```cpp
QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8());
```
- **After:**
```cpp
QJsonParseError parseError;
QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8(), &parseError);
if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) {
    qWarning() << "ChangePasswordProcessor JSON parse error:" << parseError.errorString();
    return;
}
```

### 11) `uploadlogfileprocessor.cpp`
- **Line(s):** 30  
- **Change Type:** JSON parse validation
- **Before:**
```cpp
QJsonDocument jsonResponse = QJsonDocument::fromJson(strReply.toUtf8());
```
- **After:**
```cpp
QJsonParseError parseError;
QJsonDocument jsonResponse = QJsonDocument::fromJson(strReply.toUtf8(), &parseError);
if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) {
    qWarning() << "uploadLogFileProcessor JSON parse error:" << parseError.errorString();
    return;
}
```

### 12) `addcustomerprocessor.cpp`
- **Line(s):** 40  
- **Change Type:** JSON parse validation
- **Before:**
```cpp
QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8());
```
- **After:**
```cpp
QJsonParseError parseError;
QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8(), &parseError);
if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) {
    qWarning() << "addCustomerProcessor JSON parse error:" << parseError.errorString();
    return;
}
```

### 13) `userprofileprocessor.cpp`
- **Line(s):** 31, 36  
- **Change Type:** JSON parse + schema validation
- **Before:**
```cpp
QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8());
QJsonObject jsonObject = jsonResponse.object();
m_emailId = jsonObject.value("user").toObject().value("username").toString();
```
- **After:**
```cpp
QJsonParseError parseError;
QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8(), &parseError);
if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) { return; }
QJsonObject jsonObject = jsonResponse.object();
if (!jsonObject.contains("user") || !jsonObject.value("user").isObject()) { return; }
const QJsonObject userObject = jsonObject.value("user").toObject();
```

### 14) `cameraGimbleModule/cameragimblecontroller.cpp`
- **Line(s):** 36, 43  
- **Change Type:** JSON parse + required-key schema validation
- **Before:**
```cpp
QJsonDocument jsonResponse = QJsonDocument::fromJson(strReply.toUtf8());
QJsonObject jsonObjResponse = jsonResponse.object();
```
- **After:**
```cpp
QJsonParseError parseError;
QJsonDocument jsonResponse = QJsonDocument::fromJson(strReply.toUtf8(), &parseError);
if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) { ... return; }
QJsonObject jsonObjResponse = jsonResponse.object();
if (!jsonObjResponse.contains(jsonKeyStreamKey) || !jsonObjResponse.contains(jsonKeyStreamURI)) { ... return; }
```

### 15) `missionManager/filehandler.cpp`
- **Line(s):** 184-187  
- **Change Type:** JSON parse validation
- **Before:**
```cpp
QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData);
```
- **After:**
```cpp
QJsonParseError parseError;
QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData, &parseError);
if (parseError.error != QJsonParseError::NoError) {
    return false;
}
```

## Remaining work to complete full rollout

### JSON rollout remaining
- Apply the same parse/schema pattern to all remaining unchecked call sites reported by repository scan (for example additional API processors and settings-related JSON handlers).
- Introduce a centralized JSON validation utility for consistent behavior and reduced maintenance.

### Integrity/rate-limiting remaining
- Add digest/signature verification to any other external download channel that has trusted expected hash/signature metadata.
- Move rate-limit intervals to a centralized security config and make them environment-tunable.
- Add telemetry counters for rejected packets and digest mismatches.

## Expected OWASP impact

- **DA4 (Deserialization):** improved from weak toward partial (malformed JSON handling now enforced in key flows).
- **DA8 (Anti-automation):** improved through request throttling in weather/geocode/update APIs.
- **DA9 (Untrusted assets):** improved with tile payload integrity verification capability.

## Notes

- This update intentionally does **not** modify other OWASP tracks (auth, crypto migration, secret management, TLS policy) to respect requested scope.

---

## Addendum (2026-04-20) - Fresh OWASP Improvement Opportunities

This section is appended without modifying previous content.

### Current high-impact gaps observed

- **TLS trust weakening still present**
  - File: `MyMapPlugin/Providers/GoogleMapProvider.cpp`
  - Finding: `conf.setPeerVerifyMode(QSslSocket::VerifyNone);`
  - OWASP impact: DA9, DA7
  - Recommended change: enforce default/strict peer verification and remove `VerifyNone`.

- **External link still HTTP**
  - File: `GCSInfoAboutSec.qml`
  - Finding: `Qt.openUrlExternally("http://aerogcs.com")`
  - OWASP impact: DA9
  - Recommended change: switch to `https://aerogcs.com` if endpoint supports TLS.

- **Sensitive data in logs**
  - File: `UserManagmentModule/databaseoperations.cpp`
  - Findings:
    - `qDebug()<<"username="<<userName<<userFullName<<role<<pass<<current_user;`
    - `qDebug()<<"UpdateAdmin ="<<userName<<userFullName<<role<<pass<<current_user;`
  - OWASP impact: DA2, DA3, DA10
  - Recommended change: remove `pass` from all logs and sanitize auth-related logging.

- **Legacy MD5 authentication fallback**
  - File: `UserManagmentModule/usermanagementhandler.cpp`
  - Finding: `QCryptographicHash::Md5`
  - OWASP impact: DA2, DA7
  - Recommended change: remove MD5 path; keep PBKDF2-only verification and migrate legacy users.

- **Hardcoded admin-derived encryption path**
  - File: `EncDecModule/fileencryptor.cpp`
  - Finding: `passwordToAesKey("admin")`
  - OWASP impact: DA3, DA7, DA10
  - Recommended change: remove hardcoded credential path; use per-user secret or OS-protected key material.

- **Plaintext bootstrap password file**
  - File: `UserManagmentModule/databaseoperations.cpp`
  - Finding: `Keys/admin_bootstrap_password.txt`
  - OWASP impact: DA3, DA10
  - Recommended change: avoid plaintext bootstrap storage; prefer one-time setup flow or keychain-backed secret.

### DA4 rollout still pending in some files

JSON parse validation is improved in many modules, but several paths still use `QJsonDocument::fromJson(...)` without explicit parse-error handling in current code, especially:

- `RPAConf/settingshandler.cpp` (multiple call sites)
- `LiveTracking/livetracker.cpp`
- `NoFlyZone/noflyzonedatabase.cpp`

Recommended change: apply the same `QJsonParseError` + schema checks pattern to these paths.

### Localhost HTTP notes

The following are localhost/internal service endpoints and may remain HTTP based on deployment architecture:

- `MyMapPlugin/AeroMapTileLoader.cpp` -> `http://localhost:5000/tile`
- `MyMapPlugin/AeroMapEngineController.h` -> `http://localhost:5000/tile/{z}/{x}/{y}.png`
- `TileServer/tileserverhelper.cpp` -> `http://127.0.0.1:5000/update`

OWASP note: these are lower risk than internet endpoints, but if local threat model is strict, move to local TLS or authenticated IPC.

### Prioritized next changes (recommended order)

1. Remove `VerifyNone` in Google map provider (DA9/DA7).
2. Remove password-bearing logs + plaintext bootstrap password file (DA2/DA3/DA10).
3. Remove legacy MD5 fallback and hardcoded `"admin"` crypto path (DA2/DA7/DA3).
4. Complete remaining DA4 JSON parse/schema validation rollout.
5. Switch user-facing HTTP external links to HTTPS where available.

---

## Addendum (2026-04-20) - Implemented Changes (Before/After Code)

### 1) TLS Verification Hardening
- **File:** `MyMapPlugin/Providers/GoogleMapProvider.cpp`
- **Before:**
```cpp
QSslConfiguration conf = qheader.sslConfiguration();
conf.setPeerVerifyMode(QSslSocket::VerifyNone);
qheader.setSslConfiguration(conf);
```
- **After:**
```cpp
const QString url = QStringLiteral("https://maps.google.com/maps/api/js?v=3.2&sensor=false");
qheader.setUrl(QUrl(url));
```

### 2) External HTTP Link to HTTPS
- **File:** `GCSInfoAboutSec.qml`
- **Before:**
```qml
Qt.openUrlExternally("http://aerogcs.com")
```
- **After:**
```qml
Qt.openUrlExternally("https://aerogcs.com")
```

### 3) Sensitive Password Logging Removed
- **File:** `UserManagmentModule/databaseoperations.cpp`
- **Before:**
```cpp
qDebug()<<"username="<<userName<<userFullName<<role<<pass<<current_user;
qDebug()<<"UpdateAdmin ="<<userName<<userFullName<<role<<pass<<current_user;
```
- **After:**
```cpp
qDebug()<<"username="<<userName<<userFullName<<"role:"<<role;
qDebug()<<"UpdateAdmin ="<<userName<<userFullName<<"role:"<<role;
```

### 4) Plaintext Bootstrap Password File Removed
- **File:** `UserManagmentModule/databaseoperations.cpp`
- **Before:**
```cpp
QFile pwdFile(QStringLiteral("Keys/admin_bootstrap_password.txt"));
if (pwdFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
    pwdFile.write(adminPassword.toUtf8());
    pwdFile.close();
}
```
- **After:**
```cpp
// SECURITY: avoid persisting bootstrap password in plaintext files.
```

### 5) DA4 JSON Validation Added - Settings Report
- **File:** `RPAConf/settingshandler.cpp`
- **Before:**
```cpp
QJsonDocument doc = QJsonDocument::fromJson(jsonReportFile.readAll());
```
- **After:**
```cpp
QJsonParseError reportParseError{};
QJsonDocument doc = QJsonDocument::fromJson(jsonReportFile.readAll(), &reportParseError);
if (doc.isNull() || !doc.isObject()) {
    qWarning() << "Error loading report JSON:" << reportParseError.errorString() << "@" << reportParseError.offset;
    return;
}
```

### 6) DA4 JSON Validation Added - Map JSON Loads
- **File:** `RPAConf/settingshandler.cpp`
- **Before:**
```cpp
QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData);
```
- **After:**
```cpp
QJsonParseError mapLoadParseError{};
QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonData, &mapLoadParseError);
if (jsonDocument.isNull()) {
    qWarning() << "Error loading map settings JSON:" << mapLoadParseError.errorString() << "@" << mapLoadParseError.offset;
    return false;
}
```

### 7) DA4 JSON Validation Added - Live Tracking API
- **File:** `LiveTracking/livetracker.cpp`
- **Before:**
```cpp
QJsonDocument jsonResponse = QJsonDocument::fromJson(strReply.toUtf8());
QJsonObject jsonObjResponse = jsonResponse.object();
```
- **After:**
```cpp
QJsonParseError parseError{};
QJsonDocument jsonResponse = QJsonDocument::fromJson(strReply.toUtf8(), &parseError);
if (jsonResponse.isNull() || !jsonResponse.isObject()) {
    qWarning() << "LiveTracker JSON parse error:" << parseError.errorString() << "@" << parseError.offset;
    reply->deleteLater();
    return;
}
QJsonObject jsonObjResponse = jsonResponse.object();
```

### 8) DA4 JSON Validation Added - No-Fly Zone Polygons
- **File:** `NoFlyZone/noflyzonedatabase.cpp`
- **Before:**
```cpp
QJsonDocument doc = QJsonDocument::fromJson(polygonPointsStr.toUtf8());
if (doc.isArray())
```
- **After:**
```cpp
QJsonParseError parseError{};
QJsonDocument doc = QJsonDocument::fromJson(polygonPointsStr.toUtf8(), &parseError);
if (doc.isNull()) {
    qWarning() << "NoFlyZone polygon JSON parse error:" << parseError.errorString() << "@" << parseError.offset;
} else if (doc.isArray())
```

---

## Addendum (2026-04-21) - Login/Signup OWASP Improvements (Proposed)

This section is appended without modifying previous content.

### Scope
- Login flow: `UserManagmentModule/UserLogin.qml` + `UserManagmentModule/usermanagementhandler.cpp`
- Signup/User creation flow: `UserManagmentModule/AddNewUser.qml` + `UserManagmentModule/databaseoperations.cpp`
- Credential/key handling: `EncDecModule/fileencryptor.cpp`

### 1) Remove legacy MD5 login fallback (DA2, DA7)
- **File name:** `usermanagementhandler.cpp`
- **File location:** `UserManagmentModule/usermanagementhandler.cpp`
- **Line number(s):** around `523-535` in current file
- **Before:**
```cpp
if (storedHash.startsWith(QLatin1String("pbkdf2_sha256$"))) {
    verified = verifyPbkdf2Sha256(password, storedHash);
} else if (isLegacyMd5Hex(storedHash)) {
    const QString legacyMd5 = QString(QCryptographicHash::hash(password.toUtf8(), QCryptographicHash::Md5).toHex());
    verified = (storedHash == legacyMd5);
    if (verified) {
        migratedHash = pbkdf2Sha256Encode(password);
    }
} else {
    return false;
}
```
- **After (proposed):**
```cpp
if (storedHash.startsWith(QLatin1String("pbkdf2_sha256$"))) {
    verified = verifyPbkdf2Sha256(password, storedHash);
} else {
    // Reject legacy/non-compliant hashes.
    return false;
}
```
- **What changed code performs:**
  - Ensures only PBKDF2-SHA256 hashes are accepted during login.
  - Removes weak MD5 compatibility path that can reduce password security.
  - Aligns authentication behavior with OWASP strong-credential storage expectations.

### 2) Enforce stronger signup password policy in UI (DA2)
- **File name:** `AddNewUser.qml`
- **File location:** `UserManagmentModule/AddNewUser.qml`
- **Line number(s):** around `572-605` (new user add flow)
- **Before:**
```qml
if(passwordTextEdit.text === reEnterPassTextEdit.text){
    UserManagementHandler.addNewUser(userIdTextEdit.text,
                                     userNameTextEdit.text,
                                     passwordTextEdit.text,
                                     "USER",
                                     "","","","owner")
}
```
- **After (proposed):**
```qml
var pwd = passwordTextEdit.text
var strongPwd = pwd.length >= 12
        && /[A-Z]/.test(pwd)
        && /[a-z]/.test(pwd)
        && /[0-9]/.test(pwd)
        && /[^A-Za-z0-9]/.test(pwd)
        

if (!strongPwd) {
    invalidUser.messageDescription = "Password must be 12+ chars with upper/lower/digit/special."
    invalidUser.show()
    return
}

if (passwordTextEdit.text === reEnterPassTextEdit.text) {
    UserManagementHandler.addNewUser(...)
}
```
- **What changed code performs:**
  - Blocks weak passwords at signup before account creation.
  - Reduces brute-force/credential-stuffing success probability.
  - Supports DA2 requirements for robust password controls.

### 3) Restrict password character validator in login/signup UI (DA2, DA10)
- **File name:** `UserLogin.qml`, `AddNewUser.qml`
- **File location:** `UserManagmentModule/UserLogin.qml`, `UserManagmentModule/AddNewUser.qml`
- **Line number(s):**
  - `UserLogin.qml` around `191`
  - `AddNewUser.qml` around `336`, `418`
- **Before:**
```qml
validator: RegExpValidator { regExp: /[0-9A-Za-z_' ']+/ }
onTextChanged:text = text.replace(/\s+/g,'')
```
- **After (proposed):**
```qml
// Allow full password charset and avoid weakening user passwords.
validator: RegExpValidator { regExp: /[\x20-\x7E]+/ }
// Do not mutate password input by stripping spaces automatically.
```
- **What changed code performs:**
  - Allows complex passwords including special characters.
  - Prevents accidental weakening of credentials by forced filtering.
  - Improves password entropy and user intent preservation.

### 4) Remove hardcoded admin crypto password path (DA3, DA7, DA10)
- **File name:** `fileencryptor.cpp`
- **File location:** `EncDecModule/fileencryptor.cpp`
- **Line number(s):** around `133-166`, especially `144`
- **Before:**
```cpp
bool FileEncryptor::getAdminDetails() {
    ...
    QByteArray aesKey = passwordToAesKey("admin");
    ...
}
```
- **After (proposed):**
```cpp
bool FileEncryptor::getAdminDetails() {
    // Disable insecure legacy path that relies on hardcoded credentials.
    return false;
}
```
- **What changed code performs:**
  - Eliminates deterministic hardcoded secret usage.
  - Forces secure path where password must be explicitly provided (`getAdminDetails(const QString&)`).
  - Reduces exposure if binaries/config are inspected.

### 5) Upgrade key derivation for encryption key material (DA7, DA10)
- **File name:** `fileencryptor.cpp`
- **File location:** `EncDecModule/fileencryptor.cpp`
- **Line number(s):** around `106-123`
- **Before:**
```cpp
QByteArray FileEncryptor::passwordToAesKey(QString password)
{
    QByteArray passwordBytes = password.toUtf8();
    QByteArray hashedPassword = QCryptographicHash::hash(passwordBytes, QCryptographicHash::Sha256);
    ...
    return hashedPassword;
}
```
- **After (proposed):**
```cpp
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
```
- **What changed code performs:**
  - Replaces single-hash derivation with salted, iterated KDF (PBKDF2-HMAC-SHA256).
  - Stronger defense against offline guessing/rainbow-table style attacks.
  - Better aligns encryption key derivation with OWASP crypto guidance.

### 6) Add user enumeration-safe login response behavior (DA2, DA8)
- **File name:** `UserLogin.qml` and `usermanagementhandler.cpp`
- **File location:** `UserManagmentModule/UserLogin.qml`, `UserManagmentModule/usermanagementhandler.cpp`
- **Line number(s):**
  - `UserLogin.qml` around `285-295`
  - `usermanagementhandler.cpp` around `515-577`
- **Before:**
```qml
if(valid === true){
   ...
} else {
   incorrectCustomerLoginMessage.messageDescription = LocalStrings.getLocalLogsTextValue("byrIncrctLgn")
}
```
- **After (proposed):**
```qml
// Keep one generic error for all failures, including locked or unknown user.
incorrectCustomerLoginMessage.messageDescription = "Invalid username or password."
```
- **What changed code performs:**
  - Prevents attackers from inferring which usernames are valid.
  - Maintains DA8 lockout while improving auth error handling robustness.

### 7) Add account lockout telemetry + cooldown visibility (DA8)
- **File name:** `usermanagementhandler.cpp`
- **File location:** `UserManagmentModule/usermanagementhandler.cpp`
- **Line number(s):** around `561-570`
- **Before:**
```cpp
if (attempts >= MAX_FAILED_ATTEMPTS) {
    _lockedAccounts.insert(userName, QDateTime::currentDateTime());
}
```
- **After (proposed):**
```cpp
if (attempts >= MAX_FAILED_ATTEMPTS) {
    _lockedAccounts.insert(userName, QDateTime::currentDateTime());
    qWarning() << "ACCOUNT_LOCKED user=" << userName
               << " duration_minutes=" << LOCKOUT_DURATION_MINUTES;
}
```
- **What changed code performs:**
  - Provides security-relevant telemetry for brute-force detection.
  - Supports incident monitoring without exposing password values.

### 8) Ensure DB updates never store plaintext password hash values (DA2, DA3)
- **File name:** `databaseoperations.cpp`
- **File location:** `UserManagmentModule/databaseoperations.cpp`
- **Line number(s):** around `320-327`
- **Before:**
```cpp
query.bindValue(":passwordHash", passwordHash);
```
- **After (proposed):**
```cpp
const QString finalHash = passwordHash.startsWith("pbkdf2_sha256$")
    ? passwordHash
    : pbkdf2Sha256Encode(passwordHash);
query.bindValue(":passwordHash", finalHash);
```
- **What changed code performs:**
  - Prevents accidental storage of plaintext-like values in `passwordHash`.
  - Adds defensive depth even if upstream caller passes unexpected input.
