
import 'package:flutter/material.dart';
import 'package:flutter_application_1/application/core/utils/logger.dart';
import 'package:flutter_application_1/presentation/core/app_root.dart';

class AppRoute {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    Logger.logWarning(
      'Route Name: ${settings.name},  Arguments: ${settings.arguments}, ArgumentType: ${settings.arguments.runtimeType}',
    );

    switch (settings.name) {
      case AppRoot.routeName:
      default:
        return pushRoute(settings, const AppRoot());
    }
  }

  static Route<dynamic> pushRoute(RouteSettings settings, Widget screen) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => screen,
    );
  }
}
