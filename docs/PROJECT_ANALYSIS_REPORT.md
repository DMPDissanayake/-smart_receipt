# Smart Receipt: project analysis report (current status)

Dec 20, 2026 · Branch `feature/smart_resept` at 767f4ec · Online version (pre-refactor report with a status table): https://claude.ai/artifact/EDvvQeDigoWaXfGVy4S7wj

## Executive summary

**Release readiness: not ready for a public release, for one reason.** The Gemini API key is still bundled in plain text inside the APK and the iOS app. The code itself is now on a tested Clean Architecture with a central error-handling system. Every other high-priority item from the previous report is resolved.

1. **Builds:** `flutter build apk --release` (67.2 MB) and `flutter build ios --release --no-codesign` (22.7 MB, unsigned) both succeed.
2. **Static analysis and tests:** `flutter analyze` reports 0 issues. `flutter test` passes 152 of 152 tests in 16 files.
3. **Coverage:** 45.2% of lines overall, 97.0% for `domain/` and 100% for `core/error/`. Screens that need a camera, microphone or bottom sheet are mostly untested.
4. **Previous report:** 9 of its 12 recommended actions are resolved. Still open: the bundled key (P0), moving off Isar 3, and CI.
5. **Repository:** 20 commits. The branch is 13 commits ahead of its remote (not pushed). It is 19 ahead of `main` and 1 behind. The iOS/macOS build-tool files are still uncommitted.

## Project overview and tech stack

Smart Receipt is a single-feature Flutter expense tracker. It reads a receipt photo or a spoken description with Gemini, saves the expense locally in Isar, and compares monthly spending with a budget. It runs on Flutter 3.47.9 (stable) with Dart 3.13.7. The app version is 0.0.1+1.

| Area | Package | Resolved (pubspec.lock) | Latest, if `pub outdated` flags it |
| --- | --- | --- | --- |
| State management | flutter_bloc, equatable | 9.1.1, 2.1.0 | 9.1.4, 3.0.0 |
| Dependency injection | get_it | 9.2.1 | 9.3.0 |
| Database | isar, isar_flutter_libs, path_provider | 3.1.0+1, 3.1.0+1, 2.1.6 | not flagged, not flagged, 2.1.7 |
| AI | google_generative_ai (model `gemini-3.6-flash`) | 0.4.7 | not flagged |
| Network | http (connectivity and errors) | 1.7.0 | not flagged |
| Config | flutter_dotenv | 5.2.1 | 6.0.2 |
| Input | image_picker, speech_to_text | 1.2.3, 7.4.0 | 1.2.4, 7.5.0 |
| System settings | app_settings (Open settings action) | 9.1.0 | not flagged |
| UI | flutter_screenutil, page_transition, svg_flutter, intl, lottie | 5.9.3, 2.2.2, 0.0.1, 0.20.3, 3.3.3 | lottie 3.8.2; others not flagged |

`avatar_glow`, which was declared but never used, has been removed. `flutter pub get` reports 76 packages with newer versions that the current constraints block. The Android build still needs a Gradle workaround in `android/build.gradle.kts`, because `isar_flutter_libs` hard-codes `compileSdkVersion 30`.

## Architecture

The app follows Clean Architecture: presentation → domain ← data. Presentation never imports data. Domain is pure Dart, with no Flutter, Isar or Gemini imports. Only `core/di` connects the layers. Both scan and voice now go through use cases and a bloc instead of calling a service directly. The full guide, with folder layout and checklists, is in `docs/ARCHITECTURE.md`.

```mermaid
flowchart LR
    subgraph Presentation
        V[Views and widgets] --> B["ReceiptBloc<br/>ReceiptCaptureBloc"]
    end
    subgraph Domain["Domain (pure Dart)"]
        UC[10 use cases] --> RI[4 repository interfaces]
    end
    subgraph Data
        RImpl["Repository impls<br/>(RepositoryGuard)"] --> DS[Local and remote data sources]
    end
    B --> UC
    RImpl -. implements .-> RI
    DS --> Isar[(Isar)]
    DS --> AI[[AiClient: Gemini]]
    DS --> Picker[[image_picker]]
```

**Use cases:** GetAllReceipts, GetReceiptById, AddReceipt, UpdateReceipt, DeleteReceipt, GetMonthlySummary, ScanReceiptImage, ParseVoiceExpense, PickReceiptImage, GetUserSettings.

| Layer | Path | Dart files | Lines |
| --- | --- | --- | --- |
| Presentation | `lib/feature/smart_receipt/presentation` | 24 | 2,605 |
| Shared widgets and error UI | `lib/shared` | 8 | 1,496 |
| Core (error, result, logging, network, DI, config, use case base) | `lib/core` | 15 | 787 |
| Data | `lib/feature/smart_receipt/data` | 15 | 633 |
| Domain | `lib/feature/smart_receipt/domain` | 21 | 586 |
| Utils | `lib/utils` | 6 | 290 |
| App entry | `lib/app`, `lib/main.dart` | 2 | 81 |
| **Total** | | **91** | **6,478** |

The counts leave out the generated `resep_item_model.g.dart`. The 5 empty stub files and the old `IsarService`, `ReceiptScannerService` and `smart_resept_bloc` have been deleted.

## Error handling

Errors follow one path: data sources throw typed exceptions, repositories turn them into `Failure`s, and the UI shows only safe messages.

| Stage | What happens |
| --- | --- |
| Data sources | Throw only `CacheException`, `NetworkException`, `AppTimeoutException`, `AiServiceException`, `ParseException` or `PermissionException`. |
| Repositories | `RepositoryGuard` is the only `try/catch` that converts errors. It calls `mapErrorToFailure` (every branch unit-tested) and logs through `AppLogger`. |
| Failure | Sealed: Database, Network, Timeout, Ai, Parse, Permission, Validation, Unknown. Each has `code`, `userMessage` and `technicalMessage` (logs only). |
| Blocs | Use cases return `Result<T>`, and blocs handle it with `result.fold`. Failure states carry the `Failure`. Presentation has 0 `catch` blocks. |
| UI | `presentFailure` maps every failure. `ErrorView` with Retry handles failed loads. `showFailureSnackBar` handles transient errors, with Retry or Open settings. Offline shows "No internet connection" with Retry. |
| Uncaught errors | `FlutterError.onError`, `PlatformDispatcher.onError` and `runZonedGuarded` log through `AppLogger`. A no-op `CrashReporter` is ready for Crashlytics or Sentry. |

AI calls have a 30 s timeout and a connectivity check first. `AppLogger` redacts API keys and never logs receipt images. There are no `print()` calls and no `// ignore` comments in hand-written code.

## Features and screens

Nothing was run on a device or simulator, so camera, microphone and live Gemini behaviour are **Not verified**. **Tested** means widget or bloc tests exercise the screen's logic and states. **Logic tested** means the use case and bloc are tested but the screen itself is not.

| Feature | Main file | Status | Evidence |
| --- | --- | --- | --- |
| Home screen | `home_view.dart` | Tested | Widget tests cover the saved receipts, the greeting from settings, the failed load → ErrorView → Retry flow, exactly 2 reloads after a write, and a single safe snackbar on a failed write. The notification tap still does nothing (line 132). |
| Expense summary | `expense_summary_card.dart`, `get_monthly_summary.dart` | Tested | `GetMonthlySummary` and `ExpenseSummary` unit tests cover the math. The budget (default 180,000) comes from settings. |
| Item card | `resept_item_card.dart` | Tested | No overflow at 375×812 with 12-, 36- and 79-character names. |
| Scan receipt | `scan_receipt_view.dart` | Logic tested | Capture bloc, use case, data source (timeout, MIME type, schema) and parser are tested. The screen itself is 4% covered. Needs a camera or gallery and Gemini. |
| Voice note | `voice_note_view.dart` | Logic tested | Capture bloc and `ParseVoiceExpense` are tested. The screen needs a microphone, speech recognition and Gemini. |
| Add manually, edit, delete | `receipt_result_bottom_sheet.dart`, `receipt_details_bottom_sheet.dart` | Logic tested | The bloc write paths are tested. The sheets themselves have 0% coverage. |
| Items list | `items_view.dart` | Logic tested | Uses the tested load path and ErrorView. The screen is 2% covered. |

## Code quality

The analyzer is clean, and domain and error handling are almost fully covered. The weak spot is widget coverage of the capture screens and bottom sheets.

**Tests: 152 in 16 files, all passing**

| Area | Files | Tests | Covers |
| --- | --- | --- | --- |
| Core | `category_icons`, `error_mapper`, `logging`, `result` | 36 | Every error-mapper branch, logger levels and redaction, global handlers, Result helpers, icon keys |
| Domain | `app_categories`, `expense_summary`, `usecases` | 51 | All 22 category probe samples, aliases, fallbacks, summary math, each use case's success and failure |
| Data | `receipt_mapper`, `receipt_parser`, `remote_data_source`, `repositories` | 32 | Legacy mapping, parser errors, timeout, MIME type, schema enum, exception → Failure, offline |
| Presentation and shared | `receipt_bloc`, `receipt_capture_bloc`, `resept_item_card`, `error_ui`, `widget_test` | 33 | Bloc state sequences, item card overflow, failure presentation, ErrorView, snackbar actions, home screen flows |

| Coverage (lines) | Covered / total | % |
| --- | --- | --- |
| Overall | 1,109 / 2,454 | 45.2 |
| `domain/` | 128 / 132 | 97.0 |
| `core/error/` | 49 / 49 | 100.0 |
| `core/` (all) | 159 / 203 | 78.3 |
| `data/` | 153 / 192 | 79.7 |
| Presentation and `shared/` | 635 / 1,765 | 36.0 |

**Not covered:** the Isar data source, because Isar needs its native library. Also the bottom sheets, `app_text_field`, `confirmation_dialog`, and most of the scan, voice and items screens. `bloc_test` can't be resolved with Dart 3.13.7 and `isar_generator`, so the bloc tests use `emitsInOrder`.

**Largest files**

| File | Lines |
| --- | --- |
| `lib/shared/widgets/app_text_field.dart` | 664 |
| `lib/shared/widgets/app_button.dart` | 272 |
| `presentation/widgets/receipt_details_bottom_sheet.dart` | 244 |
| `presentation/widgets/receipt_result_bottom_sheet.dart` | 242 |
| `presentation/widgets/expense_summary_card.dart` | 241 |

Only the two untouched shared widgets are over 250 lines. The category list now lives in one place (`AppCategories`), and the prompts and the `responseSchema` enum are built from it.

## Security and privacy

The Gemini API key is still shipped inside every build. Anyone with the APK or IPA can extract it and use it on your billing account. Since the refactor, the key is read only through `EnvConfig` and `AiClient`, so the fix touches one class and one DI line.

| Topic | Finding | Evidence |
| --- | --- | --- |
| Key in source control | Not committed | `.env` is in `.gitignore`. No `AIza…` key found in `lib/`, `android/app/src` or `ios/Runner`. |
| Key in the app bundle | **Exposed** | `pubspec.yaml:67` lists `.env` as an asset. `unzip -l app-release.apk` shows `assets/flutter_assets/.env` (68 bytes). The iOS build has `Runner.app/Frameworks/App.framework/flutter_assets/.env`. |
| Key in logs | Redacted | `AppLogger` removes `AIza…` keys and `key=` parameters, with a test for it. |
| Data sent off the device | Receipt photos and voice transcripts | Sent to Gemini (`gemini-3.6-flash`) with the real MIME type. The app shows no notice or consent screen before sending. |
| Data stored on the device | Expenses in Isar, unencrypted | `IsarReceiptLocalDataSource` opens the database with `inspector: true` (line 34). |
| Android permissions | INTERNET, RECORD_AUDIO | Taken from the built APK with `aapt2`. |
| iOS permissions | Camera, photo library, microphone, speech recognition | All 4 have `Info.plist` texts. Denials now show an Open settings action. |

## Remaining risks and known issues

The bundled key is the only blocking risk. The rest are maintenance or verification gaps.

| Risk | Finding | Severity |
| --- | --- | --- |
| Bundled API key | `.env` ships in both builds, as above. | High |
| Unmaintained database | Isar 3.1.0+1 needs the Gradle compileSdk patch, and the iOS build warns that `isar_flutter_libs` doesn't support Swift Package Manager. It is now isolated behind `ReceiptLocalDataSource`, so a migration only touches the data layer. | Medium |
| Low widget coverage | Capture screens and bottom sheets are mostly untested (presentation at 36%). | Medium |
| Not run on a device | Camera, gallery, microphone, Open settings, live Gemini, offline mode and the new return-to-home navigation (`popUntil(isFirst)`) have only automated tests, with fakes. | Medium |
| Old saved data | Legacy "Other" records and old icon code points are mapped and tested. Old records that fell back to "Travel & Holidays" can't be told apart from real travel. Not checked against a real old database. | Low |
| No settings screen | Budget and user name come from `SettingsRepository`, but there is no screen to change them yet. | Low |
| Branch state | 13 commits not pushed, 1 commit on `main` (dacff1f) not merged, build-tool files uncommitted. | Low |

## Recommended next steps

Effort sizes: S is under half a day, M is 1 to 3 days, L is more than 3 days.

| Priority | Action | Effort |
| --- | --- | --- |
| P0 | Stop bundling `.env`. Add a backend or Firebase AI Logic `AiClient`, register it instead of `GeminiAiClient`, remove `.env` from the assets, and rotate the current key. | M |
| P1 | Run the app on a real Android and iOS device. Check scan, voice, permission denial → Open settings, offline → Retry, and save → return to home. | S |
| P1 | Merge `main` (dacff1f), decide on the build-tool files, push, and open a pull request. | S |
| P1 | Add widget tests for the bottom sheets and the scan, voice and items screens. | M |
| P2 | Run `flutter analyze` and `flutter test --coverage` in CI, with a coverage floor for `domain/` and `core/error/`. | S |
| P2 | Plan the move from Isar 3 to `isar_community` or Drift. | L |
| P2 | Add a settings screen for the budget and user name, and wire the notification tap or hide it. | M |
| P2 | Split `app_text_field.dart` and `app_button.dart` under 250 lines. | S |
| P2 | Plug a real crash reporter into `CrashReporter`, and add a notice before sending data to Gemini. | M |

## Refactor history

| Commit | Phase | Result |
| --- | --- | --- |
| 767f4ec | 6: Architecture docs and report status | Docs only |
| 53d2bb4 | 5: Item card overflow, sturdier category matching | 152 tests |
| 5ffd7d3 | 4: Standard error handling end to end | 120 tests |
| e438b10 | 3: Data layer behind interfaces with typed errors | 96 tests |
| 4670b0e | 2: Domain layer with Result, use cases and settings | 51 tests |
| 8401dde | 1: Clean Architecture folder structure | 21 tests |
| 080f080 to 1a5542c | Earlier fixes: permissions, icons, Other Expense, tests, analyzer, release build | 16 tests |

Every phase ended with `flutter analyze` at 0 issues and all tests passing.

## Appendix: command results

Every command below was run on macOS on 20 Dec 2026.

| Command | Result |
| --- | --- |
| `flutter clean && flutter pub get` | OK. 76 packages have newer versions blocked by constraints. |
| `flutter analyze` | No issues found |
| `flutter test` | 152 passed, 0 failed, in 16 files |
| `flutter test --coverage` | 45.2% overall, 97.0% `domain/`, 100% `core/error/` (from `coverage/lcov.info`) |
| `flutter build apk --release` | Built `app-release.apk`, 67.2 MB |
| `aapt2 dump permissions` | `INTERNET`, `RECORD_AUDIO`, plus the app's own `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` |
| `flutter build ios --release --no-codesign` | Built `Runner.app`, 22.7 MB, unsigned. Warning: `isar_flutter_libs` doesn't support Swift Package Manager. |
| `unzip -l app-release.apk \| grep .env` | `assets/flutter_assets/.env`, 68 bytes |
| `grep` for `TODO`, `FIXME`, `print(` in `lib/` | 0 hits |
| `grep "catch ("` in presentation, `shared/`, `app/` | 0 hits |
| `git rev-list --left-right --count` | vs `origin/main`: 1 behind, 19 ahead. vs `origin/feature/smart_resept`: 13 ahead. |
| `git status --short` | Modified: `ios/Runner.xcodeproj/project.pbxproj`, `ios/Runner.xcworkspace/contents.xcworkspacedata`. Untracked: `ios/Podfile.lock`, `ios/.../swiftpm/`, `macos/.../swiftpm/`. |
