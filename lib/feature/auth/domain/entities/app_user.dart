import 'package:equatable/equatable.dart';

/// Sign-in provider ids, as Firebase reports them.
abstract final class AuthProviderIds {
  static const String password = 'password';
  static const String google = 'google.com';
}

/// The signed-in user. Pure Dart: the data layer maps the Firebase user to it.
class AppUser extends Equatable {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool emailVerified;

  /// Linked sign-in providers, e.g. `password` and `google.com`.
  final List<String> providerIds;

  const AppUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    this.emailVerified = false,
    this.providerIds = const [],
  });

  AppUser copyWith({String? displayName, bool? emailVerified}) => AppUser(
    uid: uid,
    email: email,
    displayName: displayName ?? this.displayName,
    photoUrl: photoUrl,
    emailVerified: emailVerified ?? this.emailVerified,
    providerIds: providerIds,
  );

  bool get hasGoogle => providerIds.contains(AuthProviderIds.google);
  bool get hasPassword => providerIds.contains(AuthProviderIds.password);

  /// Whether the user may use the app. Google accounts count as verified;
  /// email and password accounts need a confirmed email.
  bool get isVerified => emailVerified || hasGoogle;

  /// Up to two initials for the avatar, from the name or else the email.
  String get initials {
    final name = displayName?.trim() ?? '';
    final source = name.isNotEmpty ? name : (email ?? '').split('@').first;
    final parts = source
        .split(RegExp(r'[\s._-]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.substring(0, 1);
    final second = parts.length > 1 ? parts[1].substring(0, 1) : '';
    return (first + second).toUpperCase();
  }

  @override
  List<Object?> get props => [
    uid,
    email,
    displayName,
    photoUrl,
    emailVerified,
    providerIds,
  ];
}
