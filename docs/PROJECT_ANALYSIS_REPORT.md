# Smart Receipt: project analysis report (current status)

Dec 20, 2026 · Online version: https://claude.ai/artifact/EDvvQeDigoWaXfGVy4S7wj

## Executive summary

**Release readiness: Not ready for a public release.** Both release builds succeed. However, the Gemini API key sits in plain text inside the APK and the iOS app, where anyone who downloads the app can pull it out.

1. **Builds:** `flutter build apk --release` (67.0 MB) and `flutter build ios --release --no-codesign` (22.6 MB) both succeed.
2. **Static analysis and tests:** `flutter analyze` reports 0 issues. `flutter test` passes 16 of 16 tests in 3 files.
3. **Previous findings:** all 6 tracked issues from the first analysis are resolved and verified below.
4. **Open risks:** the bundled API key, item cards that overflow on names of 36 characters or more, raw error text from failed Gemini calls, and no timeout on those calls.
5. **Repository:** branch `feature/smart_resept` has 14 commits and is 7 ahead of its remote. It has diverged from `main` (13 ahead, 1 behind). Five iOS/macOS build-tool files are uncommitted.

## Resolution status after the Clean Architecture refactor

The refactor on branch `feature/smart_resept` (commits 8401dde to 53d2bb4, 20 Dec 2026) resolved 9 of the 12 recommended actions. The P0 bundled key, the Isar migration and CI are still open. After a clean build: `flutter analyze` reports 0 issues and `flutter test` passes 152 tests. Line coverage is 45.2% overall, 97.0% for `domain/` and 100% for `core/error/`. The release APK (67.2 MB) and the iOS release build without code signing (22.7 MB) both build. The sections below describe the code before the refactor, so read them alongside this table.

| Priority | Recommended action | Status | What changed |
| --- | --- | --- | --- |
| P0 | Stop bundling `.env`; call Gemini through a backend; rotate the key | Open | The key is now read only through `EnvConfig` and `AiClient`, so a backend client can replace `GeminiAiClient` in one DI line. The key is still bundled. `docs/ARCHITECTURE.md` describes the fix. |
| P1 | `ResepItemCard` long names | Resolved | The title column is `Expanded`, and the title and date are cut with an ellipsis. A widget test at 375×812 covers 12-, 36- and 79-character names. It fails on the old card (55 px and 326 px overflow) and passes now. |
| P1 | Timeout and readable AI errors | Resolved | 30 s timeout and a connectivity check before AI calls. Typed exceptions become `Failure`s in repositories only. The UI shows safe messages with Retry, or Open settings for permissions. |
| P1 | Sturdier category matching | Resolved | A `responseSchema` enum restricts Gemini to the 9 categories. `CategoryMatcher` handles quotes, punctuation, "and"/"&", reordered parts and aliases. All 22 probe samples map correctly in tests. |
| P1 | `ReceiptBloc` and summary tests | Resolved | Stream tests (`emitsInOrder`) for both blocs, plus `GetMonthlySummary` tests. `bloc_test` itself can't be resolved with Dart 3.13.7 and `isar_generator`. |
| P1 | Merge `main`, handle build-tool files, open a PR | Open | Not done: no push or merge was requested. The ios/macos build-tool files are still uncommitted. |
| P2 | Duplicate reloads in `HomeView` | Resolved | The bloc reloads the list and summary once after each write. A widget test checks there are exactly 2 extra loads. |
| P2 | Configurable budget and user name | Resolved | Both come from `SettingsRepository` (defaults 180,000 and the current name). There is no settings screen yet. |
| P2 | Real image MIME type | Resolved | `detectImageMimeType` reads the file signature (JPEG, PNG, WebP, HEIC). |
| P2 | Remove `avatar_glow` and stubs | Resolved | Removed, along with the 5 stub files. |
| P2 | Move off Isar 3 | Open | Isar is now isolated behind `ReceiptLocalDataSource` and a mapper, so only the data layer changes. The Gradle patch and the iOS Swift Package Manager warning remain. |
| P2 | Analyze and coverage in CI | Open | Not set up. |

Not verified on a device: camera, gallery, microphone, live Gemini calls, offline behaviour and old databases. Only automated tests and release builds were run.

## Project overview and tech stack

Smart Receipt is a single-feature Flutter expense tracker. It reads a receipt photo or a spoken description with Gemini, saves the expense locally in Isar, and compares monthly spending with a budget. It runs on Flutter 3.47.9 (stable) with Dart 3.13.7. The app version is 0.0.1+1.

| Area | Package | Resolved (pubspec.lock) | Latest, if `pub outdated` flags it |
| --- | --- | --- | --- |
| State management | flutter_bloc, equatable | 9.1.1, 2.1.0 | 9.1.4, 3.0.0 |
| Dependency injection | get_it | 9.2.1 | 9.3.0 |
| Database | isar, isar_flutter_libs, path_provider | 3.1.0+1, 3.1.0+1, 2.1.6 | not flagged, not flagged, 2.1.7 |
| AI | google_generative_ai (model `gemini-3.6-flash`) | 0.4.7 | not flagged |
| Config | flutter_dotenv | 5.2.1 | 6.0.2 |
| Input | image_picker, speech_to_text | 1.2.3, 7.4.0 | 1.2.4, 7.5.0 |
| UI | flutter_screenutil, page_transition, svg_flutter, intl, lottie | 5.9.3, 2.2.2, 0.0.1, 0.20.3, 3.3.3 | lottie 3.8.2; others not flagged |
| Declared but never imported | avatar_glow | 3.0.1 | not flagged |

`flutter pub get` reports 77 packages with newer versions that the current constraints block. The build needs a Gradle workaround for `isar_flutter_libs`, which hard-codes `compileSdkVersion 30`. The workaround is in `android/build.gradle.kts`.

## Architecture

The code uses a layered clean-architecture layout inside one feature module. Saving and reading receipts goes through Bloc and the repository. AI parsing does not: the scan and voice views get `ReceiptScannerService` from GetIt and call it directly.

```mermaid
flowchart TD
    UI["Views: Home, Scan, Voice, Items<br/>+ bottom sheets"] -->|events| BLOC[ReceiptBloc]
    BLOC --> REPO[ReceiptRepository interface]
    REPO -->|implemented by| IMPL[ReceiptRepositoryImpl]
    IMPL --> ISARS[IsarService]
    ISARS --> DB[(Isar database on device)]
    UI -->|direct call via GetIt| SCAN[ReceiptScannerService]
    SCAN --> PARSER[parseReceiptJson]
    SCAN -->|image bytes or transcript + API key| GEM[[Gemini API]]
    PARSER -->|ResepItem| UI
```

| Layer | Path | Dart files | Lines |
| --- | --- | --- | --- |
| Presentation | `lib/feature/smart_receipt/presentation` | 13 | 2,288 |
| Shared widgets | `lib/shared` | 5 | 1,306 |
| Utils | `lib/utils` | 8 | 486 |
| Data | `lib/feature/smart_receipt/data` | 7 | 330 |
| Core | `lib/core` | 7 | 126 |
| Domain | `lib/feature/smart_receipt/domain` | 5 | 102 |
| App entry | `lib/app`, `lib/main.dart` | 2 | 50 |
| **Total** | | **47** | **4,688** |

The counts leave out the generated `resep_item_model.g.dart` (1,552 lines). Five files are empty stubs of 0 to 1 lines: `mock_api_helper.dart`, `mock_models.dart`, `theme_cubit.dart`, `smart_receipt_remote_data_source.dart` and `smart_receipt_remote_data_source_impl.dart`.

## Features and screens

Only the home screen is exercised by a test. Nothing was run on a device or simulator, so camera, microphone and live Gemini behaviour are **Not verified**. **Partial** means it renders in a test but has a known gap. **Untested** means the code exists and compiles in both release builds, but nothing exercises it.

| Feature | Main file | Status | Evidence |
| --- | --- | --- | --- |
| Home screen | `home_view.dart` | Partial | The smoke test renders it with the quick actions and a saved receipt. The user name `'DMP Dissnayake'` is hard-coded (line 108), and the notification tap does nothing (line 109). |
| Expense summary card | `expense_summary_card.dart`, `smart_resept_bloc.dart` | Partial | It renders in the smoke test. The budget is hard-coded as `180000.0` (bloc line 129), and the `ExpenseSummary` math has no unit test. |
| Scan receipt | `scan_receipt_view.dart` | Untested | Needs a camera or gallery image and a Gemini call. Only `parseReceiptJson` is unit-tested. |
| Voice note | `voice_note_view.dart` | Untested | Needs a microphone, speech recognition and Gemini. The `_speechEnabled` guard is in the code. |
| Add manually | `receipt_result_bottom_sheet.dart` | Untested | Defaults to the Other Expense category (`home_view.dart`). |
| Receipt details (edit, delete) | `receipt_details_bottom_sheet.dart` | Untested | Sends `UpdateReceiptEvent` and `DeleteReceiptEvent`. No test covers either. |
| Items list | `items_view.dart` | Untested | Sends `LoadReceiptsEvent`. |

## Status of previous findings

All 6 issues from the first analysis are resolved, and each one was re-checked by a command or a file read.

| Issue | Previous status | Current status | Evidence |
| --- | --- | --- | --- |
| Android INTERNET permission | Missing from the main manifest (debug and profile only) | Resolved | `aapt2 dump permissions app-release.apk` lists `android.permission.INTERNET` and `android.permission.RECORD_AUDIO`. Commit 080f080. |
| iOS permission texts | No `NS*UsageDescription` keys | Resolved | `Info.plist` has `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription`. They are also in the built `Runner.app`. Commit 6c0f721. |
| Icon tree-shaking lookup | `IconData(codePoint)` built at runtime in `category_mapper.dart` | Resolved | `grep "IconData(" lib` only finds two comments. Icons resolve through `CategoryIcons.resolve`. The release APK build succeeds. Commit 6b9fedd. |
| Missing "Other Expense" category | Unmatched receipts fell back to "Travel & Holidays" | Resolved | Defined in `app_categories.dart:95` and used as the fallback of `matchExpenseCategory`. Covered by 5 tests in `category_test.dart`. Commit b29cda7. |
| Failing test | 1 test, failing (counter template, no DI setup) | Resolved | `flutter test`: 16 passed, 0 failed. Commit 48a92d0. |
| 80 analyzer issues | 0 errors, 3 warnings, 77 infos | Resolved | `flutter analyze`: "No issues found!" No `// ignore` lint suppressions in `lib/`. Commit c0e8471. |

## Code quality

The analyzer is clean, and the tests cover pure logic plus one widget smoke test. The bloc, the data layer and every screen except home have no tests.

**Tests (16 in 3 files, all passing)**

| File | Tests | Covers |
| --- | --- | --- |
| `test/category_test.dart` | 11 | Exact category matching and the Other Expense fallback, consistency of the const icon map, icon lookup by name and then by code point, fallback icon, mapping of the legacy "Other" category |
| `test/receipt_parser_test.dart` | 4 | `parseReceiptJson`: full response, default values, a string amount with a bad date, and empty or invalid JSON |
| `test/widget_test.dart` | 1 | App starts on the home screen with a fake repository, at 375×812 with the Poppins font |

**No tests:** `ReceiptBloc` (6 event handlers, including the monthly summary math), `ExpenseSummary`, `ReceiptRepositoryImpl`, `IsarService`, `ReceiptScannerService`, and the scan, voice, items and details screens. Coverage percentage: **Not verified**, because `flutter test --coverage` was not run.

**Duplication and structure**

- The 9 category names appear twice in `receipt_scanner_service.dart` (once per prompt), and a third time in `AppCategories`. Nothing keeps the prompts in sync with the list.
- After every write, `HomeView` triggers extra loads: `LoadHomeSummaryEvent` on each `ReceiptLoaded` (line 92) and `LoadReceiptsEvent` on each successful operation (line 99), even though the bloc already reloads after writes.
- One `ReceiptBloc` holds both list and summary state.

**Largest files**

| File | Lines |
| --- | --- |
| `lib/shared/widgets/app_text_field.dart` | 664 |
| `presentation/widgets/receipt_result_bottom_sheet.dart` | 357 |
| `presentation/views/voice_note_view.dart` | 302 |
| `lib/shared/widgets/app_button.dart` | 272 |
| `presentation/widgets/receipt_details_bottom_sheet.dart` | 268 |

**Error handling.** All 6 bloc handlers use `catch (e)` and surface `e.toString()`. The scan and voice views catch everything and show the raw exception text in a snackbar (`scan_receipt_view.dart:59`, `voice_note_view.dart:95`). The service only translates `ReceiptParseException`, so network and API errors from `generateContent` reach the user as raw text. No `TODO`, `FIXME` or `print()` calls were found in `lib/` or `test/`.

## Security and privacy

The Gemini API key is kept out of git but shipped inside every build. Anyone with the APK or IPA can extract it in seconds and use it on your billing account.

| Topic | Finding | Evidence |
| --- | --- | --- |
| Key in source control | Not committed | `.env` is in `.gitignore`. `git ls-files` doesn't list it. No `AIza…` key, `api_key=` literal or `secret` string found in `lib/`, `android/app/src` or `ios/Runner`. |
| Key in the app bundle | **Exposed** | `pubspec.yaml:66` lists `.env` as an asset. `unzip -l app-release.apk` shows `assets/flutter_assets/.env` (68 bytes), and it contains the `GEMINI_API_KEY` line. The iOS build has it at `Runner.app/Frameworks/App.framework/flutter_assets/.env`. |
| Key usage | Read at runtime | `main.dart` calls `dotenv.load`. `Env.geminiApiKey` and `AppConstants.kGeminiApiKey` pass it to `GenerativeModel`. |
| Data sent off the device | Receipt photos and voice transcripts | `processReceiptImage` sends the image bytes, labelled `image/jpeg`. `processReceiptText` sends the transcribed text. Both go to Gemini (`gemini-3.6-flash`). The app shows no notice or consent screen before sending. |
| Data stored on the device | Expenses in Isar, unencrypted | `IsarService` opens the database in the app documents folder with `inspector: true`. |
| Android permissions | INTERNET, RECORD_AUDIO | Taken from the built APK. CAMERA and storage are not declared, because `image_picker` uses the system intents. |
| iOS permissions | Camera, photo library, microphone, speech recognition | `Info.plist`, all 4 with a user-facing explanation. |

Whether speech recognition runs on the device or on a server depends on the platform's recognizer: **Not verified**.

## Remaining risks and known issues

The two risks most likely to reach users are the overflowing item card and raw error messages from failed Gemini calls. Category matching is correct for exact answers, but it quietly turns any small wording drift into Other Expense.

| Risk | Finding | Evidence | Severity |
| --- | --- | --- | --- |
| Exact category matching vs the prompt | The prompts list all 9 names exactly as `AppCategories` spells them. Exact answers match, ignoring case. Any rewording falls back to Other Expense. | Probe run through `matchExpenseCategory` with 22 sample AI outputs. "Groceries / Supermarket", "transportation & fuel" and "Other Expense" matched. "Groceries/Supermarket", "Groceries", "Dining and Food", "Food & Dining", "Fuel", "Utilities", "Travel", `"Dining & Food"` (with quotes) and "Dining & Food." all became Other Expense. No `responseSchema` enum restricts Gemini's answer. | Medium |
| Item card overflow on long merchant names | `ResepItemCard` overflows from about 36 characters | Probe widget test at 375×812 with Poppins: 12 characters, no overflow. 36 characters ("Cargills Food City Kandy Road Branch"), 23 px overflow. 79 characters, 313 px overflow. The title `Column` in `resept_item_card.dart` isn't wrapped in `Expanded`. | Medium |
| Old saved data | Handled for known cases | A legacy "Other" record maps to Other Expense, and a legacy `Icons.receipt_long` code point resolves to its constant icon. Both are covered in `category_test.dart`. Old records that fell back to "Travel & Holidays" can't be told apart from real travel. Running against a real pre-fix database: **Not verified**. | Low |
| Gemini failure, offline | No timeout, no connectivity check, raw error text | `generateContent` has no timeout or retry. Only `ReceiptParseException` is translated. Other exceptions reach the snackbar through `e.toString()`. Actual offline behaviour on a device: **Not verified**. | Medium |
| Image MIME type | Always sent as `image/jpeg` | `receipt_scanner_service.dart:53`. A PNG or HEIC from the gallery is mislabelled. Effect on Gemini: **Not verified**. | Low |
| Hard-coded user values | Budget 180,000, user name "DMP Dissnayake" | `smart_resept_bloc.dart:129`, `home_view.dart:108` | Low |
| Unmaintained database | Isar 3.1.0+1 needs a Gradle patch to build | `android/build.gradle.kts` compileSdk override. iOS build warns that `isar_flutter_libs` does not support Swift Package Manager. | Medium |
| Branch divergence | 1 commit on `main` (dacff1f) is missing from the branch | `git rev-list --left-right --count origin/main...HEAD` returns `1 13` | Low |

## Recommended next steps

One P0 item stands between the app and a public release: taking the API key off the device. Effort sizes: S is under half a day, M is 1 to 3 days, L is more than 3 days.

| Priority | Action | Effort |
| --- | --- | --- |
| P0 | Stop bundling `.env`. Call Gemini through a small backend or Firebase AI Logic, then rotate the current key, since it has already shipped in builds. | M |
| P1 | Wrap the title column of `ResepItemCard` in `Expanded` and add a long-name widget test. | S |
| P1 | Add a timeout and readable messages for network and API errors in `ReceiptScannerService`, plus a test with a failing fake. | S |
| P1 | Make category matching sturdier: set a `responseSchema` enum on the model, or strip quotes and punctuation and add a few aliases. Add the probe samples as tests. | S |
| P1 | Add `bloc_test` coverage for `ReceiptBloc`, including the monthly summary, and unit tests for `ExpenseSummary`. | M |
| P1 | Merge or rebase onto `main` (dacff1f), commit or discard the 5 build-tool files, then open a pull request. | S |
| P2 | Remove the duplicate reload calls in `HomeView`, or split list and summary into separate blocs. | M |
| P2 | Make the budget and user name configurable. | M |
| P2 | Send the real image MIME type. | S |
| P2 | Remove `avatar_glow` and the 5 empty stub files. | S |
| P2 | Plan the move from Isar 3 to `isar_community` or Drift, which also removes the Gradle patch. | L |
| P2 | Run `flutter analyze` and `flutter test --coverage` in CI. | S |

## Appendix: command results

Every command below was run on macOS on 20 Dec 2026, while preparing this report. The release builds, `flutter analyze` and `flutter test` were run again later the same day with identical results.

| Command | Result |
| --- | --- |
| `flutter --version` | Flutter 3.47.9 stable (framework c197ca5199, 2026-10-29), Dart 3.13.7, DevTools 2.60.0 |
| `flutter pub get` | OK. 77 packages have newer versions blocked by constraints. |
| `flutter pub outdated` | Direct dependencies behind: cupertino_icons, equatable, flutter_bloc, flutter_dotenv, get_it, image_picker, lottie, path_provider, speech_to_text. Dev dependencies behind: build_runner, flutter_native_splash. |
| `flutter analyze` | No issues found |
| `flutter test` | 16 passed, 0 failed (category_test 11, receipt_parser_test 4, widget_test 1) |
| `flutter build apk --release` | Built `app-release.apk`, 67.0 MB (66,950,841 bytes) |
| `aapt2 dump permissions` | `android.permission.INTERNET`, `android.permission.RECORD_AUDIO`, plus the app's own `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` |
| `flutter build ios --release --no-codesign` | Built `Runner.app`, 22.6 MB. Unsigned, so device install was not tested. |
| `Info.plist` usage keys | NSCameraUsageDescription, NSPhotoLibraryUsageDescription, NSMicrophoneUsageDescription, NSSpeechRecognitionUsageDescription |
| `grep "IconData(" lib` | 2 hits, both comments; no runtime construction |
| Secrets scan (`lib/`, `android/app/src`, `ios/Runner`) | No hard-coded keys. The key lives only in the untracked `.env`, which is bundled as an asset. |
| `grep TODO\|FIXME`, `grep print(` | 0 hits |
| Source size | 47 Dart files, 4,688 lines (excluding the generated file) |
| `git branch --show-current` | `feature/smart_resept` |
| `git log --oneline` | 14 commits. The 7 newest (080f080 to 1a5542c) came after the first analysis. |
| `git rev-list --left-right --count` | vs `origin/main`: 1 behind, 13 ahead. vs `origin/feature/smart_resept`: 7 ahead (not pushed). |
| `git status --short` | Modified: `ios/Runner.xcodeproj/project.pbxproj`, `ios/Runner.xcworkspace/contents.xcworkspacedata`. Untracked: `ios/Podfile.lock`, `ios/.../swiftpm/`, `macos/.../swiftpm/` |
