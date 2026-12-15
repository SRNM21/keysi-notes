import 'package:flutter/material.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';

class FolderFilterChip extends StatelessWidget {
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  const FolderFilterChip({
    super.key,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppStyle.s3),
      child: KeysiChoiceChip(label: name, isSelected: isSelected, onTap: onTap),
    );
  }
}
