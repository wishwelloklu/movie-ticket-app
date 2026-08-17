import 'package:flutter/material.dart';

class AppNavigator {
  /// Pushes a new screen onto the stack
  static Future<T?> push<T>(BuildContext context, Widget screen) {
    return Navigator.push<T>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  /// Replaces the current screen with a new one
  static Future<T?> pushReplacement<T, TO>(
    BuildContext context,
    Widget screen,
  ) {
    return Navigator.pushReplacement<T, TO>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  /// Pushes a new screen and removes all previous screens until the predicate returns true
  static Future<T?> pushAndRemoveUntil<T>(
    BuildContext context,
    Widget screen,
    bool Function(Route<dynamic>) predicate,
  ) {
    return Navigator.pushAndRemoveUntil<T>(
      context,
      MaterialPageRoute(builder: (_) => screen),
      predicate,
    );
  }

  /// Pops the current screen from the stack
  static void pop<T>(BuildContext context, [T? result]) {
    Navigator.pop<T>(context, result);
  }
}
