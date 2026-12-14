# Security Policy

## Supported Versions
Security fixes are applied to the active `main` branch.

| Version | Supported          |
| ------- | ------------------ |
| main    | :white_check_mark: |

## Reporting a Vulnerability
We take the security of ONE MORE and user data privacy seriously. If you discover a security vulnerability or potential credential leak:

1. **Do not create a public issue.**
2. Report the vulnerability privately via **GitHub Security Advisories** (preferred):  
   `https://github.com/aroucadi/one-more/security/advisories/new`  
   or via email to **alaaeddineroucadi@gmail.com**.
3. Include details of the vulnerability, reproduction steps, and potential impact.
4. We will acknowledge receipt within 48 hours and work with you to release a fix before public disclosure.

## Scope
- **In Scope:**
  - `packages/domain/` state invariant, XP calculation, and habit flame integrity vulnerabilities.
  - `firestore.rules` authorization bypasses, seat-limit ceiling escapes, and unauthorized cross-user document access.
  - Authentication, OAuth popup, and multi-device sync data leaks.
  - Infrastructure defects in official self-hosting templates (`Dockerfile`, `nginx.conf`).
- **Out of Scope:**
  - Local client-side SQLite or browser storage tampering by an individual user on their own physical device.
  - Custom misconfigurations in unendorsed third-party self-hosted deployments.
