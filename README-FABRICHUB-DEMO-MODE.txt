# FabricHub — Flutter + Laravel + MySQL

## Development Demo Mode

The app now opens at `RoleSelectionScreen` with:
- Continue as Customer
- Continue as Manufacturer
- Continue as Admin
- Normal Login (Laravel Sanctum)

The three demo roles use `DemoAuthService` and `DemoDataService` only. Demo screens do not call `ApiClient`, `AuthService`, or Laravel endpoints. Demo products, approvals, and enquiries are held in memory and reset when the app restarts.

Normal Login continues to use the existing Laravel Sanctum flow and API services.

## FlutLab

Upload this ZIP as a Flutter project. `pubspec.yaml`, `lib/`, `android/`, `ios/`, and `web/` are at the archive root. Resolve dependencies using Pub Get, then build Web for preview or Android for device testing.

## Laravel

Set `lib/config/app_config.dart` to your real HTTPS API base URL ending in `/api`. Normal Login requires the Laravel API and existing user accounts. Demo Mode does not require a backend.

Do not use localhost for FlutLab cloud preview. For Web preview, configure Laravel CORS to allow the FlutLab preview origin.

## Security boundary

Demo identities are hardcoded sample identities and are not Laravel users. Demo mode must never be used as authentication for protected API endpoints. The demo service layer is independent from the Sanctum service layer.

## Limitations

This is a development demo mode. Local changes are in-memory only and do not persist after app restart. Production API capabilities still depend on the deployed Laravel backend.
