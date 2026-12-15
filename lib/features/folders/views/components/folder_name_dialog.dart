import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/dialog_action_row.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_inputs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class FolderNameDialog extends StatefulWidget {
  final Folder? folder;

  const FolderNameDialog({super.key, this.folder});

  bool get isEdit => folder != null;

  static Future<void> show(
    BuildContext context, {
    required FoldersBloc foldersBloc,
    Folder? folder,
  }) {
    return KeysiSheet.show<void>(
      context: context,
      builder: (_) => BlocProvider<FoldersBloc>.value(
        value: foldersBloc,
        child: FolderNameDialog(folder: folder),
      ),
    );
  }

  @override
  State<FolderNameDialog> createState() => _FolderNameDialogState();
}

class _FolderNameDialogState extends State<FolderNameDialog> {
  late final TextEditingController _nameController;
  late final FocusNode _nameFocusNode;
  String? _nameError;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.folder?.name ?? '');
    _nameFocusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _nameFocusNode.requestFocus();

        if (widget.isEdit) {
          _nameController.selection = TextSelection(
            baseOffset: 0,
            extentOffset: _nameController.text.length,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _nameController.text.trim();

    if (name.isEmpty) {
      setState(() {
        _nameError = AppStrings.folderNameRequiredError;
      });
      _nameFocusNode.requestFocus();
      return;
    }

    if (widget.isEdit) {
      _editFolder(name);
    } else {
      _createFolder(name);
    }
  }

  void _createFolder(String name) {
    context.read<FoldersBloc>().add(AddFolderEvent(name));
    NavigationUtils.pop(context);
    Messenger.showSnackBar(
      content: const Flexible(child: Text(AppStrings.folderAddedMessage)),
    );
  }

  void _editFolder(String name) {
    final Folder folder = widget.folder!;
    context.read<FoldersBloc>().add(
      EditFolderEvent(folder.copyWith(name: name)),
    );
    NavigationUtils.pop(context);
    Messenger.showSnackBar(
      content: const Flexible(child: Text(AppStrings.folderUpdatedMessage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.isEdit
        ? AppStrings.editFolderTitle
        : AppStrings.newFolderTitle;
    final String buttonText = widget.isEdit
        ? AppStrings.saveAction
        : AppStrings.createAction;

    return KeysiSheet(
      child: Column(
        spacing: AppStyle.s4,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          KeysiModalHeader(
            icon: widget.isEdit
                ? LucideIcons.folderPen600
                : LucideIcons.folderPlus600,
            title: title,
            onClose: () => NavigationUtils.pop(context),
            padding: EdgeInsets.zero,
          ),
          KeysiTextField(
            controller: _nameController,
            focusNode: _nameFocusNode,
            hintText: AppStrings.folderNameHint,
            errorText: _nameError,
            maxLength: AppDimensions.maxFolderNameLength,
            surfaceFill: true,
            onChanged: (_) {
              if (_nameError != null) {
                setState(() {
                  _nameError = null;
                });
              }
            },
            onSubmitted: (_) => _submit(),
          ),
          DialogActionRow(
            cancelLabel: AppStrings.cancelAction,
            confirmLabel: buttonText,
            onCancel: () => NavigationUtils.pop(context),
            onConfirm: _submit,
          ),
        ],
      ),
    );
  }
}
