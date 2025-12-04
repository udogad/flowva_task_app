# Setup Instructions for Flowva Tasks App

Complete step-by-step instructions to get the project ready for development and deployment.

## Prerequisites

- Flutter SDK >= 3.0.0
- Dart >= 3.0.0
- Android SDK (for Android builds)
- Xcode 13+ (for iOS builds, macOS only)
- Git
- Free Supabase account

## Part 1: Environment Setup

### 1.1 Install Flutter

```bash
# Check if Flutter is installed
flutter --version

# If not, install from https://flutter.dev/docs/get-started/install
```

### 1.2 Verify Installation

```bash
flutter doctor
```

All items should show green checkmarks. Address any issues before proceeding.

## Part 2: Project Setup

### 2.1 Clone Repository

```bash
git clone https://github.com/yourusername/flowva_tasks_app.git
cd flowva_tasks_app
```

### 2.2 Get Dependencies

```bash
flutter clean
flutter pub get
```

### 2.3 Generate Code

This generates code for Freezed models and JSON serialization:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 2.4 Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Edit with your Supabase credentials
# nano .env  (or use your editor)
```

Edit `.env` and fill in:

```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIs...your-key
```

## Part 3: Supabase Setup

### 3.1 Create Supabase Project

1. Go to [supabase.com](https://supabase.com)
2. Click "New Project"
3. Fill in:
   - **Name**: `flowva-tasks`
   - **Database Password**: Strong password
   - **Region**: Your region
4. Click "Create new project"
5. Wait 1–2 minutes for setup

### 3.2 Get Credentials

1. Go to **Settings** → **API**
2. Copy **Project URL** (e.g., `https://xxxxx.supabase.co`)
3. Copy **Anon Key**
4. Paste into `.env` file

### 3.3 Create Database Schema

1. In Supabase dashboard, go to **SQL Editor**
2. Click **New Query**
3. Copy the SQL from [README.md](README.md) → Setup Supabase → Create Database Schema
4. Click **Run**
5. Verify tables are created in **Table Editor**

## Part 4: Development

### 4.1 Run on Emulator/Device

**Android:**
```bash
# Start Android emulator
flutter emulators --launch android_default

# Run app
flutter run --dart-define=SUPABASE_URL=$(grep SUPABASE_URL .env | cut -d '=' -f2) \
            --dart-define=SUPABASE_ANON_KEY=$(grep SUPABASE_ANON_KEY .env | cut -d '=' -f2)
```

**iOS:**
```bash
# Start iOS simulator
open -a Simulator

# Run app
flutter run --dart-define=SUPABASE_URL=$(grep SUPABASE_URL .env | cut -d '=' -f2) \
            --dart-define=SUPABASE_ANON_KEY=$(grep SUPABASE_ANON_KEY .env | cut -d '=' -f2)
```

**Physical Device:**
```bash
flutter devices  # List devices
flutter run -d <device-id> --dart-define=...
```

### 4.2 Verify Installation

1. **Signup**: Create account with test email
2. **Create Task**: Tap + button
3. **Edit Task**: Tap task tile
4. **Delete Task**: Tap task → delete icon
5. **Check Supabase**: Verify data in dashboard

## Part 5: Testing

### 5.1 Run All Tests

```bash
flutter test
```

### 5.2 Run Tests with Coverage

```bash
flutter test --coverage
```

### 5.3 View Coverage Report

```bash
# macOS
open coverage/lcov.info

# Linux
genhtml coverage/lcov.info -o coverage/html
xdg-open coverage/html/index.html
```

## Part 6: Code Quality

### 6.1 Run Analyzer

```bash
flutter analyze
```

Fix any errors before committing.

### 6.2 Format Code

```bash
flutter format .
```

### 6.3 Pre-commit Checklist

- [ ] `flutter analyze` passes (no errors)
- [ ] `flutter test` passes (all tests)
- [ ] `flutter format .` applied
- [ ] No hardcoded secrets
- [ ] `.env` is in `.gitignore`

## Part 7: Version Control

### 7.1 Initialize Git (First Time)

```bash
git init
git config user.name "Your Name"
git config user.email "your@email.com"
```

### 7.2 Create First Commit

```bash
git add .
git commit -m "Initial commit: Flowva Tasks v1.0.0

- Clean Architecture (Domain/Data/Presentation)
- Riverpod state management
- Supabase authentication & realtime sync
- Offline support with Hive caching
- Material Design 3 UI
- Comprehensive tests & CI/CD"
```

### 7.3 Add Remote & Push

```bash
git remote add origin https://github.com/yourusername/flowva_tasks_app.git
git branch -M main
git push -u origin main
```

## Part 8: Build & Deploy

### 8.1 Build Debug APK

```bash
flutter build apk --debug
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

### 8.2 Build Release APK

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=$(grep SUPABASE_URL .env | cut -d '=' -f2) \
  --dart-define=SUPABASE_ANON_KEY=$(grep SUPABASE_ANON_KEY .env | cut -d '=' -f2)
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### 8.3 Build App Bundle (for Play Store)

```bash
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=$(grep SUPABASE_URL .env | cut -d '=' -f2) \
  --dart-define=SUPABASE_ANON_KEY=$(grep SUPABASE_ANON_KEY .env | cut -d '=' -f2)
```

Output: `build/app/outputs/bundle/release/app-release.aab`

For detailed deployment steps, see [DEPLOYMENT.md](DEPLOYMENT.md).

## Part 9: Troubleshooting

### Flutter Doctor Issues

```bash
flutter doctor --verbose
```

Address each issue reported.

### Build Failures

```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Supabase Connection Issues

- Verify URL and Anon Key in `.env`
- Check RLS policies in Supabase dashboard
- Ensure network connectivity
- Check app logs: `flutter logs`

### Test Failures

```bash
flutter test -v
```

## Part 10: Next Steps

1. ✅ Complete Parts 1–5 above
2. 📚 Read [README.md](README.md) for architecture overview
3. 🎬 Record demo using [DEMO.md](DEMO.md) script
4. 💼 Submit using [HIRING_EMAIL.md](HIRING_EMAIL.md) template
5. 🚀 Deploy using [DEPLOYMENT.md](DEPLOYMENT.md)

## Help & Resources

| Topic | Link |
|-------|------|
| Flutter Docs | https://flutter.dev/docs |
| Supabase Docs | https://supabase.com/docs |
| Riverpod | https://riverpod.dev |
| GitHub Issues | https://github.com/yourusername/flowva_tasks_app/issues |

---

**Estimated Time**: 15–20 minutes total

Good luck! 🚀
