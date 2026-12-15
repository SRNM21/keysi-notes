import 'package:flutter/material.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';

class NoteFolderBadge extends StatelessWidget {
  final String folderName;

  const NoteFolderBadge({super.key, required this.folderName});

  @override
  Widget build(BuildContext context) {
    return KeysiBadge(label: folderName);
  }
}
