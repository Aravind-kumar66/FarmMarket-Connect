# Android project setup

This folder contains the Flutter application source. To generate the standard Android
Gradle wrapper/platform scaffolding with your installed Flutter SDK:

```cmd
cd mobile
flutter create --platforms=android .
flutter pub get
flutter run
```

If Flutter asks to overwrite `lib/main.dart`, choose no; the project source is already here.
The generated AndroidManifest can then be checked against the local-development manifest
included in this folder. Keep the INTERNET permission and local cleartext setting for
development only.
