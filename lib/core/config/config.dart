import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';

export 'package:keysi_notes/core/config/app_assets.dart';
export 'package:keysi_notes/core/config/app_dimensions.dart';
export 'package:keysi_notes/core/config/app_routes.dart';
export 'package:keysi_notes/core/config/app_strings.dart';
export 'package:keysi_notes/core/config/security_config.dart';

class Config {
  const Config._();

  static const String homePageHeaderTitle = AppStrings.appTitle;

  static const String noteEditorTitleHint = AppStrings.noteEditorTitleHint;
  static const String noteEditorContentHint = AppStrings.noteEditorContentHint;
  static const String noteEditorListHint = AppStrings.noteEditorListHint;
  static const EdgeInsets noteEditorHorizontalPadding =
      AppDimensions.noteEditorHorizontalPadding;

  static const double folderItemHeight = AppDimensions.folderItemHeight;

  static const String defaultPin = SecurityConfig.defaultPin;
  static const int pinLength = SecurityConfig.pinLength;
  static const int maxPinAttempts = SecurityConfig.maxPinAttempts;
  static const int pinLockoutDurationSeconds =
      SecurityConfig.pinLockoutDurationSeconds;
  static const String vaultHeaderTitle = AppStrings.vaultHeaderTitle;
  static const String vaultEmptyTitle = AppStrings.vaultEmptyTitle;
  static const String vaultEmptyMessage = AppStrings.vaultEmptyMessage;
  static const String vaultNoSearchMatchTitle =
      AppStrings.vaultNoSearchMatchTitle;

  static const String calendarHeaderTitle = AppStrings.calendarHeaderTitle;
  static const String calendarRemindersTitle =
      AppStrings.calendarRemindersTitle;
  static const String calendarEmptyRemindersText =
      AppStrings.calendarEmptyRemindersText;
  static const String calendarAddReminderButtonText =
      AppStrings.calendarAddReminderButtonText;
  static const double calendarDayCellSpacing =
      AppDimensions.calendarDayCellSpacing;
  static const int calendarYearBase = AppDimensions.calendarYearBase;
}
