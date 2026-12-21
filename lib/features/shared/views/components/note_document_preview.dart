import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/int.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/theme/app_colors.dart';
import 'package:keysi_notes/core/utils/rich_text_span_utils.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/shared/views/components/checklist_item_row.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/components/note_image_display.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NoteDocumentPreview extends StatelessWidget {
  final NoteDocument document;

  const NoteDocumentPreview({super.key, required this.document});

  @override
  Widget build(BuildContext context) {
    NoteBlock? firstImageBlock;
    int imageCount = 0;
    final List<int> visibleTextIndices = <int>[];

    for (int i = 0; i < document.blocks.length; i++) {
      final NoteBlock block = document.blocks[i];
      if (block.isImageBlock) {
        firstImageBlock ??= block;
        imageCount++;
      } else if (block.type == NoteBlockType.divider ||
          block.text.trim().isNotEmpty) {
        visibleTextIndices.add(i);
      }
    }

    if (firstImageBlock == null && visibleTextIndices.isEmpty) {
      return const SizedBox.shrink();
    }

    if (firstImageBlock == null &&
        visibleTextIndices.length == 1 &&
        document.blocks[visibleTextIndices.first].type ==
            NoteBlockType.paragraph &&
        document.blocks[visibleTextIndices.first].spans.isEmpty) {
      return Text(
        document.blocks[visibleTextIndices.first].text,
        style: context.textTheme.bodySmall,
        maxLines: AppDimensions.previewMaxNoteLines,
        overflow: TextOverflow.ellipsis,
      );
    }

    final int maxBlocks = firstImageBlock != null
        ? AppDimensions.previewMaxListItems - 1
        : AppDimensions.previewMaxListItems;
    final bool hasMore = visibleTextIndices.length > maxBlocks;
    final List<int> displayed = hasMore
        ? visibleTextIndices.take(maxBlocks).toList()
        : visibleTextIndices;

    return Column(
      spacing: AppStyle.s2,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (firstImageBlock != null)
          _PreviewImageCard(
            mediaId: firstImageBlock.imageId!,
            totalImageCount: imageCount,
          ),
        for (final int index in displayed)
          _PreviewBlockRow(
            key: ValueKey<String>(document.blocks[index].id),
            block: document.blocks[index],
            orderedNumber:
                document.blocks[index].type == NoteBlockType.orderedList
                ? document.orderedListNumberFor(index)
                : 1,
            maxLines: displayed.length == 1 && firstImageBlock == null
                ? AppDimensions.previewMaxNoteLines
                : 1,
          ),
        if (hasMore)
          Text(AppStrings.ellipsis, style: context.textTheme.labelSmall),
      ],
    );
  }
}

class _PreviewImageCard extends StatelessWidget {
  final String mediaId;
  final int totalImageCount;

  const _PreviewImageCard({
    required this.mediaId,
    required this.totalImageCount,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final int extraCount = totalImageCount - 1;

    return ClipRRect(
      borderRadius: AppStyle.borderRadiusLG,
      child: Stack(
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            height: AppDimensions.previewImageHeight,
            child: NoteImageDisplay(
              mediaId: mediaId,
              fit: BoxFit.cover,
              width: double.infinity,
              height: AppDimensions.previewImageHeight,
              cacheWidth: AppDimensions.previewImageCacheWidth,
              unavailableFallback: _PreviewImageFallbackChip(
                imageCount: totalImageCount,
              ),
            ),
          ),
          if (extraCount > 0)
            PositionedDirectional(
              end: AppStyle.s2,
              bottom: AppStyle.s2,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppStyle.s3,
                  vertical: AppStyle.s1,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: AppStyle.borderRadiusPill,
                  border: Border.all(
                    color: colors.outline.withValues(
                      alpha: AppDimensions.alphaOutlineStrong,
                    ),
                  ),
                ),
                child: Text(
                  AppStrings.extraImagesBadgeLabel(extraCount),
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PreviewImageFallbackChip extends StatelessWidget {
  final int imageCount;

  const _PreviewImageFallbackChip({required this.imageCount});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Container(
      width: double.infinity,
      height: AppDimensions.previewImageHeight,
      color: colors.surfaceContainer,
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppStyle.s2,
        children: <Widget>[
          Icon(
            LucideIcons.image600,
            size: AppStyle.iconSizeSM,
            color: colors.onSurfaceVariant,
          ),
          Text(
            imageCount.pluralize(AppStrings.imageSingular),
            style: context.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewBlockRow extends StatelessWidget {
  final NoteBlock block;
  final int orderedNumber;
  final int maxLines;

  const _PreviewBlockRow({
    super.key,
    required this.block,
    required this.orderedNumber,
    required this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    if (block.type == NoteBlockType.divider) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppStyle.s1),
        child: KeysiDivider(),
      );
    }

    final bool isCheckedCheckbox =
        block.type == NoteBlockType.checkbox && block.isChecked;
    final TextStyle? baseStyle = _previewStyle(
      context,
      block.type,
      isChecked: isCheckedCheckbox,
    );
    final Color highlightColor = context.theme.brightness == Brightness.dark
        ? AppColors.editorHighlightDark
        : AppColors.editorHighlightLight;
    final InlineSpan textSpan = RichTextSpanUtils.buildTextSpan(
      text: block.text,
      spans: block.spans,
      baseStyle: baseStyle,
      highlightColor: highlightColor,
      forceLineThrough: isCheckedCheckbox,
      includeDecorationColor: isCheckedCheckbox,
    );

    if (block.type == NoteBlockType.checkbox) {
      return ChecklistItemRow(
        textSpan: textSpan,
        isChecked: block.isChecked,
        maxLines: maxLines,
        textAlign: block.align.textAlign,
      );
    }

    final Widget richText = Text.rich(
      textSpan,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: block.align.textAlign,
    );

    return switch (block.type) {
      NoteBlockType.bulletList => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppStyle.s2,
        children: <Widget>[
          Text(
            AppStrings.bulletSymbol,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.secondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(child: richText),
        ],
      ),
      NoteBlockType.orderedList => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppStyle.s2,
        children: <Widget>[
          Text(
            '$orderedNumber${AppStrings.orderedListSuffix}',
            style: context.textTheme.bodySmall,
          ),
          Expanded(child: richText),
        ],
      ),
      NoteBlockType.quote => Container(
        padding: const EdgeInsetsDirectional.only(start: AppStyle.s2),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
              color: context.colors.secondary,
              width: AppDimensions.borderWidthFocusRing,
            ),
          ),
        ),
        child: richText,
      ),
      _ => richText,
    };
  }

  TextStyle? _previewStyle(
    BuildContext context,
    NoteBlockType type, {
    bool isChecked = false,
  }) {
    final TextStyle? body = context.textTheme.bodySmall;
    if (type == NoteBlockType.checkbox && isChecked) {
      final Color disabledColor = context.theme.disabledColor;
      return body?.copyWith(
        decoration: TextDecoration.lineThrough,
        decorationColor: disabledColor,
        color: disabledColor,
      );
    }
    return switch (type) {
      NoteBlockType.heading1 ||
      NoteBlockType.heading2 ||
      NoteBlockType.heading3 => body?.copyWith(
        fontWeight: FontWeight.w600,
        color: context.colors.onSurface,
      ),
      NoteBlockType.quote => body?.copyWith(fontStyle: FontStyle.italic),
      _ => body,
    };
  }
}
