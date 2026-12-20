import 'package:get_it/get_it.dart';
import 'package:smart_receipt/core/config/env_config.dart';
import 'package:smart_receipt/core/network/connectivity_checker.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/receipt_image_picker_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/receipt_local_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/migration_state_store.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/ai_client.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/firestore_receipt_remote_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/gemini_ai_client.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_remote_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/legacy_migration_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/receipt_ai_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/receipt_image_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/receipt_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/settings_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/legacy_migration_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_ai_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_image_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/settings_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/add_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/delete_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_all_receipts.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_monthly_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_receipt_by_id.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/parse_voice_expense.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/pick_receipt_image.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/run_legacy_migration.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/scan_receipt_image.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/update_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/watch_receipts.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/migration_cubit.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_bloc.dart';

/// Registers everything the smart receipt feature needs.
void registerSmartReceiptModule(GetIt sl) {
  registerSmartReceiptData(sl);
  registerSmartReceiptPresentation(sl);
}

/// Data sources and repository implementations.
void registerSmartReceiptData(GetIt sl) {
  // Data sources
  sl.registerLazySingleton<ReceiptLocalDataSource>(
    IsarReceiptLocalDataSource.new,
  );
  sl.registerLazySingleton<MigrationStateStore>(
    SharedPreferencesMigrationStateStore.new,
  );
  sl.registerLazySingleton<ReceiptCloudDataSource>(
    () => FirestoreReceiptRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<ReceiptImagePickerDataSource>(
    ImagePickerDataSource.new,
  );
  sl.registerLazySingleton<ConnectivityChecker>(DnsConnectivityChecker.new);
  sl.registerLazySingleton<AiClient>(() => GeminiAiClient(sl<EnvConfig>()));
  sl.registerLazySingleton<ReceiptRemoteDataSource>(
    () => ReceiptRemoteDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<ReceiptRepository>(
    () => ReceiptRepositoryImpl(sl(), sl(), logger: sl()),
  );
  sl.registerLazySingleton<LegacyMigrationRepository>(
    () => LegacyMigrationRepositoryImpl(
      local: sl(),
      cloud: sl(),
      profiles: sl(),
      store: sl(),
      session: sl(),
      logger: sl(),
    ),
  );
  sl.registerLazySingleton<ReceiptAiRepository>(
    () => ReceiptAiRepositoryImpl(sl(), sl(), logger: sl()),
  );
  sl.registerLazySingleton<ReceiptImageRepository>(
    () => ReceiptImageRepositoryImpl(sl(), logger: sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl(), sl(), logger: sl()),
  );
}

/// What account deletion must clear on this device for this feature: the
/// local pre-account receipts, when they belong to the deleted account.
/// The migration flags stay, so the migration never runs for another
/// account on this device.
List<Future<void> Function(String uid)> localUserStateSteps(GetIt sl) => [
  (uid) async {
    final state = await sl<MigrationStateStore>().read();
    if (state.ownerUid == uid) await sl<ReceiptLocalDataSource>().deleteAll();
  },
];

/// Use cases and blocs. Needs only the domain repositories, so tests can
/// register fakes and reuse this wiring.
void registerSmartReceiptPresentation(GetIt sl) {
  sl.registerLazySingleton(() => GetAllReceipts(sl()));
  sl.registerLazySingleton(() => WatchReceipts(sl()));
  sl.registerLazySingleton(() => RunLegacyMigration(sl()));
  sl.registerLazySingleton(() => AddReceipt(sl()));
  sl.registerLazySingleton(() => UpdateReceipt(sl()));
  sl.registerLazySingleton(() => DeleteReceipt(sl()));
  sl.registerLazySingleton(() => GetReceiptById(sl()));
  sl.registerLazySingleton(() => GetMonthlySummary(sl(), sl()));
  sl.registerLazySingleton(() => GetUserSettings(sl()));
  sl.registerLazySingleton(() => PickReceiptImage(sl()));
  sl.registerLazySingleton(() => ScanReceiptImage(sl(), sl()));
  sl.registerLazySingleton(() => ParseVoiceExpense(sl(), sl()));

  sl.registerFactory<ReceiptBloc>(
    () => ReceiptBloc(
      getAllReceipts: sl(),
      watchReceipts: sl(),
      addReceipt: sl(),
      updateReceipt: sl(),
      deleteReceipt: sl(),
      getReceiptById: sl(),
      getMonthlySummary: sl(),
      getUserSettings: sl(),
    ),
  );
  sl.registerFactory(() => MigrationCubit(sl()));
  sl.registerFactory<ReceiptCaptureBloc>(
    () =>
        ReceiptCaptureBloc(pickImage: sl(), scanImage: sl(), parseVoice: sl()),
  );
}
