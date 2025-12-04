# Flowva Tasks App — Complete Project Structure

## Overview

This document maps the entire repository structure, explaining the purpose of each directory and key files.

---

## Directory Tree

```
flowva_tasks_app/
├── lib/                                  # Dart source code (application logic)
│   ├── main.dart                        # App entry point, router configuration
│   ├── domain/                          # Business logic layer (entities, repos, usecases)
│   │   ├── entities/
│   │   │   ├── user.dart               # User domain model
│   │   │   └── task.dart               # Task domain model
│   │   ├── repositories/
│   │   │   ├── auth_repository.dart    # Auth repository interface
│   │   │   └── task_repository.dart    # Task repository interface
│   │   ├── usecases/
│   │   │   ├── login_usecase.dart      # Login business logic
│   │   │   ├── signup_usecase.dart     # Sign up business logic
│   │   │   ├── get_tasks.dart          # Fetch tasks usecase
│   │   │   ├── create_task.dart        # Create task usecase
│   │   │   ├── update_task.dart        # Update task usecase
│   │   │   └── delete_task.dart        # Delete task usecase
│   │   └── core/
│   │       └── result.dart             # Result<T> type for error handling
│   ├── data/                            # Data access layer (repos impl, datasources, models)
│   │   ├── datasources/
│   │   │   ├── supabase_client.dart    # Supabase remote datasource
│   │   │   └── local_cache.dart        # Hive local cache datasource
│   │   ├── models/
│   │   │   ├── user_dto.dart           # User data transfer object
│   │   │   └── task_dto.dart           # Task data transfer object
│   │   └── repositories/
│   │       ├── auth_repository_impl.dart   # Auth repo implementation
│   │       └── task_repository_impl.dart   # Task repo implementation
│   └── presentation/                    # UI layer (pages, widgets, state management)
│       ├── pages/
│       │   ├── login_page.dart         # Login screen
│       │   ├── signup_page.dart        # Sign up screen
│       │   ├── tasks_page.dart         # Main tasks list screen
│       │   ├── task_detail_page.dart   # Task creation/editing screen
│       │   ├── profile_page.dart       # User profile screen
│       │   └── reset_password_page.dart # Password reset screen
│       ├── widgets/
│       │   └── task_tile.dart          # Task list item widget
│       └── providers.dart              # Riverpod providers and state management
├── test/                                # Test suite
│   ├── domain/
│   │   └── usecases/
│   │       ├── login_usecase_test.dart       # LoginUseCase unit tests
│   │       └── create_task_usecase_test.dart # CreateTaskUseCase unit tests
│   └── presentation/
│       └── pages/
│           └── login_page_test.dart    # LoginPage widget tests
├── assets/                              # App resources (images, icons, etc.)
│   ├── README.md                       # Assets documentation
│   ├── icons/                          # App icons
│   ├── images/                         # General images
│   ├── demo/                           # Demo screenshots
│   ├── fonts/                          # Custom fonts
│   └── l10n/                           # Localization (i18n)
├── android/                             # Android-specific code
│   ├── app/
│   │   ├── build.gradle               # Gradle build configuration
│   │   ├── src/main/
│   │   │   └── AndroidManifest.xml    # Android manifest
│   │   └── src/main/kotlin/           # Kotlin code (if any)
│   ├── gradle.properties              # Gradle properties
│   └── build.gradle                   # Project-level Gradle config
├── ios/                                 # iOS-specific code
│   ├── Runner/
│   │   ├── GeneratedPluginRegistrant.m # Plugin registry
│   │   └── Runner.xcodeproj/          # Xcode project
│   └── Podfile                        # CocoaPods dependencies
├── .github/
│   └── workflows/
│       └── ci.yml                     # GitHub Actions CI/CD workflow
├── pubspec.yaml                        # Dart/Flutter package manifest
├── pubspec.lock                        # Locked dependency versions
├── analysis_options.yaml               # Dart analyzer configuration
├── .gitignore                          # Git ignore rules
├── .env.example                        # Environment variables template
├── README.md                           # Main documentation
├── QUICK_START.md                      # 5-minute quick start guide
├── DEPLOYMENT.md                       # Deployment instructions
├── CHANGELOG.md                        # Version history
├── DEMO.md                             # 90-second demo script
├── HIRING_EMAIL.md                     # Email template for job applications
├── build.sh                            # Build script for APK generation
└── PROJECT_STRUCTURE.md                # This file

```

---

## Key Files Explained

### Source Code (`lib/`)

#### Domain Layer
- **`entities/`**: Core business models (Task, User)
  - Immutable with Freezed
  - No external dependencies
  - Pure Dart classes
  
- **`repositories/`**: Abstract interfaces for data access
  - Define contracts for data operations
  - Dependency inversion principle
  
- **`usecases/`**: Business logic and validation
  - Orchestrate repository calls
  - Input validation
  - Error handling
  
- **`core/result.dart`**: Result type for error modeling
  - Eliminates try-catch in some cases
  - Functional error handling

#### Data Layer
- **`datasources/`**: External data access
  - `supabase_client.dart`: Remote Supabase operations
  - `local_cache.dart`: Local Hive caching
  
- **`models/`**: Data transfer objects (DTOs)
  - JSON serialization with `json_serializable`
  - Mapper methods to domain entities
  
- **`repositories/`**: Concrete implementations
  - Combine remote and local datasources
  - Implement domain repository interfaces
  - Error mapping and resilience

#### Presentation Layer
- **`pages/`**: Full-screen widgets
  - LoginPage, SignupPage, TasksPage, etc.
  - Navigate via GoRouter
  - ConsumerWidget for Riverpod integration
  
- **`widgets/`**: Reusable UI components
  - TaskTile (list item)
  - AttachmentPreview (if images added)
  
- **`providers.dart`**: Riverpod state management
  - Dependency injection
  - Async providers for usecases
  - State notifiers for UI state
  - Auth actions helper class

### Configuration Files

- **`pubspec.yaml`**: Package manifest + dependencies
  - List all Dart/Flutter packages
  - Asset declarations (images, fonts)
  
- **`analysis_options.yaml`**: Dart linter rules
  - Strict static analysis
  - Code quality enforcement
  - CI will fail on violations
  
- **`.env.example`**: Environment variable template
  - Never commit actual values
  - Copy to `.env` for local setup
  
- **`.gitignore`**: Git ignore rules
  - Excludes .env, build/, etc.

### Documentation

| File | Purpose |
|------|---------|
| `README.md` | Complete guide: setup, architecture, security, troubleshooting |
| `QUICK_START.md` | 5-minute setup guide for new developers |
| `DEPLOYMENT.md` | Android & iOS build, signing, Play Store/App Store upload |
| `CHANGELOG.md` | Version history and planned features |
| `DEMO.md` | 90-second demo script with narration |
| `HIRING_EMAIL.md` | Email template + resume bullets for job applications |
| `PROJECT_STRUCTURE.md` | This file — project organization |

### Build & Testing

| File | Purpose |
|------|---------|
| `.github/workflows/ci.yml` | GitHub Actions: analyze, test, format, build APK |
| `build.sh` | Local build script for Android APK |
| `test/` | Unit and widget tests |

---

## File Count Summary

| Category | Count | Approx. LOC |
|----------|-------|------------|
| Source Code (lib/) | 15 files | 2,500+ |
| Tests | 3 files | 300+ |
| Configuration | 5 files | 200+ |
| Documentation | 7 files | 1,000+ |
| Build/Android | 3 files | 150+ |
| Build/iOS | 2 files | 100+ |
| **Total** | **38 files** | **4,250+** |

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                  PRESENTATION LAYER                      │
│     (Pages, Widgets, Riverpod Providers)                 │
├─────────────────────────────────────────────────────────┤
│                    DOMAIN LAYER                          │
│    (Entities, Repository Interfaces, Usecases)          │
├─────────────────────────────────────────────────────────┤
│                     DATA LAYER                           │
│  (Repositories, Datasources, DTOs, Models)              │
├─────────────────────────────────────────────────────────┤
│                EXTERNAL SERVICES                         │
│        (Supabase, Hive, Flutter Secure Storage)         │
└─────────────────────────────────────────────────────────┘
```

### Dependency Flow

```
Presentation ──uses──> Domain (Usecases)
                       │
                       └──────> Domain (Repositories)
                                 │
                                 └──> Data (Repositories Impl)
                                      │
                                      └──> Data (Datasources)
```

---

## Naming Conventions

### Files
- **Entities**: `<name>.dart` (e.g., `task.dart`, `user.dart`)
- **DTOs**: `<name>_dto.dart` (e.g., `task_dto.dart`)
- **Repositories**: `<name>_repository.dart` or `<name>_repository_impl.dart`
- **Pages**: `<name>_page.dart`
- **Widgets**: `<name>_widget.dart` or just `<name>.dart`
- **Tests**: `<name>_test.dart`

### Classes
- **Domain Models**: PascalCase (e.g., `User`, `Task`)
- **Repositories**: `<Name>Repository` interface, `<Name>RepositoryImpl` concrete
- **Usecases**: `<Action>UseCase` (e.g., `LoginUseCase`, `GetTasksUseCase`)
- **Pages**: `<Name>Page` (e.g., `LoginPage`)
- **Widgets**: `<Name>Widget` or just `<Name>` (e.g., `TaskTile`)
- **Providers**: camelCase (e.g., `authStateProvider`, `tasksProvider`)

---

## File Modification Guide

### Adding a New Feature (Example: Task Tags)

1. **Domain Layer**:
   - Add `Tag` entity in `domain/entities/tag.dart`
   - Add `TaskRepository.getTags()` to interface

2. **Data Layer**:
   - Add `TagDTO` in `data/models/tag_dto.dart`
   - Implement `getTags()` in `task_repository_impl.dart`
   - Add Supabase query in `supabase_client.dart`

3. **Presentation Layer**:
   - Add `tagsProvider` in `presentation/providers.dart`
   - Create `TagListWidget` in `presentation/widgets/`
   - Update `TaskDetailPage` to show/edit tags

4. **Tests**:
   - Add `GetTagsUseCase` test
   - Add widget test for `TagListWidget`

5. **Documentation**:
   - Update README with new feature
   - Add to CHANGELOG under "Unreleased"

---

## Performance Considerations

| Area | Optimization |
|------|--------------|
| **State Management** | Riverpod selectors prevent unnecessary rebuilds |
| **List Rendering** | ListView.builder for lazy loading |
| **Image Caching** | CachedNetworkImage handles caching |
| **Local Database** | Hive is fast for small-medium datasets |
| **API Calls** | Debouncing + pagination recommended |
| **Code Splitting** | Lazy routes via GoRouter |

---

## Security Checklist

- ✅ No secrets in code
- ✅ Secrets in `.env` (git-ignored)
- ✅ Tokens in secure storage
- ✅ RLS policies on Supabase
- ✅ Input validation (client & server)
- ✅ HTTPS/TLS enforcement
- ✅ No sensitive logging

See **README.md** → Security section for details.

---

## Maintenance Notes

### Code Updates
- Always run `flutter analyze` before committing
- Keep `pubspec.yaml` dependencies updated monthly
- Review `CHANGELOG.md` before upgrading packages

### Testing
- Target 80%+ code coverage
- Test happy path + error cases
- Mock external dependencies

### Documentation
- Update README when API changes
- Keep CHANGELOG current
- Add comments for complex logic

---

## Common Workflows

### Setting Up Locally
```bash
git clone <repo>
cd flowva_tasks_app
cp .env.example .env
# Edit .env with Supabase credentials
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

### Running Tests
```bash
flutter test
flutter test --coverage
```

### Building for Production
```bash
flutter clean
flutter pub get
flutter build apk --release --dart-define=...
```

### CI/CD
- Pushes to `main` trigger GitHub Actions
- Runs: analyze, test, format, build APK
- See `.github/workflows/ci.yml`

---

## Resources

- **Flutter Docs**: https://flutter.dev/docs
- **Clean Architecture**: https://resocoder.com/flutter-clean-architecture
- **Riverpod**: https://riverpod.dev
- **Supabase**: https://supabase.com/docs
- **Hive**: https://pub.dev/packages/hive
- **Go Router**: https://pub.dev/packages/go_router

---

**Last Updated**: December 4, 2024
