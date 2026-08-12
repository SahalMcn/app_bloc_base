import 'package:flutter/material.dart';
import 'package:flutter_application_1/application/core/app_details.dart';

extension ResponsiveNumExtension on num {
  /// Dynamic responsive width calculation based on design width (orientation safe)
  double get w {
    final width = AppDetails.screenSize.width;
    final height = AppDetails.screenSize.height;
    if (width <= 0 || height <= 0) return toDouble();
    final shortestSide = width < height ? width : height;
    return toDouble() * (shortestSide / AppDetails.designWidth);
  }

  /// Dynamic responsive height calculation based on design height (orientation safe)
  double get h {
    final width = AppDetails.screenSize.width;
    final height = AppDetails.screenSize.height;
    if (width <= 0 || height <= 0) return toDouble();
    final longestSide = width > height ? width : height;
    return toDouble() * (longestSide / AppDetails.designHeight);
  }

  /// Dynamic responsive radius scaling (using min scale, orientation safe)
  double get r {
    final width = AppDetails.screenSize.width;
    final height = AppDetails.screenSize.height;
    if (width <= 0 || height <= 0) return toDouble();
    final shortestSide = width < height ? width : height;
    final longestSide = width > height ? width : height;

    final scaleW = shortestSide / AppDetails.designWidth;
    final scaleH = longestSide / AppDetails.designHeight;
    final scale =
        (scaleW > 0 && scaleH > 0) ? (scaleW < scaleH ? scaleW : scaleH) : 1.0;
    return toDouble() * scale;
  }

  /// Dynamic responsive font size scaling (orientation safe)
  double get sp {
    final width = AppDetails.screenSize.width;
    final height = AppDetails.screenSize.height;
    if (width <= 0 || height <= 0) return toDouble();
    final shortestSide = width < height ? width : height;
    return toDouble() * (shortestSide / AppDetails.designWidth);
  }
}

class ResponsivePadding {
  const ResponsivePadding._();

  static EdgeInsets pageSymmetric(
      {double horizontal = 24.0, double vertical = 20.0}) {
    return EdgeInsets.symmetric(
      horizontal: horizontal.w,
      vertical: vertical.h,
    );
  }

  static EdgeInsets symmetric(
      {double horizontal = 0.0, double vertical = 0.0}) {
    return EdgeInsets.symmetric(
      horizontal: horizontal.w,
      vertical: vertical.h,
    );
  }

  static EdgeInsets all(double value) {
    return EdgeInsets.all(value.r);
  }

  static EdgeInsets only({
    double left = 0.0,
    double top = 0.0,
    double right = 0.0,
    double bottom = 0.0,
  }) {
    return EdgeInsets.only(
      left: left.w,
      top: top.h,
      right: right.w,
      bottom: bottom.h,
    );
  }
}
