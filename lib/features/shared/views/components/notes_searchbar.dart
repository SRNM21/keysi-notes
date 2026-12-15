import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_inputs.dart';

class NotesSearchbar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  const NotesSearchbar({super.key, required this.onChanged, this.onClear});

  @override
  Widget build(BuildContext context) {
    return KeysiSearchField(
      hintText: AppStrings.searchNotesHint,
      onChanged: onChanged,
      onClear: onClear,
    );
  }
}
