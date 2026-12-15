# CLIQ21 Admin Web

Standalone editable Flutter UI preview. No live data, production credentials, backend source or authentication service included. Public visibility does not grant write permission or an open-source license.

## Build locally
Install Flutter with Dart compatible with `pubspec.yaml` (Dart ^3.13.5). Verify `flutter --version`.

```sh
flutter pub get
flutter analyze
flutter build web --release --target lib/admin_main.dart
```

For development: `flutter run -d chrome --target lib/admin_main.dart`.

## Vercel preview
After successful validation, deploy `build/web` as static output using an owner-authorized Vercel account. From the built output directory, run `vercel deploy` and review the preview URL. Do not attach production API credentials or promote to production before access-control and integration testing. Existing protected Render preview is unchanged.

## Acceptance gates
- Verify dependency resolution, analyzer, release build and browser smoke tests.
- Verify responsive layout and map rendering; provision suitable map tile service for commercial scale.
- Implement individual authentication, server-enforced RBAC and staging-only API integration separately. Preview has no operational authority.
- Keep production database and backend private. Never commit credentials or customer data.

Build and deployment are not certified by source extraction alone.
