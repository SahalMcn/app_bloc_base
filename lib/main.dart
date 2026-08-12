import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/application/core/app_details.dart';
import 'package:flutter_application_1/application/core/route/app_route.dart';
import 'package:flutter_application_1/application/core/theme/app_theme.dart';
import 'package:flutter_application_1/application/core/theme/theme/theme_cubit.dart';
import 'package:flutter_application_1/application/core/utils/enums.dart';
import 'package:flutter_application_1/domain/core/di/injection.dart';
import 'package:flutter_application_1/presentation/core/app_root.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dropdown_alert/dropdown_alert.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:flutter_application_1/application/core/utils/smooth_scroll_behavior.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait for the best mobile UX
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // High-refresh rate touch optimization for supported mobile displays
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Optimizes RAM overhead for budget Androids (1GB - 2GB RAM)
  PaintingBinding.instance.imageCache.maximumSize =
      100; // max 100 images in memory
  PaintingBinding.instance.imageCache.maximumSizeBytes =
      50 * 1024 * 1024; // 50 MB limit

  // Forces Android to use the display's peak available refresh rate (e.g., 90Hz, 120Hz)
  if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      await FlutterDisplayMode.setHighRefreshRate();
    } catch (e) {
      // Ignore if not supported on this device
    }
  }

  await configureDependency(env: Environment.test);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    AppDetails.screenSize = MediaQuery.sizeOf(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ThemeCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) {
          return MaterialApp(
            navigatorKey: AppDetails.globalNavigatorKey,
            debugShowCheckedModeBanner: false,
            title: 'App',
            onGenerateRoute: AppRoute.onGenerateRoute,
            initialRoute: AppRoot.routeName,
            scrollBehavior: SmoothScrollBehavior(),
            theme: AppTheme.getTheme(AppThemeMode.light).copyWith(
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: {
                  TargetPlatform.android:
                      PredictiveBackPageTransitionsBuilder(),
                  TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
                  TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
                },
              ),
            ),
            builder: (context, child) => Stack(
              children: [
                SafeArea(
                  top: false,
                  bottom: true,
                  child: child!,
                ),
                const DropdownAlert(),
              ],
            ),
          );
        },
      ),
    );
  }
}
