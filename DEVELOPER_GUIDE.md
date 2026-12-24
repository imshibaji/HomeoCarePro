# HomeoCare Pro — Developer Guide & Maintenance Runbook

## 1. Architecture & File Structure

```text
HomeoCarePro/
├── pubspec.yaml                                  # Version 1.0.8+8, dependencies, assets
├── analysis_options.yaml                         # Dart lint rules
├── README.md                                     # Setup, build & GitHub release guide
├── DEVELOPER_GUIDE.md                            # Architecture, contracts, troubleshooting & changelog
├── .github/workflows/release.yml                 # Multi-platform CI/CD with partial-success releases
├── assets/data/seed_data.json                    # Lossless Bengali/English seed DB (from Electron seedData.js)
├── web/                                          # Web index.html (Noto Sans Bengali) & manifest.json
├── lib/
│   ├── main.dart                                 # App bootstrap & splash screen
│   ├── config/
│   │   ├── app_meta.dart                         # Version (1.0.8), buildNumber (8), edition flag (PREMIUM/FREE), GitHub repo
│   │   ├── app_constants.dart                    # Potency/route/unit/gender/outcome enums & UiPlatformMode
│   │   └── app_theme.dart                        # Separate themes for Desktop, Mobile, and Web
│   ├── models/
│   │   └── homeo_models.dart                     # Strongly typed models matching original SQLite tables
│   ├── data/
│   │   └── homeo_repository.dart                 # Offline CRUD, bilingual search, repertory, warnings, JSON backup/restore
│   ├── services/
│   │   ├── pdf_service.dart                      # Cross-platform PDF export (Medicine, Invoice, Track Report, Stock)
│   │   └── update_service.dart                   # GitHub Releases semantic version checker
│   ├── state/
│   │   └── homeo_controller.dart                 # Shared ChangeNotifier state controller
│   └── ui/
│       ├── platform_router.dart                  # Routes Android/iOS -> Mobile, Web -> Web, Desktop OS -> Desktop
│       ├── desktop/desktop_shell.dart            # Deep teal sidebar Desktop Studio shell
│       ├── mobile/mobile_shell.dart              # Mobile-first bottom nav + More sheet shell
│       ├── web/web_shell.dart                    # Modern SaaS top horizontal pill nav + KPI strip shell
│       └── shared/
│           ├── app_badges.dart                   # Badges, alert banners, base64 logo avatar
│           ├── searchable_medicine_picker.dart   # Bottom sheet (Mobile) / Dialog (Desktop & Web)
│           ├── invoice_preview_dialog.dart       # Customized clinic invoice modal + PDF button
│           ├── feature_workspaces.dart           # Tab router with LayoutVariant enum
│           ├── medicine_workspace.dart           # Materia Medica Search (distinct Mobile/Desktop/Web layouts)
│           ├── repertory_workspace.dart          # Symptom Repertorizer (tabbed Mobile / split Desktop & Web)
│           ├── composition_workspace.dart        # Composition Builder + real-time interaction warnings
│           ├── prescription_workspace.dart       # Doctor Rx, live symptom suggestions, billing & outcomes
│           ├── purchases_workspace.dart          # Purchase & Stock duration history
│           ├── add_edit_medicine_workspace.dart  # Add / Edit Medicine form
│           └── settings_workspace.dart           # UI mode switcher, branding, JSON backup/restore, updates
└── test/
    ├── app_meta_test.dart                        # Verifies version 1.0.8 & semantic version comparator
    └── homeo_logic_test.dart                     # Verifies seeding, search, repertory, warnings & backup schema
```

---

## 2. Important Code Contracts

- **Database Persistence (`HomeoRepository`)**
  - Uses `SharedPreferences` key `homeocare_pro_db_v1` storing the exact JSON structure exported by `electron/database.js` (`export_version: 1`).
  - This eliminates native C++/SQLite build errors on Windows, Linux, Android, iOS, and Web while staying **100% migration-compatible** with Electron `.json` backups.
- **Edition Flag (`AppMeta.appEdition`)**
  - `'PREMIUM'` enables GitHub Releases update checking.
  - `'FREE'` hides/disables live update checks cleanly (matching `electron/editionConfig.js`).
- **Versioning Contract**
  - Always bump version together in:
    1. `pubspec.yaml` (`version: X.Y.Z+BUILD`)
    2. `lib/config/app_meta.dart` (`version`, `buildNumber`)
    3. `test/app_meta_test.dart`
    4. `README.md` (append release note at the very end).
- **Adding New Features in Future Versions (1.0.2, 1.0.3, ...)**
  - Add new fields/tables inside `lib/models/homeo_models.dart` and `lib/data/homeo_repository.dart`.
  - Expose methods on `HomeoController`.
  - Update the corresponding workspace inside `lib/ui/shared/` — Desktop, Mobile, and Web shells automatically stay in sync!

---

## 3. Manual Bug-Fix Runbook & Troubleshooting

| Issue | Likely Cause | Fix |
| :--- | :--- | :--- |
| `MissingPluginException` on first run | Platform runner folders not generated yet | Run `flutter create . --platforms=android,ios,web,windows,macos,linux --project-name=homeocare_pro && flutter pub get`. |
| Bengali text shows boxes on Desktop/PDF | Missing Noto Sans Bengali font installed on OS | Install `fonts-noto-core` (Linux) or bundle a `.ttf` font under `assets/fonts/` and register in `pubspec.yaml`. Web already loads Google Fonts Noto Sans Bengali via `web/index.html`. |
| Restore JSON backup fails | File missing `tables.medicines` array | Confirm the file is an unmodified `export_version: 1` backup exported from HomeoCare Pro (Electron or Flutter). |
| GitHub update check shows unconfigured message | `AppMeta.githubOwner` is still placeholder | Replace `'YOUR_GITHUB_USERNAME'` in `lib/config/app_meta.dart` with your actual GitHub username and push a `vX.Y.Z` tag. |
| `ClassNotFoundException: com.shibaji.homeocarepro.MainActivity` | Android `namespace` / `MainActivity` path does not match `AndroidManifest.xml` | Run `bash scripts/set_package_id.sh com.shibaji.homeocarepro && adb uninstall com.example.homeocare_pro && flutter clean && flutter pub get`. |
| One CI platform fails in GitHub Actions | Runner SDK / toolchain mismatch | Other passing platforms still release automatically; inspect the failed job log and re-run only that job. |

---

## 4. Custom Launcher Icons & Store Assets Setup

All custom branding graphics are bundled in the project:
- `assets/icon/app_icon.png` (`1024×1024`) — master launcher icon & in-app logo fallback.
- `store_assets/play_store_icon_512x512.png` (`512×512`) — exact Google Play Console app icon.
- `store_assets/feature_graphic_1024x500.png` (`1024×500`) — exact Google Play Console feature graphic.
- `store_assets/screenshot_mobile_day_materia_medica.png` — Day Mode phone store screenshot.
- `store_assets/screenshot_mobile_night_rx_billing.png` — Night Mode phone store screenshot.
- `store_assets/screenshot_desktop_web_showcase.png` — Desktop & Web showcase graphic.
- `web/icons/Icon-192.png`, `web/icons/Icon-512.png`, `web/favicon.png` — Web PWA icons.

Generate **all** Android, iOS, Web, Windows, and macOS icons from `assets/icon/app_icon.png` in one command:
```bash
flutter pub get
dart run flutter_launcher_icons
```

---

## 5. GitHub Repository, CI/CD & Live Auto-Update Guide

**Configured Repository:** `https://github.com/imshibaji/HomeoCarePro`  
**Live Update API:** `https://api.github.com/repos/imshibaji/HomeoCarePro/releases/latest`  
**Releases Page:** `https://github.com/imshibaji/HomeoCarePro/releases`

### Step 1: Connect Local Project & Push to GitHub
```bash
git init
git branch -M main
git remote add origin https://github.com/imshibaji/HomeoCarePro.git
git add .
git commit -m "Initial HomeoCare Pro v1.0.13 release"
git push -u origin main
```

### Step 2: Enable GitHub Actions Write Permissions (Required ONCE)
1. Open `https://github.com/imshibaji/HomeoCarePro/settings/actions`.
2. Scroll to **Workflow permissions**.
3. Select **Read and write permissions** → click **Save**.

### Step 3: Trigger Multi-Platform Build & Release
Every time you want to ship a new version (e.g., `1.0.14`):
1. Bump version sequentially in `pubspec.yaml` (`1.0.14+14`), `lib/config/app_meta.dart`, `test/app_meta_test.dart`, `README.md`, and this file.
2. Verify locally:
   ```bash
   flutter analyze --no-fatal-infos --no-fatal-warnings
   flutter test
   ```
3. Commit and push the version tag:
   ```bash
   git add .
   git commit -m "Release v1.0.14"
   git tag v1.0.14
   git push origin main --tags
   ```
4. GitHub Actions (`.github/workflows/release.yml`) automatically:
   - Applies unified package ID **`com.shibaji.homeocarepro`** on every platform.
   - Builds **Web**, **Android APK**, **Windows**, **Linux**, and **macOS** in parallel with **partial-success** publishing (`Pending / On Hold` if any single platform fails).
   - Attaches assets to the GitHub Release:
     - `homeocare-pro-android.apk`
     - `homeocare-pro-windows.zip`
     - `homeocare-pro-macos.zip`
     - `homeocare-pro-linux.zip`
     - `homeocare-pro-web.zip`

### Step 4: Verify Live Auto-Update Check
Open in browser or run:
```bash
curl -s https://api.github.com/repos/imshibaji/HomeoCarePro/releases/latest | head -n 40
```
Once published, every installed HomeoCare Pro app checks on startup (`UpdateService.checkForUpdates(silent: true)`), displays the **Update Available** banner in Desktop/Mobile shells, matches the right OS asset, and offers a one-tap download link + install guide inside **Settings → 4. Software Updates**.

---

## 6. Google Play Store (Android) Complete Publishing Guide

**Package Name (`applicationId`):** `com.shibaji.homeocarepro`

### Step 1: Apply Package ID & Icons
```bash
bash scripts/set_package_id.sh com.shibaji.homeocarepro
flutter pub get
dart run flutter_launcher_icons
```

### Step 2: Generate Upload Keystore (ONE TIME — back up safely!)
```bash
keytool -genkey -v -keystore ~/homeocarepro-upload-keystore.jks   -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
> Keep `homeocarepro-upload-keystore.jks` and both passwords backed up safely in a password manager. Never commit `.jks` or `key.properties` to Git.

### Step 3: Verify Keystore & SHA Fingerprints
```bash
keytool -list -v -keystore ~/homeocarepro-upload-keystore.jks -alias upload
```
Check that:
- Alias name is `upload`
- Algorithm is `RSA 2048-bit`
- Save the `SHA-1` and `SHA-256` fingerprints (needed if you later integrate Firebase/Google Sign-In).

### Step 4: Create `android/key.properties`
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=/Users/YOUR_USER/homeocarepro-upload-keystore.jks
```
Confirm `.gitignore` includes `android/key.properties` and `*.jks`.

### Step 5: Configure Release Signing in `android/app/build.gradle.kts`
Add near the top (after `plugins { ... }`):
```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
```
Inside `android { ... }`:
```kotlin
signingConfigs {
    create("release") {
        keyAlias = keystoreProperties.getProperty("keyAlias")
        keyPassword = keystoreProperties.getProperty("keyPassword")
        storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
        storePassword = keystoreProperties.getProperty("storePassword")
    }
}
buildTypes {
    getByName("release") {
        signingConfig = signingConfigs.getByName("release")
        isMinifyEnabled = false
        isShrinkResources = false
    }
}
```

### Step 6: Pre-Upload Verification Checklist
- [ ] `pubspec.yaml` `versionCode` (number after `+`) is strictly higher than the previous Play upload (e.g., `1.0.13+13` → `1.0.14+14`).
- [ ] `android/app/build.gradle.kts` has `namespace = "com.shibaji.homeocarepro"` and `applicationId = "com.shibaji.homeocarepro"`.
- [ ] `android/app/src/main/AndroidManifest.xml` has `android:name=".MainActivity"`.
- [ ] `flutter analyze --no-fatal-infos --no-fatal-warnings` passes.
- [ ] `flutter test` passes.

### Step 7: Build Signed App Bundle (`.aab`)
```bash
flutter clean
flutter pub get
flutter build appbundle --release
```
Verify the signed output exists and inspect signature:
```bash
ls -lh build/app/outputs/bundle/release/app-release.aab
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab | tail -n 10
```

### Step 8: Upload & Launch on Google Play Console
1. **Create App**: Name `HomeoCare Pro`, Default Language `English`, Type `App`, Free/Paid.
2. **Policy & Declarations**:
   - **App Access**: All functionality works offline without login.
   - **Ads**: No ads.
   - **Content Rating**: Complete IARC questionnaire.
   - **Data Safety**: Data stays locally on device (offline `SharedPreferences`), no data collected on external servers.
   - **Health / Medical Disclaimer**: Declare as clinical reference tool for registered practitioners.
3. **Store Listing Assets**:
   - App Icon (`512×512`): `store_assets/play_store_icon_512x512.png`
   - Feature Graphic (`1024×500`): `store_assets/feature_graphic_1024x500.png`
   - Phone Screenshots: `store_assets/screenshot_mobile_day_materia_medica.png`, `store_assets/screenshot_mobile_night_rx_billing.png`
4. **Release Track**:
   - Upload `app-release.aab` to **Internal testing** first to verify install & launch on a real Android phone.
   - For new personal developer accounts, complete **Closed testing** (12 testers opted in for 14 continuous days).
   - Promote to **Production** and submit for review.
5. **Play Store Update Policy Note**: Google Play **forbids** sideloading APK updates from GitHub inside Play Store builds. Ship Play Store updates directly through Play Console (never prompt Play Store users to download an external APK).

---

## 7. Apple App Store / iPhone (iOS) Complete Publishing Guide

**Bundle Identifier:** `com.shibaji.homeocarepro`  
**Requirement:** A Mac running **Xcode** (latest stable) + an active **Apple Developer Program** membership (\$99/year).

### Step 1: Apply Unified Bundle ID & Generate iOS Icons
```bash
bash scripts/set_package_id.sh com.shibaji.homeocarepro
flutter pub get
dart run flutter_launcher_icons
```

### Step 2: Configure Signing in Xcode
1. Open the iOS workspace in Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```
2. Select **Runner** in the left navigator → **Signing & Capabilities** tab.
3. Check **Automatically manage signing**.
4. Select your **Team** (your Apple Developer account).
5. Confirm **Bundle Identifier** is **`com.shibaji.homeocarepro`**.
6. Under **General → Display Name**, confirm **`HomeoCare Pro`**.
7. Confirm **Version** (`1.0.13`) and **Build** (`13`) match `pubspec.yaml`.

### Step 3: Verify `ios/Runner/Info.plist`
Ensure required usage descriptions exist (needed because `file_picker` lets users upload a clinic logo / restore JSON backups):
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Select a clinic logo image for branding and prescription invoices.</string>
<key>NSCameraUsageDescription</key>
<string>Optionally capture a clinic logo or document image.</string>
<key>UIFileSharingEnabled</key>
<true/>
```

### Step 4: Pre-Upload Verification & CocoaPods Sync
```bash
cd ios
pod install --repo-update
cd ..
flutter test
flutter build ios --release --no-codesign
```
*(If `pod install` passes and `--no-codesign` succeeds, your Dart & native iOS code are 100% healthy.)*

### Step 5: Create App Record in App Store Connect
1. Visit `https://appstoreconnect.apple.com` → **My Apps → `+` → New App**.
2. Platform: **iOS**, Name: **HomeoCare Pro**, Primary Language: **English (U.S.)**.
3. Bundle ID: **`com.shibaji.homeocarepro`**, SKU: `homeocarepro-ios`.

### Step 6: Build Signed IPA & Upload to TestFlight / App Store
**Option A (Recommended — CLI):**
```bash
flutter build ipa --release
```
Upload `build/ios/ipa/*.ipa` using Apple **Transporter** app (from Mac App Store) or via Xcode.

**Option B (Xcode GUI):**
1. Run `open ios/Runner.xcworkspace`.
2. Select destination **Any iOS Device (arm64)**.
3. Menu bar → **Product → Archive**.
4. When Organizer opens, click **Distribute App → App Store Connect → Upload**.

### Step 7: TestFlight & App Store Submission
1. Wait 5–15 minutes for Apple processing, then open **App Store Connect → TestFlight**.
2. Enable **Internal Testing** and install **HomeoCare Pro** on your real iPhone to test Day/Night Mode, Materia Medica, Repertory, PDF printing, and JSON Backup/Restore.
3. Fill out **App Store Listing**:
   - Screenshots (6.7" iPhone + optional iPad)
   - App Privacy Questionnaire (data stays offline on device)
   - Medical disclaimer note in Description & **App Review Information**
   - Support URL (`https://github.com/imshibaji/HomeoCarePro`)
4. Select the processed build and click **Add for Review → Submit to App Review**.
