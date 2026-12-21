import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/int.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/g_date_format.dart';
import 'package:keysi_notes/core/utils/note_document_codec.dart';
import 'package:keysi_notes/features/notes/bloc/notes_bloc.dart';
import 'package:keysi_notes/features/notes/domain/entities/note.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/shared/utils/note_utils.dart';
import 'package:keysi_notes/features/shared/views/components/item_checker.dart';
import 'package:keysi_notes/features/shared/views/components/item_pin_indicator.dart';
import 'package:keysi_notes/features/shared/views/components/item_selection_indicator.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';
import 'package:keysi_notes/features/shared/views/components/note_document_preview.dart';
import 'package:keysi_notes/features/shared/views/components/note_folder_badge.dart';

class NoteItem extends StatelessWidget {
  final NotesLoaded? state;
  final int matchCount;
  final Note note;
  final String? folderName;
  final ValueChanged<Note>? onTap;
  final ValueChanged<Note>? onLongPress;
  final bool? isSelected;
  final bool? isSelectionMode;
  final bool showFolderLabel;

  const NoteItem({
    super.key,
    this.state,
    required this.note,
    this.matchCount = 0,
    this.folderName,
    this.onTap,
    this.onLongPress,
    this.isSelected,
    this.isSelectionMode,
    this.showFolderLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool selected =
        isSelected ?? (state?.selectedIds.contains(note.id) ?? false);
    final bool selectionMode =
        isSelectionMode ?? (state?.isSelectionMode ?? false);
    final NoteDocument? previewDocument = _resolvePreviewDocument();

    return ItemPinIndicator(
      isPinned: note.isPinned,
      item: ItemSelectionIndicator(
        isSelected: selected,
        item: KeysiCard(
          padding: const EdgeInsets.all(AppStyle.s5),
          onTap: () => _handleTap(context, selectionMode),
          onLongPress: () => _handleLongPress(context),
          semanticSelected: selected,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppStyle.s4,
            children: <Widget>[
              if (showFolderLabel && folderName != null)
                NoteFolderBadge(folderName: folderName!),
              _NoteItemTitle(title: note.title),
              if (previewDocument != null)
                ClipRect(child: NoteDocumentPreview(document: previewDocument)),
              _NoteItemFooter(
                updatedAt: note.updatedAt,
                isSelectionMode: selectionMode,
                isSelected: selected,
                matchCount: matchCount,
              ),
            ],
          ),
        ),
      ),
    );
  }

  NoteDocument? _resolvePreviewDocument() {
    if (note.content.isEmpty) {
      return null;
    }

    final NoteDocument document = NoteDocumentCodec.decode(note.content);
    return document.hasMeaningfulContent ? document : null;
  }

  void _handleTap(BuildContext context, bool selectionMode) {
    if (onTap != null) {
      onTap!(note);
      return;
    }

    if (selectionMode) {
      context.read<NotesBloc>().add(ToggleNoteSelection(note.id));
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    context.push(NoteUtils.editRoute(note));
  }

  void _handleLongPress(BuildContext context) {
    if (onLongPress != null) {
      onLongPress!(note);
      return;
    }

    if (state != null) {
      context.read<NotesBloc>().add(ToggleNoteSelection(note.id));
    }
  }
}

class _NoteItemTitle extends StatelessWidget {
  final String title;

  const _NoteItemTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final String resolvedTitle = title.trim().isEmpty
        ? AppStrings.previewTitleDefault
        : title;

    return Text(
      resolvedTitle,
      style: context.textTheme.titleSmall,
      maxLines: AppDimensions.previewMaxTitleLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _NoteItemFooter extends StatelessWidget {
  final DateTime updatedAt;
  final bool isSelectionMode;
  final bool isSelected;
  final int matchCount;

  const _NoteItemFooter({
    required this.updatedAt,
    required this.isSelectionMode,
    required this.isSelected,
    required this.matchCount,
  });

  @override
  Widget build(BuildContext context) {
    final String dateStr = GDateFormat.preview(updatedAt);

    return Row(
      children: <Widget>[
        Text(
          dateStr,
          style: context.textTheme.labelSmall,
          maxLines: AppDimensions.previewMaxDateLines,
          overflow: TextOverflow.ellipsis,
        ),
        if (matchCount > 0) ...<Widget>[
          const SizedBox(width: AppStyle.s3),
          SizedBox(
            height: AppStyle.s5,
            child: VerticalDivider(
              color: context.colors.onSurfaceVariant,
              thickness: AppDimensions.dividerThickness,
              width: AppDimensions.dividerThickness,
            ),
          ),
          const SizedBox(width: AppStyle.s3),
          Text(
            matchCount.pluralize(
              AppStrings.matchSingular,
              plural: AppStrings.matchPlural,
            ),
            style: context.textTheme.labelSmall,
          ),
        ],
        const Spacer(),
        if (isSelectionMode)
          ItemChecker(isSelected: isSelected)
        else
          const SizedBox(height: AppDimensions.itemCheckerSize),
      ],
    );
  }
}
