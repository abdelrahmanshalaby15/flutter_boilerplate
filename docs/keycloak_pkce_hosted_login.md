---
name: Keycloak PKCE Hosted Login
overview: Add OAuth2 authorization code flow with PKCE using the system browser / in-app auth session via `flutter_appauth`, wired to Keycloak's hosted login page, with a custom URL-scheme redirect matching `com.example.flutter_boilerplate`. Replace the in-app password grant when OIDC config is complete; keep mock and generic `/auth/login` fallbacks.
todos:
  - id: deps-appauth
    content: Add flutter_appauth to pubspec.yaml
    status: pending
  - id: app-config-redirect
    content: Extend AppConfig with issuer, discoveryUrl, redirectUri, and OIDC gate; update .env.development.example
    status: pending
  - id: oidc-service
    content: Implement KeycloakOidcAuthService (authorizeAndExchangeCode, map to AuthUserModel)
    status: pending
  - id: repo-bloc-ui
    content: Add signInWithOidc to repository; AuthOidcRequested + LoginPage hosted button
    status: pending
  - id: remove-ropc
    content: Remove Keycloak ROPC path from auth_remote_data_source; keep generic /auth/login
    status: pending
  - id: android-ios-manifests
    content: Register custom URL scheme in AndroidManifest.xml and iOS Info.plist
    status: pending
  - id: readme-keycloak
    content: Document Keycloak client settings, redirect URI, and platform scope in README.md
    status: pending
  - id: verify
    content: Run flutter analyze and flutter test; adjust widget test if needed
    status: pending
isProject: false
---

# Hosted Keycloak login (Authorization Code + PKCE)

## Goal

- Open Keycloak’s **hosted login UI** (browser / `ASWebAuthenticationSession` / Chrome Custom Tabs via `flutter_appauth`).
- Use **Authorization Code + PKCE** (no password grant in the app for Keycloak).
- **Redirect**: custom URL scheme as chosen — e.g. `com.example.flutter_boilerplate:/oauthredirect` (must match Keycloak client **Valid Redirect URIs** and [android `applicationId`](../android/app/build.gradle.kts)).

## Architecture

```mermaid
sequenceDiagram
  participant UI as LoginPage
  participant Bloc as AuthBloc
  participant OIDC as KeycloakOidcAuthService
  participant AppAuth as FlutterAppAuth
  participant KC as KeycloakHostedUI
  participant Repo as AuthRepository

  UI->>Bloc: AuthOidcRequested
  Bloc->>Repo: signInWithOidc
  Repo->>OIDC: authorizeAndExchangeCode
  OIDC->>AppAuth: authorize
  AppAuth->>KC: open browser
  KC-->>AppAuth: redirect with code
  AppAuth->>OIDC: tokens
  OIDC->>Repo: AuthUserModel
  Repo->>Repo: TokenStorage.save
  Bloc-->>UI: AuthSuccess
```

## 1. Dependencies

- Add [`flutter_appauth`](https://pub.dev/packages/flutter_appauth) to [pubspec.yaml](../pubspec.yaml) (PKCE + token exchange handled by the package).
- No new crypto dependency if the package covers PKCE (it does).

## 2. Configuration ([app_config.dart](../lib/core/utils/app_config.dart) + env files)

Add compile-time defines (mirroring existing style):

- **`KEYCLOAK_REDIRECT_URI`** — full redirect, e.g. `com.example.flutter_boilerplate:/oauthredirect`
- Reuse **`KEYCLOAK_BASE_URL`**, **`KEYCLOAK_REALM`**, **`KEYCLOAK_CLIENT_ID`**, **`KEYCLOAK_CLIENT_SECRET`** (secret only if confidential client; public clients leave empty).

Add helpers:

- **`issuer`** — normalized `{base}/realms/{realm}` (no trailing slash on base).
- **`discoveryUrl`** — `{issuer}/.well-known/openid-configuration` (used by `flutter_appauth` discovery).

**OIDC mode gate** (all required for hosted PKCE): non-empty issuer parts, `clientId`, and `redirectUri`. When false, keep existing non-OIDC behavior.

Update [`.env.development.example`](../.env.development.example) (and README table) with `KEYCLOAK_REDIRECT_URI=...` placeholder.

## 3. OIDC auth service (new)

Add e.g. [lib/core/network/keycloak_oidc_auth_service.dart](../lib/core/network/keycloak_oidc_auth_service.dart) (or under `features/auth/data/`) that wraps `FlutterAppAuth`:

- Call `authorizeAndExchangeCode` with:
  - `issuer` or `discoveryUrl`
  - `clientId`, `redirectUrl` from `AppConfig`
  - `scopes`: `openid`, `profile`, `email` (adjust if you need less)
  - `preferEphemeralSession`: optional (iOS privacy)
- On success: map `AuthorizationTokenResponse` to **`AuthUserModel`**:
  - `token` = `accessToken`
  - `refreshToken` = `refreshToken` (nullable)
  - `id` / `email` from **`idToken`** JWT payload via existing [jwt_payload.dart](../lib/core/network/jwt_payload.dart) (`sub`, `email`, `preferred_username` fallback), same pattern as current Keycloak password path.

Use **`Dio` only for discovery if needed**; token exchange is performed by `flutter_appauth` (no need to put auth code through your `HttpClientsModule` interceptors for the initial login).

## 4. Repository and domain wiring

- Extend [AuthRepository](../lib/features/auth/domain/repositories/auth_repository.dart) + [AuthRepositoryImpl](../lib/features/auth/data/repositories/auth_repository_impl.dart) with something like `Future<Either<Failure, AuthUser>> signInWithOidc()` that:
  - Calls the OIDC service
  - Persists tokens via existing `TokenStorage.save` (same as password/mock path).
- Keep **`safeApiCall`** wrapping for unexpected errors; map `PlatformException` / package errors to `Failure` messages.

## 5. BLoC and UI

- Add **`AuthOidcRequested`** (or equivalent) in [auth_event.dart](../lib/features/auth/presentation/bloc/auth_event.dart); handle in [auth_bloc.dart](../lib/features/auth/presentation/bloc/auth_bloc.dart) calling the new repository method.
- Update [login_page.dart](../lib/features/auth/presentation/pages/login_page.dart):
  - If **OIDC gate** is true: show primary **“Continue with Keycloak”** (hosted login); hide email/password fields (no credentials in app).
  - Else if **mock**: keep current mock sign-in behavior.
  - Else: keep **email/password** form for generic `POST /auth/login` ([auth_remote_data_source.dart](../lib/features/auth/data/datasources/auth_remote_data_source.dart)).

## 6. Remove / narrow legacy Keycloak password grant

In [auth_remote_data_source.dart](../lib/features/auth/data/datasources/auth_remote_data_source.dart):

- **Remove `_signInKeycloak` / ROPC** when OIDC is the supported Keycloak path, so there is a single Keycloak story (hosted + PKCE).
- Keep **`POST /auth/login`** branch when Keycloak OIDC is **not** configured.

## 7. Platform: custom scheme redirect

**Android** — [android/app/src/main/AndroidManifest.xml](../android/app/src/main/AndroidManifest.xml):

- Add `<intent-filter>` on the main activity with `<data android:scheme="com.example.flutter_boilerplate" android:host="oauthredirect" />` (or path-only pattern matching `KEYCLOAK_REDIRECT_URI` — document that changing scheme requires manifest alignment).

**iOS** — [ios/Runner/Info.plist](../ios/Runner/Info.plist):

- Add `CFBundleURLTypes` entry for the same scheme (and document `Runner` Xcode URL Types if team edits there).

**macOS / Windows / Linux / Web**: `flutter_appauth` support varies by platform. Plan deliverable targets **Android + iOS** first; add a short README note that other platforms may need a follow-up (e.g. different plugin or `web_only` stub).

## 8. Keycloak admin (documentation only)

README subsection: enable **Standard flow** for the client, set **Valid Redirect URIs** and **Web origins** to match the custom scheme URL, disable **Direct access grants** if you no longer use ROPC, public vs confidential client notes for `client_secret`.

## 9. Verification

- `flutter analyze` / `flutter test` (widget test may need to mock OIDC gate off or inject config — keep default test path on mock/non-OIDC).
- Manual: run with `--dart-define-from-file=.env.development` containing real issuer + redirect + client id; complete login in browser; confirm tokens in secure storage and navigation to `/home`.
