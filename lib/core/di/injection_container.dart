import 'package:get_it/get_it.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/isar_service.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/receipt_scanner_service.dart';
import 'package:smart_receipt/feature/smart_receipt/data/repositories/smart_receipt_repository_impl.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/smart_receipt_repository.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_bloc.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // 1. Data Source
  final isarService = IsarService();
  sl.registerSingleton<IsarService>(isarService);

  // 2. Repository (SmartReceiptRepository)
  sl.registerLazySingleton<ReceiptRepository>(
    () => ReceiptRepositoryImpl(sl<IsarService>()),
  );

  // 3. Bloc (SmartReseptBloc)
  sl.registerFactory<ReceiptBloc>(() => ReceiptBloc(sl<ReceiptRepository>()));

  // 4. Other Services
  sl.registerLazySingleton<ReceiptScannerService>(
    () => ReceiptScannerService(),
  );
}
