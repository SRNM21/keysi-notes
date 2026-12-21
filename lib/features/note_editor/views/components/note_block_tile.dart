import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/note_editor/data/editor_theme.dart';
import 'package:keysi_notes/features/note_editor/utils/rich_text_editing_controller.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NoteBlockTile extends StatelessWidget {
  final NoteBlock block;
  final int orderedNumber;
  final bool showEmptyPlaceholder;
  final RichTextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final FocusOnKeyEventCallback onKeyEvent;
  final VoidCallback onToggleCheckbox;

  const NoteBlockTile({
    super.key,
    required this.block,
    required this.orderedNumber,
    required this.showEmptyPlaceholder,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onKeyEvent,
    required this.onToggleCheckbox,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool isQuote = block.type == NoteBlockType.quote;
    final TextStyle? textStyle = NoteEditorTheme.blockTextStyle(
      context,
      block.type,
      isChecked: block.isChecked,
    );
    final String? hintText = _resolveHint();
    final double indentPadding =
        block.indentLevel * AppDimensions.editorIndentStep;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: indentPadding,
        top: _verticalTopPadding,
        bottom: _verticalBottomPadding,
      ),
      child: DecoratedBox(
        decoration: isQuote
            ? BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    color: colors.secondary,
                    width: AppDimensions.editorQuoteBarWidth,
                  ),
                ),
              )
            : const BoxDecoration(),
        child: Padding(
          padding: isQuote
              ? const EdgeInsetsDirectional.only(
                  start: AppStyle.s3,
                  top: AppStyle.s1,
                  bottom: AppStyle.s1,
                )
              : EdgeInsets.zero,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _BlockLeadingSlot(
                block: block,
                orderedNumber: orderedNumber,
                onToggleCheckbox: onToggleCheckbox,
              ),
              Expanded(
                child: Focus(
                  skipTraversal: true,
                  onKeyEvent: onKeyEvent,
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    minLines: 1,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    textAlign: block.align.textAlign,
                    style: textStyle,
                    cursorColor: colors.secondary,
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: textStyle?.copyWith(color: colors.tertiary),
                    ),
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double get _verticalTopPadding {
    return switch (block.type) {
      NoteBlockType.heading1 => AppStyle.s3,
      NoteBlockType.heading2 => AppStyle.s2,
      NoteBlockType.heading3 => AppStyle.s2,
      NoteBlockType.quote => AppStyle.s2,
      _ => AppStyle.s1,
    };
  }

  double get _verticalBottomPadding {
    return switch (block.type) {
      NoteBlockType.heading1 || NoteBlockType.heading2 => AppStyle.s2,
      NoteBlockType.quote => AppStyle.s2,
      _ => AppStyle.s1,
    };
  }

  String? _resolveHint() {
    if (showEmptyPlaceholder) {
      return AppStrings.noteEditorContentHint;
    }
    return switch (block.type) {
      NoteBlockType.checkbox => AppStrings.noteEditorCheckboxHint,
      NoteBlockType.quote => AppStrings.noteEditorQuoteHint,
      _ => null,
    };
  }
}

class _BlockLeadingSlot extends StatelessWidget {
  final NoteBlock block;
  final int orderedNumber;
  final VoidCallback onToggleCheckbox;

  const _BlockLeadingSlot({
    required this.block,
    required this.orderedNumber,
    required this.onToggleCheckbox,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return switch (block.type) {
      NoteBlockType.bulletList => _ListMarkerSlot(
        marker: Text(
          AppStrings.bulletSymbol,
          style: context.textTheme.bodyMedium?.copyWith(
            color: colors.secondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      NoteBlockType.orderedList => _ListMarkerSlot(
        marker: Text(
          '$orderedNumber${AppStrings.orderedListSuffix}',
          style: context.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
      NoteBlockType.checkbox => Padding(
        padding: const EdgeInsetsDirectional.only(end: AppStyle.s3),
        child: TextFieldTapRegion(
          child: Focus(
            canRequestFocus: false,
            descendantsAreFocusable: false,
            child: SizedBox(
              width: AppStyle.s7,
              height: AppStyle.s7,
              child: Checkbox(
                value: block.isChecked,
                onChanged: (_) => onToggleCheckbox(),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ),
      ),
      NoteBlockType.quote => Padding(
        padding: const EdgeInsetsDirectional.only(
          top: AppStyle.s2,
          end: AppStyle.s2,
        ),
        child: ExcludeSemantics(
          child: Icon(
            LucideIcons.quote600,
            size: AppStyle.iconSizeXS,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
      NoteBlockType.paragraph ||
      NoteBlockType.heading1 ||
      NoteBlockType.heading2 ||
      NoteBlockType.heading3 ||
      NoteBlockType.divider ||
      NoteBlockType.image => const SizedBox.shrink(),
    };
  }
}

class _ListMarkerSlot extends StatelessWidget {
  final Widget marker;

  const _ListMarkerSlot({required this.marker});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppStyle.s2),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppDimensions.editorListMarkerMinWidth,
          minHeight: AppStyle.s7,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: marker,
        ),
      ),
    );
  }
}
