@echo off
echo Building SWA Flutter App for Release...

REM Nettoyer le projet
echo Cleaning project...
flutter clean

REM Récupérer les dépendances
echo Getting dependencies...
flutter pub get

REM Générer le code
echo Generating code...
flutter packages pub run build_runner build --delete-conflicting-outputs

REM Analyser le code
echo Analyzing code...
flutter analyze

REM Lancer les tests
echo Running tests...
flutter test

REM Build APK pour Android
echo Building Android APK...
flutter build apk --release

REM Build App Bundle pour Android
echo Building Android App Bundle...
flutter build appbundle --release

REM Build pour iOS (si sur macOS)
echo Building iOS...
flutter build ios --release

REM Build pour Web
echo Building Web...
flutter build web --release

REM Build pour Windows
echo Building Windows...
flutter build windows --release

REM Build pour macOS
echo Building macOS...
flutter build macos --release

REM Build pour Linux
echo Building Linux...
flutter build linux --release

echo Build completed successfully!
echo APK: build/app/outputs/flutter-apk/app-release.apk
echo App Bundle: build/app/outputs/bundle/release/app-release.aab
echo Web: build/web/
echo Windows: build/windows/runner/Release/
echo macOS: build/macos/Build/Products/Release/
echo Linux: build/linux/x64/release/bundle/
