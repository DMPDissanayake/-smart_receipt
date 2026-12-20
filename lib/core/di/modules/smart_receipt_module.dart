import 'package:get_it/get_it.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/local/isar_service.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_scanner_service.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/receipt_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_bloc.dart';

/// Registers everything the smart receipt feature needs.
void registerSmartReceiptModule(GetIt sl) {
  // Data sources
  sl.registerSingleton<IsarService>(IsarService());
  sl.registerLazySingleton<ReceiptScannerService>(ReceiptScannerService.new);

  // Repositories
  sl.registerLazySingleton<ReceiptRepository>(
    () => ReceiptRepositoryImpl(sl<IsarService>()),
  );

  // Blocs
  sl.registerFactory<ReceiptBloc>(() => ReceiptBloc(sl<ReceiptRepository>()));
}
