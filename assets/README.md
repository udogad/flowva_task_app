# Assets Directory

This directory contains all app assets including icons, images, and localization files.

## Structure

- **icons/** — App icons and icon assets
- **images/** — General images and illustrations
- **demo/** — Demo screenshots and GIFs for marketing/documentation
- **fonts/** — Custom fonts (if any)
- **l10n/** — Localization (i18n) ARB files

## Guidelines

- **Icons**: Use vector (SVG) for clarity and small file size
- **Images**: Optimize PNGs and JPGs; use WebP for newer devices
- **Localization**: Use ARB format for Flutter i18n
- **Demo**: Screenshots should be 1080×1920 for standard mobile, 2x resolution

## Using Assets

In `pubspec.yaml`, assets are registered under the `flutter` key:

```yaml
flutter:
  assets:
    - assets/
    - assets/demo/
```

Access in code:

```dart
Image.asset('assets/images/logo.png')
```
