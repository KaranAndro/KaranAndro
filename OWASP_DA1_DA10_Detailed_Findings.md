# OWASP Desktop Application Security Detailed Findings (DA1-DA10)

Date: 2026-04-17  
Project: AeroGCS Defence  
Assessment Type: Evidence-based source review

---

## DA1 - Injection

### Positive Observations
- Parameterized SQL with `prepare` and `bindValue` is used widely in `UserManagmentModule/databaseoperations.cpp`.
- SQL query hardening is visible in `readerthread.cpp`.
- XXE mitigations are present in `KML/kmlfilecontroller.cpp` (external entity features disabled).

### Gaps
- Command construction via concatenated string exists in `cameraGimbleModule/cameragimblecontroller.cpp` (`ffmpeg` command includes dynamic input).
- Direct process command invocation style can allow argument injection if input is not fully controlled.

### DA1 Verdict
**Partial (60%)**

---

## DA2 - Broken Authentication

### Positive Observations
- PBKDF2 helper usage exists in user management flow.
- Account lockout logic is implemented in `UserManagmentModule/usermanagementhandler.cpp`.

### Gaps
- Legacy MD5 fallback remains in `UserManagmentModule/usermanagementhandler.cpp`.
- Password-related debug logging still appears in `UserManagmentModule/databaseoperations.cpp` in code paths where password can be empty.
- Empty-password checks use string comparisons (`pass == ""`) instead of stricter policy handling.

### DA2 Verdict
**Partial (45%)**

---

## DA3 - Sensitive Data Exposure

### Positive Observations
- Security constants are centralized in `common/SecurityConstants.h`.

### Gaps
- Hardcoded API keys still present in `common/SecurityConstants.h` (centralized but not secret-managed).
- Bootstrap password file path (`Keys/admin_bootstrap_password.txt`) present in `UserManagmentModule/databaseoperations.cpp`.
- Hardcoded `"admin"` password use remains in `EncDecModule/fileencryptor.cpp`.
- Verbose debug logs around auth/reset processors still present (`forgotpasswordprocessor.cpp`, `changepasswordprocessor.cpp`).

### DA3 Verdict
**Weak (35%)**

---

## DA4 - Deserialization Vulnerabilities

### Positive Observations
- Some modules correctly use `QJsonParseError` in `fromJson` calls.

### Gaps
- Multiple JSON parse calls do not pass or validate parse errors, such as:
  - `Weather/weatherforcast.cpp`
  - `cameraGimbleModule/cameragimblecontroller.cpp`
  - `forgotpasswordprocessor.cpp`
  - `changepasswordprocessor.cpp`
  - `addcustomerprocessor.cpp`
  - `userprofileprocessor.cpp`
  - `uploadlogfileprocessor.cpp`
  - other similar paths

### DA4 Verdict
**Weak (30%)**

---

## DA5 - Poor Code Quality

### Positive Observations
- Some memory lifecycle fixes exist (for example `deleteLater` usage in network reply paths).
- File operation checks and warning logs are present in a number of modules.

### Gaps
- Mixed coding styles and inconsistent defensive checks remain.
- Some older `new`/manual-lifetime patterns still exist and can regress if not maintained.

### DA5 Verdict
**Partial (55%)**

---

## DA6 - Reverse Engineering

### Positive Observations
- Centralization of constants improves maintainability.

### Gaps
- Secrets are still compiled into code (`common/SecurityConstants.h`), making string extraction straightforward from binaries.
- No evidence of anti-tamper/obfuscation/hardening strategy in application code.

### DA6 Verdict
**Weak (30%)**

---

## DA7 - Broken Cryptography

### Positive Observations
- PBKDF2 is available and used in parts of authentication.

### Gaps
- Non-PBKDF2 key derivation path in `EncDecModule/fileencryptor.cpp` still uses plain SHA-256 transform for AES key material.
- Hardcoded admin-based cryptographic flow still exists.
- Legacy MD5 authentication compatibility path persists.
- TLS trust weakening present in `MyMapPlugin/Providers/GoogleMapProvider.cpp` (`VerifyNone`).

### DA7 Verdict
**Weak (30%)**

---

## DA8 - Insufficient Anti-Automation

### Positive Observations
- Failed-login tracking and lockout counters are present in `UserManagmentModule/usermanagementhandler.cpp`.

### Gaps
- API/network call rate limiting is not consistently implemented (weather, geocode, tile/update flows).
- No broader abuse controls for repeated automated non-login requests.

### DA8 Verdict
**Partial (50%)**

---

## DA9 - Untrusted Assets

### Positive Observations
- Some services use HTTPS and local endpoints.

### Gaps
- HTTP usage remains in production code paths:
  - `MyMapPlugin/AeroGeoCodingProcessor.cpp`
  - `MyMapPlugin/AeroMapTileLoader.cpp`
  - `TileServer/tileserverhelper.cpp`
- Certificate verification is disabled in one network provider (`GoogleMapProvider.cpp`).
- No strong evidence of checksum/signature validation for downloaded remote assets.

### DA9 Verdict
**Partial (45%)**

---

## DA10 - Sensitive Assets

### Positive Observations
- Secure wipe utility exists in `common/SecurityConstants.h`.

### Gaps
- Sensitive credentials/keys are written to or read from disk-backed files (`Keys/*` paths).
- No broad evidence that secure wipe utility is consistently used at all sensitive data lifecycle points.
- Sensitive runtime values still handled in regular `QString`/`QByteArray` flows with normal memory semantics.

### DA10 Verdict
**Partial (40%)**

---

## Final Computed Compliance

- DA1: 60
- DA2: 45
- DA3: 35
- DA4: 30
- DA5: 55
- DA6: 30
- DA7: 30
- DA8: 50
- DA9: 45
- DA10: 40

**Overall = (60+45+35+30+55+30+30+50+45+40) / 10 = 42%**

## Conclusion

The codebase has meaningful progress in selected areas (SQL parameterization, lockout logic, some hardening), but remains below acceptable OWASP desktop baseline due to ongoing weaknesses in secret handling, cryptographic compatibility fallbacks, transport trust configuration, and deserialization hygiene.

