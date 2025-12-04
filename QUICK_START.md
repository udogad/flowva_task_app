# Flowva Tasks — Quick Start Guide

Get up and running in **5 minutes**.

---

## 1. Prerequisites

- Flutter 3.0.0+ installed ([Get Flutter](https://flutter.dev/docs/get-started/install))
- Free Supabase account ([Create one](https://supabase.com))
- Terminal/Command Line

---

## 2. Clone & Setup

```bash
# Clone repo
git clone https://github.com/yourusername/flowva_tasks_app.git
cd flowva_tasks_app

# Get dependencies
flutter pub get

# Generate code (Freezed, JSON serialization, etc.)
flutter pub run build_runner build --delete-conflicting-outputs
```

**Time: ~2 min** ⏱️

---

## 3. Configure Supabase

### Get Credentials

1. Go to [supabase.com](https://supabase.com) → **New Project**
2. Fill in name, password, region → **Create**
3. Wait ~2 min for setup
4. Go to **Settings** → **API**
5. Copy **Project URL** and **Anon Key**

### Setup Database

In Supabase Dashboard, go to **SQL Editor** → **New Query** → paste this:

```sql
-- Create users table
create table if not exists users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  display_name text,
  created_at timestamp with time zone default now()
);

-- Create tasks table
create table if not exists tasks (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  description text default '',
  completed boolean default false,
  owner_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Enable Row Level Security
alter table tasks enable row level security;

-- RLS Policies
create policy "Users can view own tasks" on tasks for select using (auth.uid() = owner_id);
create policy "Users can create tasks" on tasks for insert with check (auth.uid() = owner_id);
create policy "Users can update own tasks" on tasks for update using (auth.uid() = owner_id);
create policy "Users can delete own tasks" on tasks for delete using (auth.uid() = owner_id);
```

Click **Run** ✓

**Time: ~1 min** ⏱️

---

## 4. Add Environment Variables

```bash
# Create .env file
cp .env.example .env

# Edit .env with your credentials
# SUPABASE_URL=https://your-project.supabase.co
# SUPABASE_ANON_KEY=your-key-here
```

---

## 5. Run the App

```bash
flutter run --dart-define=SUPABASE_URL=$(grep SUPABASE_URL .env | cut -d '=' -f2) \
            --dart-define=SUPABASE_ANON_KEY=$(grep SUPABASE_ANON_KEY .env | cut -d '=' -f2)
```

Or use a simpler approach:

```bash
export SUPABASE_URL=$(grep SUPABASE_URL .env | cut -d '=' -f2)
export SUPABASE_ANON_KEY=$(grep SUPABASE_ANON_KEY .env | cut -d '=' -f2)
flutter run --dart-define=SUPABASE_URL=$SUPABASE_URL \
            --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

**Time: ~2 min** ⏱️

---

## 6. Test the App

1. **Sign Up**: Create an account with test@example.com / Password123
2. **Create Task**: Tap **+** → Enter title & description → Save
3. **Edit Task**: Tap task → Edit → Save
4. **Mark Complete**: Tap checkbox to toggle
5. **Delete Task**: Tap task → Tap delete icon → Confirm

---

## Common Commands

| Command | Purpose |
|---------|---------|
| `flutter run` | Run app (with env vars) |
| `flutter test` | Run all tests |
| `flutter analyze` | Check code quality |
| `flutter format .` | Format code |
| `flutter pub get` | Install dependencies |
| `flutter pub run build_runner build --delete-conflicting-outputs` | Generate code |
| `flutter build apk --release` | Build Android APK |
| `flutter build ios --release` | Build iOS app |

---

## Troubleshooting

### `Bad state: No element` error
→ Supabase URL or key is wrong. Check `.env` file.

### `PlatformException` during sign up
→ Check RLS policies in Supabase. Run the SQL setup again.

### Build fails
→ Run:
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## Next Steps

1. **Read Architecture**: Check [README.md](README.md) → Architecture section
2. **Run Tests**: `flutter test`
3. **Review Code**: Start with `lib/main.dart`
4. **Deploy**: See [DEPLOYMENT.md](DEPLOYMENT.md)

---

**You're all set! Happy coding 🚀**

For detailed docs, see [README.md](README.md).
