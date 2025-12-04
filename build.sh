#!/bin/bash

set -e

echo "🚀 Building Flowva Tasks App..."

if [ -z "$SUPABASE_URL" ] || [ -z "$SUPABASE_ANON_KEY" ]; then
  echo "❌ Error: SUPABASE_URL and SUPABASE_ANON_KEY environment variables must be set"
  echo "Set them in .env file or export them before running this script"
  exit 1
fi

echo "📦 Getting dependencies..."
flutter pub get

echo "🔧 Running code generation..."
flutter pub run build_runner build --delete-conflicting-outputs

echo "📱 Building Android APK (release)..."
flutter build apk --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY

echo "✅ Build complete!"
echo "📍 APK location: build/app/outputs/flutter-apk/app-release.apk"

if [ -f "build/app/outputs/flutter-apk/app-release.apk" ]; then
  ls -lh build/app/outputs/flutter-apk/app-release.apk
fi

echo ""
echo "To build iOS bundle (requires Xcode and provisioning profiles):"
echo "  flutter build ios --release"
echo ""
