import 'package:flutter/material.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';

/// The user's Google photo, or their initials when there is none (or it
/// fails to load).
class UserAvatar extends StatelessWidget {
  final AppUser? user;
  final double radius;

  const UserAvatar({super.key, required this.user, required this.radius});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.initColors();
    final initials = Text(
      user?.initials ?? '?',
      style: TextStyle(
        fontSize: radius * 0.75,
        fontWeight: FontWeight.w600,
        color: colors.primaryColor,
      ),
    );
    final photoUrl = user?.photoUrl;
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.primaryColor.withValues(alpha: 0.15),
      child: photoUrl == null
          ? initials
          : ClipOval(
              child: Image.network(
                photoUrl,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(child: initials),
              ),
            ),
    );
  }
}
