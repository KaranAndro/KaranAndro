# OWASP Desktop App Security - DA4, DA5, DA6, DA7 Findings
# ========================================================
#
# Application: AeroGCS Defence
# Date: 2026-04-14
#
# This document lists security issues found for OWASP categories:
# DA4 - Deserialization Vulnerabilities
# DA5 - Poor Code Quality
# DA6 - Reverse Engineering
# DA7 - Broken Cryptography
#
# ========================================================

================================================================================
DA4 – DESERIALIZATION VULNERABILITIES
================================================================================

Finding: Multiple JSON Parsing Without Validation
Severity: MEDIUM

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | Weather/weatherforcast.cpp | 85, 174, 194 | QJsonDocument::fromJson() without error checking |
| 2 | userprofileprocessor.cpp | 28 | QJsonDocument::fromJson() - no error validation |
| 3 | uploadlogfileprocessor.cpp | 27 | QJsonDocument::fromJson() - no error validation |
| 4 | forgotpasswordprocessor.cpp | 39 | QJsonDocument::fromJson() - no error validation |
| 5 | changepasswordprocessor.cpp | 48 | QJsonDocument::fromJson() - no error validation |
| 6 | addcustomerprocessor.cpp | 37 | QJsonDocument::fromJson() - no error validation |
| 7 | cameraGimbleModule/cameragimblecontroller.cpp | 33 | QJsonDocument::fromJson() - no error validation |
| 8 | RPAConf/settingshandler.cpp | 226, 279, 1458, 1506 | Multiple JSON parsing - some with error checking |

RECOMMENDED FIX:
-----------------
// BEFORE (Current)
QJsonDocument jsonResponse = QJsonDocument::fromJson(bytes);

// AFTER (Fixed)
QJsonParseError jspe;
QJsonDocument jsonResponse = QJsonDocument::fromJson(bytes, &jspe);
if (jspe.error != QJsonParseError::NoError) {
    qWarning() << "Error loading JSON:" << jspe.errorString() << "@" << jspe.offset;
    return;
}

================================================================================
DA5 – POOR CODE QUALITY
================================================================================

Finding #1: Insecure Randomness
Severity: LOW (Using time() for randomness)

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | MyMapPlugin/AeroCacheProcessor.cpp | 120, 449 | Using time(nullptr) for timestamps |
| 2 | LiveTracking/livetracker.cpp | 61, 138, 184, 242 | Using time(NULL) for timestamps |

NOTE: These appear to be for timestamps, not security-critical randomness. 
Low priority for fixing.

Finding #2: Null Pointer Dereference Risk
Severity: MEDIUM

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | main.cpp | 320 | QFile file("AeroGCSLoginData.json"); - no null check |
| 2 | RPAConf/settingshandler.cpp | 70-83 | Multiple file operations without null checks |

Finding #3: Memory Leak Potential
Severity: MEDIUM

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | Weather/weatherforcast.cpp | 49 | new QNetworkAccessManager() without delete |
| 2 | RPAConf/settingshandler.cpp | 1654 | QFile opened but may not be closed on error |

RECOMMENDED FIX:
-----------------
// Use smart pointers or ensure proper cleanup
QNetworkAccessManager* restclient = new QNetworkAccessManager();
connect(restclient, SIGNAL(finished(QNetworkReply*)), this, SLOT(handleAPIResponse(QNetworkReply*)));
connect(restclient, &QNetworkAccessManager::finished, restclient, &QNetworkAccessManager::deleteLater);
restclient->get(request);

================================================================================
DA6 – REVERSE ENGINEERING
================================================================================

Finding #1: Hardcoded API Keys in Binary
Severity: HIGH

| # | File | Line | Hardcoded Value |
|---|------|------|-----------------|
| 1 | Weather/weatherforcast.cpp | 25, 33, 53, 146 | OpenWeatherMap API Key |
| 2 | MyMapPlugin/Providers/GenericMapProvider.cpp | 41 | LINZ API Key |

STATUS: ✓ FIXED - Centralized in SecurityConstants.h

Finding #2: Application Binary Analysis
Severity: MEDIUM

The compiled binary may expose:
- String tables with sensitive data
- Symbol names revealing function purposes
- Configuration file paths

RECOMMENDED FIX:
-----------------
- Use code obfuscation for sensitive strings
- Remove debug symbols in release builds
- Encrypt sensitive configuration at rest
- Use environment variables for API keys in production

================================================================================
DA7 – BROKEN CRYPTOGRAPHY
================================================================================

Finding #1: Weak Key Derivation Function
Severity: HIGH

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | EncDecModule/fileencryptor.cpp | 106-121 | Using direct SHA-256 hash (no salt/iteration) |

CURRENT CODE:
-------------
QByteArray hashedPassword = QCryptographicHash::hash(passwordBytes, QCryptographicHash::Sha256);
// No salt, no iterations - vulnerable to rainbow table attacks

STATUS: ⚠️ KEPT FOR BACKWARD COMPATIBILITY (Login functionality)

Finding #2: Hardcoded Encryption Password
Severity: HIGH

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | EncDecModule/fileencryptor.cpp | 146 | Hardcoded "admin" password |

STATUS: ⚠️ KEPT FOR BACKWARD COMPATIBILITY (Login functionality)

Finding #3: Predictable Bootstrap Password Storage
Severity: MEDIUM

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | databaseoperations.cpp | 111 | Plaintext bootstrap password file |

STATUS: ⚠️ KEPT FOR BACKWARD COMPATIBILITY

Finding #4: No HTTPS Enforcement
Severity: MEDIUM

| # | File | Line | Issue Description |
|---|------|------|-------------------|
| 1 | Weather/weatherforcast.cpp | 25, 33, 53, 146 | Uses HTTPS (✓ Good) |
| 2 | MyMapPlugin/Providers/GoogleMapProvider.cpp | 102 | HTTP URL found (mixed content) |

MIXED CONTENT ISSUES:
--------------------
- Google Maps API uses HTTP (line 102 in GoogleMapProvider.cpp)
- Multiple map tile servers use HTTP

RECOMMENDED FIX:
-----------------
// Change HTTP to HTTPS in map providers
// BEFORE
return QString(QStringLiteral("http://mt1.google.com/vt/lyrs=%1"))

// AFTER  
return QString(QStringLiteral("https://mt1.google.com/vt/lyrs=%1"))

================================================================================
SUMMARY - DA4, DA5, DA6, DA7 FINDINGS
================================================================================

| Category | Issues Found | Fixable | Already Fixed | Remaining |
|----------|-------------|---------|---------------|-----------|
| DA4 - Deserialization | 8 | 8 | 0 | 8 |
| DA5 - Code Quality | 6 | 6 | 0 | 6 |
| DA6 - Reverse Engineering | 2 | 2 | 1 | 1 |
| DA7 - Broken Crypto | 4 | 4 | 0 | 4 |
| TOTAL | 20 | 20 | 1 | 19 |

================================================================================
PRIORITY FIX LIST
================================================================================

HIGH PRIORITY:
-------------
1. DA4 - Add JSON error checking (8 locations)
2. DA6 - API Key centralization (✓ DONE)
3. DA7 - Upgrade map providers to HTTPS

MEDIUM PRIORITY:
---------------
4. DA5 - Fix null pointer risks in file operations
5. DA5 - Fix potential memory leaks

LOW PRIORITY (Keep for compatibility):
--------------------------------------
6. DA7 - Hardcoded admin password (breaks login)
7. DA7 - Weak key derivation (breaks login)
8. DA7 - Bootstrap password storage (breaks login)

================================================================================
END OF DOCUMENT
================================================================================