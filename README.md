# Flowva Tasks App

A production-ready Flutter task management application showcasing **Clean Architecture**, **Riverpod** state management, **Supabase** backend integration, and **Hive** local caching with offline support.

## 🚀 Quick Features

- ✅ **Email/Password Authentication** via Supabase
- ✅ **Task CRUD Operations** with optimistic UI updates
- ✅ **Realtime Sync** using Supabase Realtime subscriptions
- ✅ **Offline Support** with local Hive cache and sync queue
- ✅ **Clean Architecture** (Domain → Data → Presentation)
- ✅ **Riverpod** for reactive state management
- ✅ **Go Router** for type-safe navigation
- ✅ **Material Design 3** with light/dark theme support
- ✅ **Secure Storage** for auth tokens
- ✅ **Unit & Widget Tests** with mocking
- ✅ **CI/CD** with GitHub Actions

## 📋 Table of Contents

1. [Quick Start](#quick-start)
2. [Setup Supabase](#setup-supabase)
3. [Environment Configuration](#environment-configuration)
4. [Running the App](#running-the-app)
5. [Testing](#testing)
6. [Architecture](#architecture)
7. [Security](#security)
8. [Deployment](#deployment)

---

## Quick Start

### Prerequisites

- **Flutter**: `>=3.0.0` (install via [flutter.dev](https://flutter.dev/docs/get-started/install))
- **Dart**: Included with Flutter
- **Supabase Account**: Free tier at [supabase.com](https://supabase.com)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/flowva_tasks_app.git
   cd flowva_tasks_app
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code** (for Freezed, JSON serialization, etc.)
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

---

## Setup Supabase

### 1. Create a Free Supabase Project

1. Go to [supabase.com](https://supabase.com)
2. Click **"Start Your Project"** → Sign in or create an account
3. Click **"New Project"** and fill in:
   - **Name**: `flowva-tasks`
   - **Database Password**: Choose a strong password (save it!)
   - **Region**: Choose closest to you
4. Click **"Create new project"** and wait ~2 minutes for setup

### 2. Get Your Credentials

1. In your Supabase dashboard, go to **Settings** → **API**
2. Copy:
   - **Project URL** (e.g., `https://xxxxx.supabase.co`)
   - **Anon Key** (public, safe for mobile apps)
3. **Save these securely** — you'll need them in the next step

### 3. Create Database Schema

Run the following SQL in your Supabase dashboard (**SQL Editor** → **New Query**):

```sql
-- Create users table (extends auth.users)
create table if not exists users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  display_name text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Create tasks table
create table if not exists tasks (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  description text default '',
  completed boolean default false,
  owner_id uuid not null references auth.users(id) on delete cascade,
  attachment_url text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Create attachments bucket
insert into storage.buckets (id, name, public) values ('task_attachments', 'task_attachments', true)
  on conflict (id) do nothing;

-- Enable Row Level Security (RLS)
alter table tasks enable row level security;

-- RLS Policy: Users can only see their own tasks
create policy "Users can view own tasks"
  on tasks for select
  using (auth.uid() = owner_id);

-- RLS Policy: Users can create tasks
create policy "Users can create tasks"
  on tasks for insert
  with check (auth.uid() = owner_id);

-- RLS Policy: Users can update own tasks
create policy "Users can update own tasks"
  on tasks for update
  using (auth.uid() = owner_id);

-- RLS Policy: Users can delete own tasks
create policy "Users can delete own tasks"
  on tasks for delete
  using (auth.uid() = owner_id);

-- RLS Policy: Storage access for attachments
create policy "Users can upload attachments"
  on storage.objects for insert
  with check (bucket_id = 'task_attachments' and auth.role() = 'authenticated');

create policy "Users can view attachments"
  on storage.objects for select
  using (bucket_id = 'task_attachments');
```

---

## Environment Configuration

1. **Create `.env` file** from template:
   ```bash
   cp .env.example .env
   ```

2. **Edit `.env`** and add your Supabase credentials:
   ```env
   SUPABASE_URL=https://your-project-id.supabase.co
   SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIs...your-key-here
   ```

3. **Run the app with environment variables**:
   ```bash
   flutter run --dart-define=SUPABASE_URL=$(grep SUPABASE_URL .env | cut -d '=' -f2) \
               --dart-define=SUPABASE_ANON_KEY=$(grep SUPABASE_ANON_KEY .env | cut -d '=' -f2)
   ```

   Or use a helper script (create `run.sh`):
   ```bash
   #!/bin/bash
   set -a
   source .env
   set +a
   flutter run --dart-define=SUPABASE_URL=$SUPABASE_URL \
               --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
   ```

---

## Running the App

### Development

```bash
flutter run
```

### Device/Emulator Specific

**Android Emulator:**
```bash
flutter emulators --launch android_default
flutter run
```

**iOS Simulator:**
```bash
open -a Simulator
flutter run
```

**Physical Device:**
```bash
flutter devices
flutter run -d <device-id>
```

---

## Testing

### Run All Tests

```bash
flutter test
```

### Run Specific Test File

```bash
flutter test test/domain/usecases/login_usecase_test.dart
```

### Run With Coverage

```bash
flutter test --coverage
lcov --list coverage/lcov.info  # View coverage report
```

### Generate Coverage Report (HTML)

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html  # macOS
xdg-open coverage/html/index.html  # Linux
```

---

## Architecture

### Clean Architecture Layers

```
┌─────────────────────────────────────────┐
│    Presentation (UI, Pages, Widgets)    │
├─────────────────────────────────────────┤
│       Domain (Entities, Usecases)       │
├─────────────────────────────────────────┤
│  Data (Repositories, Datasources, DTOs) │
└─────────────────────────────────────────┘
```

### Project Structure

```
lib/
├── main.dart                    # App entry point & router setup
├── domain/
│   ├── entities/               # Core business models (Task, User)
│   ├── repositories/           # Abstract repository interfaces
│   ├── usecases/               # Business logic (GetTasks, CreateTask, etc.)
│   └── core/
│       └── result.dart         # Result<T> type for error handling
├── data/
│   ├── datasources/            # Remote (Supabase) and local (Hive) sources
│   ├── models/                 # DTOs with JSON serialization
│   └── repositories/           # Concrete repository implementations
└── presentation/
    ├── pages/                  # Full-screen widgets (Login, Tasks, etc.)
    ├── widgets/                # Reusable UI components (TaskTile, etc.)
    └── providers.dart          # Riverpod providers & state management
```

### Dependency Flow

```
Presentation → Domain (Usecases)
Usecases → Domain (Repositories)
Repositories → Data (Datasources)
```

---

## Security

### Best Practices Implemented

1. **No Hardcoded Secrets**
   - All secrets in `.env` (git-ignored)
   - Use `String.fromEnvironment()` for build-time injection

2. **Secure Token Storage**
   - Auth tokens stored in `flutter_secure_storage`
   - Never logged or exposed in Dart code

3. **Row-Level Security (RLS)**
   - Supabase RLS policies enforce user isolation at database level
   - Users can only access/modify their own tasks

4. **Input Validation**
   - Client-side validation (UX)
   - Server-side validation (security) enforced via Supabase RLS

5. **TLS/HTTPS**
   - All Supabase communication over TLS 1.2+
   - Certificate pinning recommended for production

### RLS SQL Statements

All RLS policies included in [Setup Supabase](#3-create-database-schema) section.

---

## Deployment

### Android

1. **Generate Keystore** (if not exists):
   ```bash
   keytool -genkey -v -keystore ~/my-release-key.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias my-key-alias
   ```

2. **Configure Signing** (`android/app/build.gradle`):
   ```gradle
   signingConfigs {
     release {
       keyAlias 'my-key-alias'
       keyPassword System.getenv("KEYSTORE_PASSWORD")
       storeFile file(System.getenv("KEYSTORE_PATH"))
       storePassword System.getenv("KEYSTORE_PASSWORD")
     }
   }
   ```

3. **Build Release APK**:
   ```bash
   export KEYSTORE_PATH="$HOME/my-release-key.jks"
   export KEYSTORE_PASSWORD="your-password"
   flutter build apk --release
   ```

4. **Build App Bundle** (for Play Store):
   ```bash
   flutter build appbundle --release
   ```

### iOS (Local)

```bash
flutter build ios --release
open ios/Runner.xcworkspace
# Sign & archive in Xcode
```

### Play Store Submission

1. Create App in [Google Play Console](https://play.google.com/console)
2. Build release bundle:
   ```bash
   flutter build appbundle --release
   ```
3. Upload to Play Store in Console
4. Fill in description, screenshots, privacy policy
5. Submit for review

---

## Performance Tips

1. **Use `const` constructors** — reduces rebuilds
2. **Scope providers carefully** — avoid global state
3. **Cache images** — `CachedNetworkImage` handles it
4. **Lazy list rendering** — ListView builder pattern used
5. **Profile with DevTools**:
   ```bash
   flutter pub global activate devtools
   devtools
   ```

---

## Troubleshooting

### `SUPABASE_URL_PLACEHOLDER` Error

**Fix**: Ensure `--dart-define` flags are passed when running:
```bash
flutter run --dart-define=SUPABASE_URL=<your-url> \
            --dart-define=SUPABASE_ANON_KEY=<your-key>
```

### Build Runner Fails

```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### RLS Permission Denied

**Check**: Verify RLS policies in Supabase dashboard under **Auth** > **Policies**. Ensure `owner_id` matches authenticated user.

### Hive Box Already Open

```bash
flutter clean
flutter pub get
```

---

## Contributing

1. Fork repository
2. Create feature branch: `git checkout -b feature/my-feature`
3. Commit: `git commit -am 'Add feature'`
4. Push: `git push origin feature/my-feature`
5. Open Pull Request

---

## Resources

- **Flutter**: https://flutter.dev
- **Supabase**: https://supabase.com/docs
- **Riverpod**: https://riverpod.dev
- **Clean Architecture**: https://resocoder.com/flutter-clean-architecture
- **Go Router**: https://pub.dev/packages/go_router

---

## License

MIT License — see [LICENSE](LICENSE) file.

---

## Support

For issues or questions:
1. Check [Troubleshooting](#troubleshooting) section
2. Review [GitHub Issues](https://github.com/yourusername/flowva_tasks_app/issues)
3. Open a new issue with:
   - Steps to reproduce
   - Expected vs. actual behavior
   - Device/OS info
   - Logs (use `flutter logs`)

---

**Happy coding! 🚀**
