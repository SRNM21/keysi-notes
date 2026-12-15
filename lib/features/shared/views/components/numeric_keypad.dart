import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/numeric_keypad_key.dart';

class NumericKeypad extends StatelessWidget {
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final bool enabled;

  const NumericKeypad({
    super.key,
    required this.onDigitPressed,
    required this.onClear,
    required this.onBackspace,
    this.enabled = true,
  });

  void _handleKeyPress(String key) {
    if (!enabled) return;

    switch (key) {
      case AppStrings.keypadClearKey:
        onClear();
      case AppStrings.keypadBackspaceKey:
        onBackspace();
      default:
        onDigitPressed(key);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppStyle.s3,
      children: <Widget>[
        for (final List<String> row in AppStrings.numericKeypadRows)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppStyle.s3,
            children: <Widget>[
              for (final String key in row)
                NumericKeypadKey(
                  label: key,
                  enabled: enabled,
                  onPressed: () => _handleKeyPress(key),
                ),
            ],
          ),
      ],
    );
  }
}
