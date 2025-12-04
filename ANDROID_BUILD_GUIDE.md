# Android Build Guide for Flowva Tasks App

Complete instructions for building Android APK and App Bundle for Play Store.

---

## Prerequisites

- Flutter SDK 3.0.0+
- Android SDK (API 21+)
- Gradle 7.0+
- Java Development Kit (JDK) 11+
- Supabase credentials
- Signing keystore (for release builds)

---

## Part 1: Quick Debug Build

For testing on device/emulator:

```bash
# Get dependencies
flutter pub get

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Build debug APK
flutter build apk --debug

# Output: build/app/outputs/flutter-apk/app-debug.apk
```

Install on device:
```bash
flutter install -d <device-id>
```

---

## Part 2: Release Build (Simple)

For quick release testing:

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

---

## Part 3: Signed Release APK

For submission to Play Store.

### 3.1 Create Keystore (One-time)

```bash
keytool -genkey -v -keystore ~/flowva-release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias flowva-key
```

When prompted:
- **Keystore password**: Enter strong password (e.g., `MySecurePass123!`)
- **Key password**: Same as above (or different)
- **First and Last Name**: Your name
- **Organization Unit**: Your company/team
- **Organization**: Your company
- **City**: Your city
- **State/Province**: Your state
- **Country**: Your country code (e.g., US)

Save the keystore path and password securely.

### 3.2 Configure Gradle (android/app/build.gradle)

Add signing config:

```gradle
android {
    ...
    signingConfigs {
        release {
            keyAlias = System.getenv("KEY_ALIAS") ?: "flowva-key"
            keyPassword = System.getenv("KEY_PASSWORD") ?: ""
            storeFile = file(System.getenv("KEYSTORE_PATH") ?: "")
            storePassword = System.getenv("KEYSTORE_PASSWORD") ?: ""
        }
    }

    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### 3.3 Build Signed APK

```bash
# Set environment variables
export KEYSTORE_PATH="$HOME/flowva-release-key.jks"
export KEYSTORE_PASSWORD="MySecurePass123!"
export KEY_ALIAS="flowva-key"
export KEY_PASSWORD="MySecurePass123!"
export SUPABASE_URL="your-supabase-url"
export SUPABASE_ANON_KEY="your-anon-key"

# Build
flutter build apk --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### 3.4 Verify Signature

```bash
jarsigner -verify -verbose -certs \
  build/app/outputs/flutter-apk/app-release.apk
```

Should show "jar verified OK".

---

## Part 4: App Bundle for Play Store

Recommended for Play Store (smaller download):

### 4.1 Build App Bundle

```bash
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### 4.2 Verify Bundle

```bash
# Install bundletool
wget https://github.com/google/bundletool/releases/latest/download/bundletool-all.jar

# Validate bundle
java -jar bundletool-all.jar validate --bundle=build/app/outputs/bundle/release/app-release.aab
```

---

## Part 5: Upload to Play Store

### 5.1 Setup Play Store

1. Go to [Google Play Console](https://play.google.com/console)
2. Create new app (or use existing)
3. Fill in:
   - **App name**: "Flowva Tasks"
   - **App ID**: `com.udogad.flowva_tasks_app`
   - **App type**: Application
   - **Default language**: English

### 5.2 Fill in Store Details

1. **App Details**:
   - Short description: "Manage tasks in real-time with offline support"
   - Full description: (from README.md features)
   - Category: Productivity
   - Content rating: Everyone

2. **Graphics**:
   - Add icon (192×192 PNG)
   - Add screenshots (1080×1920 PNG, min 2)
   - Add feature graphic (1024×500 PNG)
   - Add video (optional)

3. **Privacy Policy**:
   - Add privacy policy URL
   - Contact email

4. **Content Rating Questionnaire**:
   - Complete the form (usually "Everyone" for task apps)

### 5.3 Release APK/Bundle

1. Go to **Release** → **Production**
2. Click **Create New Release**
3. Upload `app-release.aab` (App Bundle)
4. Add release notes:
   ```
   Flowva Tasks v1.0.0

   - Secure task management with Supabase
   - Real-time sync across devices
   - Offline support with automatic sync
   - Material Design 3 UI
   - Email/password authentication
   ```
5. **Review** the release details
6. **Submit for Review**

### 5.4 Wait for Review

- Initial review: 2–24 hours
- After approval: App appears in Play Store
- Users can download and install

---

## Part 6: Subsequent Releases

### 6.1 Update Version

Edit `pubspec.yaml`:

```yaml
version: 1.0.1+2  # Change from 1.0.0+1
```

Format: `major.minor.patch+buildNumber`

### 6.2 Update Changelog

Edit `CHANGELOG.md`:

```markdown
## [1.0.1] - 2024-12-11

### Fixed
- Fixed task sync issues
- Improved error handling

### Changed
- Updated UI colors
```

### 6.3 Build & Upload

```bash
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY

# Upload to Play Console (same steps as 5.3)
```

---

## Troubleshooting

### Build fails: "keystore not found"

```bash
# Check keystore path
ls -la ~/flowva-release-key.jks

# Set correct path
export KEYSTORE_PATH="$HOME/flowva-release-key.jks"
```

### Build fails: "invalid keystore format"

- Keystore is corrupted or password is wrong
- Recreate keystore with correct password

### APK won't install: "App not installed"

```bash
# Check ABI compatibility
flutter build apk --release --split-per-abi
```

Installs arm64 version (smallest).

### Play Store upload fails: "Signature mismatch"

- Use same keystore for all builds
- Don't change `android/app/build.gradle` between releases
- Never lose the keystore file

### App crashes on Play Store but works locally

- May be obfuscation issue
- Check ProGuard rules in `android/app/proguard-rules.pro`
- Run on physical device (not just emulator)

---

## Best Practices

✅ **DO:**
- Keep keystore file backed up safely
- Save keystore password securely
- Use signed APK for testing before uploading
- Test on multiple device versions
- Increment version number for each release
- Update CHANGELOG with each release

❌ **DON'T:**
- Commit keystore to Git
- Lose the keystore file (can't update app after)
- Use same password for all keys
- Build with --release without proper signing
- Skip testing before Play Store upload
- Change package name after upload (creates new app)

---

## File Locations

| File | Location |
|------|----------|
| Keystore | `~/.flowva-release-key.jks` (home directory) |
| Debug APK | `build/app/outputs/flutter-apk/app-debug.apk` |
| Release APK | `build/app/outputs/flutter-apk/app-release.apk` |
| App Bundle | `build/app/outputs/bundle/release/app-release.aab` |
| Gradle config | `android/app/build.gradle` |
| Manifest | `android/app/src/main/AndroidManifest.xml` |

---

## Performance Tips

- Use `--split-per-abi` for smaller APKs
- App Bundle is preferred (automatic ABI splitting)
- Enable ProGuard/R8 obfuscation for release
- Monitor app size in Play Console
- Test on low-end devices (minimum API 21)

---

## Resources

- [Google Play Console](https://play.google.com/console)
- [Flutter Build Documentation](https://flutter.dev/docs/deployment/android)
- [Android Signing Docs](https://developer.android.com/studio/publish/app-signing)

---

**Time Estimate**: 
- First build: 15 minutes
- Subsequent builds: 5 minutes
- Play Store review: 2–24 hours
