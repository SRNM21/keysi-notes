import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/keysi_buttons.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class KeysiTextField extends StatelessWidget {
  final Key? fieldKey;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? errorText;
  final int? maxLength;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;
  final TextInputAction? textInputAction;
  final bool isDense;
  final bool surfaceFill;
  final EdgeInsetsGeometry? contentPadding;
  final BorderRadius? borderRadius;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const KeysiTextField({
    super.key,
    this.fieldKey,
    this.controller,
    this.focusNode,
    this.hintText,
    this.errorText,
    this.maxLength,
    this.keyboardType,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.textInputAction,
    this.isDense = false,
    this.surfaceFill = false,
    this.contentPadding,
    this.borderRadius,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final OutlineInputBorder? customDefaultBorder = borderRadius == null
        ? null
        : AppStyle.outlineInputBorder(
            colors.outline,
            borderRadius: borderRadius,
          );
    final OutlineInputBorder? customFocusedBorder = borderRadius == null
        ? null
        : AppStyle.outlineInputBorder(
            colors.secondary,
            borderRadius: borderRadius,
            width: AppDimensions.borderWidthFocused,
          );
    final OutlineInputBorder? customErrorBorder = borderRadius == null
        ? null
        : AppStyle.outlineInputBorder(colors.error, borderRadius: borderRadius);
    final OutlineInputBorder? customFocusedErrorBorder = borderRadius == null
        ? null
        : AppStyle.outlineInputBorder(
            colors.error,
            borderRadius: borderRadius,
            width: AppDimensions.borderWidthFocused,
          );

    return TextField(
      key: fieldKey,
      controller: controller,
      focusNode: focusNode,
      maxLength: maxLength,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textAlign: textAlign,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        errorText: errorText,
        isDense: isDense,
        fillColor: surfaceFill ? colors.surface : colors.surfaceContainerLow,
        contentPadding: contentPadding,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        border: customDefaultBorder,
        enabledBorder: customDefaultBorder,
        focusedBorder: customFocusedBorder,
        errorBorder: customErrorBorder,
        focusedErrorBorder: customFocusedErrorBorder,
      ),
    );
  }
}

class KeysiSearchField extends StatefulWidget {
  final Key? fieldKey;
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final bool surfaceFill;
  final bool isPill;

  const KeysiSearchField({
    super.key,
    this.fieldKey,
    this.controller,
    required this.hintText,
    required this.onChanged,
    this.onClear,
    this.surfaceFill = false,
    this.isPill = true,
  });

  @override
  State<KeysiSearchField> createState() => _KeysiSearchFieldState();
}

class _KeysiSearchFieldState extends State<KeysiSearchField> {
  TextEditingController? _internalController;
  bool _hasText = false;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    _hasText = _effectiveController.text.isNotEmpty;
  }

  @override
  void didUpdateWidget(covariant KeysiSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (widget.controller == null) {
        _internalController ??= TextEditingController();
      } else {
        _internalController?.dispose();
        _internalController = null;
      }
      _hasText = _effectiveController.text.isNotEmpty;
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  void _clear() {
    _effectiveController.clear();
    if (_hasText) {
      setState(() => _hasText = false);
    }
    widget.onChanged('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final BorderRadius borderRadius = widget.isPill
        ? AppStyle.borderRadiusPill
        : AppStyle.borderRadiusXL;
    final OutlineInputBorder defaultBorder = AppStyle.outlineInputBorder(
      colors.outline.withValues(alpha: AppDimensions.alphaOutlineStrong),
      borderRadius: borderRadius,
    );

    return TapRegion(
      onTapOutside: (_) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: TextField(
        key: widget.fieldKey,
        controller: _effectiveController,
        textInputAction: TextInputAction.search,
        onChanged: (String value) {
          final bool nextHasText = value.isNotEmpty;
          if (nextHasText != _hasText) {
            setState(() => _hasText = nextHasText);
          }
          widget.onChanged(value);
        },
        decoration: InputDecoration(
          hintText: widget.hintText,
          fillColor: widget.surfaceFill
              ? colors.surface
              : colors.surfaceContainerLow,
          prefixIcon: Icon(
            LucideIcons.search600,
            size: AppStyle.iconSizeSM,
            color: colors.secondary,
          ),
          suffixIcon: _hasText
              ? KeysiIconButton(
                  tooltip: AppStrings.clearSearchTooltip,
                  icon: LucideIcons.x600,
                  variant: KButtonVariant.ghost,
                  shape: KIconButtonShape.circle,
                  size: KButtonSize.extraSmall,
                  onPressed: _clear,
                )
              : null,
          border: defaultBorder,
          enabledBorder: defaultBorder,
          focusedBorder: AppStyle.outlineInputBorder(
            colors.secondary,
            borderRadius: borderRadius,
            width: AppDimensions.borderWidthFocused,
          ),
        ),
      ),
    );
  }
}
