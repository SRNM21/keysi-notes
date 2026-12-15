import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/int.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_badges.dart';

class FolderCountBadge extends StatelessWidget {
  final int count;

  const FolderCountBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return KeysiBadge(
      label: count.toString(),
      variant: KeysiBadgeVariant.subtle,
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyle.s3,
        vertical: AppStyle.s1,
      ),
      semanticsLabel: count.pluralize(AppStrings.noteSingular),
    );
  }
}
