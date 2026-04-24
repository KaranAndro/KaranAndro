# DA10 - Sensitive Assets: Analysis
# ==============================================

This document shows the DA10 security findings - Sensitive Assets.

---

## DA10-1: Insecure Storage of Encryption Keys

### Issue
Encryption keys stored in plain files in Keys/ directory.

### File: EncDecModule/fileencryptor.cpp
### Lines: 136, 181, 229, 274, 319, 359, 406

---

### BEFORE (Current Code):
```cpp
QString keyFileName = "Keys/"+ userID + "_key.dat";
QFile keyFile(keyFileName);
if (keyFile.open(QIODevice::WriteOnly)) {
    // Keys stored in plain files - vulnerable to theft
    keyFile.write(encryptedKey);
    keyFile.close();
}
```

### STATUS: ⚠️ KEPT FOR BACKWARD COMPATIBILITY (Login functionality)

Changing this would break existing user logins. Requires migration strategy.

---

## DA10-2: Bootstrap Password in Plaintext File

### Issue
Bootstrap password stored in plaintext file.

### File: UserManagmentModule/databaseoperations.cpp
### Line: 111

---

### BEFORE (Current Code):
```cpp
QFile pwdFile(QStringLiteral("Keys/admin_bootstrap_password.txt"));
if (pwdFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
    pwdFile.write(adminPassword.toUtf8());  // Plaintext storage
    pwdFile.close();
}
```

### STATUS: ⚠️ KEPT FOR BACKWARD COMPATIBILITY (Login functionality)

---

## DA10-3: No Secure Memory Wiping

### Issue
No secure memory clearing after sensitive data usage.

### File: EncDecModule/fileencryptor.cpp
### Lines: Throughout

---

### BEFORE (Current Code):
```cpp
QByteArray passwordBytes = password.toUtf8();
// After use, no secure wiping - data remains in memory
return hashedPassword;
```

### RECOMMENDED FIX (Not Applied):
```cpp
#include <memory>
#include <cstring>

void secureWipe(QByteArray& data) {
    if (!data.isEmpty()) {
        memset_s(data.data(), data.size(), 0, data.size());
        data.clear();
    }
}

// Use after sensitive operations
secureWipe(passwordBytes);
```

### STATUS: 🔄 FUTURE WORK (Low priority)

---

## DA10-4: Sensitive Data in Memory (QString)

### Issue
Password stored as QString during login - inherent to Qt design.

### File: UserManagmentModule/usermanagementhandler.cpp
### Lines: 489-546

---

### BEFORE (Current Code):
```cpp
bool UserManagementHandler::validateUserPass(QString userName, QString password) {
    // Password passed as QString - remains in memory until garbage collected
    bool verified = verifyPbkdf2Sha256(password, storedHash);
    // ...
}
```

### STATUS: ⚠️ NOT FIXED (Qt design limitation)

This is inherent to Qt - difficult to avoid without major refactoring to use QByteArray throughout.

---

## DA10-5: Sensitive Data Logging Fixed in DA2

### Status: ✅ ALREADY FIXED

The following issues were fixed in DA2:
- DA2-1: Password in debug output (databaseoperations.cpp:371) - ✅ FIXED
- DA2-2: Password in debug output (databaseoperations.cpp:415) - ✅ FIXED

---

## Summary

| Issue | File | Status | Reason |
|-------|------|--------|--------|
| DA10-1 | fileencryptor.cpp | ⚠️ Kept | Breaks login |
| DA10-2 | databaseoperations.cpp | ⚠️ Kept | Breaks login |
| DA10-3 | fileencryptor.cpp | 🔄 Future | Low priority |
| DA10-4 | usermanagementhandler.cpp | ⚠️ Not fixed | Qt design |
| DA10-5 | Various | ✅ Fixed | Done in DA2 |

---

## Recommendation for Future

1. **Use OS Keychain** - Windows Credential Manager / Linux libsecret
2. **Implement secure memory wiping** for sensitive data
3. **Migrate to QByteArray** for password handling instead of QString