

import 'package:flutter/material.dart';

import '../models/auth_user.dart';
import '../models/user_role.dart';

import '../screens/agent/main_screen.dart';
import '../screens/admin/admin_main_screen.dart';
import '../screens/manager/manager_main_screen.dart';
import '../screens/smc/smc_main_screen.dart';

class AuthRedirect {
  static Widget getHome(AuthUser user) {
    switch (user.role) {
      case UserRole.agent:
        return const MainScreen();

      case UserRole.admin:
        if (user.accountType == AccountType.gestion) {
          return const AdminMainScreen();
        }
        return const MainScreen();

      case UserRole.chefService:
      case UserRole.chefDivision:
      case UserRole.directeur:
        if (user.accountType == AccountType.gestion) {
          return const ManagerMainScreen();
        }
        return const MainScreen();

      case UserRole.smc:
        if (user.accountType == AccountType.gestion) {
          return const SmcMainScreen();
        }
        return const MainScreen();
    }
  }
}
