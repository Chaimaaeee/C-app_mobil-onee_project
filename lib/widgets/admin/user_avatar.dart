import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import 'role_colors.dart';

// Widget : le cercle avec les initiales de l'utilisateur ("AS").
class UserAvatar extends StatelessWidget {
  final AppUser user;
  final double size;

  const UserAvatar({super.key, required this.user, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final c = RoleColors.of(context, user);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.background, shape: BoxShape.circle),
      child: Text(
        user.initiales,
        style: TextStyle(
          fontSize: size * 0.32,
          fontWeight: FontWeight.w700,
          color: c.foreground,
        ),
      ),
    );
  }
}