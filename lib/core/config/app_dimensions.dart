import 'package:flutter/material.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class AppDimensions {
  const AppDimensions._();

  static const Duration animationDuration = Duration(milliseconds: 200);
  static const Duration shortAnimationDuration = Duration(milliseconds: 160);
  static const Duration checkerAnimationDuration = Duration(milliseconds: 180);
  static const Duration scrollAnimationDuration = Duration(milliseconds: 250);
  static const Duration calendarPageTransitionDuration = Duration(
    milliseconds: 300,
  );
  static const Duration shakeAnimationDuration = Duration(milliseconds: 350);
  static const Duration autoSaveDebounceDuration = Duration(seconds: 2);
  static const Duration autoSaveStatusResetDuration = Duration(seconds: 2);
  static const Duration backToExitDuration = Duration(seconds: 2);
  static const Duration defaultSnackBarDuration = Duration(seconds: 4);
  static const Duration oneSecondDuration = Duration(seconds: 1);
  static const Duration defaultEventDuration = Duration(hours: 1);
  static const Duration appUpdateCheckTimeout = Duration(seconds: 15);
  static const Duration appUpdateDownloadConnectTimeout = Duration(seconds: 20);

  static const Curve defaultAnimationCurve = Curves.easeInOutCubic;
  static const Curve scrollAnimationCurve = Curves.easeOut;
  static const Curve calendarPageCurve = Curves.easeInOut;
  static const Curve shakeCurve = Curves.easeInOut;
  static const Curve pinDotAnimationCurve = Curves.easeOut;

  static const double spacingCompact = 6;
  static const double spacingCozy = 10;
  static const double spacingSnug = 14;
  static const double badgeVerticalPadding = 3;
  static const double itemCheckerSize = 22;
  static const double buttonIconSizeXS = 14;
  static const double compactIconSize = 18;
  static const double iconBoxSize = 40;
  static const double listButtonMinHeight = 48;
  static const double selectableTileMinHeight = 48;

  static const double borderWidthThin = 1;
  static const double borderWidthSubtle = 1.2;
  static const double borderWidthMedium = 1.3;
  static const double borderWidthDefault = 1.4;
  static const double borderWidthCard = 1.5;
  static const double borderWidthCheckbox = 1.6;
  static const double borderWidthFocused = 1.8;
  static const double borderWidthFocusRing = 2;
  static const double borderWidthPinDot = 2;
  static const double borderWidthSelection = 2.2;
  static const double dividerThickness = 1;
  static const double dividerHeight = 1;
  static const double pillRadiusValue = 999;

  static const double alphaTransparent = 0;
  static const double alphaHoverOverlay = 0.06;
  static const double alphaFocusOverlay = 0.08;
  static const double alphaPressedOverlay = 0.1;
  static const double alphaSplash = 0.12;
  static const double alphaDestructiveLight = 0.12;
  static const double alphaTimeHighlight = 0.14;
  static const double alphaDisabledBorder = 0.15;
  static const double alphaHoverLight = 0.18;
  static const double alphaDarkDestructive = 0.22;
  static const double alphaPressedLight = 0.24;
  static const double alphaSelectionHighlight = 0.3;
  static const double alphaErrorBorder = 0.3;
  static const double alphaErrorBorderDark = 0.65;
  static const double alphaPressedDark = 0.38;
  static const double alphaYearDivider = 0.4;
  static const double alphaDisabled = 0.45;
  static const double alphaHalf = 0.5;
  static const double alphaDividerLight = 0.55;
  static const double alphaDisabledSurface = 0.6;
  static const double alphaOutlineMuted = 0.65;
  static const double alphaOutlineSoft = 0.7;
  static const double alphaOutlineCard = 0.75;
  static const double alphaEmptySurface = 0.78;
  static const double alphaOutlineDialog = 0.8;
  static const double alphaPressedFill = 0.82;
  static const double alphaOutlineStrong = 0.85;
  static const double alphaOutlineFocus = 0.9;
  static const double alphaHoverFill = 0.92;

  static const double bottomActionBarHeight = AppStyle.s11;
  static const double simpleHeaderHeight = AppStyle.s11;
  static const double navigationBarHeight = 72;
  static const double sidebarWidth = 300;
  static const double dragHandleWidth = 44;
  static const double dragHandleHeight = 5;
  static const double moveSheetPlaceholderHeight = 200;
  static const double emptyStateMaxWidth = 340;
  static const double vaultCardMaxWidth = 420;
  static const double dialogMaxWidth = 460;
  static const double addReminderMaxWidth = 640;
  static const double settingsMaxWidth = 640;
  static const double settingsIconBoxSize = 40;
  static const double settingsMinTileHeight = 64;
  static const double aboutHeroImageMaxWidth = 220;
  static const double aboutFooterImageMaxWidth = 280;
  static const double aboutHeroImageAspectRatio = 1;
  static const double aboutFooterImageAspectRatio = 3 / 2;
  static const double themeOptionMinHeight = 56;
  static const double pinStepIndicatorHeight = 6;
  static const double pinStepIndicatorActiveWidth = 28;
  static const double pinStepIndicatorInactiveWidth = 10;
  static const double timeZoneSheetHeightFraction = 0.85;
  static const int changePinStepCount = 3;
  static const double dialogIconSize = 52;
  static const double emptyIconSize = 64;
  static const double reminderEmptyIconSize = 44;
  static const double reminderStatusIconBoxSize = 40;
  static const double folderItemHeight = 50;
  static const double buttonMinHeightMedium = 44;

  static const double fabSize = 72;
  static const double editorToolbarHeight = 58;
  static const double editorToolbarMaxWidth = 560;
  static const double editorToolbarButtonSize = 48;
  static const double editorToolbarButtonVisualWidth = 42;
  static const double editorToolbarButtonVisualHeight = 40;
  static const double editorToolbarFormatTriggerWidth = 72;
  static const double editorToolbarActiveDotSize = 6;
  static const double editorToolbarFadeWidth = 20;
  static const double editorToolbarDividerHeight = 24;
  static const double editorToolbarTooltipOffset = 40;
  static const double editorToolbarTransitionSlideOffset = 0.04;
  static const double editorHeaderActionSize = 44;
  static const double editorIndentStep = 24;
  static const int editorMaxIndentLevel = 4;
  static const double editorDividerHeight = 20;
  static const double editorDividerThickness = 1.5;
  static const double editorQuoteBarWidth = 3;
  static const double editorListMarkerMinWidth = 24;
  static const double editorImageMaxHeight = 360;
  static const double editorImageMinHeight = 120;
  static const double editorImageFallbackAspectRatio = 4 / 3;
  static const double editorImageMinAspectRatio = 0.65;
  static const double editorImageFullScale = 1;
  static const double editorImageMinimizedScale = 0.5;
  static const double editorImageActionButtonSize = 36;
  static const double previewImageHeight = 132;
  static const int previewImageCacheWidth = 720;
  static const double lightboxMinScale = 1;
  static const double lightboxRubberBandMinScale = 0.75;
  static const double lightboxMaxScale = 5;
  static const double lightboxDoubleTapScale = 2.5;
  static const double lightboxZoomResetThreshold = 1.05;
  static const double lightboxScrollScaleDivisor = 300;
  static const int maxNoteImageBytes = 15 * 1024 * 1024;
  static const int noteMediaMemoryCacheMaxEntries = 24;
  static const int noteMediaMemoryCacheMaxBytes = 32 * 1024 * 1024;
  static const int editorDocSchemaVersion = 1;
  static const int docCacheMaxEntries = 256;
  static const int maxUndoHistoryEntries = 100;
  static const Duration undoCoalesceDuration = Duration(milliseconds: 800);
  static const int utf16LowSurrogateMin = 0xDC00;
  static const int utf16LowSurrogateMax = 0xDFFF;

  static const int previewMaxTitleLines = 1;
  static const int previewMaxListItems = 4;
  static const int previewMaxNoteLines = 5;
  static const int previewMaxDateLines = 1;
  static const int maxFolderNameLength = 60;
  static const int folderDeleteCountdownSeconds = 5;
  static const int reminderTitleMaxLines = 3;

  static const EdgeInsets noteEditorHorizontalPadding = EdgeInsets.zero;

  static const double pinRibbonRotationAngle = 0.25;
  static const double checkerIconSize = 14;
  static const double statusChipIconSize = 14;
  static const double reminderMetaIconSize = 13;
  static const double reminderTitleFontSize = 15;
  static const double reminderActionIconSize = 18;
  static const double loadingIndicatorSmallSize = 20;
  static const double loadingIndicatorStrokeWidth = 2;

  static const double pinDotFilledSize = 18;
  static const double pinDotEmptySize = 16;
  static const double shakeDeltaX = 12;
  static const int shakeCycles = 3;
  static const double keypadKeySize = AppStyle.s11;
  static const double keypadKeyWidthFactor = 4 / 3;

  static const double calendarDayCellSpacing = 4;
  static const double calendarMaxDayCellSize = 48;
  static const double calendarYearGridHeight = 520;
  static const double calendarYearMinHeight = 320;
  static const int calendarYearBase = 1970;
  static const int calendarDateKeyYearMultiplier = 10000;
  static const int calendarDateKeyMonthMultiplier = 100;
  static const int calendarLastYear = 2100;
  static const int calendarLastMonth = 12;
  static const int calendarLastDay = 31;
  static const int calendarDaysPerWeek = 7;
  static const int calendarGridRows = 6;
  static const int calendarMonthsPerYear = 12;
  static const int calendarYearColumns = 2;
  static const int calendarYearRows = 6;
  static const double calendarNavButtonSize = 38;
  static const double calendarCompactCellBreakpoint = 36;
  static const double calendarCompactDotBreakpoint = 38;
  static const double calendarCompactDayFontSize = 13;
  static const double calendarRegularDayFontSize = 15;
  static const double calendarCompactDotBottom = 3;
  static const double calendarRegularDotBottom = 4;
  static const double calendarReminderDotSize = 5;
  static const double calendarReminderDotSpacing = 2.5;
  static const int calendarMaxEventDots = 3;
  static const double miniMonthDayRowHeight = 19;
  static const double miniMonthWeekdayFontSize = 10;
  static const double miniMonthDayFontSize = 10.5;
  static const double miniMonthDotSize = 5;
  static const double miniMonthEventDotSize = 3;
  static const double miniMonthEventDotBottom = 1;
  static const double sheetMaxHeightFraction = 0.85;
  static const double dialogMaxHeightFraction = 0.82;
  static const double repeatSheetMaxHeightFraction = 0.75;
  static const double timePickerItemExtent = 40;
  static const double timePickerHeight = 180;
  static const double timePickerSqueeze = 1.15;
  static const double timePickerMagnification = 1.08;
  static const double customAlertInputWidth = 76;
  static const int hoursPerHalfDay = 12;
  static const int minutesPerHour = 60;
  static const int minutePadWidth = 2;
  static const int secondsPerMinute = 60;
  static const int daysPerWeek = 7;
  static const int defaultStartHourMax = 22;
  static const int allDayEndHour = 23;
  static const int allDayEndMinute = 59;
  static const int allDayEndSecond = 59;
  static const int allDayEndMillisecond = 999;
  static const int allDayReminderHour = 9;
  static const int reminderNotificationSlotCount = 5;
  static const int notificationIdMask = 0x7FFFFFFF;
  static const int notificationIdBaseDivisor = 10;
  static const int notificationIdHashPrime = 31;
  static const int notificationLedOnMs = 1000;
  static const int notificationLedOffMs = 500;
  static const List<int> alarmVibrationPattern = <int>[
    0,
    500,
    300,
    500,
    300,
    700,
  ];
  static const int defaultCustomAlertValue = 15;
  static const int minCustomAlertValue = 1;

  static const double lineHeightTight = 1.2;
  static const double lineHeightSnug = 1.25;
  static const double lineHeightNormal = 1.3;
  static const double lineHeightTitle = 1.35;
  static const double lineHeightRelaxed = 1.4;
  static const double lineHeightBodySmall = 1.45;
  static const double lineHeightBody = 1.5;

  static const double scrollAlignmentCenter = 0.5;
  static const int loggerStackFrameIndex = 2;

  static const double appUpdateProgressBarHeight = 8;
  static const int appUpdateDownloadProgressMinDeltaBytes = 65536;
  static const double appUpdateDownloadProgressMinDeltaFraction = 0.01;
  static const int bytesPerKilobyte = 1024;
  static const int bytesPerMegabyte = 1048576;
  static const int percentageMultiplier = 100;
  static const int httpStatusOk = 200;
  static const int httpStatusRedirectMin = 300;
  static const int httpStatusRedirectMax = 399;
  static const int httpStatusForbidden = 403;
  static const int httpStatusNotFound = 404;
  static const int httpStatusTooManyRequests = 429;
}
