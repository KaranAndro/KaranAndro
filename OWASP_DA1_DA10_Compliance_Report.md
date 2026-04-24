# OWASP Desktop Application Security Compliance Report (DA1-DA10)

Date: 2026-04-17  
Project: AeroGCS Defence  
Scope: Source-level review of current repository state (focused on first-party app code paths)

## Scoring Method

- Each DA category is scored on a 0-100 scale using observed controls and gaps in code.
- Status mapping:
  - `Good`: mostly implemented controls (70-100)
  - `Partial`: mixed implementation (40-69)
  - `Weak`: major gaps remain (0-39)
- Final percentage is the arithmetic average of DA1-DA10 scores.

## Overall Compliance

**Overall OWASP DA1-DA10 compliance: 42% (Partial, below target)**

## Category-Wise Scorecard

| OWASP DA Category | Score | Status | Notes |
|---|---:|---|---|
| DA1 - Injection | 60% | Partial | SQL parameterization improved in key files; command construction risks still present. |
| DA2 - Broken Authentication | 45% | Partial | PBKDF2 and lockout logic present; legacy MD5 and password logging paths still exist. |
| DA3 - Sensitive Data Exposure | 35% | Weak | Hardcoded credentials/secrets and plaintext sensitive storage still present. |
| DA4 - Deserialization Vulnerabilities | 30% | Weak | Many `QJsonDocument::fromJson` paths lack robust parse error handling. |
| DA5 - Poor Code Quality | 55% | Partial | Some leak handling and defensive checks added; inconsistent quality remains. |
| DA6 - Reverse Engineering | 30% | Weak | Sensitive keys/values compiled into code, easy extraction from binary strings. |
| DA7 - Broken Cryptography | 30% | Weak | Weak KDF design and hardcoded admin key path still active. |
| DA8 - Insufficient Anti-Automation | 50% | Partial | Login lockout exists; API request throttling/rate limiting mostly absent. |
| DA9 - Untrusted Assets | 45% | Partial | Mixed network trust posture; SSL verification is disabled in one provider. |
| DA10 - Sensitive Assets | 40% | Partial | Sensitive files and memory handling controls are incomplete in runtime usage. |

## Top High-Risk Findings

1. Password-related debug logging still present in `UserManagmentModule/databaseoperations.cpp`.
2. Legacy MD5 verification path still active in `UserManagmentModule/usermanagementhandler.cpp`.
3. Hardcoded `"admin"` key derivation path in `EncDecModule/fileencryptor.cpp`.
4. SSL certificate verification disabled (`VerifyNone`) in `MyMapPlugin/Providers/GoogleMapProvider.cpp`.
5. Multiple HTTP endpoints still used in network paths (for example `MyMapPlugin/AeroGeoCodingProcessor.cpp`, `TileServer/tileserverhelper.cpp`, `MyMapPlugin/AeroMapTileLoader.cpp`).
6. JSON parsing without explicit parse-error checks remains in several files (`Weather/weatherforcast.cpp`, `forgotpasswordprocessor.cpp`, `changepasswordprocessor.cpp`, and others).

## Priority Recommendations

- Remove all password-bearing logs and enforce a secure logging policy.
- Eliminate legacy MD5 auth fallback; migrate all accounts to PBKDF2-only verification.
- Replace hardcoded secrets with runtime secret provisioning (OS key store or environment-backed secure config).
- Enforce TLS verification and remove `VerifyNone`.
- Add strict JSON parse validation (`QJsonParseError`) in all deserialization points.
- Implement request throttling/rate limiting for externally callable API workflows.

## Deliverables Generated

- `OWASP_DA1_DA10_Compliance_Report.md` (this summary scorecard)
- `OWASP_DA1_DA10_Detailed_Findings.md` (detailed evidence by DA category)

