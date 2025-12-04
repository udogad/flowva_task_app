# Changelog

All notable changes to Flowva Tasks App will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2024-12-04

### Added

- **Authentication**: Email/password signup and login with Supabase
- **Task Management**: Full CRUD operations (Create, Read, Update, Delete)
- **Realtime Sync**: Task list updates automatically via Supabase Realtime subscriptions
- **Offline Support**: Local caching with Hive and automatic sync queue for offline writes
- **Optimistic UI**: Immediate feedback on create/update/delete operations with automatic rollback on failure
- **User Profile**: Profile page showing email and membership details
- **Password Reset**: Email-based password reset functionality
- **Clean Architecture**: Strict separation of domain, data, and presentation layers
- **State Management**: Riverpod for reactive and testable state management
- **Secure Storage**: Auth tokens stored securely with `flutter_secure_storage`
- **Material Design 3**: Modern UI with light/dark theme support
- **Accessibility**: Semantic labels, proper tappable sizes, and text scaling support
- **Type-Safe Navigation**: Go Router with deep link support
- **Testing**: Unit tests for usecases, widget tests for pages, mocked Supabase interactions
- **CI/CD**: GitHub Actions workflow for automated testing, linting, and APK builds
- **Linting**: Flutter Lints with strict analysis options
- **Documentation**: Comprehensive README, deployment guide, and demo script
- **Build Scripts**: Automated build scripts for Android APK generation

### Security

- Row-Level Security (RLS) policies in Supabase for user data isolation
- No hardcoded secrets; all credentials via environment variables
- Input validation on client and server (RLS enforcement)
- Secure token storage with `flutter_secure_storage`

### Architecture

- Clean Architecture with layered separation of concerns
- Domain-Driven Design principles
- Repository pattern for data access abstraction
- Usecase layer for business logic
- Freezed for immutable models
- JSON serialization with `json_serializable`

---

## Future Enhancements (Planned)

### [1.1.0] (Planned)

- [ ] Image attachment uploads to Supabase Storage
- [ ] Thumbnail caching with `cached_network_image`
- [ ] Task categories and tagging
- [ ] Due dates and reminders
- [ ] Task sharing and collaboration
- [ ] Dark mode toggle persistence
- [ ] Offline conflict resolution UI
- [ ] Push notifications

### [1.2.0] (Planned)

- [ ] Social provider login (Google, GitHub)
- [ ] Two-factor authentication (2FA)
- [ ] Audit logs for task changes
- [ ] Task analytics dashboard
- [ ] Advanced filtering and search
- [ ] Recurring tasks
- [ ] Task templates

### [2.0.0] (Planned)

- [ ] Web app using Flutter Web
- [ ] Desktop apps (Windows, macOS, Linux)
- [ ] Team workspaces
- [ ] Task dependencies and Gantt charts
- [ ] Integrations (Slack, Google Calendar)
- [ ] API for third-party extensions

---

## Development Notes

### Testing

Run tests locally:
```bash
flutter test                      # All tests
flutter test --coverage           # With coverage report
```

### Code Generation

Generate code after schema changes:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Linting

Check code quality:
```bash
flutter analyze                   # Run analyzer
flutter format .                  # Format code
```

---

## Known Issues & Limitations

1. **iOS Signing**: Must be configured locally with valid certificates (not automated in CI)
2. **Real-time Sync**: Requires active internet connection for realtime subscriptions
3. **Offline Queue**: Last-write-wins conflict resolution (no complex 3-way merging)
4. **Attachment Upload**: File size limited by Supabase Storage quota (plan dependent)

---

## Contributors

- Flowva Hub Hiring Team

---

## License

MIT License — See LICENSE file for details

---

**Version**: 1.0.0 (December 4, 2024)
