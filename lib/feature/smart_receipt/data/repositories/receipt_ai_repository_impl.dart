import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/repository_guard.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/network/connectivity_checker.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/data/datasources/remote/receipt_remote_data_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_ai_repository.dart';

class ReceiptAiRepositoryImpl
    with RepositoryGuard
    implements ReceiptAiRepository {
  final ReceiptRemoteDataSource _remote;
  final ConnectivityChecker _connectivity;

  @override
  final AppLogger logger;

  ReceiptAiRepositoryImpl(
    this._remote,
    this._connectivity, {
    this.logger = const AppLogger(),
  });

  @override
  Future<Result<ResepItem>> scanImage(String imagePath) =>
      guard(() => _online(() => _remote.scanImage(imagePath)));

  @override
  Future<Result<ResepItem>> parseText(String text) =>
      guard(() => _online(() => _remote.parseText(text)));

  /// Fails fast with a clear offline error instead of waiting for a timeout.
  Future<T> _online<T>(Future<T> Function() call) async {
    if (!await _connectivity.hasConnection) {
      throw const NetworkException('No internet connection');
    }
    return call();
  }
}
