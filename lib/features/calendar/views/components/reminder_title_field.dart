import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class ReminderTitleField extends StatefulWidget {
  final String initialValue;
  final bool autofocus;
  final String? errorText;
  final Color? backgroundColor;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  const ReminderTitleField({
    super.key,
    this.initialValue = '',
    this.autofocus = true,
    required this.errorText,
    this.backgroundColor,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  State<ReminderTitleField> createState() => _ReminderTitleFieldState();
}

class _ReminderTitleFieldState extends State<ReminderTitleField> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool hasError = widget.errorText != null;
    final bool isFocused = _focusNode.hasFocus;

    final Color borderColor = hasError
        ? colors.error
        : isFocused
        ? colors.secondary
        : colors.outline.withValues(alpha: AppDimensions.alphaOutlineCard);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AnimatedContainer(
          duration: AppDimensions.shortAnimationDuration,
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? colors.surfaceContainerLow,
            borderRadius: AppStyle.borderRadiusXXL,
            border: Border.all(
              color: borderColor,
              width: isFocused || hasError
                  ? AppDimensions.borderWidthFocused
                  : AppDimensions.borderWidthDefault,
            ),
          ),
          child: TextField(
            key: const Key(AppStrings.reminderTitleFieldKey),
            controller: _controller,
            focusNode: _focusNode,
            autofocus: widget.autofocus,
            minLines: 1,
            maxLines: AppDimensions.reminderTitleMaxLines,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            cursorColor: colors.secondary,
            style: context.textTheme.titleMedium?.copyWith(
              height: AppDimensions.lineHeightTitle,
            ),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            onChanged: widget.onChanged,
            onSubmitted: (_) => widget.onSubmitted(),
            decoration: InputDecoration(
              hintText: AppStrings.reminderTitleHint,
              hintStyle: context.textTheme.titleMedium?.copyWith(
                color: colors.onSurfaceVariant.withValues(
                  alpha: AppDimensions.alphaOutlineSoft,
                ),
              ),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppStyle.s5,
                vertical: AppDimensions.spacingSnug,
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: AppStyle.s4, top: AppStyle.s2),
            child: Text(
              widget.errorText!,
              style: context.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
          ),
      ],
    );
  }
}
