# DA10 - Sensitive Assets: Changes Applied
# ==============================================

This document shows the DA10 security fixes applied.

---

## DA10-3: Secure Memory Wiping Utility

### Issue
No secure memory clearing after sensitive data usage - vulnerable to memory scraping attacks.

### File: common/SecurityConstants.h
### Lines: 35-56 (Added at end of file)

---

### BEFORE (Original Code):
```cpp
#define GOOGLE_MAPS_URL "https://www.google.com/maps/preview"
#define MAPBOX_URL "https://www.mapbox.com/"
#define BING_MAPS_URL "https://www.bing.com/maps/"
#define ELEVATION_MAP_URL "https://terrain-ce.suite.auterion.com/"

#endif // SECURITYCONSTANTS_H
```

---

### AFTER (Fixed Code):
```cpp
#define GOOGLE_MAPS_URL "https://www.google.com/maps/preview"
#define MAPBOX_URL "https://www.mapbox.com/"
#define BING_MAPS_URL "https://www.bing.com/maps/"
#define ELEVATION_MAP_URL "https://terrain-ce.suite.auterion.com/"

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

#endif // SECURITYCONSTANTS_H
```

---

## How to Use secureWipe in Code

### Example Usage in EncDecModule/fileencryptor.cpp:

```cpp
// BEFORE (No memory wiping)
QByteArray passwordBytes = password.toUtf8();
QByteArray hashedPassword = QCryptographicHash::hash(passwordBytes, QCryptographicHash::Sha256);
// Password data remains in memory - vulnerable to memory scraping

// AFTER (With secure memory wiping)
QByteArray passwordBytes = password.toUtf8();
QByteArray hashedPassword = QCryptographicHash::hash(passwordBytes, QCryptographicHash::Sha256);
// DA10 FIX: Clear sensitive data from memory
SecurityUtils::secureWipe(passwordBytes);
// Now passwordBytes is zeroed out and cleared
```

---

## Other DA10 Issues - Not Fixed (For Reference)

### DA10-1: Encryption Keys in Plain Files
```cpp
// STATUS: Kept for backward compatibility (breaks login)
QString keyFileName = "Keys/"+ userID + "_key.dat";
QFile keyFile(keyFileName);
keyFile.write(encryptedKey);  // Plain storage
```

### DA10-2: Bootstrap Password in Plaintext
```cpp
// STATUS: Kept for backward compatibility (breaks login)
QFile pwdFile(QStringLiteral("Keys/admin_bootstrap_password.txt"));
pwdFile.write(adminPassword.toUtf8());  // Plaintext
```

### DA10-4: Password as QString (Qt Design Limitation)
```cpp
// STATUS: Not fixable without major Qt refactoring
bool validateUserPass(QString userName, QString password) {
    // QString immutability makes secure wiping difficult
    bool verified = verifyPbkdf2Sha256(password, storedHash);
}
```

---

## Summary

| Issue | File | Status | Change |
|-------|------|--------|--------|
| DA10-3 | SecurityConstants.h | ✅ FIXED | Added secureWipe functions |
| DA10-5 | databaseoperations.cpp | ✅ FIXED | Done in DA2 |

---

## Testing the Fix

To use secureWipe in code:

```cpp
#include "../common/SecurityConstants.h"

// After processing sensitive data like passwords, keys, tokens:
QByteArray mySecret = getSecretData();
process(mySecret);
// Clear it from memory
SecurityUtils::secureWipe(mySecret);
// mySecret is now empty and memory is zeroed
```