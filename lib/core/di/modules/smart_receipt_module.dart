import 'package:get_it/get_it.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/isar_service.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/settings_local_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_scanner_service.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/receipt_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/settings_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/settings_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/add_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/delete_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_all_receipts.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_monthly_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_receipt_by_id.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/get_user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/update_receipt.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';

/// Registers everything the smart receipt feature needs.
void registerSmartReceiptModule(GetIt sl) {
  // Data sources
  sl.registerSingleton<IsarService>(IsarService());
  sl.registerLazySingleton<SettingsLocalDataSource>(
    DefaultSettingsLocalDataSource.new,
  );
  sl.registerLazySingleton<ReceiptScannerService>(ReceiptScannerService.new);

  // Repositories
  sl.registerLazySingleton<ReceiptRepository>(
    () => ReceiptRepositoryImpl(sl<IsarService>()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl()),
  );

  registerSmartReceiptPresentation(sl);
}

/// Use cases and blocs. Split out so tests can register fake repositories
/// and reuse the real wiring above the data layer.
void registerSmartReceiptPresentation(GetIt sl) {
  sl.registerLazySingleton(() => GetAllReceipts(sl()));
  sl.registerLazySingleton(() => AddReceipt(sl()));
  sl.registerLazySingleton(() => UpdateReceipt(sl()));
  sl.registerLazySingleton(() => DeleteReceipt(sl()));
  sl.registerLazySingleton(() => GetReceiptById(sl()));
  sl.registerLazySingleton(() => GetMonthlySummary(sl(), sl()));
  sl.registerLazySingleton(() => GetUserSettings(sl()));

  sl.registerFactory<ReceiptBloc>(
    () => ReceiptBloc(
      getAllReceipts: sl(),
      addReceipt: sl(),
      updateReceipt: sl(),
      deleteReceipt: sl(),
      getReceiptById: sl(),
      getMonthlySummary: sl(),
      getUserSettings: sl(),
    ),
  );
}
