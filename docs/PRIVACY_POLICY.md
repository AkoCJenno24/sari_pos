# Privacy Policy — Sari POS

**Effective Date:** December 16, 2026  
**App Package:** `ph.saripos.app`

Sari POS is an offline-first point-of-sale application built for Philippine sari-sari store owners. This Privacy Policy explains how we collect, use, store, and protect your information in accordance with the **Philippine Data Privacy Act of 2012 (Republic Act No. 10173)**.

## 1. Information We Collect

- **Account Information:** Your email address, display name, and store name when you register an account for cloud backup and restore.
- **Store Records (Stored Locally & Optionally Backed Up):** Products, prices, stock levels, sales transactions, expenses, cash drawer counts, and customer *utang* (credit) records (such as customer nicknames and optional contact details you enter).
- **Device Permissions:**
  - **Camera (`CAMERA`) & Photos:** Used on-device to scan product barcodes and optionally capture or pick local product photos stored in app-private storage. Photos are not uploaded to third-party servers.
  - **Biometrics (`USE_BIOMETRIC`):** Used strictly on-device via Android BiometricPrompt to unlock the optional Owner Lock. Biometric data never leaves your phone.

## 2. How We Use Your Information

- To operate offline point-of-sale, inventory, *utang*, and reporting features locally on your device.
- To authenticate your account and store encrypted-in-transit private backups in Supabase (`ap-southeast-1`, Singapore) so you can restore your store if you change or lose your phone.
- We do **not** sell your data, run third-party ad trackers, or process real GCash/Maya payments on your behalf (digital wallet entries are manual records verified by the store owner).

## 3. Data Storage & Security

- Daily records live locally in an app-private SQLite database on your device.
- Cloud backups are stored in a private, owner-isolated Supabase Storage bucket protected by Row-Level Security (RLS) and HTTPS/TLS encryption.
- Optional Owner Lock PINs are stored locally using salted PBKDF2-HMAC-SHA256 hashes.

## 4. Data Retention & Account Deletion

- You may permanently delete your account and all cloud backups at any time directly inside the app via **Settings → User Profile → Delete Account** (requires an internet connection to remove cloud records).
- Deleting your account permanently removes your authentication record, store metadata, all stored cloud backup files, and wipes local store records on the device.
- Local data remaining on your device can also be cleared by uninstalling the app or clearing app storage.

## 5. Your Rights Under RA 10173

As a data subject under Philippine law, you have the right to be informed, access, rectify, export (via built-in CSV/PDF exports), and erase your personal data.

## 6. Contact

For privacy requests or questions, contact the Sari POS developer at: **support@saripos.ph**.
