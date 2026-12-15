import 'package:flutter/material.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_cards.dart';

class ReminderFormCard extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;

  const ReminderFormCard({
    super.key,
    required this.child,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return KeysiCard(backgroundColor: backgroundColor, child: child);
  }
}
