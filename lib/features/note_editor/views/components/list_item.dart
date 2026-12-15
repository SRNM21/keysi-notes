import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/config.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/features/notes/domain/entities/checklist_item.dart';

class ListItem extends StatelessWidget {
  final ChecklistItem item;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final KeyEventResult Function(FocusNode node, KeyEvent event) onKeyEvent;
  final VoidCallback onToggle;

  const ListItem({
    super.key,
    required this.item,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onKeyEvent,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (controller.text != item.text) {
      controller.value = controller.value.copyWith(
        text: item.text,
        selection: TextSelection.collapsed(offset: item.text.length),
        composing: TextRange.empty,
      );
    }

    return Row(
      children: <Widget>[
        Checkbox(value: item.isCompleted, onChanged: (_) => onToggle()),
        Expanded(
          child: Focus(onKeyEvent: onKeyEvent, child: _buildTextField(context)),
        ),
      ],
    );
  }

  Widget _buildTextField(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      decoration: const InputDecoration(hintText: Config.noteEditorListHint),
      style: context.textTheme.bodyMedium?.copyWith(
        decoration: item.isCompleted
            ? TextDecoration.lineThrough
            : TextDecoration.none,
        color: item.isCompleted ? context.theme.disabledColor : null,
      ),
      minLines: 1,
      maxLines: null,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      onEditingComplete: () {},
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      onChanged: onChanged,
    );
  }
}
