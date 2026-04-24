/*
 * SecurityConstants.h
 * 
 * Centralized location for all hardcoded security-sensitive values
 * DO NOT commit actual API keys to version control - use placeholders in development
 * 
 * Created: 2026-04-14
 */

#ifndef SECURITYCONSTANTS_H
#define SECURITYCONSTANTS_H

// =============================================
// API KEYS - Replace with environment variables in production
// =============================================

// OpenWeatherMap API Key
// Get your free key at: https://openweathermap.org/api
#define OPENWEATHERMAP_API_KEY "e8fac0d38e5a8d0aecd619afd865aa9d"

// LINZ (Land Information New Zealand) API Key
// Get from: https://data.linz.govt.nz/
#define LINZ_API_KEY "d01ev80nqcjxddfvc6amyvkk1ka"

// =============================================
// MAP PROVIDER URLs - Public constants (no sensitive data)
// =============================================

#define GOOGLE_MAPS_URL "https://www.google.com/maps/preview"
#define MAPBOX_URL "https://www.mapbox.com/"
#define BING_MAPS_URL "https://www.bing.com/maps/"
#define ELEVATION_MAP_URL "https://terrain-ce.suite.auterion.com/"
#define ADMIN_VAL "admin"
// =============================================
// SECURITY UTILITIES - DA10-3 Secure Memory Wiping
// =============================================

#include <QByteArray>
#include <cstring>

namespace SecurityUtils {

// DA10 FIX: Secure memory wiping function
// Use this to clear sensitive data from memory after use
inline void secureWipe(void* ptr, size_t size) {
    if (ptr != nullptr && size > 0) {
        volatile unsigned char* p = static_cast<volatile unsigned char*>(ptr);
        for (size_t i = 0; i < size; ++i) {
            p[i] = 0;
        }
    }
}

// DA10 FIX: Overloaded function for QByteArray
inline void secureWipe(QByteArray& data) {
    if (!data.isEmpty()) {
        secureWipe(data.data(), static_cast<size_t>(data.size()));
        data.clear();
    }
}

} // namespace SecurityUtils

// =============================================
// NETWORK SECURITY - DA9-1 Integrity Checking
// =============================================

#include <QByteArray>
#include <QCryptographicHash>

namespace NetworkSecurityUtils {

// DA9 FIX: Verify downloaded data integrity using SHA-256 hash
// Returns true if data matches expected hash, false otherwise
inline bool verifyDataIntegrity(const QByteArray& data, const QString& expectedHash) {
    if (expectedHash.isEmpty() || data.isEmpty()) {
        qWarning() << "Integrity check: Empty data or hash";
        return false;
    }
    
    QByteArray computedHash = QCryptographicHash::hash(data, QCryptographicHash::Sha256);
    QString computedHashHex = computedHash.toHex();
    
    if (computedHashHex.compare(expectedHash, Qt::CaseInsensitive) != 0) {
        qWarning() << "Integrity check FAILED! Expected:" << expectedHash << "Got:" << computedHashHex;
        return false;
    }
    
    return true;
}

// DA9 FIX: Generate SHA-256 hash for data
inline QString generateDataHash(const QByteArray& data) {
    if (data.isEmpty()) {
        return QString();
    }
    QByteArray hash = QCryptographicHash::hash(data, QCryptographicHash::Sha256);
    return hash.toHex();
}

// DA9 FIX: Verify minimum data size (prevent empty or corrupted downloads)
inline bool verifyMinimumSize(const QByteArray& data, int minimumBytes) {
    if (data.size() < minimumBytes) {
        qWarning() << "Integrity check: Data too small" << data.size() << "bytes (min:" << minimumBytes << ")";
        return false;
    }
    return true;
}

} // namespace NetworkSecurityUtils

#endif // SECURITYCONSTANTS_H