import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';

class AppStyle {
  const AppStyle._();

  static const double s1 = 2;
  static const double s2 = 4;
  static const double s3 = 8;
  static const double s4 = 12;
  static const double s5 = 16;
  static const double s6 = 20;
  static const double s7 = 24;
  static const double s8 = 32;
  static const double s9 = 40;
  static const double s10 = 48;
  static const double s11 = 64;
  static const double s12 = 80;
  static const double s14 = 128;
  static const double s18 = 256;

  static const double fontSizeXXS = 12;
  static const double fontSizeXS = 14;
  static const double fontSizeSM = 16;
  static const double fontSizeMD = 18;
  static const double fontSizeLG = 20;
  static const double fontSizeXL = 24;
  static const double fontSizeXXL = 28;
  static const double fontSize3XL = 32;
  static const double fontSize4XL = 36;
  static const double fontSize5XL = 40;

  static final BorderRadius borderRadiusSM = BorderRadius.circular(s2);
  static final BorderRadius borderRadiusMD = BorderRadius.circular(s3);
  static final BorderRadius borderRadiusLG = BorderRadius.circular(s4);
  static final BorderRadius borderRadiusXL = BorderRadius.circular(s5);
  static final BorderRadius borderRadiusXXL = BorderRadius.circular(s6);
  static final BorderRadius borderRadiusXXXL = BorderRadius.circular(s7);
  static final BorderRadius borderRadiusPill = BorderRadius.circular(
    AppDimensions.pillRadiusValue,
  );
  static const BorderRadius bottomSheetTopRadius = BorderRadius.vertical(
    top: Radius.circular(s7),
  );
  static const BorderRadius drawerRightRadius = BorderRadius.horizontal(
    right: Radius.circular(s7),
  );

  static const double iconSizeXS = 16;
  static const double iconSizeSM = 20;
  static const double iconSizeMD = 24;
  static const double iconSizeLG = 32;

  static OutlineInputBorder outlineInputBorder(
    Color color, {
    BorderRadius? borderRadius,
    double width = AppDimensions.borderWidthDefault,
  }) => OutlineInputBorder(
    borderRadius: borderRadius ?? borderRadiusXL,
    borderSide: BorderSide(color: color, width: width),
  );

  static RoundedRectangleBorder bottomSheetShape(
    Color borderColor, {
    double width = AppDimensions.borderWidthDefault,
  }) => RoundedRectangleBorder(
    borderRadius: bottomSheetTopRadius,
    side: BorderSide(color: borderColor, width: width),
  );

  static RoundedRectangleBorder dialogShape(
    Color borderColor, {
    double width = AppDimensions.borderWidthDefault,
  }) => RoundedRectangleBorder(
    borderRadius: borderRadiusXXXL,
    side: BorderSide(color: borderColor, width: width),
  );
}
