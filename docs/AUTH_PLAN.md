# Auth and cloud sync plan

Plan written before the auth work (phase 0). Each phase ends with
`flutter analyze` at 0 issues, all tests passing, and one commit.

## Facts checked in the project

| Fact | Where it was read | Value |
| --- | --- | --- |
| Android applicationId and namespace | `android/app/build.gradle.kts` | `com.dmp.smartreceipt` |
| iOS bundle id (Runner) | `ios/Runner.xcodeproj/project.pbxproj` (Debug, Release, Profile) | `com.dmp.smartreceipt` |
| iOS deployment target | `project.pbxproj`, `ios/Podfile` | 15.0 |
| Android minSdk | `build.gradle.kts` | `maxOf(flutter.minSdkVersion, 24)` |
| Firebase project id | `firebase.json`, `GoogleService-Info.plist`, `firebase_options.dart` | `smart-receipt-b50cd` |
| iOS REVERSED_CLIENT_ID | `ios/Runner/GoogleService-Info.plist` | present (used for the URL scheme) |
| Android web OAuth client (type 3) | `android/app/google-services.json` | present (google_sign_in reads it on Android) |
| isar compileSdk workaround | `android/build.gradle.kts` | patches `isar_flutter_libs` to compileSdk 36 |
| Consent dialog before AI requests | searched `lib/` | **does not exist** (the analysis report also says so) |

## Package versions (pub.dev, checked 2026-12-21)

`firebase_core 5.3.0`, `firebase_auth 7.2.0`, `cloud_firestore 7.3.0`,
`google_sign_in 7.2.0` (7.x API: `GoogleSignIn.instance.initialize()` then
`authenticate()`, cancellation is `GoogleSignInException` with
`GoogleSignInExceptionCode.canceled`, tokens come from
`account.authentication.idToken`), `firebase_app_check 0.5.3`
(`activate(providerAndroid:, providerApple:)`), `shared_preferences 2.5.6`
(device-level migration flag).

## Decisions

- **Receipt ids become `String`.** Firestore document ids are strings. New
  receipts get Firestore auto ids; migrated receipts get
  `legacy-<installId>-<isarId>`, which is deterministic on one device (safe to
  retry) and cannot collide with another device's legacy data.
- **Session scoping by widget key.** The auth gate builds the signed-in app
  under a `ValueKey(uid)`, with the user-scoped blocs inside it. Signing out or
  switching account disposes those blocs and their Firestore subscriptions.
- **Account deletion never leaves an orphan login with no data.** Before
  anything is deleted, the repository checks that the last sign-in is recent;
  if not, it returns `requiresRecentLogin` and the UI asks for the password
  (or a Google re-sign-in). Steps then run in order: receipts, profile doc,
  Auth user, local state; a failed step is reported with what was and was not
  deleted.
- **Firebase config files are not committed** (public repository). See
  `docs/FIREBASE_SETUP.md`. `firebase_startup.dart` no longer imports
  `firebase_options.dart`, so tests compile without it.
- The missing consent dialog is reported, not invented.

## Files

### Add
- `lib/feature/auth/domain/`: `entities/app_user.dart`,
  `entities/reauthentication.dart`, `repositories/auth_repository.dart`,
  `validation/auth_validators.dart`, `usecases/` (observe_auth_state,
  get_current_user, sign_up_with_email, sign_in_with_email,
  sign_in_with_google, link_google_account, sign_out,
  send_email_verification, reload_user, send_password_reset,
  update_display_name, delete_account, ensure_verified_user).
- `lib/feature/auth/data/`: `datasources/auth_remote_data_source.dart`
  (interface + FirebaseAuthDataSource), `datasources/google_sign_in_client.dart`
  (interface + plugin wrapper), `datasources/firebase_auth_error_codes.dart`,
  `datasources/user_profile_remote_data_source.dart`,
  `datasources/local_user_state.dart`, `repositories/auth_repository_impl.dart`.
- `lib/feature/smart_receipt/data/`: `datasources/remote/firestore_receipt_remote_data_source.dart`,
  `datasources/remote/firestore_error_codes.dart`,
  `mappers/receipt_firestore_mapper.dart`,
  `datasources/local/migration_state_store.dart`,
  `repositories/legacy_migration_repository_impl.dart`; domain
  `repositories/legacy_migration_repository.dart`,
  `usecases/watch_receipts.dart`, `usecases/run_legacy_migration.dart`.
- `lib/feature/auth/presentation/`: AuthBloc, form cubits, views (login,
  sign up, verify email, forgot password, account, migration), auth gate,
  Google button, password field, user avatar.
- `lib/core/di/modules/auth_module.dart`, `lib/core/firebase/app_check.dart`.
- `firestore.rules`, `firestore.indexes.json`, `.firebaserc`,
  `firestore-tests/` (rules tests on the emulator).
- `docs/FIREBASE_SETUP.md`; tests under `test/feature/auth/` and new data tests.

### Change
- `core/error/exceptions.dart`, `failures.dart`, `error_mapper.dart`:
  `AuthException`, `AuthFailure`.
- `shared/error/failure_presentation.dart`: AuthFailure view.
- Receipt domain, repository impl, mapper, bloc (snapshots), fakes, tests:
  string ids, Firestore, uid scope.
- `SettingsRepositoryImpl`: reads budget and name from `users/{uid}`
  (interface unchanged); `UserSettings.defaults` loses the hard-coded name.
- `ScanReceiptImage`, `ParseVoiceExpense`: require a verified user.
- `app/smart_resept.dart`: auth gate and per-user scope.
- `main.dart`: single Firebase init, App Check, no `debugPrint`.
- `receipt_local_data_source.dart`: `inspector: kDebugMode`, `deleteAll`.
- `home_view.dart`, `home_app_bar.dart`: account avatar; dead notification
  button removed.
- `ios/Runner/Info.plist`: Google Sign-In URL scheme and `GIDClientID`.
- `firebase.json`, `.gitignore`, `docs/ARCHITECTURE.md`,
  `docs/PROJECT_ANALYSIS_REPORT.md`.

### Delete
- Nothing in `lib/`. The Isar data source stays, used only for the
  one-time migration.
