import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/receipt_ai_repository.dart';

/// Turns a spoken expense description into a receipt with AI.
class ParseVoiceExpense implements UseCase<ResepItem, String> {
  final ReceiptAiRepository _repository;
  const ParseVoiceExpense(this._repository);

  static const emptyText = ValidationFailure(
    code: 'voice_text_empty',
    userMessage: "We didn't catch anything. Please try again.",
  );

  @override
  Future<Result<ResepItem>> call(String text) async {
    if (text.trim().isEmpty) return const Err(emptyText);
    return _repository.parseText(text.trim());
  }
}
