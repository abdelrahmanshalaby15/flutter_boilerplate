# flutter_boilerplate

A new Flutter project.

## Configuration (dart-define-from-file)

Compile-time flags are read from [lib/core/utils/app_config.dart](lib/core/utils/app_config.dart) via `fromEnvironment`. For local development, use a **define file** instead of typing many `--dart-define` flags.

1. Copy the template, e.g. `cp .env.development.example .env.development` or `cp .env.development.example .env` (`.env` matches the default VS Code launch config **flutter_boilerplate (.env)**).
2. Edit that file with your values (these files are **gitignored**; do not commit secrets).
3. Run or test with:

```bash
flutter run --dart-define-from-file=.env.development
```

```bash
flutter test --dart-define-from-file=.env.development
```

```bash
flutter build apk --dart-define-from-file=.env.development
```

Keys in `.env.development.example` match `AppConfig`: `USE_MOCK_API`, `KEYCLOAK_BASE_URL`, `KEYCLOAK_REALM`, `KEYCLOAK_CLIENT_ID`, `KEYCLOAK_CLIENT_SECRET`. Use lowercase `true` / `false` for `USE_MOCK_API`. Leave `KEYCLOAK_CLIENT_SECRET` empty for public OIDC clients.

Values are baked in when Dart compiles that invocation: after changing the file, **stop and re-run** the app (hot reload alone does not reload defines).

VS Code: use [.vscode/launch.json](.vscode/launch.json). Configurations pass `--dart-define-from-file` with `${workspaceFolder}/...`: **flutter_boilerplate (.env)** (create a local `.env` with the same keys as the example), **flutter_boilerplate (.env.development)**, or **flutter_boilerplate (.env.development.example)** for placeholders without copying.

## Networking (Dio interceptors)

The app uses a bundled [`HttpClientsModule`](lib/core/network/http_clients_module.dart): one **API** `Dio` (with interceptors) and one **bare** `Dio` for Keycloak token refresh only.

**Registration order** on the API client is: `AuthInterceptor`, then `ErrorInterceptor`, then `RefreshTokenInterceptor`, then `PrettyDioLogger`. Dio invokes **`onError` in reverse order**, so refresh runs **before** errors are mapped to [`ApiException`](lib/core/error/exceptions.dart). See the file header in [`http_clients_module.dart`](lib/core/network/http_clients_module.dart) for the full rationale.

[`AuthInterceptor`](lib/core/network/interceptors/auth_interceptor.dart), [`ErrorInterceptor`](lib/core/network/interceptors/error_interceptor.dart), and [`PrettyDioLogger`](https://pub.dev/packages/pretty_dio_logger) are registered in GetIt ([`injection.dart`](lib/core/di/injection.dart)). [`RefreshTokenInterceptor`](lib/core/network/interceptors/refresh_token_interceptor.dart) is constructed inside `HttpClientsModule.create` so it shares the live API `Dio` instance used for `fetch` retries.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
