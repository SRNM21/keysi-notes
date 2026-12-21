import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_assets.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/theme/app_colors.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/core/utils/keysi_dialog.dart';
import 'package:keysi_notes/features/shared/views/components/empty_note_display.dart';
import 'package:keysi_notes/features/shared/views/components/header_icon_button.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:keysi_notes/features/shared/views/components/numeric_keypad.dart';
import 'package:keysi_notes/features/shared/views/components/selection_bottom_action_bar.dart';
import 'package:keysi_notes/features/shared/views/components/selection_header.dart';
import 'package:keysi_notes/features/shared/views/components/simple_header.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

double _contrastRatio(Color foreground, Color background) {
  final double fgLuminance = foreground.computeLuminance();
  final double bgLuminance = background.computeLuminance();
  final double lighter = math.max(fgLuminance, bgLuminance);
  final double darker = math.min(fgLuminance, bgLuminance);
  return (lighter + 0.05) / (darker + 0.05);
}

Color _compositeOver(Color foreground, Color background) {
  return Color.alphaBlend(foreground, background);
}

void main() {
  group('Cute Pink Bubbly Theme & Base Components', () {
    test(
      'lightTheme and darkTheme define cohesive pink bubbly color roles',
      () {
        final ColorScheme light = AppTheme.lightTheme.colorScheme;
        expect(light.surface, AppColors.pastelSakura);
        expect(light.surfaceContainerLow, AppColors.white);
        expect(light.primary, AppColors.strawberryPink);
        expect(light.secondary, AppColors.sweetBerry);
        expect(light.onSurface, AppColors.berryInk);
        expect(light.onSurfaceVariant, AppColors.mutedRose);
        expect(light.outline, AppColors.softBlushPink);

        final ColorScheme dark = AppTheme.darkTheme.colorScheme;
        expect(dark.surface, AppColors.darkPlumSurface);
        expect(dark.surfaceContainerLow, AppColors.darkPlumCard);
        expect(dark.surfaceContainer, AppColors.darkPlumMuted);
        expect(dark.surfaceContainerHighest, AppColors.darkPlumElevated);
        expect(dark.primary, AppColors.kawaiiPink);
        expect(dark.onPrimary, AppColors.darkBerryInk);
        expect(dark.secondary, AppColors.sweetBerry);
        expect(dark.onSecondary, AppColors.darkBerryInk);
        expect(dark.onError, AppColors.darkBerryInk);
        expect(dark.tertiary, AppColors.darkBlushRose);
        expect(dark.outline, AppColors.darkPlumBorder);

        expect(
          _contrastRatio(light.onSurface, AppColors.editorHighlightLight),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(dark.onSurface, AppColors.editorHighlightDark),
          greaterThanOrEqualTo(4.5),
        );
      },
    );

    test(
      'darkTheme passes WCAG AA/AAA text contrast, border visibility, and tonal hierarchy',
      () {
        final ColorScheme dark = AppTheme.darkTheme.colorScheme;

        expect(
          dark.surface.computeLuminance(),
          lessThan(dark.surfaceContainerLow.computeLuminance()),
        );
        expect(
          dark.surfaceContainerLow.computeLuminance(),
          lessThan(dark.surfaceContainer.computeLuminance()),
        );
        expect(
          dark.surfaceContainer.computeLuminance(),
          lessThan(dark.surfaceContainerHighest.computeLuminance()),
        );

        final List<(String, Color, Color, double)>
        checks = <(String, Color, Color, double)>[
          ('onSurface on surface', dark.onSurface, dark.surface, 7),
          ('onSurface on card', dark.onSurface, dark.surfaceContainerLow, 7),
          ('onSurface on muted', dark.onSurface, dark.surfaceContainer, 7),
          (
            'onSurfaceVariant on surface',
            dark.onSurfaceVariant,
            dark.surface,
            4.5,
          ),
          (
            'onSurfaceVariant on card',
            dark.onSurfaceVariant,
            dark.surfaceContainerLow,
            4.5,
          ),
          (
            'onSurfaceVariant on muted',
            dark.onSurfaceVariant,
            dark.surfaceContainer,
            4.5,
          ),
          (
            'input hint on card',
            _compositeOver(
              dark.onSurfaceVariant.withValues(
                alpha: AppDimensions.alphaOutlineSoft,
              ),
              dark.surfaceContainerLow,
            ),
            dark.surfaceContainerLow,
            4.5,
          ),
          ('primary on surface', dark.primary, dark.surface, 7),
          ('primary on card', dark.primary, dark.surfaceContainerLow, 7),
          ('primary on muted', dark.primary, dark.surfaceContainer, 7),
          ('primary on highest', dark.primary, dark.surfaceContainerHighest, 7),
          ('onPrimary on primary', dark.onPrimary, dark.primary, 7),
          ('secondary on surface', dark.secondary, dark.surface, 4.5),
          ('secondary on card', dark.secondary, dark.surfaceContainerLow, 4.5),
          ('secondary on muted', dark.secondary, dark.surfaceContainer, 4.5),
          ('onSecondary on secondary', dark.onSecondary, dark.secondary, 7),
          (
            'onSecondary on pressed secondary',
            dark.onSecondary,
            _compositeOver(
              dark.secondary.withValues(alpha: AppDimensions.alphaPressedFill),
              dark.surfaceContainerLow,
            ),
            4.5,
          ),
          ('tertiary on card', dark.tertiary, dark.surfaceContainerLow, 4.5),
          ('onTertiary on tertiary', dark.onTertiary, dark.tertiary, 4.5),
          ('error on surface', dark.error, dark.surface, 4.5),
          ('error on card', dark.error, dark.surfaceContainerLow, 4.5),
          ('error on errorContainer', dark.error, dark.errorContainer, 4.5),
          (
            'onErrorContainer on errorContainer',
            dark.onErrorContainer,
            dark.errorContainer,
            7,
          ),
          ('onError on error', dark.onError, dark.error, 7),
          (
            'destructive button text on base fill',
            dark.onErrorContainer,
            _compositeOver(
              dark.error.withValues(alpha: AppDimensions.alphaDarkDestructive),
              dark.surfaceContainerLow,
            ),
            7,
          ),
          (
            'destructive button text on pressed fill',
            dark.onErrorContainer,
            _compositeOver(
              dark.error.withValues(alpha: AppDimensions.alphaPressedDark),
              dark.surfaceContainerLow,
            ),
            4.5,
          ),
          ('outline border on card', dark.outline, dark.surfaceContainerLow, 3),
          ('outline border on surface', dark.outline, dark.surface, 3),
        ];

        for (final (String label, Color fg, Color bg, double minRatio)
            in checks) {
          expect(
            _contrastRatio(fg, bg),
            greaterThanOrEqualTo(minRatio),
            reason: '$label must meet >= $minRatio:1 contrast',
          );
        }

        final SystemUiOverlayStyle darkOverlay = AppTheme.systemOverlayStyle(
          Brightness.dark,
        );
        expect(darkOverlay.statusBarIconBrightness, Brightness.light);
        expect(darkOverlay.systemNavigationBarIconBrightness, Brightness.light);
        expect(darkOverlay.systemNavigationBarColor, AppColors.darkPlumSurface);

        final SystemUiOverlayStyle lightOverlay = AppTheme.systemOverlayStyle(
          Brightness.light,
        );
        expect(lightOverlay.statusBarIconBrightness, Brightness.dark);
        expect(lightOverlay.systemNavigationBarIconBrightness, Brightness.dark);
        expect(lightOverlay.systemNavigationBarColor, AppColors.pastelSakura);
      },
    );

    test(
      'lightTheme and darkTheme apply Poppins font and flat glow-free elevation',
      () {
        for (final ThemeData theme in <ThemeData>[
          AppTheme.lightTheme,
          AppTheme.darkTheme,
        ]) {
          expect(
            theme.textTheme.titleLarge?.fontFamily,
            AppAssets.poppinsFontFamily,
          );
          expect(theme.textTheme.headlineSmall?.fontWeight, FontWeight.w600);
          expect(theme.textTheme.titleLarge?.fontWeight, FontWeight.w600);
          expect(theme.textTheme.titleMedium?.fontWeight, FontWeight.w500);
          expect(theme.textTheme.titleSmall?.fontWeight, FontWeight.w500);
          expect(theme.textTheme.labelLarge?.fontWeight, FontWeight.w500);
          expect(theme.textTheme.labelMedium?.fontWeight, FontWeight.w500);
          expect(
            theme.textTheme.bodyMedium?.fontFamily,
            AppAssets.poppinsFontFamily,
          );
          expect(theme.textTheme.bodyLarge?.fontWeight, FontWeight.w400);
          expect(theme.textTheme.bodyMedium?.fontWeight, FontWeight.w400);
          expect(theme.textTheme.bodySmall?.fontWeight, FontWeight.w400);
          expect(theme.textTheme.labelSmall?.fontWeight, FontWeight.w400);
          expect(
            theme.textTheme.labelMedium?.fontFamily,
            AppAssets.poppinsFontFamily,
          );
          expect(theme.colorScheme.shadow, Colors.transparent);
          expect(theme.splashFactory, InkRipple.splashFactory);
          expect(theme.cardTheme.elevation, 0);
          expect(theme.dialogTheme.elevation, 0);
          expect(theme.bottomSheetTheme.elevation, 0);
          expect(theme.floatingActionButtonTheme.elevation, 0);
          expect(theme.drawerTheme.elevation, 0);
        }
      },
    );

    testWidgets(
      'KeysiDialog modal dialog and sheet render consistently with zero elevation',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Builder(
              builder: (BuildContext context) {
                return Scaffold(
                  body: Column(
                    children: <Widget>[
                      KeysiButton(
                        onPressed: () {
                          KeysiDialog.showModalDialog<void>(
                            context: context,
                            builder: (_) => const Padding(
                              padding: EdgeInsets.all(AppStyle.s5),
                              child: Text('Dialog Body'),
                            ),
                          );
                        },
                        child: const Text('Open Dialog'),
                      ),
                      KeysiButton(
                        onPressed: () {
                          KeysiDialog.showModalSheet<void>(
                            context: context,
                            builder: (_) => const Padding(
                              padding: EdgeInsets.all(AppStyle.s5),
                              child: Text('Sheet Body'),
                            ),
                          );
                        },
                        child: const Text('Open Sheet'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open Dialog'));
        await tester.pumpAndSettle();
        final Dialog dialog = tester.widget<Dialog>(find.byType(Dialog));
        expect(dialog.elevation, 0);
        expect(find.text('Dialog Body'), findsOneWidget);
        Navigator.of(tester.element(find.text('Dialog Body'))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();
        expect(find.text('Sheet Body'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'SimpleHeader renders bubbly HeaderIconButton and primary title',
      (WidgetTester tester) async {
        bool backTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: SimpleHeader(
                title: 'My Page',
                onBackButtonPressed: () => backTapped = true,
              ),
            ),
          ),
        );

        expect(find.byType(HeaderIconButton), findsOneWidget);
        final Text titleWidget = tester.widget<Text>(find.text('My Page'));
        expect(titleWidget.style?.color, AppColors.strawberryPink);

        await tester.tap(find.byTooltip(AppStrings.backTooltip));
        await tester.pump();
        expect(backTapped, isTrue);
      },
    );

    testWidgets(
      'KButton variants render with bubbly rounded corners and pink styling',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: <Widget>[
                  KeysiButton(onPressed: () {}, child: const Text('Primary')),
                  KeysiButton(
                    variant: KButtonVariant.secondary,
                    onPressed: () {},
                    child: const Text('Secondary'),
                  ),
                  KeysiButton(
                    variant: KButtonVariant.destructive,
                    onPressed: () {},
                    child: const Text(AppStrings.deleteAction),
                  ),
                ],
              ),
            ),
          ),
        );

        final List<TextButton> buttons = tester
            .widgetList<TextButton>(find.byType(TextButton))
            .toList();
        expect(buttons, hasLength(3));

        for (final TextButton button in buttons) {
          final OutlinedBorder? shape = button.style?.shape?.resolve(
            const <WidgetState>{},
          );
          expect(shape, isA<RoundedRectangleBorder>());
          expect(
            (shape! as RoundedRectangleBorder).borderRadius,
            AppStyle.borderRadiusXXL,
          );
        }

        final BorderSide? secondaryBorder = buttons[1].style?.side?.resolve(
          const <WidgetState>{},
        );
        expect(secondaryBorder, isNotNull);
        expect(secondaryBorder!.width, greaterThan(0));
      },
    );

    testWidgets(
      'SelectionHeader, SelectionBottomActionBar, and EmptyNoteDisplay render cleanly',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Stack(
                children: <Widget>[
                  Column(
                    children: <Widget>[
                      SelectionHeader(
                        isSelectionMode: true,
                        selectedCount: 3,
                        onClearSelection: () {},
                        onSelectAll: () {},
                        defaultHeader: const SizedBox.shrink(),
                      ),
                      const Expanded(child: EmptyNoteDisplay()),
                    ],
                  ),
                  SelectionBottomActionBar(
                    visible: true,
                    actions: <SelectionAction>[
                      SelectionAction(
                        icon: LucideIcons.trash2600,
                        label: AppStrings.deleteAction,
                        onPressed: () {},
                      ),
                      SelectionAction(
                        icon: LucideIcons.pin600,
                        label: AppStrings.pinAction,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.selectedCountLabel(3)), findsOneWidget);
        expect(find.text(AppStrings.emptyNotesTitle), findsOneWidget);
        expect(find.text(AppStrings.deleteAction), findsOneWidget);
        expect(find.text(AppStrings.pinAction), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'NumericKeypad renders readable CLR button with strawberryPink foreground',
      (WidgetTester tester) async {
        String? tapped;
        bool cleared = false;
        bool backspaced = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: NumericKeypad(
                onDigitPressed: (String d) => tapped = d,
                onClear: () => cleared = true,
                onBackspace: () => backspaced = true,
              ),
            ),
          ),
        );

        final TextButton clrButton = tester.widget<TextButton>(
          find.ancestor(
            of: find.text(AppStrings.keypadClearKey),
            matching: find.byType(TextButton),
          ),
        );
        final Color? clrForeground = clrButton.style?.foregroundColor?.resolve(
          const <WidgetState>{},
        );
        final Color? clrBackground = clrButton.style?.backgroundColor?.resolve(
          const <WidgetState>{},
        );
        expect(clrForeground, AppColors.strawberryPink);
        expect(clrBackground, AppColors.blushTint);
        expect(clrForeground, isNot(equals(clrBackground)));

        await tester.tap(find.text('5'));
        await tester.tap(find.text(AppStrings.keypadClearKey));
        await tester.tap(find.byIcon(LucideIcons.delete600));
        await tester.pump();

        expect(tapped, '5');
        expect(cleared, isTrue);
        expect(backspaced, isTrue);
      },
    );

    testWidgets(
      'KButton and NumericKeypad render with accessible dark mode contrast and distinct pressed states',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    KeysiButton(onPressed: () {}, child: const Text('Primary')),
                    KeysiButton(
                      variant: KButtonVariant.secondary,
                      onPressed: () {},
                      child: const Text('Secondary'),
                    ),
                    KeysiButton(
                      variant: KButtonVariant.destructive,
                      onPressed: () {},
                      child: const Text(AppStrings.deleteAction),
                    ),
                    NumericKeypad(
                      onDigitPressed: (_) {},
                      onClear: () {},
                      onBackspace: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final ColorScheme dark = AppTheme.darkTheme.colorScheme;
        final TextButton primaryButton = tester.widget<TextButton>(
          find.ancestor(
            of: find.text('Primary'),
            matching: find.byType(TextButton),
          ),
        );
        final Color primaryBg = primaryButton.style!.backgroundColor!.resolve(
          const <WidgetState>{},
        )!;
        final Color primaryFg = primaryButton.style!.foregroundColor!.resolve(
          const <WidgetState>{},
        )!;
        expect(primaryBg, dark.secondary);
        expect(primaryFg, dark.onSecondary);
        expect(_contrastRatio(primaryFg, primaryBg), greaterThanOrEqualTo(7));

        final TextButton secondaryButton = tester.widget<TextButton>(
          find.ancestor(
            of: find.text('Secondary'),
            matching: find.byType(TextButton),
          ),
        );
        final Color secondaryBase = secondaryButton.style!.backgroundColor!
            .resolve(const <WidgetState>{})!;
        final Color secondaryPressed = secondaryButton.style!.backgroundColor!
            .resolve(<WidgetState>{WidgetState.pressed})!;
        expect(secondaryBase, dark.surfaceContainer);
        expect(secondaryPressed, dark.surfaceContainerHighest);
        expect(secondaryPressed, isNot(equals(secondaryBase)));

        final TextButton destructiveButton = tester.widget<TextButton>(
          find.ancestor(
            of: find.text(AppStrings.deleteAction),
            matching: find.byType(TextButton),
          ),
        );
        final Color destructiveFg = destructiveButton.style!.foregroundColor!
            .resolve(const <WidgetState>{})!;
        final Color destructiveBg = _compositeOver(
          destructiveButton.style!.backgroundColor!.resolve(
            const <WidgetState>{},
          )!,
          dark.surfaceContainerLow,
        );
        expect(destructiveFg, dark.onErrorContainer);
        expect(
          _contrastRatio(destructiveFg, destructiveBg),
          greaterThanOrEqualTo(7),
        );

        final TextButton clrButton = tester.widget<TextButton>(
          find.ancestor(
            of: find.text(AppStrings.keypadClearKey),
            matching: find.byType(TextButton),
          ),
        );
        final Color clrBg = clrButton.style!.backgroundColor!.resolve(
          const <WidgetState>{},
        )!;
        final Color clrFg = clrButton.style!.foregroundColor!.resolve(
          const <WidgetState>{},
        )!;
        expect(clrBg, dark.surfaceContainerHighest);
        expect(clrFg, dark.primary);
        expect(_contrastRatio(clrFg, clrBg), greaterThanOrEqualTo(7));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'KButton destructiveSolid, destructiveGhost, outline, and ghost maintain visual distinction and WCAG contrast',
      (WidgetTester tester) async {
        for (final ThemeData theme in <ThemeData>[
          AppTheme.lightTheme,
          AppTheme.darkTheme,
        ]) {
          final ColorScheme scheme = theme.colorScheme;
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      KeysiButton(
                        variant: KButtonVariant.destructiveSolid,
                        onPressed: () {},
                        child: const Text('Delete Forever'),
                      ),
                      KeysiButton(
                        variant: KButtonVariant.destructiveGhost,
                        onPressed: () {},
                        child: const Text('Remove'),
                      ),
                      KeysiButton(
                        variant: KButtonVariant.outline,
                        onPressed: () {},
                        child: const Text('Outline'),
                      ),
                      KeysiButton(
                        variant: KButtonVariant.ghost,
                        onPressed: () {},
                        child: const Text('Ghost'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final TextButton solidBtn = tester.widget<TextButton>(
            find.ancestor(
              of: find.text('Delete Forever'),
              matching: find.byType(TextButton),
            ),
          );
          final Color solidBg = solidBtn.style!.backgroundColor!.resolve(
            const <WidgetState>{},
          )!;
          final Color solidFg = solidBtn.style!.foregroundColor!.resolve(
            const <WidgetState>{},
          )!;
          expect(_contrastRatio(solidFg, solidBg), greaterThanOrEqualTo(7));

          final TextButton ghostDestructiveBtn = tester.widget<TextButton>(
            find.ancestor(
              of: find.text('Remove'),
              matching: find.byType(TextButton),
            ),
          );
          final Color ghostDestructiveFg = ghostDestructiveBtn
              .style!
              .foregroundColor!
              .resolve(const <WidgetState>{})!;
          final Color ghostDestructiveBg = ghostDestructiveBtn
              .style!
              .backgroundColor!
              .resolve(const <WidgetState>{})!;
          expect(ghostDestructiveBg, Colors.transparent);
          expect(
            _contrastRatio(ghostDestructiveFg, scheme.surfaceContainerLow),
            greaterThanOrEqualTo(7),
          );

          final TextButton outlineBtn = tester.widget<TextButton>(
            find.ancestor(
              of: find.text('Outline'),
              matching: find.byType(TextButton),
            ),
          );
          final BorderSide? outlineFocus = outlineBtn.style!.side!.resolve(
            <WidgetState>{WidgetState.focused},
          );
          expect(outlineFocus?.width, AppDimensions.borderWidthFocusRing);

          final TextButton ghostBtn = tester.widget<TextButton>(
            find.ancestor(
              of: find.text('Ghost'),
              matching: find.byType(TextButton),
            ),
          );
          final BorderSide? ghostFocus = ghostBtn.style!.side!.resolve(
            <WidgetState>{WidgetState.focused},
          );
          expect(ghostFocus?.width, AppDimensions.borderWidthFocusRing);
        }
      },
    );

    testWidgets(
      'Base Keysi components (Card, SelectableCard, ListButton, ChoiceChip, IconButton, Badge, ConfirmationDialog, Sheet) render cleanly',
      (WidgetTester tester) async {
        bool? confirmationResult;
        bool chipTapped = false;
        bool listTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Builder(
              builder: (BuildContext context) {
                return Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppStyle.s5),
                    child: Column(
                      spacing: AppStyle.s3,
                      children: <Widget>[
                        const KeysiCard(
                          padding: EdgeInsets.all(AppStyle.s4),
                          child: Row(
                            spacing: AppStyle.s3,
                            children: <Widget>[
                              KeysiIconBox(icon: LucideIcons.folder600),
                              KeysiBadge(label: 'Work'),
                            ],
                          ),
                        ),
                        KeysiSelectableCard(
                          isSelected: true,
                          showCheckmark: true,
                          onTap: () {},
                          child: const Text('Option A'),
                        ),
                        KeysiChoiceChip(
                          label: 'Chip A',
                          isSelected: true,
                          onTap: () => chipTapped = true,
                        ),
                        KeysiListButton(
                          title: 'Nav Item',
                          isSelected: true,
                          onTap: () => listTapped = true,
                        ),
                        KeysiIconButton(
                          tooltip: 'Open Confirm',
                          icon: LucideIcons.trash2600,
                          variant: KButtonVariant.destructive,
                          onPressed: () async {
                            confirmationResult =
                                await KeysiConfirmationDialog.show(
                                  context: context,
                                  title: 'Delete item?',
                                  message: AppStrings.permanentDeleteWarning,
                                  confirmButtonKey: const Key(
                                    'test_confirm_btn',
                                  ),
                                );
                          },
                        ),
                        KeysiButton(
                          variant: KButtonVariant.outline,
                          onPressed: () {
                            KeysiSheet.show<void>(
                              context: context,
                              builder: (_) => const KeysiSheet(
                                header: KeysiModalHeader(
                                  icon: LucideIcons.slidersHorizontal600,
                                  title: 'Sheet Title',
                                ),
                                child: Text('Sheet Content'),
                              ),
                            );
                          },
                          child: const Text('Show Base Sheet'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Chip A'));
        await tester.tap(find.text('Nav Item'));
        await tester.pump();
        expect(chipTapped, isTrue);
        expect(listTapped, isTrue);

        await tester.tap(find.byTooltip('Open Confirm'));
        await tester.pumpAndSettle();
        expect(find.text('Delete item?'), findsOneWidget);
        await tester.tap(find.byKey(const Key('test_confirm_btn')));
        await tester.pumpAndSettle();
        expect(confirmationResult, isTrue);

        await tester.tap(find.text('Show Base Sheet'));
        await tester.pumpAndSettle();
        expect(find.text('Sheet Title'), findsOneWidget);
        expect(find.text('Sheet Content'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'SelectionBottomActionBar visually distinguishes destructive actions from neutral actions',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Stack(
                children: <Widget>[
                  SelectionBottomActionBar(
                    visible: true,
                    actions: <SelectionAction>[
                      SelectionAction(
                        icon: LucideIcons.trash2600,
                        label: AppStrings.deleteAction,
                        variant: KButtonVariant.destructiveGhost,
                        onPressed: () {},
                      ),
                      SelectionAction(
                        icon: LucideIcons.pin600,
                        label: AppStrings.pinAction,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Text deleteText = tester.widget<Text>(
          find.text(AppStrings.deleteAction),
        );
        final Text pinText = tester.widget<Text>(
          find.text(AppStrings.pinAction),
        );
        expect(deleteText.style?.color, AppColors.berryOnErrorContainer);
        expect(pinText.style?.color, AppColors.strawberryPink);
        expect(deleteText.style?.color, isNot(equals(pinText.style?.color)));
      },
    );
  });
}
