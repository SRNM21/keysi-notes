import 'package:flutter/material.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';

class SettingsSectionCard extends StatelessWidget {
  final Widget child;

  const SettingsSectionCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return KeysiCard(child: child);
  }
}
