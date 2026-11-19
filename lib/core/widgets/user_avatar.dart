import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../features/auth/domain/auth_user.dart';
import '../theme/app_palette.dart';

/// Widget displaying the student avatar with support for:
/// 1. Locally uploaded image bytes ([localImageBytes])
/// 2. Network image URL ([AuthUser.photoUrl])
/// 3. Fallback to dynamic initials derived from [AuthUser.initials].
class UserAvatar extends StatelessWidget {
  final AuthUser? user;
  final double radius;
  final String? initials;
  final Uint8List? localImageBytes;

  const UserAvatar({
    super.key,
    required this.user,
    this.radius = 20,
    this.initials,
    this.localImageBytes,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final userInitials = initials ?? user?.initials ?? 'ST';
    final photoUrl = user?.photoUrl;

    if (localImageBytes != null && localImageBytes!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: palette.primary,
        backgroundImage: MemoryImage(localImageBytes!),
      );
    }

    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: palette.sidebarActive,
        backgroundImage: NetworkImage(photoUrl),
        onBackgroundImageError: (exception, stackTrace) {},
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: palette.sidebarActive,
      child: Text(
        userInitials,
        style: TextStyle(
          color: palette.primary,
          fontSize: radius * 0.75,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
