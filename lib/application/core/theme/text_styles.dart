import 'package:flutter/material.dart';
import 'package:flutter_application_1/application/core/app_details.dart';
import 'package:flutter_application_1/application/core/theme/colors.dart';
import 'package:flutter_application_1/application/core/theme/theme/theme_cubit.dart';
import 'package:flutter_application_1/application/core/utils/enums.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const baseTestStyle = TextStyle(fontFamily: 'Poppins');
const baseHeadingStyle = TextStyle(fontFamily: 'Jost');

final _scaleWidth = AppDetails.screenSize.width / AppDetails.designWidth;

extension TextStyleX on TextStyle {
  TextStyle get w300 => copyWith(fontWeight: FontWeight.w300);
  TextStyle get w400 => copyWith(fontWeight: FontWeight.w400);
  TextStyle get w500 => copyWith(fontWeight: FontWeight.w500);
  TextStyle get w600 => copyWith(fontWeight: FontWeight.w600);
  TextStyle get w700 => copyWith(fontWeight: FontWeight.w700);
  TextStyle get w800 => copyWith(fontWeight: FontWeight.w800);
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);

  TextStyle get s09 => copyWith(fontSize: 9 * _scaleWidth);
  TextStyle get s10 => copyWith(fontSize: 10 * _scaleWidth);
  TextStyle get s11 => copyWith(fontSize: 11 * _scaleWidth);
  TextStyle get s12 => copyWith(fontSize: 12 * _scaleWidth);
  TextStyle get s14 => copyWith(fontSize: 14 * _scaleWidth);
  TextStyle get s16 => copyWith(fontSize: 16 * _scaleWidth);
  TextStyle get s18 => copyWith(fontSize: 18 * _scaleWidth);
  TextStyle get s20 => copyWith(fontSize: 20 * _scaleWidth);
  TextStyle get s22 => copyWith(fontSize: 22 * _scaleWidth);
  TextStyle get s24 => copyWith(fontSize: 24 * _scaleWidth);
  TextStyle get s26 => copyWith(fontSize: 26 * _scaleWidth);
  TextStyle get s28 => copyWith(fontSize: 28 * _scaleWidth);
  TextStyle get s31 => copyWith(fontSize: 31 * _scaleWidth);

  TextStyle get underline => copyWith(
        decoration: TextDecoration.underline,
      );

  TextStyle get poppins => copyWith(fontFamily: 'Poppins');
  TextStyle get jost => copyWith(fontFamily: 'Jost');

  TextStyle get primary => copyWith(color: ColorResources.primary);
  TextStyle get brand => copyWith(color: ColorResources.brand);
  TextStyle get black => copyWith(color: ColorResources.black);
  TextStyle get dark => copyWith(color: ColorResources.dark);
  TextStyle get grey1 => copyWith(color: ColorResources.grey1);
  TextStyle get grey2 => copyWith(color: ColorResources.grey2);
  TextStyle get grey3 => copyWith(color: ColorResources.grey3);
  TextStyle get grey4 => copyWith(color: ColorResources.grey4);
  TextStyle get bg => copyWith(color: ColorResources.bg);
  TextStyle get white => copyWith(color: ColorResources.white);
  TextStyle get success => copyWith(color: ColorResources.success);
  TextStyle get warning => copyWith(color: ColorResources.warning);
  TextStyle get danger => copyWith(color: ColorResources.danger);
  TextStyle get blue => copyWith(color: ColorResources.blue);
}

class ThemeTextStyles {
  static TextStyle getPrimaryTextStyle(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state.themeMode;
    final baseStyle = Theme.of(context).textTheme.titleSmall;

    switch (themeMode) {
      case AppThemeMode.light:
        return baseStyle!.dark;
      case AppThemeMode.dark:
        return baseStyle!.white;
    }
  }

  static TextStyle getSecondaryTextStyle(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state.themeMode;
    final baseStyle = Theme.of(context).textTheme.titleSmall;

    switch (themeMode) {
      case AppThemeMode.light:
        return baseStyle!.grey1;
      case AppThemeMode.dark:
        return baseStyle!.grey2;
    }
  }
}
