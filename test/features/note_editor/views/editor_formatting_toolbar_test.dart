import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/theme/app_theme.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/views/components/editor_formatting_toolbar.dart';
import 'package:keysi_notes/features/note_editor/views/components/editor_toolbar_button.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';

double _channelLuminance(double value) {
  return value <= 0.03928
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color color) {
  return 0.2126 * _channelLuminance(color.r) +
      0.7152 * _channelLuminance(color.g) +
      0.0722 * _channelLuminance(color.b);
}

double _contrastRatio(Color foreground, Color background) {
  final double l1 = _relativeLuminance(foreground);
  final double l2 = _relativeLuminance(background);
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

NoteEditorState _buildEditorState({
  bool isFormattingBarExpanded = false,
  bool isTitleFocused = false,
  bool isInsertingImage = false,
  NoteBlockType blockType = NoteBlockType.paragraph,
  RichInlineStyle activeInlineStyle = RichInlineStyle.empty,
  int indentLevel = 0,
}) {
  final NoteBlock block = NoteBlock.withId(
    id: 'b1',
    type: blockType,
    text: 'Sample body',
    indentLevel: indentLevel,
  );
  return NoteEditorState(
    status: NoteEditorStatus.loaded,
    document: NoteDocument(blocks: <NoteBlock>[block]),
    focusedBlockId: isTitleFocused ? null : block.id,
    isTitleFocused: isTitleFocused,
    activeInlineStyle: activeInlineStyle,
    isFormattingBarExpanded: isFormattingBarExpanded,
    isInsertingImage: isInsertingImage,
    updatedAt: DateTime(2026, 12, 17),
  );
}

Widget _wrapToolbar({
  required NoteEditorState state,
  ThemeData? theme,
  MediaQueryData? mediaQueryData,
  VoidCallback? onInsertImage,
  VoidCallback? onToggleExpanded,
}) {
  Widget child = Scaffold(
    body: Align(
      alignment: Alignment.bottomCenter,
      child: EditorFormattingToolbar(
        state: state,
        onToggleInlineStyle: (_) {},
        onToggleBlockType: (_) {},
        onSetAlignment: (_) {},
        onAdjustIndent: (_) {},
        onInsertDivider: () {},
        onInsertImage: onInsertImage ?? () {},
        onToggleExpanded: onToggleExpanded ?? () {},
      ),
    ),
  );

  if (mediaQueryData != null) {
    child = MediaQuery(data: mediaQueryData, child: child);
  }

  return MaterialApp(theme: theme ?? AppTheme.lightTheme, home: child);
}

void main() {
  group('EditorFormattingToolbar design, contrast, and accessibility', () {
    testWidgets(
      'meets WCAG contrast ratios across light and dark themes for buttons, trigger, and tooltips',
      (WidgetTester tester) async {
        for (final ThemeData theme in <ThemeData>[
          AppTheme.lightTheme,
          AppTheme.darkTheme,
        ]) {
          final ColorScheme colors = theme.colorScheme;
          final bool isDark = colors.brightness == Brightness.dark;

          expect(
            _contrastRatio(colors.onSurface, colors.surfaceContainerLow),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            _contrastRatio(colors.onSurface, colors.surfaceContainer),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            _contrastRatio(colors.onPrimary, colors.primary),
            greaterThanOrEqualTo(3),
          );
          expect(
            _contrastRatio(colors.primary, colors.surfaceContainerLow),
            greaterThanOrEqualTo(3),
          );
          expect(
            _contrastRatio(colors.onSurfaceVariant, colors.surfaceContainer),
            greaterThanOrEqualTo(3),
          );

          final Color tooltipBg = isDark
              ? colors.surfaceContainerHighest
              : colors.onSurface;
          final Color tooltipFg = isDark
              ? colors.onSurface
              : colors.surfaceContainerLow;
          expect(
            _contrastRatio(tooltipFg, tooltipBg),
            greaterThanOrEqualTo(4.5),
          );

          await tester.pumpWidget(
            _wrapToolbar(
              theme: theme,
              state: _buildEditorState(
                activeInlineStyle: const RichInlineStyle(bold: true),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final Container dock = tester.widget<Container>(
            find.byKey(const Key(AppStrings.editorToolbarKey)),
          );
          final BoxDecoration dockDecoration =
              dock.decoration! as BoxDecoration;
          expect(dockDecoration.color, colors.surface);
          expect(
            find.byKey(const Key(AppStrings.editorFormatActiveDotKey)),
            findsOneWidget,
          );
        }
      },
    );

    testWidgets(
      'enforces >= 48dp touch targets and >= 8dp spacing between adjacent buttons',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrapToolbar(state: _buildEditorState(isFormattingBarExpanded: true)),
        );
        await tester.pumpAndSettle();

        final List<Finder> firstGroupTooltips = <Finder>[
          find.byTooltip(AppStrings.formatBoldTooltip),
          find.byTooltip(AppStrings.formatItalicTooltip),
          find.byTooltip(AppStrings.formatUnderlineTooltip),
          find.byTooltip(AppStrings.formatStrikethroughTooltip),
          find.byTooltip(AppStrings.formatHighlightTooltip),
        ];

        Rect? previousRect;
        for (final Finder finder in firstGroupTooltips) {
          final Rect rect = tester.getRect(finder);
          expect(
            rect.width,
            greaterThanOrEqualTo(AppDimensions.editorToolbarButtonSize),
          );
          expect(
            rect.height,
            greaterThanOrEqualTo(AppDimensions.editorToolbarButtonSize),
          );
          if (previousRect != null) {
            expect(rect.left - previousRect.right, greaterThanOrEqualTo(8));
          }
          previousRect = rect;
        }

        final Size closeSize = tester.getSize(
          find.byTooltip(AppStrings.closeFormatToolbarTooltip),
        );
        expect(
          closeSize.width,
          greaterThanOrEqualTo(AppDimensions.editorToolbarButtonSize),
        );
        expect(
          closeSize.height,
          greaterThanOrEqualTo(AppDimensions.editorToolbarButtonSize),
        );

        await tester.pumpWidget(_wrapToolbar(state: _buildEditorState()));
        await tester.pumpAndSettle();

        final Size triggerSize = tester.getSize(
          find.byTooltip(AppStrings.formatToolbarTooltip),
        );
        expect(
          triggerSize.width,
          greaterThanOrEqualTo(AppDimensions.editorToolbarFormatTriggerWidth),
        );
        expect(
          triggerSize.height,
          greaterThanOrEqualTo(AppDimensions.editorToolbarButtonSize),
        );
      },
    );

    testWidgets(
      'exposes toggle semantics only on toggle controls and active disclosure semantics on format trigger',
      (WidgetTester tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            _wrapToolbar(
              state: _buildEditorState(
                blockType: NoteBlockType.checkbox,
                activeInlineStyle: const RichInlineStyle(bold: true),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final SemanticsNode checkboxNode = tester.getSemantics(
            find.byTooltip(AppStrings.formatCheckboxTooltip),
          );
          expect(checkboxNode.flagsCollection.isToggled, Tristate.isTrue);
          expect(
            checkboxNode.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );

          final SemanticsNode dividerNode = tester.getSemantics(
            find.byTooltip(AppStrings.formatDividerTooltip),
          );
          expect(dividerNode.flagsCollection.isToggled, Tristate.none);
          expect(
            dividerNode.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );

          final SemanticsNode formatTriggerNode = tester.getSemantics(
            find.byTooltip(AppStrings.formatToolbarTooltip),
          );
          expect(
            formatTriggerNode.flagsCollection.isExpanded,
            Tristate.isFalse,
          );
          expect(formatTriggerNode.value, AppStrings.formatToolbarActiveValue);
          expect(
            formatTriggerNode.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );
          expect(
            find.byKey(const Key(AppStrings.editorFormatActiveDotKey)),
            findsOneWidget,
          );

          await tester.pumpWidget(_wrapToolbar(state: _buildEditorState()));
          await tester.pumpAndSettle();

          expect(
            find.byKey(const Key(AppStrings.editorFormatActiveDotKey)),
            findsNothing,
          );
          final SemanticsNode inactiveFormatNode = tester.getSemantics(
            find.byTooltip(AppStrings.formatToolbarTooltip),
          );
          expect(inactiveFormatNode.value, isEmpty);
        } finally {
          handle.dispose();
        }
      },
    );

    testWidgets(
      'updates horizontal scroll edge fades as expanded strip scrolls on small phones',
      (WidgetTester tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(375, 667);

        await tester.pumpWidget(
          _wrapToolbar(state: _buildEditorState(isFormattingBarExpanded: true)),
        );
        await tester.pumpAndSettle();

        List<AnimatedOpacity> fades = tester
            .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
            .toList();
        expect(fades, hasLength(2));
        expect(fades[0].opacity, 0);
        expect(fades[1].opacity, 1);

        final ScrollableState scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable),
        );
        scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
        await tester.pumpAndSettle();

        fades = tester
            .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
            .toList();
        expect(fades[0].opacity, 1);
        expect(fades[1].opacity, 0);
      },
    );

    testWidgets(
      'supports reduced motion, 2x dynamic text scaling, loading state, and tooltips above toolbar',
      (WidgetTester tester) async {
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        tester.view.devicePixelRatio = 1;

        int imageTapCount = 0;

        for (final ThemeData theme in <ThemeData>[
          AppTheme.lightTheme,
          AppTheme.darkTheme,
        ]) {
          for (final Size size in const <Size>[
            Size(375, 667),
            Size(667, 375),
          ]) {
            tester.view.physicalSize = size;
            for (final bool expanded in const <bool>[false, true]) {
              await tester.pumpWidget(
                _wrapToolbar(
                  theme: theme,
                  mediaQueryData: MediaQueryData(
                    size: size,
                    disableAnimations: true,
                    textScaler: const TextScaler.linear(2),
                  ),
                  state: _buildEditorState(isFormattingBarExpanded: expanded),
                ),
              );
              await tester.pump();
              expect(tester.takeException(), isNull);
            }
          }
        }

        tester.view.physicalSize = const Size(375, 667);
        await tester.pumpWidget(
          _wrapToolbar(
            state: _buildEditorState(isInsertingImage: true),
            onInsertImage: () => imageTapCount++,
          ),
        );
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.tap(
          find.byKey(const Key(AppStrings.editorImageToolbarButtonKey)),
        );
        await tester.pump();
        expect(imageTapCount, 0);

        await tester.pumpWidget(
          _wrapToolbar(state: _buildEditorState(isFormattingBarExpanded: true)),
        );
        await tester.pumpAndSettle();

        final Rect toolbarRect = tester.getRect(
          find.byKey(const Key(AppStrings.editorToolbarKey)),
        );
        await tester.longPress(find.byTooltip(AppStrings.formatBoldTooltip));
        await tester.pumpAndSettle();

        final Rect tooltipRect = tester.getRect(
          find.text(AppStrings.formatBoldTooltip),
        );
        expect(tooltipRect.bottom, lessThan(toolbarRect.top));

        final Finder closeButton = find.byWidgetPredicate(
          (Widget widget) =>
              widget is EditorToolbarButton && widget.isStandalone,
        );
        expect(closeButton, findsOneWidget);

        final AnimatedContainer closeDecorationHost = tester
            .widget<AnimatedContainer>(
              find.descendant(
                of: closeButton,
                matching: find.byType(AnimatedContainer),
              ),
            );
        expect(
          (closeDecorationHost.decoration! as BoxDecoration).borderRadius,
          AppStyle.borderRadiusPill,
        );

        await tester.pumpWidget(
          _wrapToolbar(state: _buildEditorState(isTitleFocused: true)),
        );
        await tester.pumpAndSettle();

        final EditorToolbarButton checkboxWhenTitleFocused = tester
            .widget<EditorToolbarButton>(
              find.ancestor(
                of: find.byTooltip(AppStrings.formatCheckboxTooltip),
                matching: find.byType(EditorToolbarButton),
              ),
            );
        expect(checkboxWhenTitleFocused.onPressed, isNull);

        final EditorToolbarButton imageWhenTitleFocused = tester
            .widget<EditorToolbarButton>(
              find.byKey(const Key(AppStrings.editorImageToolbarButtonKey)),
            );
        expect(imageWhenTitleFocused.onPressed, isNotNull);
      },
    );
  });
}
