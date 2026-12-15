import 'package:flutter/material.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';

class DialogActionRow extends StatelessWidget {
  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback? onConfirm;
  final KButtonVariant cancelVariant;
  final KButtonVariant confirmVariant;
  final Key? cancelButtonKey;
  final Key? confirmButtonKey;
  final double spacing;

  const DialogActionRow({
    super.key,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
    this.cancelVariant = KButtonVariant.secondary,
    this.confirmVariant = KButtonVariant.primary,
    this.cancelButtonKey,
    this.confirmButtonKey,
    this.spacing = AppStyle.s3,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: spacing,
      children: <Widget>[
        Expanded(
          child: KeysiButton(
            key: cancelButtonKey,
            variant: cancelVariant,
            onPressed: onCancel,
            child: Text(cancelLabel),
          ),
        ),
        Expanded(
          child: KeysiButton(
            key: confirmButtonKey,
            variant: confirmVariant,
            onPressed: onConfirm,
            child: Text(confirmLabel),
          ),
        ),
      ],
    );
  }
}
