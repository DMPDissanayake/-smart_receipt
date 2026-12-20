import 'package:smart_receipt/core/error/repository_guard.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/session/session_provider.dart';
import 'package:smart_receipt/feature/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:smart_receipt/feature/auth/data/mappers/user_profile_mapper.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/repositories/settings_repository.dart';

/// Budget and name from the signed-in user's `users/{uid}` profile.
///
/// A missing profile (e.g. its creation failed at sign-up) is created here
/// with the defaults; the user is verified by the time this runs.
class SettingsRepositoryImpl
    with RepositoryGuard
    implements SettingsRepository {
  final UserProfileRemoteDataSource _profiles;
  final SessionProvider _session;
  @override
  final AppLogger logger;

  SettingsRepositoryImpl(
    this._profiles,
    this._session, {
    this.logger = const AppLogger(),
  });

  @override
  Future<Result<UserSettings>> getSettings() => guard(() async {
    final user = _session.requireUser;
    var profile = await _profiles.get(user.uid);
    if (profile == null) {
      profile = UserProfile(
        displayName: user.displayName ?? '',
        email: user.email ?? '',
        budget: UserSettings.defaults.monthlyBudget,
      );
      await _profiles.ensure(user.uid, profile);
    }
    final name = profile.displayName.isNotEmpty
        ? profile.displayName
        : (user.displayName ?? '');
    return UserSettings(
      monthlyBudget: profile.budget ?? UserSettings.defaults.monthlyBudget,
      userName: name,
    );
  });
}
