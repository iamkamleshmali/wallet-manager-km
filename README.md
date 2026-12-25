# Wallet Manager

[![Website](https://img.shields.io/badge/Website-walletmanager.pages.dev-0EA5E9)](https://walletmanager.pages.dev)

An offline-first personal finance and expense tracker Android app built with Flutter (package `com.kamlesh.moneymanager`), paired with its Next.js showcase website hosted on Cloudflare Pages.

## Key Features

- **Offline SQLite Storage** — Local relational database (`sqflite`) storing `accounts`, `categories`, and `transactions` entirely on-device.
- **Passcode & Biometric Unlock** — Salted SHA-256 PIN lock stored in `flutter_secure_storage` with fingerprint/face authentication via `local_auth`.
- **Daily Transaction Reminders** — Configurable evening local notification (`flutter_local_notifications`, default 8:00 PM) to log daily expenses.
- **CSV Export & Import** — Export and share transactions as CSV, or import existing CSV records back into the ledger.
- **Google Drive Cloud Sync** — Manual backup and restore of the SQLite database using the user's isolated Google Drive `appDataFolder`.
- **GitHub Releases In-App Updater** — Checks the latest GitHub release, downloads the APK with `dio`, and launches installation via `open_filex`.
- **Charts, Calendar & Utilities** — Interactive pie and net worth trend charts (`fl_chart`), calendar view, transaction search, receipt photo capture, and built-in CalcBox / calculator keypad.

## Repository Structure

The Flutter Android app lives at the repository root, alongside the static showcase website in `website/`:

```text
wallet-manager-km/
├── android/                          # Android project configuration (com.kamlesh.moneymanager)
├── lib/
│   ├── core/
│   │   ├── constants/                # App & release configuration
│   │   ├── database/                 # SQLite schema and data access (app_database.dart)
│   │   ├── services/                 # Auth, CSV, Google Drive, and notification services
│   │   ├── theme/                    # Dark-Mode Fluid Glass theme and shared widgets
│   │   └── utils/                    # Currency and date formatters
│   ├── features/                     # accounts, navigation, security, settings, stats, transactions, updater
│   └── main.dart                     # App entry point
├── pubspec.yaml                      # Flutter dependencies (v1.1.0+3)
├── .github/workflows/build-apk.yml   # GitHub Actions APK build workflow
└── website/                          # Next.js static showcase site (Cloudflare Pages)
    ├── app/                          # App Router pages, layout, robots.ts, sitemap.ts
    ├── components/                   # Landing page sections and interactive previews
    ├── hooks/                        # Live GitHub Releases API hook
    ├── lib/                          # Site config and utilities
    └── public/                       # Static assets and Cloudflare Pages _headers
```

## Tech Stack

- **Mobile (Android):** Flutter, Dart (`>=3.0.0 <4.0.0`), Riverpod, `sqflite`, `fl_chart`, `local_auth`, `flutter_secure_storage`, `flutter_local_notifications`, `google_sign_in`, `googleapis`, `dio`, `csv`, `share_plus`, `image_picker`
- **Website:** Next.js 16, React 19, TypeScript, Tailwind CSS 3, Framer Motion, Lucide React, `canvas-confetti`
- **Hosting & CI:** Cloudflare Pages (`website/` static export to `out/`), GitHub Actions

## Built By

- **Portfolio:** [https://kamleshmali.pages.dev](https://kamleshmali.pages.dev)
- **GitHub:** [https://github.com/iFlexKM](https://github.com/iFlexKM)
- **Instagram:** [https://www.instagram.com/kamlesh.malii](https://www.instagram.com/kamlesh.malii)
