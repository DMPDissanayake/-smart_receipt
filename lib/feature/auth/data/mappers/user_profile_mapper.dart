import 'package:equatable/equatable.dart';

/// The `users/{uid}` document, as the app reads it.
class UserProfile extends Equatable {
  final String displayName;
  final String email;
  final String? photoUrl;
  final double? budget;
  final bool legacyMigrated;

  const UserProfile({
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.budget,
    this.legacyMigrated = false,
  });

  @override
  List<Object?> get props => [
    displayName,
    email,
    photoUrl,
    budget,
    legacyMigrated,
  ];
}

/// Converts the profile document. Timestamps are written by the data source
/// with server time, so they are not part of [UserProfile].
abstract final class UserProfileMapper {
  static const String displayName = 'displayName';
  static const String email = 'email';
  static const String photoUrl = 'photoUrl';
  static const String budget = 'budget';
  static const String legacyMigrated = 'legacyMigrated';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';

  /// Reads a document, tolerating missing or mistyped fields.
  static UserProfile fromMap(Map<String, dynamic> data) => UserProfile(
    displayName: data[displayName] is String ? data[displayName] as String : '',
    email: data[email] is String ? data[email] as String : '',
    photoUrl: data[photoUrl] is String ? data[photoUrl] as String : null,
    budget: data[budget] is num ? (data[budget] as num).toDouble() : null,
    legacyMigrated: data[legacyMigrated] == true,
  );

  /// The fields of a new document, without timestamps.
  static Map<String, dynamic> toNewDocument(UserProfile profile) => {
    displayName: profile.displayName,
    email: profile.email,
    photoUrl: profile.photoUrl,
    budget: profile.budget,
    legacyMigrated: profile.legacyMigrated,
  };
}
