import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/note_editor/bloc/note_editor_bloc.dart';
import 'package:keysi_notes/features/note_editor/views/components/editor_toolbar_button.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/note_text_align.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EditorFormattingToolbar extends StatelessWidget {
  final NoteEditorState state;
  final ValueChanged<RichInlineAttribute> onToggleInlineStyle;
  final ValueChanged<NoteBlockType> onToggleBlockType;
  final ValueChanged<NoteTextAlign> onSetAlignment;
  final ValueChanged<int> onAdjustIndent;
  final VoidCallback onInsertDivider;
  final VoidCallback onInsertImage;
  final VoidCallback onToggleExpanded;

  const EditorFormattingToolbar({
    super.key,
    required this.state,
    required this.onToggleInlineStyle,
    required this.onToggleBlockType,
    required this.onSetAlignment,
    required this.onAdjustIndent,
    required this.onInsertDivider,
    required this.onInsertImage,
    required this.onToggleExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final Duration switchDuration = disableAnimations
        ? Duration.zero
        : AppDimensions.shortAnimationDuration;

    return TextFieldTapRegion(
      child: Focus(
        canRequestFocus: false,
        descendantsAreFocusable: false,
        child: RepaintBoundary(
          child: Container(
            key: const Key(AppStrings.editorToolbarKey),
            constraints: const BoxConstraints(
              minHeight: AppDimensions.editorToolbarHeight,
            ),
            padding: const EdgeInsets.symmetric(vertical: AppStyle.s2),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(
                top: BorderSide(
                  color: colors.outline.withValues(
                    alpha: AppDimensions.alphaOutlineDialog,
                  ),
                  width: AppDimensions.borderWidthDefault,
                ),
              ),
            ),
            child: AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: AppDimensions.defaultAnimationCurve,
              switchOutCurve: AppDimensions.defaultAnimationCurve,
              transitionBuilder: (Widget child, Animation<double> animation) {
                if (disableAnimations) {
                  return child;
                }
                final Animation<Offset> offsetAnimation = Tween<Offset>(
                  begin: const Offset(
                    0,
                    AppDimensions.editorToolbarTransitionSlideOffset,
                  ),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: offsetAnimation,
                    child: child,
                  ),
                );
              },
              child: state.isFormattingBarExpanded
                  ? _ExpandedFormattingRow(
                      key: const Key(AppStrings.editorExpandedToolbarKey),
                      state: state,
                      onToggleInlineStyle: onToggleInlineStyle,
                      onToggleBlockType: onToggleBlockType,
                      onSetAlignment: onSetAlignment,
                      onAdjustIndent: onAdjustIndent,
                      onClose: onToggleExpanded,
                    )
                  : _PrimaryToolbarRow(
                      key: const Key(AppStrings.editorPrimaryToolbarKey),
                      state: state,
                      onToggleBlockType: onToggleBlockType,
                      onInsertDivider: onInsertDivider,
                      onInsertImage: onInsertImage,
                      onOpenFormatting: onToggleExpanded,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrimaryToolbarRow extends StatelessWidget {
  final NoteEditorState state;
  final ValueChanged<NoteBlockType> onToggleBlockType;
  final VoidCallback onInsertDivider;
  final VoidCallback onInsertImage;
  final VoidCallback onOpenFormatting;

  const _PrimaryToolbarRow({
    super.key,
    required this.state,
    required this.onToggleBlockType,
    required this.onInsertDivider,
    required this.onInsertImage,
    required this.onOpenFormatting,
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled = state.isBodyFormattingEnabled;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.editorToolbarMaxWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppStyle.s4),
          child: Row(
            spacing: AppStyle.s3,
            children: <Widget>[
              Expanded(
                child: _ToolbarCapsule(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      EditorToolbarButton(
                        tooltip: AppStrings.formatCheckboxTooltip,
                        icon: LucideIcons.squareCheck600,
                        isToggle: true,
                        isActive:
                            enabled &&
                            state.activeBlockType == NoteBlockType.checkbox,
                        onPressed: enabled
                            ? () => onToggleBlockType(NoteBlockType.checkbox)
                            : null,
                      ),
                      EditorToolbarButton(
                        tooltip: AppStrings.formatDividerTooltip,
                        icon: LucideIcons.separatorHorizontal600,
                        onPressed: enabled ? onInsertDivider : null,
                      ),
                      EditorToolbarButton(
                        key: const Key(AppStrings.editorImageToolbarButtonKey),
                        tooltip: AppStrings.formatImageTooltip,
                        icon: LucideIcons.imagePlus600,
                        isLoading: state.isInsertingImage,
                        onPressed: state.canInsertImage ? onInsertImage : null,
                      ),
                    ],
                  ),
                ),
              ),
              EditorToolbarFormatTrigger(
                tooltip: AppStrings.formatToolbarTooltip,
                hasActiveFormatting: enabled && state.hasActiveRichFormatting,
                onPressed: enabled ? onOpenFormatting : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpandedFormattingRow extends StatelessWidget {
  final NoteEditorState state;
  final ValueChanged<RichInlineAttribute> onToggleInlineStyle;
  final ValueChanged<NoteBlockType> onToggleBlockType;
  final ValueChanged<NoteTextAlign> onSetAlignment;
  final ValueChanged<int> onAdjustIndent;
  final VoidCallback onClose;

  const _ExpandedFormattingRow({
    super.key,
    required this.state,
    required this.onToggleInlineStyle,
    required this.onToggleBlockType,
    required this.onSetAlignment,
    required this.onAdjustIndent,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool isDark = colors.brightness == Brightness.dark;
    final bool enabled = state.isBodyFormattingEnabled;
    final RichInlineStyle inline = state.activeInlineStyle;
    final NoteBlockType blockType = state.activeBlockType;
    final NoteTextAlign align = state.activeAlignment;

    final List<List<Widget>> toolGroups = <List<Widget>>[
      <Widget>[
        EditorToolbarButton(
          tooltip: AppStrings.formatBoldTooltip,
          icon: LucideIcons.bold600,
          isToggle: true,
          isActive: enabled && inline.bold,
          onPressed: enabled
              ? () => onToggleInlineStyle(RichInlineAttribute.bold)
              : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatItalicTooltip,
          icon: LucideIcons.italic600,
          isToggle: true,
          isActive: enabled && inline.italic,
          onPressed: enabled
              ? () => onToggleInlineStyle(RichInlineAttribute.italic)
              : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatUnderlineTooltip,
          icon: LucideIcons.underline600,
          isToggle: true,
          isActive: enabled && inline.underline,
          onPressed: enabled
              ? () => onToggleInlineStyle(RichInlineAttribute.underline)
              : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatStrikethroughTooltip,
          icon: LucideIcons.strikethrough600,
          isToggle: true,
          isActive: enabled && inline.strikethrough,
          onPressed: enabled
              ? () => onToggleInlineStyle(RichInlineAttribute.strikethrough)
              : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatHighlightTooltip,
          icon: LucideIcons.highlighter600,
          isToggle: true,
          isActive: enabled && inline.highlight,
          onPressed: enabled
              ? () => onToggleInlineStyle(RichInlineAttribute.highlight)
              : null,
        ),
      ],
      <Widget>[
        EditorToolbarButton(
          tooltip: AppStrings.formatHeading1Tooltip,
          icon: LucideIcons.heading1600,
          isToggle: true,
          isActive: enabled && blockType == NoteBlockType.heading1,
          onPressed: enabled
              ? () => onToggleBlockType(NoteBlockType.heading1)
              : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatHeading2Tooltip,
          icon: LucideIcons.heading2600,
          isToggle: true,
          isActive: enabled && blockType == NoteBlockType.heading2,
          onPressed: enabled
              ? () => onToggleBlockType(NoteBlockType.heading2)
              : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatHeading3Tooltip,
          icon: LucideIcons.heading3600,
          isToggle: true,
          isActive: enabled && blockType == NoteBlockType.heading3,
          onPressed: enabled
              ? () => onToggleBlockType(NoteBlockType.heading3)
              : null,
        ),
      ],
      <Widget>[
        EditorToolbarButton(
          tooltip: AppStrings.formatBulletListTooltip,
          icon: LucideIcons.list600,
          isToggle: true,
          isActive: enabled && blockType == NoteBlockType.bulletList,
          onPressed: enabled
              ? () => onToggleBlockType(NoteBlockType.bulletList)
              : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatOrderedListTooltip,
          icon: LucideIcons.listOrdered600,
          isToggle: true,
          isActive: enabled && blockType == NoteBlockType.orderedList,
          onPressed: enabled
              ? () => onToggleBlockType(NoteBlockType.orderedList)
              : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatQuoteTooltip,
          icon: LucideIcons.quote600,
          isToggle: true,
          isActive: enabled && blockType == NoteBlockType.quote,
          onPressed: enabled
              ? () => onToggleBlockType(NoteBlockType.quote)
              : null,
        ),
      ],
      <Widget>[
        EditorToolbarButton(
          tooltip: AppStrings.formatAlignLeftTooltip,
          icon: LucideIcons.textAlignStart600,
          isToggle: true,
          isActive: enabled && align == NoteTextAlign.left,
          onPressed: enabled ? () => onSetAlignment(NoteTextAlign.left) : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatAlignCenterTooltip,
          icon: LucideIcons.textAlignCenter600,
          isToggle: true,
          isActive: enabled && align == NoteTextAlign.center,
          onPressed: enabled
              ? () => onSetAlignment(NoteTextAlign.center)
              : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatAlignRightTooltip,
          icon: LucideIcons.textAlignEnd600,
          isToggle: true,
          isActive: enabled && align == NoteTextAlign.right,
          onPressed: enabled ? () => onSetAlignment(NoteTextAlign.right) : null,
        ),
      ],
      <Widget>[
        EditorToolbarButton(
          tooltip: AppStrings.formatIndentIncreaseTooltip,
          icon: LucideIcons.listIndentIncrease600,
          onPressed: state.canIndentIn ? () => onAdjustIndent(1) : null,
        ),
        EditorToolbarButton(
          tooltip: AppStrings.formatIndentDecreaseTooltip,
          icon: LucideIcons.listIndentDecrease600,
          onPressed: state.canIndentOut ? () => onAdjustIndent(-1) : null,
        ),
      ],
    ];

    return Row(
      children: <Widget>[
        Expanded(child: _ScrollableFormattingStrip(groups: toolGroups)),
        SizedBox(
          height: AppDimensions.editorToolbarDividerHeight,
          child: VerticalDivider(
            color: isDark
                ? colors.outline.withValues(
                    alpha: AppDimensions.alphaOutlineStrong,
                  )
                : colors.onSurfaceVariant.withValues(
                    alpha: AppDimensions.alphaYearDivider,
                  ),
            thickness: AppDimensions.dividerThickness,
            width: AppDimensions.dividerThickness,
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppStyle.s3,
            end: AppStyle.s4,
          ),
          child: EditorToolbarButton(
            tooltip: AppStrings.closeFormatToolbarTooltip,
            icon: LucideIcons.x600,
            isStandalone: true,
            onPressed: onClose,
          ),
        ),
      ],
    );
  }
}

class _ToolbarCapsule extends StatelessWidget {
  final Widget child;

  const _ToolbarCapsule({required this.child});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Container(
      height: AppDimensions.editorToolbarButtonSize,
      padding: const EdgeInsets.symmetric(horizontal: AppStyle.s1),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppStyle.borderRadiusPill,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: AppStyle.borderRadiusPill,
        border: Border.all(
          color: colors.outline.withValues(
            alpha: AppDimensions.alphaOutlineStrong,
          ),
          width: AppDimensions.borderWidthMedium,
        ),
      ),
      child: child,
    );
  }
}

class _ScrollableFormattingStrip extends StatefulWidget {
  final List<List<Widget>> groups;

  const _ScrollableFormattingStrip({required this.groups});

  @override
  State<_ScrollableFormattingStrip> createState() =>
      _ScrollableFormattingStripState();
}

class _ScrollableFormattingStripState
    extends State<_ScrollableFormattingStrip> {
  late final ScrollController _scrollController;
  bool _canScrollLeft = false;
  bool _canScrollRight = false;
  bool _fadeSyncScheduled = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_syncScrollFades);
    _scheduleFadeSync();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_syncScrollFades)
      ..dispose();
    super.dispose();
  }

  void _scheduleFadeSync() {
    if (_fadeSyncScheduled) {
      return;
    }
    _fadeSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fadeSyncScheduled = false;
      _syncScrollFades();
    });
  }

  void _syncScrollFades() {
    if (!mounted || !_scrollController.hasClients) {
      return;
    }
    final ScrollPosition position = _scrollController.position;
    if (!position.hasContentDimensions) {
      return;
    }
    final bool nextLeft = position.pixels > AppStyle.s1;
    final bool nextRight =
        position.maxScrollExtent - position.pixels > AppStyle.s1;
    if (nextLeft != _canScrollLeft || nextRight != _canScrollRight) {
      setState(() {
        _canScrollLeft = nextLeft;
        _canScrollRight = nextRight;
      });
    }
  }

  bool _handleScrollMetrics(ScrollMetricsNotification notification) {
    _scheduleFadeSync();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final Color surfaceColor = context.colors.surface;
    final Duration fadeDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppDimensions.shortAnimationDuration;

    return Stack(
      children: <Widget>[
        NotificationListener<ScrollMetricsNotification>(
          onNotification: _handleScrollMetrics,
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsetsDirectional.only(
              start: AppStyle.s4,
              end: AppStyle.s3,
            ),
            child: Row(
              spacing: AppStyle.s3,
              children: <Widget>[
                for (final List<Widget> group in widget.groups)
                  _ToolbarCapsule(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppStyle.s3,
                      children: group,
                    ),
                  ),
              ],
            ),
          ),
        ),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: AppDimensions.editorToolbarFadeWidth,
          child: _ToolbarEdgeFade(
            visible: _canScrollLeft,
            isLeading: true,
            color: surfaceColor,
            duration: fadeDuration,
          ),
        ),
        PositionedDirectional(
          end: 0,
          top: 0,
          bottom: 0,
          width: AppDimensions.editorToolbarFadeWidth,
          child: _ToolbarEdgeFade(
            visible: _canScrollRight,
            isLeading: false,
            color: surfaceColor,
            duration: fadeDuration,
          ),
        ),
      ],
    );
  }
}

class _ToolbarEdgeFade extends StatelessWidget {
  final bool visible;
  final bool isLeading;
  final Color color;
  final Duration duration;

  const _ToolbarEdgeFade({
    required this.visible,
    required this.isLeading,
    required this.color,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: duration,
        curve: AppDimensions.defaultAnimationCurve,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: isLeading
                  ? AlignmentDirectional.centerStart
                  : AlignmentDirectional.centerEnd,
              end: isLeading
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              colors: <Color>[
                color,
                color.withValues(alpha: AppDimensions.alphaTransparent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
