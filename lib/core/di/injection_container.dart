import 'package:get_it/get_it.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/receipt_scanner_service.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/smart_resept_bloc.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  //ProductBloc
  sl.registerFactory<SmartReseptBloc>(() => SmartReseptBloc());

  // Services
  sl.registerLazySingleton<ReceiptScannerService>(
    () => ReceiptScannerService(),
  );
}
