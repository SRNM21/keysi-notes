import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/folders/bloc/folder_name_cubit.dart';
import 'package:keysi_notes/features/folders/bloc/folders_bloc.dart';
import 'package:keysi_notes/features/folders/domain/entities/folder.dart';
import 'package:keysi_notes/features/shared/utils/navigation_utils.dart';
import 'package:keysi_notes/features/shared/views/components/dialog_action_row.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_dialogs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_inputs.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_sheets.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';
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

  void _submit(BuildContext context) {
    final FoldersState foldersState = context.read<FoldersBloc>().state;
    final List<Folder> existingFolders = foldersState is FoldersLoaded
        ? foldersState.folders
        : const <Folder>[];

    context.read<FolderNameCubit>().submit(
      _nameController.text,
      existingFolders: existingFolders,
    );
  }

  void _createFolder(BuildContext context, String name) {
    context.read<FoldersBloc>().add(AddFolderEvent(name));
    NavigationUtils.pop(context);
    Messenger.showSnackBar(
      content: const Flexible(child: Text(AppStrings.folderAddedMessage)),
    );
  }

  void _editFolder(BuildContext context, String name) {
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

    return BlocLayout<FolderNameCubit, FolderNameState>(
      reuseExisting: true,
      create: (_) => FolderNameCubit(editingFolder: widget.folder),
      listenWhen: (FolderNameState previous, FolderNameState current) =>
          previous.validationSequence != current.validationSequence ||
          (previous.submittedName == null && current.submittedName != null),
      listener: (BuildContext context, FolderNameState state) {
        if (state.submittedName != null) {
          if (widget.isEdit) {
            _editFolder(context, state.submittedName!);
          } else {
            _createFolder(context, state.submittedName!);
          }
          return;
        }

        _nameFocusNode.requestFocus();
      },
      builder: (BuildContext context, FolderNameState state) {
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
                errorText: state.errorText,
                maxLength: AppDimensions.maxFolderNameLength,
                surfaceFill: true,
                onChanged: (_) => context.read<FolderNameCubit>().clearError(),
                onSubmitted: (_) => _submit(context),
              ),
              DialogActionRow(
                cancelLabel: AppStrings.cancelAction,
                confirmLabel: buttonText,
                onCancel: () => NavigationUtils.pop(context),
                onConfirm: () => _submit(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
