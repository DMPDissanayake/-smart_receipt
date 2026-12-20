import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/receipt_image_source.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/parse_voice_expense.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/pick_receipt_image.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/usecases/scan_receipt_image.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_capture_state.dart';

import 'package:smart_receipt/feature/auth/domain/usecases/ensure_verified_user.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fakes.dart';

final scanned = ResepItem(
  title: 'Keells',
  price: 1200,
  category: AppCategories.otherExpense,
  dateTime: DateTime(2026, 12, 18),
);

final verified = EnsureVerifiedUser(
  FakeAuthRepository(currentUser: verifiedUser),
);

void main() {
  late FakeReceiptImageRepository images;
  late FakeReceiptAiRepository ai;
  late ReceiptCaptureBloc bloc;

  setUp(() {
    images = FakeReceiptImageRepository(const Success('/tmp/r.jpg'));
    ai = FakeReceiptAiRepository(Success(scanned));
    bloc = ReceiptCaptureBloc(
      pickImage: PickReceiptImage(images),
      scanImage: ScanReceiptImage(ai, verified),
      parseVoice: ParseVoiceExpense(ai, verified),
    );
  });

  tearDown(() => bloc.close());

  test('starts idle', () => expect(bloc.state, const CaptureIdle()));

  test('picking an image scans it and emits the receipt', () async {
    bloc.add(const CaptureImageRequested(ReceiptImageSource.camera));
    await expectLater(
      bloc.stream,
      emitsInOrder([const CaptureInProgress(), CaptureSucceeded(scanned)]),
    );
    expect(images.lastSource, ReceiptImageSource.camera);
    expect(ai.scannedPaths, ['/tmp/r.jpg']);
  });

  test('a cancelled pick emits nothing and does not call AI', () async {
    images.result = const Success(null);
    bloc.add(const CaptureImageRequested(ReceiptImageSource.gallery));
    await bloc.close();
    expect(bloc.state, const CaptureIdle());
    expect(ai.scannedPaths, isEmpty);
  });

  test(
    'a denied permission emits CaptureFailed that retries the pick',
    () async {
      images.result = const Err(PermissionFailure());
      const request = CaptureImageRequested(ReceiptImageSource.camera);
      bloc.add(request);
      await expectLater(
        bloc.stream,
        emits(const CaptureFailed(PermissionFailure(), retry: request)),
      );
    },
  );

  test('a failed scan can be retried with the same image path', () async {
    ai.result = const Err(NetworkFailure());
    bloc.add(const CaptureImageRequested(ReceiptImageSource.camera));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        const CaptureInProgress(),
        const CaptureFailed(
          NetworkFailure(),
          retry: CaptureImagePathSubmitted('/tmp/r.jpg'),
        ),
      ]),
    );
    ai.result = Success(scanned);
    bloc.add(const CaptureImagePathSubmitted('/tmp/r.jpg'));
    await expectLater(
      bloc.stream,
      emitsInOrder([const CaptureInProgress(), CaptureSucceeded(scanned)]),
    );
  });

  test('voice text is parsed, and failures keep the text for retry', () async {
    bloc.add(const CaptureVoiceSubmitted('lunch 1200'));
    await expectLater(
      bloc.stream,
      emitsInOrder([const CaptureInProgress(), CaptureSucceeded(scanned)]),
    );
    ai.result = const Err(TimeoutFailure());
    bloc.add(const CaptureVoiceSubmitted('lunch 1200'));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        const CaptureInProgress(),
        const CaptureFailed(
          TimeoutFailure(),
          retry: CaptureVoiceSubmitted('lunch 1200'),
        ),
      ]),
    );
  });
}
