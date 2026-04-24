# OWASP Desktop App Security - DA8, DA9, DA10 Findings
# ========================================================
#
# Application: AeroGCS Defence
# Date: 2026-04-14
#
# This document lists security issues found for OWASP categories:
# DA8 - Insufficient Anti-Automation
# DA9 - Untrusted Assets
# DA10 - Sensitive Assets
#
# ========================================================

================================================================================
DA8 – INSUFFICIENT ANTI-AUTOMATION
================================================================================

Finding #1: No Rate Limiting on API Calls
Severity: MEDIUM

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | Weather/weatherforcast.cpp | 16-54 | Weather API calls without rate limiting |
| 2 | MyMapPlugin/AeroGeoCodingProcessor.cpp | 64-95 | Geocoding API calls without rate limiting |
| 3 | TileServer/tileserverhelper.cpp | 64-86 | Tile server API calls without rate limiting |

STATUS: ⚠️ NOT FIXED - No rate limiting implemented

RECOMMENDED FIX:
-----------------
// Add rate limiting using QTimer or counter
class RateLimiter {
private:
    QDateTime lastRequestTime;
    int minIntervalMs;
public:
    RateLimiter(int intervalMs) : minIntervalMs(intervalMs) {}
    
    bool canProceed() {
        if (lastRequestTime.isValid()) {
            if (lastRequestTime.msecsTo(QDateTime::currentDateTime()) < minIntervalMs) {
                return false;
            }
        }
        lastRequestTime = QDateTime::currentDateTime();
        return true;
    }
};


Finding #2: No CAPTCHA Implementation
Severity: LOW

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | UserManagmentModule/usermanagementhandler.cpp | - | No CAPTCHA for login attempts |

STATUS: ⚠️ NOT FIXED - Not critical for desktop app


Finding #3: No Account Lockout Policy
Severity: MEDIUM

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | UserManagmentModule/usermanagementhandler.cpp | 480-530 | No limit on failed login attempts |

STATUS: ⚠️ NOT FIXED - Could allow brute force attacks

RECOMMENDED FIX:
-----------------
// Track failed login attempts
int failedAttempts = 0;
const int MAX_ATTEMPTS = 5;

if (verifyPbkdf2Sha256(password, storedHash)) {
    failedAttempts = 0;
    return true;
} else {
    failedAttempts++;
    if (failedAttempts >= MAX_ATTEMPTS) {
        // Lock account for 30 minutes
        lockAccount(userName, 30);
    }
    return false;
}


================================================================================
DA9 – UNTRUSTED ASSETS
================================================================================

Finding #1: No Integrity Check on Downloads
Severity: HIGH

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | MyMapPlugin/AeroMapTileLoader.cpp | 50 | Map tiles downloaded without checksum verification |
| 2 | MyMapPlugin/AeroCacheProcessor.cpp | 300-350 | Tile cache updates without integrity check |
| 3 | LogDownloader/logfiilesdownload.cpp | - | Log files downloaded without integrity verification |

STATUS: ⚠️ NOT FIXED - No SHA/MD5 verification

RECOMMENDED FIX:
-----------------
// Verify downloaded content
QByteArray hash = QCryptographicHash::hash(data, QCryptographicHash::Sha256);
if (hash != expectedHash) {
    qWarning() << "Downloaded data integrity check failed";
    return false;
}


Finding #2: Insecure External Resources (HTTP URLs)
Severity: MEDIUM

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | MyMapPlugin/Providers/GoogleMapProvider.cpp | 102, 123 | HTTP URLs for map tiles |
| 2 | MyMapPlugin/Providers/EsriMapProvider.cpp | 24, 31, 38 | HTTP URLs for ESRI maps |
| 3 | MyMapPlugin/Providers/GenericMapProvider.cpp | 54, 61, 69, 76, 103 | Multiple HTTP URLs |

STATUS: ⚠️ NOT FIXED - Mixed content (HTTP/HTTPS)

RECOMMENDED FIX:
-----------------
// BEFORE
return QString(QStringLiteral("http://mt1.google.com/vt/lyrs=%1"))

// AFTER
return QString(QStringLiteral("https://mt1.google.com/vt/lyrs=%1"))


Finding #3: No SSL/TLS Certificate Validation Options
Severity: MEDIUM

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | Weather/weatherforcast.cpp | 25, 33, 53 | Uses HTTPS but no custom CA handling |
| 2 | netconnectivity.cpp | 20 | Network check without SSL config |

STATUS: ⚠️ NOT FIXED - Uses default SSL config

Note: Using default Qt SSL config is generally secure, but enterprise deployments may need custom CA.


================================================================================
DA10 – SENSITIVE ASSETS
================================================================================

Finding #1: Insecure Storage of Encryption Keys
Severity: HIGH

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | EncDecModule/fileencryptor.cpp | 389-395 | Keys stored in plain files (Keys/*.dat) |
| 2 | UserManagmentModule/databaseoperations.cpp | 111 | Bootstrap password in plaintext file |

STATUS: ⚠️ KEPT FOR BACKWARD COMPATIBILITY

RECOMMENDED FIX (Future):
-----------------
// Use OS keychain/credential store
// Windows: Use Credential Manager API
// Linux: Use libsecret
// Or encrypt key file with user-specific key derived from login


Finding #2: Sensitive Data in Memory
Severity: MEDIUM

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | EncDecModule/fileencryptor.cpp | - | Password stored in QString during login |
| 2 | UserManagmentModule/databaseoperations.cpp | 369-371 | Password passed as QString to functions |

STATUS: ⚠️ NOT FIXED - In memory plain text

Note: This is inherent to Qt password handling - difficult to avoid without major refactoring.


Finding #3: No Secure Memory Wiping
Severity: LOW

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | EncDecModule/fileencryptor.cpp | - | No secure memory clearing after use |

STATUS: ⚠️ NOT FIXED - Low priority

RECOMMENDED FIX:
-----------------
// Use memset_s or secureZeroMemory
#include <memory>
#include <cstring>

void secureWipe(QByteArray& data) {
    if (!data.isEmpty()) {
        memset_s(data.data(), data.size(), 0, data.size());
        data.clear();
    }
}


Finding #4: Debug Builds Include Sensitive Info
Severity: HIGH

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | All .cpp files | - | qDebug() statements throughout codebase |

STATUS: ⚠️ NOT FIXED - Already removed password logging in DA2

Note: Already fixed DA2-1 and DA2-2 for password logging.


================================================================================
SUMMARY - DA8, DA9, DA10 FINDINGS
================================================================================

| Category | Issues Found | Fixable | Already Fixed | Remaining |
|----------|-------------|---------|---------------|-----------|
| DA8 - Anti-Automation | 3 | 3 | 0 | 3 |
| DA9 - Untrusted Assets | 3 | 3 | 0 | 3 |
| DA10 - Sensitive Assets | 4 | 4 | 1 | 3 |
| TOTAL | 10 | 10 | 1 | 9 |

================================================================================
PRIORITY FIX LIST - DA8, DA9, DA10
================================================================================

HIGH PRIORITY:
-------------
1. DA9-1: Add integrity check on downloads (map tiles, logs)
2. DA9-2: Change HTTP to HTTPS in map providers
3. DA10-1: Consider OS keychain for key storage (future)

MEDIUM PRIORITY:
---------------
4. DA8-1: Add rate limiting on API calls
5. DA8-3: Add account lockout after failed attempts
6. DA10-2: Sensitive data in memory (low priority fix)

LOW PRIORITY:
------------
7. DA8-2: CAPTCHA implementation (not needed for desktop app)
8. DA10-3: Secure memory wiping
9. DA10-4: Debug builds (already handled in DA2)

================================================================================
FILES REQUIRING CHANGES
================================================================================

| # | File | Changes Needed | Priority |
|---|------|---------------|----------|
| 1 | Weather/weatherforcast.cpp | Add rate limiting | Medium |
| 2 | MyMapPlugin/AeroGeoCodingProcessor.cpp | Add rate limiting | Medium |
| 3 | MyMapPlugin/Providers/GoogleMapProvider.cpp | Change HTTP to HTTPS | High |
| 4 | MyMapPlugin/Providers/EsriMapProvider.cpp | Change HTTP to HTTPS | High |
| 5 | MyMapPlugin/Providers/GenericMapProvider.cpp | Change HTTP to HTTPS | High |
| 6 | MyMapPlugin/AeroMapTileLoader.cpp | Add integrity check | High |
| 7 | MyMapPlugin/AeroCacheProcessor.cpp | Add integrity check | High |
| 8 | LogDownloader/logfiilesdownload.cpp | Add integrity check | High |
| 9 | UserManagmentModule/usermanagementhandler.cpp | Add account lockout | Medium |

================================================================================
END OF DOCUMENT
================================================================================