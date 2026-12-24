# HomeoCare Pro (Flutter Multi-Platform v1.0.22)

**HomeoCare Pro** is a complete conversion of the original JavaScript/Electron HomeoCare Pro application into a single, clean, offline-ready **Flutter** codebase supporting **Mobile (Android & iOS)**, **Desktop (Windows, macOS, Linux)**, and **Web**.

Every platform gets its own **separate, distinct UI shell**:
- **Mobile (`MobileShell`)** — Mobile-First UI with compact AppBar, rounded bottom NavigationBar, "More" bottom sheet, chip filters, and card-stack detail navigation.
- **Desktop (`DesktopShell`)** — Native Studio UI with persistent deep-teal 260px left sidebar, split master-detail panes, dense clinical tables, and disclaimer footer.
- **Web (`WebShell`)** — Modern Web SaaS Portal UI with horizontal top pill navigation bar, KPI summary strip, and centered `max-width: 1320px` dashboard layout.

> You can also preview all 3 UIs from **Settings → 1. Platform UI Mode** on any device.

---

## Features Preserved (100% Parity with Electron JS v1.0.0)

1. **Materia Medica Search** — 50 pre-seeded medicines in Bengali & English, route filter (All / Oral / External / Both), Keynotes, Diseases, Aggravation (`<`), Amelioration (`>`), Action & Usage Method, Dosage & Potency Guide, Remedy Relationships, Edit shortcut, and PDF export.
2. **Symptom Repertorizer** — 42 pre-seeded symptoms across chapters, multi-symptom checkbox selection, ranked remedies by Match Count & Grade Score, suggested dosage, and quick jump to Materia Medica Details.
3. **Composition Builder** — Create/edit/delete compositions, searchable medicine picker, potency selector (`Q`, `6X`, `6C`, `30C`, `200C`, `1M`, `10M`, `LM 0/1`), real-time compatibility alerts (`Q + high potency`, `inimical`, `antidote`, `complementary`), and 5 pre-seeded compositions.
4. **Doctor Rx & Patient History** — Register/search patients, step-by-step visit timeline, **live symptom-based Quick Remedy Suggestions** (with short description, **Details**, **Add to Rx**, and **Cancel**), medicine rows with potency/route/dosage/duration/price, interaction warnings, billing summary (visiting fee + medicine total − discount = grand total + Paid/Due), auto-generated invoice numbers (`INV-YYYYMMDD-<patientId>-<visitNo>`), inline Outcome tracker, Invoice Preview & Print/Save PDF, and Track Report PDF.
5. **Purchase & Stock History** — Add stock entries with searchable medicine picker or custom name, unit/pack type, quantity, supplier, buy/sell price, batch notes, live **Days Running** counter, **Mark Finished**, delete, and PDF report.
6. **Add / Edit Medicine** — Full bilingual CRUD for adding new medicines or editing existing ones with dosage rules.
7. **Settings, Backup & Auto-Update** — App name/tagline/logo upload, clinic & doctor invoice customization, portable **Full JSON Backup / Restore** (100% compatible with the original Electron `export_version: 1` backup files), and GitHub Releases semantic version update checker (`1.0.1` → `1.0.2`).

---

## Quick Start & Setup

### Prerequisites
- Flutter SDK `3.27.x` (stable channel)
- Dart `>=3.3.0 <4.0.0`

### 1. Generate Platform Folders (First Time Only)
Inside the `HomeoCarePro` folder:

```bash
flutter create . --platforms=android,ios,web,windows,macos,linux --project-name=homeocare_pro
flutter pub get
```

### 2. Run Locally on Any Platform
```bash
# Web (Chrome)
flutter run -d chrome

# Desktop (Linux / Windows / macOS)
flutter run -d linux      # or windows / macos

# Mobile (Android Emulator / Device)
flutter run -d android
```

### 3. Run Automated Tests
```bash
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
```

---

## Multi-Platform Production Builds

```bash
# Android APK
flutter build apk --release

# Web (Static / PWA)
flutter build web --release

# Windows Desktop
flutter build windows --release

# Linux Desktop
flutter build linux --release

# macOS Desktop
flutter build macos --release
```

---

## Launching & Auto-Updates via GitHub Releases

1. Create a GitHub repository and push this project.
2. Open `lib/config/app_meta.dart` and replace `YOUR_GITHUB_USERNAME` with your GitHub username (and verify `githubRepo`).
3. To publish a new release (e.g., `v1.0.8`):
   - Bump version in `pubspec.yaml` (`version: 1.0.2+2`), `lib/config/app_meta.dart` (`version = '1.0.2'`, `buildNumber = 2`), and `test/app_meta_test.dart`.
   - Commit, tag, and push:
     ```bash
     git add .
     git commit -m "chore: release v1.0.8"
     git tag v1.0.8
     git push origin main --tags
     ```
4. `.github/workflows/release.yml` automatically builds **Web, Android APK, Windows, Linux, and macOS**. It uses **partial-success publishing**: any platform that succeeds is published immediately, while failed platforms are marked `Pending / On Hold` in the release notes.

---

## Unified Package / Bundle ID (`com.shibaji.homeocarepro`)

All platforms use **`com.shibaji.homeocarepro`** (configured in `lib/config/app_meta.dart` and `.github/workflows/release.yml`).

After generating platform folders locally (or when updating an existing local project), run the bundled helper script once:

```bash
flutter create . --platforms=android,ios,web,windows,macos,linux --org com.shibaji --project-name=homeocare_pro
bash scripts/set_package_id.sh com.shibaji.homeocarepro
flutter clean
flutter pub get
```

This automatically updates:
- **Android**: `build.gradle` / `build.gradle.kts` (`namespace` & `applicationId`), `AndroidManifest.xml` (`android:name=".MainActivity"`), and moves `MainActivity.kt` / `.java` to `com/shibaji/homeocarepro/`
- **iOS**: `ios/Runner.xcodeproj/project.pbxproj` (`PRODUCT_BUNDLE_IDENTIFIER`)
- **macOS**: `macos/Runner/Configs/AppInfo.xcconfig` & `project.pbxproj`
- **Linux**: `linux/CMakeLists.txt` (`APPLICATION_ID`)
- **Windows**: `windows/runner/Runner.rc` (`CompanyName`)

---

## Official GitHub Releases & Auto-Update Repository

- Repository: https://github.com/imshibaji/HomeoCarePro
- Releases & Downloads: https://github.com/imshibaji/HomeoCarePro/releases

---

## Version & Release History

- **v1.0.30 (Build 30)** — Fixed Windows `git checkout` exit code 128 (`invalid path 'android/.../com\/shibaji\/homeocarepro/MainActivity.kt'`): removed Bash 5-incompatible `PKG_PATH="${PKG_ID//./\/}"` in `scripts/set_package_id.sh` and replaced it with cross-platform Python `pkg_id.replace('.', '/')`.
- **v1.0.29 (Build 29)** — Fixed GitHub Actions Dart SDK mismatch: removed pinned `flutter-version: '3.27.x'` from `.github/workflows/release.yml` so all jobs use the latest `stable` Flutter SDK (compatible with `shared_preferences: ^2.5.6`), and added `--no-pub` + `rm -f test/widget_test.dart` to `flutter create`.
- **v1.0.28 (Build 28)** — Upgraded **GitHub Actions CI/CD (`.github/workflows/release.yml`)**: now triggers automatically on every push to **`main`** (as well as `v*.*.*` tags), auto-computes release tag from `pubspec.yaml`, builds all **6 platforms** in parallel (**Web, Android APK, Windows, Linux, macOS, iOS unsigned IPA**), deploys Web app to **GitHub Pages** (`https://imshibaji.github.io/HomeoCarePro/`), and fixes **partial-success publishing** (removed `continue-on-error: true` from build jobs and verifies downloaded files so only succeeded builds publish while failed ones are marked `Pending / On Hold`).
- **v1.0.27 (Build 27)** — Fixed **Night (Dark) Mode** contrast on the **Meds + Visiting Fee / Total** summary box in `prescription_workspace.dart` (replaced hardcoded light-blue `#E0F2FE` with `AppTheme.softBox(context)` & `AppTheme.softBoxBorder(context)`), and added a persistent **`Default Visiting Fee`** field in **Settings** (`AppSettings.defaultVisitingFee`) that auto-fills every new prescription while remaining editable per visit.
- **v1.0.26 (Build 26)** — Made **Quick Remedy Suggestions** cards ultra-compact across all platforms (Mobile, Desktop & Web): removed the `Details` button, added suggested **potency, dosage & frequency** right inside the card, moved **`+ Add`** into a sleek compact top-right pill button, and tightened vertical padding & spacing.
- **v1.0.25 (Build 25)** — Fixed **Night (Dark) Mode** contrast inside **Doctor Rx & History (`prescription_workspace.dart`)**: replaced hardcoded white **Quick Remedy Suggestions** cards with theme-adaptive `AppTheme.panelBg(context)` & `AppTheme.borderColor(context)`, updated suggestion title/Bengali name/description text colors, and brightened dark-teal headings (`Prescriptions & Track Report`, `Quick Remedy Suggestions`, `Total Fee`, `Next Plan`, and prescription left accent borders) with `AppTheme.primaryHeading(context)`.
- **v1.0.24 (Build 24)** — Fixed `DiseaseRemedy.medicineId` compile error in `lib/data/homeo_repository.dart:471` (`diagnoseFromSymptoms` now matches shared remedies by normalized `medicineName` instead of non-existent `medicineId`).
- **v1.0.23 (Build 23)** — Upgraded **Repertory / Symptom Section** into a **3-in-1 Clinical Aid & Diagnosis Engine**: added horizontal **Chapter filter chips** for the 42 symptoms, added **Possible Diseases (Differential Diagnosis)** and **Recommended Medical Tests & Checkups** (aggregated and prioritized by `Essential`, `Recommended`, `If Persistent` urgency) directly inside Repertory results alongside ranked Remedies, added one-tap **`View Disease & Tests`** jump to `Diseases & Remedies`, and fixed remaining Dark Mode contrast issues inside Repertory result cards.
- **v1.0.22 (Build 22)** — Expanded **Diseases & Remedies** seed data to **52 bilingual (English + Bengali) diseases** and **56 unique medical diagnostic tests/checkups**; added `DiseaseTest` model, automatic upgrade backfill, urgency-badged **Recommended Tests & Diagnosis** cards (`Essential`, `Recommended`, `If Persistent`), test-name search, and Add/Edit/Delete test management with global delete confirmation.
- **v1.0.21 (Build 21)** — Fixed `disease_workspace.dart` to call `showSearchableMedicinePicker(...)` via an `OutlinedButton.icon` (matching `composition_workspace.dart`).
- **v1.0.20 (Build 20)** — Added **Disease-First Home Screen (`Diseases & Remedies`)** as the default launch tab across Mobile, Desktop, and Web with **18 pre-seeded bilingual (English + Bengali) diseases** attached to the existing 50 remedies; includes Symptoms (`উপসর্গ`), Causes (`কারণ`), Care & Precautions, potency/route/dosage notes, quick jump to full Materia Medica, and full Add/Edit/Delete CRUD with global delete confirmation.
- **v1.0.19 (Build 19)** — Hidden `Create & Manage Remedy Compositions` form by default (shows only Saved Compositions list until `+ New` or Edit is tapped), improved Dark Mode composition colors, and added a global theme-aware **Delete Confirmation Dialog** (`showDeleteConfirmation`) across all delete buttons in the app (`Composition`, `Prescription`, and `Purchase & Stock`).
- **v1.0.18 (Build 18)** — Moved **Version & Release History** to the very end of `README.md` and removed it completely from `DEVELOPER_GUIDE.md`.
- **v1.0.17 (Build 17)** — Reorganized `DEVELOPER_GUIDE.md` so **Version & Release History** (`Section 8`) sits at the **very end** of the document after all setup, GitHub, Google Play Store, and Apple App Store (iOS) guides; renumbered Sections 4–7 sequentially.
- **v1.0.16 (Build 16)** — Fixed the **50px vertical `RenderFlex` overflow** in the Add New Patient form (`prescription_workspace.dart:233`) when the mobile soft keyboard opens by wrapping the form in `Flexible + SingleChildScrollView`, hiding the patient list flex slot while the form is expanded, and replacing remaining light-only borders/text colors in the Patients panel for Dark Mode.
- **v1.0.15 (Build 15)** — Removed invalid enclosing `const` keywords on `Expanded` in `prescription_workspace.dart` and `TableRow` in `invoice_preview_dialog.dart` (plus full-project `const` ancestor audit for all `AppTheme.*(context)` helpers).
- **v1.0.14 (Build 14)** — Overhauled **Night (Dark) Mode** contrast & color composition across the entire app: added semantic theme-aware helpers in `AppTheme`, dark `DataTableThemeData`, dark-adaptive `AppBadge` and `AlertBanner` (`Aggravation`, `Amelioration`), fixed invisible text in the `Action & Route` card and `Dosage` table header, swept hardcoded light colors across all shared workspaces, and redesigned the **Edit** button into a sleek compact inline badge-style action button.
- **v1.0.13 (Build 13)** — Configured live GitHub Releases repository (`https://github.com/imshibaji/HomeoCarePro`) in `AppMeta` & `test/app_meta_test.dart`, and expanded `DEVELOPER_GUIDE.md` with complete end-to-end step-by-step publishing, signing, verification, and auto-update guides for **GitHub**, **Google Play Store (Android)**, and **Apple App Store (iPhone / iOS)**.
- **v1.0.12 (Build 12)** — Fixed missing `child: FeatureWorkspaceRouter(` wrapper and unmatched brackets inside `lib/ui/mobile/mobile_shell.dart` introduced when adding the update notification banner in v1.0.11; verified strict delimiter balance (`()`, `[]`, `{}`) across all Dart files.
- **v1.0.11 (Build 11)** — Bundled custom **HomeoCare Pro** app logo (`assets/icon/app_icon.png`), Web PWA icons, and Play Store graphics (`store_assets/play_store_icon_512x512.png`, `feature_graphic_1024x500.png`, promotional screenshots); configured `flutter_launcher_icons`; upgraded `UpdateService` for silent startup auto-check, platform-specific GitHub Releases asset matching, release notes, and mobile/desktop update banners; and added full **Google Play Store Publishing & GitHub Auto-Update** guides to `DEVELOPER_GUIDE.md`.
- **v1.0.10 (Build 10)** — Added persistent **Auto / Day / Night** theme mode (`AppThemeMode`) across Desktop, Mobile, and Web shells with separate Day (Light) and Night (Dark) themes in `AppTheme`, quick one-tap switcher buttons in all 3 shell headers/sidebars, and a full `Appearance (Day / Night / Auto)` selector in `SettingsWorkspace`.
- **v1.0.9 (Build 9)** — Standardized unified package/bundle ID **`com.shibaji.homeocarepro`** across all platforms: added `AppMeta.packageId`, created `scripts/set_package_id.sh` (Android/iOS/macOS/Linux/Windows auto-updater & `MainActivity` mover), updated `.github/workflows/release.yml` CI jobs to apply the ID automatically, and updated `test/app_meta_test.dart`.
- **v1.0.8 (Build 8)** — Migrated `file_picker` to `^13.1.0` (`FilePicker.pickFile` + `readAsBytes`), updated `shared_preferences: ^2.5.6` and `printing: ^5.14.3` for AGP 9.0+ Built-in Kotlin & Android API 36/37 compatibility, and added defensive `try/catch/finally` in `HomeoController.initialize()`.
- **v1.0.7 (Build 7)** — Upgraded `file_picker` from `^8.1.4` to `^10.3.8` in `pubspec.yaml` to resolve the Android `compileSdk 36` mismatch with `:flutter_plugin_android_lifecycle`.
- **v1.0.6 (Build 6)** — Wrapped Desktop & Web search bar rows in `medicine_workspace.dart` with `LayoutBuilder` and auto-compacted the `DesktopShell` sidebar on windows `< 820px` to eliminate remaining `RenderFlex` overflows.
- **v1.0.5 (Build 5)** — Added responsive `LayoutBuilder` stacking (< 720–760px) in `medicine_workspace.dart`, `repertory_workspace.dart`, and `prescription_workspace.dart`, and converted the detail card header `Row` to a `Wrap` to eliminate narrow-window `RenderFlex` overflows.
- **v1.0.4 (Build 4)** — Fixed `RenderFlex` overflow errors in all 10 `DropdownButtonFormField` widgets by adding `isExpanded: true`, widened dropdown containers, and wrapped WebShell KPI pills in `Flexible`.
- **v1.0.3 (Build 3)** — Fixed relative import path in `lib/ui/shared/app_badges.dart` (`../models/homeo_models.dart` → `../../models/homeo_models.dart`) and verified zero broken relative imports across `lib/`.
- **v1.0.2 (Build 2)** — Fixed Flutter 3.27+/3.32+ compile error in `lib/config/app_theme.dart` by updating `CardTheme(...)` to `CardThemeData(...)` across Desktop, Mobile, and Web themes.
- **v1.0.1 (Build 1)** — Initial complete JavaScript/Electron → Flutter multi-platform conversion:
  - Separate distinct UI shells for **Mobile** (bottom nav + bottom sheets), **Desktop** (deep-teal sidebar studio), and **Web** (top pill nav + KPI strip portal).
  - Full feature parity: Materia Medica (50 remedies), Repertorizer (42 symptoms), Composition Builder (5 saved + live compatibility alerts), Doctor Rx & Billing with live Quick Remedy Suggestions, Purchase & Stock History, Add/Edit Medicine, Settings & Branding, Electron-compatible JSON Backup/Restore, PDF export/printing, and GitHub Releases auto-update checker.
  - Added automated tests and partial-success multi-platform GitHub Actions workflow.

---
