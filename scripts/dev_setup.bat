@echo off
echo Setting up SWA Flutter Development Environment...

REM Vérifier Flutter
echo Checking Flutter installation...
flutter doctor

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

REM Lancer l'application en mode debug
echo Starting development server...
echo Press Ctrl+C to stop the server
flutter run --debug

pause
