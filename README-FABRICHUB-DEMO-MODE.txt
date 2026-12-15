# FabricHub — Flutter + Laravel + MySQL

## Development Demo Mode
The app opens at RoleSelectionScreen with Customer, Manufacturer, Admin, and Normal Login options.
Demo identities and data are independent of Sanctum. Demo data is local and in-memory only.
Normal Login retains Laravel Sanctum integration.

## FlutLab
The Flutter source is rooted at pubspec.yaml, lib/, android/, ios/, and web/.
Resolve dependencies with Pub Get, then build Web for preview or Android for device testing.

## APK via GitHub Actions
Open Actions and run "Build FabricHub Android APK". Download the fabrichub-android-apk artifact.
