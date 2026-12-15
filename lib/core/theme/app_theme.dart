import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keysi_notes/core/config/app_assets.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/theme/app_colors.dart';

class AppTheme {
  const AppTheme._();

  static const Color _lightBackground = AppColors.pastelSakura;
  static const Color _lightForeground = AppColors.berryInk;
  static const Color _lightCard = AppColors.white;

  static const Color _lightPrimary = AppColors.strawberryPink;
  static const Color _lightPrimaryForeground = AppColors.white;

  static const Color _lightSecondary = AppColors.sweetBerry;
  static const Color _lightSecondaryForeground = AppColors.white;

  static const Color _lightMuted = AppColors.blushTint;
  static const Color _lightMutedForeground = AppColors.mutedRose;

  static const Color _lightAccent = AppColors.chibiRose;
  static const Color _lightAccentForeground = AppColors.white;

  static const Color _lightDestructive = AppColors.berryDestructive;
  static const Color _lightBorder = AppColors.softBlushPink;

  static const Color _darkBackground = AppColors.darkPlumSurface;
  static const Color _darkForeground = AppColors.darkRoseInk;
  static const Color _darkCard = AppColors.darkPlumCard;

  static const Color _darkPrimary = AppColors.kawaiiPink;
  static const Color _darkPrimaryForeground = AppColors.darkBerryInk;

  static const Color _darkSecondary = AppColors.sweetBerry;
  static const Color _darkSecondaryForeground = AppColors.darkBerryInk;

  static const Color _darkMuted = AppColors.darkPlumMuted;
  static const Color _darkElevated = AppColors.darkPlumElevated;
  static const Color _darkMutedForeground = AppColors.darkMutedRose;

  static const Color _darkAccent = AppColors.darkBlushRose;
  static const Color _darkAccentForeground = AppColors.darkBerryInk;

  static const Color _darkDestructive = AppColors.darkBerryDestructive;
  static const Color _darkBorder = AppColors.darkPlumBorder;

  static SystemUiOverlayStyle systemOverlayStyle(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: brightness,
      systemNavigationBarColor: isDark ? _darkBackground : _lightBackground,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    );
  }

  static RoundedRectangleBorder _cardShape(ColorScheme scheme) =>
      RoundedRectangleBorder(
        borderRadius: AppStyle.borderRadiusXXL,
        side: BorderSide(
          color: scheme.outline.withValues(
            alpha: AppDimensions.alphaOutlineCard,
          ),
          width: AppDimensions.borderWidthDefault,
        ),
      );

  static final RoundedRectangleBorder _buttonShape = RoundedRectangleBorder(
    borderRadius: AppStyle.borderRadiusXXL,
  );

  static RoundedRectangleBorder _dialogShape(ColorScheme scheme) =>
      AppStyle.dialogShape(
        scheme.outline.withValues(alpha: AppDimensions.alphaOutlineDialog),
      );

  static EdgeInsets get _buttonPadding => const EdgeInsets.symmetric(
    horizontal: AppStyle.s6,
    vertical: AppStyle.s4,
  );

  static EdgeInsets get _inputPadding => const EdgeInsets.symmetric(
    horizontal: AppStyle.s5,
    vertical: AppStyle.s4,
  );

  static TextTheme _textTheme(Color text, Color secondary) => TextTheme(
    displayLarge: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSize5XL,
      fontWeight: FontWeight.w600,
      height: AppDimensions.lineHeightTight,
      color: text,
    ),
    displayMedium: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSize4XL,
      fontWeight: FontWeight.w600,
      height: AppDimensions.lineHeightTight,
      color: text,
    ),
    displaySmall: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSize3XL,
      fontWeight: FontWeight.w600,
      height: AppDimensions.lineHeightSnug,
      color: text,
    ),
    headlineLarge: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeXXL,
      fontWeight: FontWeight.w600,
      height: AppDimensions.lineHeightNormal,
      color: text,
    ),
    headlineMedium: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeXL,
      fontWeight: FontWeight.w600,
      height: AppDimensions.lineHeightNormal,
      color: text,
    ),
    headlineSmall: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeLG,
      fontWeight: FontWeight.w600,
      height: AppDimensions.lineHeightTitle,
      color: text,
    ),
    titleLarge: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeLG,
      fontWeight: FontWeight.w600,
      height: AppDimensions.lineHeightTitle,
      color: text,
    ),
    titleMedium: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeMD,
      fontWeight: FontWeight.w500,
      height: AppDimensions.lineHeightRelaxed,
      color: text,
    ),
    titleSmall: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeSM,
      fontWeight: FontWeight.w500,
      height: AppDimensions.lineHeightRelaxed,
      color: text,
    ),
    bodyLarge: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeMD,
      fontWeight: FontWeight.w400,
      height: AppDimensions.lineHeightBody,
      color: text,
    ),
    bodyMedium: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeSM,
      fontWeight: FontWeight.w400,
      height: AppDimensions.lineHeightBody,
      color: text,
    ),
    bodySmall: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeXS,
      fontWeight: FontWeight.w400,
      height: AppDimensions.lineHeightBodySmall,
      color: secondary,
    ),
    labelLarge: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeXS,
      fontWeight: FontWeight.w500,
      height: AppDimensions.lineHeightNormal,
      color: text,
    ),
    labelMedium: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeXXS,
      fontWeight: FontWeight.w500,
      height: AppDimensions.lineHeightNormal,
      color: text,
    ),
    labelSmall: TextStyle(
      fontFamily: AppAssets.dynaPuffFontFamily,
      fontSize: AppStyle.fontSizeXXS,
      fontWeight: FontWeight.w400,
      height: AppDimensions.lineHeightSnug,
      color: secondary,
    ),
  );

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: _lightPrimary,
    onPrimary: _lightPrimaryForeground,
    secondary: _lightSecondary,
    onSecondary: _lightSecondaryForeground,
    error: _lightDestructive,
    onError: AppColors.white,
    surface: _lightBackground,
    onSurface: _lightForeground,
    surfaceContainerLowest: _lightBackground,
    surfaceContainerLow: _lightCard,
    surfaceContainer: _lightMuted,
    surfaceContainerHigh: _lightSecondary,
    surfaceContainerHighest: _lightBorder,
    onSurfaceVariant: _lightMutedForeground,
    outline: _lightBorder,
    outlineVariant: _lightBorder,
    shadow: Colors.transparent,
    scrim: AppColors.rosyScrim,
    inverseSurface: _lightPrimary,
    onInverseSurface: _lightPrimaryForeground,
    inversePrimary: _darkPrimary,
    primaryContainer: _lightSecondary,
    onPrimaryContainer: _lightSecondaryForeground,
    secondaryContainer: _lightCard,
    onSecondaryContainer: _lightMutedForeground,
    tertiary: _lightAccent,
    onTertiary: _lightAccentForeground,
    tertiaryContainer: AppColors.kawaiiPink,
    onTertiaryContainer: _lightForeground,
    errorContainer: AppColors.berryErrorContainer,
    onErrorContainer: AppColors.berryOnErrorContainer,
    surfaceDim: _lightMuted,
    surfaceBright: _lightCard,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: _darkPrimary,
    onPrimary: _darkPrimaryForeground,
    secondary: _darkSecondary,
    onSecondary: _darkSecondaryForeground,
    error: _darkDestructive,
    onError: _darkPrimaryForeground,
    surface: _darkBackground,
    onSurface: _darkForeground,
    surfaceContainerLowest: _darkBackground,
    surfaceContainerLow: _darkCard,
    surfaceContainer: _darkMuted,
    surfaceContainerHigh: _darkSecondary,
    surfaceContainerHighest: _darkElevated,
    onSurfaceVariant: _darkMutedForeground,
    outline: _darkBorder,
    outlineVariant: _darkBorder,
    shadow: Colors.transparent,
    scrim: AppColors.darkScrim,
    inverseSurface: _darkPrimary,
    onInverseSurface: _darkPrimaryForeground,
    inversePrimary: _lightPrimary,
    primaryContainer: _darkSecondary,
    onPrimaryContainer: _darkSecondaryForeground,
    secondaryContainer: _darkCard,
    onSecondaryContainer: _darkMutedForeground,
    tertiary: _darkAccent,
    onTertiary: _darkAccentForeground,
    tertiaryContainer: _darkMuted,
    onTertiaryContainer: _darkForeground,
    errorContainer: AppColors.darkErrorContainer,
    onErrorContainer: AppColors.darkOnErrorContainer,
    surfaceDim: _darkBackground,
    surfaceBright: _darkCard,
  );

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required TextTheme textTheme,
  }) {
    return ThemeData(
      useMaterial3: true,
      fontFamily: AppAssets.dynaPuffFontFamily,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      dividerColor: scheme.outlineVariant.withValues(
        alpha: AppDimensions.alphaOutlineMuted,
      ),
      disabledColor: scheme.onSurfaceVariant.withValues(
        alpha: AppDimensions.alphaDisabled,
      ),
      hintColor: scheme.onSurfaceVariant.withValues(
        alpha: AppDimensions.alphaOutlineSoft,
      ),
      splashColor: scheme.secondary.withValues(
        alpha: AppDimensions.alphaSplash,
      ),
      highlightColor: scheme.secondary.withValues(
        alpha: AppDimensions.alphaFocusOverlay,
      ),
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: scheme.brightness,
        primaryColor: scheme.secondary,
      ),
      appBarTheme: AppBarTheme(
        systemOverlayStyle: systemOverlayStyle(scheme.brightness),
        backgroundColor: scheme.surface,
        foregroundColor: scheme.primary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: AppStyle.s11,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.primary),
        iconTheme: IconThemeData(
          color: scheme.secondary,
          size: AppStyle.iconSizeMD,
        ),
        actionsIconTheme: IconThemeData(
          color: scheme.secondary,
          size: AppStyle.iconSizeMD,
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppStyle.drawerRightRadius,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: _cardShape(scheme),
        clipBehavior: Clip.antiAlias,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppStyle.borderRadiusXXXL),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.secondary,
          foregroundColor: scheme.onSecondary,
          disabledBackgroundColor: scheme.secondary.withValues(
            alpha: AppDimensions.alphaDisabled,
          ),
          disabledForegroundColor: scheme.onSecondary.withValues(
            alpha: AppDimensions.alphaOutlineSoft,
          ),
          padding: _buttonPadding,
          textStyle: textTheme.labelLarge,
          shape: _buttonShape,
          elevation: 0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.surfaceContainerLow,
          foregroundColor: scheme.primary,
          disabledBackgroundColor: scheme.surfaceContainer,
          disabledForegroundColor: scheme.onSurfaceVariant.withValues(
            alpha: AppDimensions.alphaHalf,
          ),
          padding: _buttonPadding,
          textStyle: textTheme.labelLarge,
          shape: _buttonShape,
          side: BorderSide(
            color: scheme.outline.withValues(
              alpha: AppDimensions.alphaOutlineDialog,
            ),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          disabledForegroundColor: scheme.onSurfaceVariant.withValues(
            alpha: AppDimensions.alphaDisabled,
          ),
          padding: _buttonPadding,
          textStyle: textTheme.labelLarge,
          shape: _buttonShape,
          side: BorderSide(
            color: scheme.outline,
            width: AppDimensions.borderWidthDefault,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.secondary,
          disabledForegroundColor: scheme.onSurfaceVariant.withValues(
            alpha: AppDimensions.alphaDisabled,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppStyle.s4,
            vertical: AppStyle.s3,
          ),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: AppStyle.borderRadiusXL),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: _inputPadding,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant.withValues(
            alpha: AppDimensions.alphaOutlineSoft,
          ),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        helperStyle: textTheme.bodySmall,
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
        floatingLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.primary,
        ),
        prefixIconColor: scheme.secondary,
        suffixIconColor: scheme.secondary,
        border: AppStyle.outlineInputBorder(scheme.outline),
        enabledBorder: AppStyle.outlineInputBorder(scheme.outline),
        focusedBorder: AppStyle.outlineInputBorder(
          scheme.secondary,
          width: AppDimensions.borderWidthFocused,
        ),
        errorBorder: AppStyle.outlineInputBorder(scheme.error),
        focusedErrorBorder: AppStyle.outlineInputBorder(
          scheme.error,
          width: AppDimensions.borderWidthFocused,
        ),
        disabledBorder: AppStyle.outlineInputBorder(
          scheme.outline.withValues(alpha: AppDimensions.alphaHalf),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            if (states.contains(WidgetState.disabled)) {
              return scheme.secondary.withValues(
                alpha: AppDimensions.alphaDividerLight,
              );
            }
            return scheme.secondary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll<Color>(scheme.onSecondary),
        side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
          return BorderSide(
            color: states.contains(WidgetState.disabled)
                ? scheme.secondary.withValues(alpha: AppDimensions.alphaHalf)
                : scheme.secondary,
            width: AppDimensions.borderWidthCheckbox,
          );
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyle.s2 + AppStyle.s1),
        ),
        visualDensity: VisualDensity.compact,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onSecondary;
          }
          return scheme.secondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.secondary;
          }
          return scheme.surfaceContainer;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return scheme.outline;
        }),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.secondary;
          }
          return scheme.tertiary;
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurfaceVariant,
        selectedIconTheme: IconThemeData(
          size: AppStyle.iconSizeMD,
          color: scheme.primary,
        ),
        unselectedIconTheme: IconThemeData(
          size: AppStyle.iconSizeMD,
          color: scheme.onSurfaceVariant,
        ),
        selectedLabelStyle: textTheme.labelMedium,
        unselectedLabelStyle: textTheme.labelMedium,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.surfaceContainer,
        height: AppDimensions.navigationBarHeight,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          return textTheme.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          return IconThemeData(
            size: AppStyle.iconSizeMD,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          );
        }),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surfaceContainerLow,
        modalBarrierColor: scheme.scrim,
        dragHandleColor: scheme.outline,
        dragHandleSize: const Size(
          AppDimensions.dragHandleWidth,
          AppDimensions.dragHandleHeight,
        ),
        elevation: 0,
        modalElevation: 0,
        shadowColor: Colors.transparent,
        shape: AppStyle.bottomSheetShape(
          scheme.outline.withValues(alpha: AppDimensions.alphaOutlineStrong),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        barrierColor: scheme.scrim,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: _dialogShape(scheme),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.primary,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.primary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onPrimary,
        ),
        closeIconColor: scheme.onPrimary,
        actionTextColor: scheme.onPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppStyle.borderRadiusXXL),
        elevation: 0,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppStyle.s5,
          vertical: AppStyle.s2,
        ),
        iconColor: scheme.secondary,
        textColor: scheme.onSurface,
        selectedColor: scheme.primary,
        selectedTileColor: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: AppStyle.borderRadiusXL),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(
          alpha: AppDimensions.alphaDisabledSurface,
        ),
        thickness: AppDimensions.dividerThickness,
        space: AppStyle.s4,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.secondary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.secondary,
        selectionColor: scheme.tertiary.withValues(
          alpha: AppDimensions.alphaSelectionHighlight,
        ),
        selectionHandleColor: scheme.secondary,
      ),
    );
  }

  static final ThemeData lightTheme = _buildTheme(
    scheme: _lightScheme,
    textTheme: _textTheme(_lightForeground, _lightMutedForeground),
  );

  static final ThemeData darkTheme = _buildTheme(
    scheme: _darkScheme,
    textTheme: _textTheme(_darkForeground, _darkMutedForeground),
  );
}
