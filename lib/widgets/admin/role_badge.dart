import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import 'role_colors.dart';

// Widget : la petite étiquette du rôle (Agent, Chef serv., Admin...).
class RoleBadge extends StatelessWidget {
  final AppUser user;

  const RoleBadge({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final c = RoleColors.of(context, user);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        user.roleLabel,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: c.foreground,
        ),
      ),
    );
  }
}