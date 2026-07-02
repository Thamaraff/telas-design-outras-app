import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavigationUiHelper {
  const NavigationUiHelper._();

  static void handleBack(
    BuildContext context, {
    String fallbackRouteName = 'Primeirapag',
  }) {
    final router = GoRouter.of(context);

    if (router.canPop()) {
      router.pop();
      return;
    }

    final rootNavigator = Navigator.maybeOf(context, rootNavigator: true);
    if (rootNavigator?.canPop() ?? false) {
      rootNavigator!.pop();
      return;
    }

    router.goNamed(fallbackRouteName);
  }

  static double contentBottomPadding(
    BuildContext context, {
    bool hasBottomNavigationBar = false,
    double extra = 24.0,
  }) {
    final mediaQuery = MediaQuery.of(context);
    final systemBottom =
        math.max(mediaQuery.viewPadding.bottom, mediaQuery.viewInsets.bottom);
    final navBarAllowance = hasBottomNavigationBar ? 84.0 : 0.0;
    return navBarAllowance + systemBottom + extra;
  }
}
