# Smart Receipt architecture

Smart Receipt uses Clean Architecture with three layers per feature and a shared `core`. Errors are handled the same way everywhere: data sources throw typed exceptions, repositories turn them into `Failure`s, use cases and blocs pass `Result`s, and the UI shows only safe messages.

## Layers and the dependency rule

```mermaid
flowchart LR
    subgraph Presentation
        V[Views and widgets] --> B[Blocs]
    end
    subgraph Domain["Domain (pure Dart)"]
        UC[Use cases] --> RI[Repository interfaces]
        E[Entities]
    end
    subgraph Data
        RImpl[Repository implementations] --> DS[Data sources]
        M[Models and mappers]
    end
    B --> UC
    RImpl -. implements .-> RI
    DS --> Isar[(Isar)]
    DS --> AI[[AiClient: Gemini]]
    DS --> Picker[[image_picker]]
    Core[core: Result, Failure, errors, logging, DI, config] --- Presentation
    Core --- Domain
    Core --- Data
```

**Dependency rule:** presentation → domain ← data. Presentation never imports data, and domain imports neither.

| Layer | May import | Must not import |
| --- | --- | --- |
| Domain | Dart SDK, `equatable`, `intl`, `core/result`, `core/error/failures.dart`, `core/usecase` | Flutter, Isar, Gemini, image_picker, data, presentation |
| Data | Domain, `core`, Isar, Gemini, image_picker, Flutter services | Presentation |
| Presentation | Domain, `core`, `shared`, Flutter, flutter_bloc | Data (only `core/di` wires data in) |

`core/di` is the composition root. It is the only code that knows about all three layers.

## Folder structure

```
lib/
  app/                     MaterialApp, global messenger, app-wide failure snackbar
  core/
    config/                env_config.dart (EnvConfig interface, DotenvEnvConfig)
    di/                    injection_container.dart, modules/smart_receipt_module.dart
    error/                 failures.dart, exceptions.dart, error_mapper.dart, repository_guard.dart
    logging/               app_logger.dart, crash_reporter.dart, global_error_handlers.dart
    network/               connectivity_checker.dart
    result/                result.dart (Result, Success, Err)
    theme/                 app_colors.dart
    ui/                    category_icons.dart (const icons by iconKey)
    usecase/               usecase.dart (UseCase, NoParams)
  feature/smart_receipt/
    domain/
      entities/            ResepItem, Category, ExpenseSummary, UserSettings, AppCategories, CategoryMatcher
      repositories/        ReceiptRepository, ReceiptAiRepository, ReceiptImageRepository, SettingsRepository
      usecases/            one class per action, each with call()
    data/
      datasources/local/   Isar receipts, image picker, settings
      datasources/remote/  AiClient, GeminiAiClient, prompts, parser, MIME type detection
      mappers/             ReceiptMapper (Isar model <-> entity, legacy data)
      models/              Isar collection (+ generated .g.dart)
      repositories/        *_impl.dart, the only place exceptions become Failures
    presentation/
      bloc/                ReceiptBloc (saved receipts, summary), ReceiptCaptureBloc (scan, voice)
      views/               screens
      widgets/             feature widgets, CategoryStyle extension (icon, colour)
  shared/
    error/                 failure_presentation.dart, error_snackbar.dart
    widgets/               ErrorView and other shared widgets
  utils/                   routes, dimensions, assets, enums
```

## Error-handling flow

```mermaid
flowchart LR
    X[Platform or package error<br/>SocketException, IsarError,<br/>GenerativeAIException...] --> DS
    DS[Data source] -- throws typed AppException --> R
    R["Repository<br/>RepositoryGuard.guard()"] -- mapErrorToFailure<br/>+ AppLogger --> Res[Result: Err of Failure]
    Res --> UC[Use case] --> BL["Bloc<br/>result.fold()"]
    BL -- state carries Failure --> UI["UI<br/>presentFailure()"]
    UI --> EV[ErrorView with Retry]
    UI --> SB[Snackbar: Retry or Open settings]
```

1. **Data sources** throw only the typed exceptions in `core/error/exceptions.dart`: `CacheException`, `NetworkException`, `AppTimeoutException`, `AiServiceException`, `ParseException` and `PermissionException`. Raw errors that slip through are mapped as well.
2. **Repositories** wrap every call in `RepositoryGuard.guard()`. It is the only `try/catch` that converts exceptions to failures. It calls `mapErrorToFailure` and logs the technical message and stack trace with `AppLogger`. Database and unknown failures are also sent to the `CrashReporter`.
3. **`Failure`** (sealed, Equatable) carries `code`, `userMessage` (safe to show) and `technicalMessage` (logs only). The subtypes are `DatabaseFailure`, `NetworkFailure`, `TimeoutFailure`, `AiFailure`, `ParseFailure`, `PermissionFailure`, `ValidationFailure` and `UnknownFailure`.
4. **Use cases** return `Result<T>` and never throw. Blocs handle results with `result.fold`, and failure states carry the `Failure`, never a string. Presentation has no `catch`.
5. **UI**:
   - `presentFailure()` is the single mapping from a failure to a title, message and action. Localize the strings there later.
   - `ErrorView` is used when a screen has nothing else to show.
   - `showFailureSnackBar()` shows transient errors: Retry repeats the exact request that failed, and permission failures offer Open settings.
   - Add, update and delete failures are shown once, by the app root.
6. **Uncaught errors**: `FlutterError.onError`, `PlatformDispatcher.instance.onError` and `runZonedGuarded` in `main.dart` all log through `AppLogger`. To add Crashlytics or Sentry, implement `CrashReporter` and pass it in `main.dart`.

**Offline:** AI calls check `ConnectivityChecker` first and fail at once with `NetworkFailure` ("No internet connection") plus Retry, instead of waiting for the 30-second timeout.

**Logging rules:** `AppLogger` redacts API keys (`AIza…`, `key=`). Never log receipt images, full AI responses or other personal data.

## Security note: the Gemini API key

**The key is still bundled in the app.** `DotenvEnvConfig` reads `GEMINI_API_KEY` from the `.env` asset, which is packed into the APK and the iOS app, so anyone with the app file can extract it. It is fine for development, but not for a public release.

**The P0 fix** is to move AI calls behind a server you control:
1. Add a backend endpoint, or use Firebase AI Logic with App Check, that holds the key and calls Gemini.
2. Add an `AiClient` implementation that calls that endpoint, and register it in `smart_receipt_module.dart` instead of `GeminiAiClient`. Nothing else changes, because the rest of the app only sees `AiClient`.
3. Remove `.env` from the `flutter: assets:` list in `pubspec.yaml`.
4. Rotate the current key, since it has already shipped in builds.

## How to add a use case

1. **Entity:** if needed, add a pure-Dart entity in `domain/entities/` (Equatable, no Flutter imports).
2. **Repository interface:** add the method to the interface in `domain/repositories/`, returning `Future<Result<T>>`.
3. **Use case:** add `domain/usecases/<verb_noun>.dart` implementing `UseCase<T, Params>` with one `call()`. Put business rules here, not in the bloc.
4. **Data source:** add the method to the interface and implementation in `data/datasources/`. Throw only typed exceptions from `core/error/exceptions.dart`.
5. **Repository implementation:** implement it in `data/repositories/` as `guard(() => ...)`. Map models to entities with a mapper.
6. **Error mapping:** if a new package error type can reach a repository, add a branch to `mapErrorToFailure` and a test for it.
7. **DI:** register the use case (and any new data source) in `core/di/modules/<feature>_module.dart`.
8. **Bloc:** add an event, call the use case, and `fold` the result into a success state or a state carrying the `Failure`.
9. **UI:** show failures with `ErrorView` or `showFailureSnackBar`. Never show `technicalMessage` or exception text.
10. **Tests:** write a use case test with a fake repository, a repository test with a throwing fake data source, a bloc test with `emitsInOrder`, and a widget test for any new screen state.
11. **Verify:** `flutter analyze` must report 0 issues and `flutter test` must pass.

## How to add a feature

1. Create `lib/feature/<name>/{domain,data,presentation}` with the same subfolders as `smart_receipt`.
2. Add `core/di/modules/<name>_module.dart` and call it from `setupDependencies()`.
3. Follow the use case checklist above for each action.
4. Reuse `core` (Result, Failure, logging, connectivity) and `shared` (ErrorView, snackbar) rather than creating feature copies.

## Testing

- Tests mirror `lib/`: `test/core`, `test/feature/smart_receipt/{domain,data,presentation}`, `test/shared`, plus the app smoke test in `test/widget_test.dart`.
- `test/helpers/fakes.dart` has in-memory fakes for every domain repository. `test/helpers/app_harness.dart` loads the real Poppins font and sets a 375×812 phone size.
- `bloc_test` can't be resolved with this Dart SDK (3.13.7) and `isar_generator`, so bloc tests use `flutter_test`'s `emitsInOrder`.
- The Isar data source (`IsarReceiptLocalDataSource`) is not unit tested, because Isar needs its native library. It is covered only by running the app.
