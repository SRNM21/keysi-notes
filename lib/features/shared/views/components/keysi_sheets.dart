import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/core/utils/keysi_dialog.dart';

class KeysiSheet extends StatelessWidget {
  final Widget? header;
  final Widget child;
  final Widget? footer;
  final bool scrollable;
  final bool avoidKeyboard;
  final double? heightFraction;
  final double? maxHeightFraction;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  const KeysiSheet({
    super.key,
    this.header,
    required this.child,
    this.footer,
    this.scrollable = true,
    this.avoidKeyboard = true,
    this.heightFraction,
    this.maxHeightFraction,
    this.maxWidth,
    this.padding,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isScrollControlled = true,
    bool isDismissible = true,
    Color? backgroundColor,
    Color? borderColor,
  }) {
    return KeysiDialog.showModalSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double bottomInset = avoidKeyboard
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0;
    final EdgeInsetsGeometry resolvedPadding =
        padding ??
        EdgeInsets.fromLTRB(
          AppStyle.s5,
          0,
          AppStyle.s5,
          bottomInset + AppStyle.s5,
        );

    Widget body;
    if (scrollable && header == null && footer == null) {
      body = SingleChildScrollView(padding: resolvedPadding, child: child);
    } else if (scrollable) {
      body = Padding(
        padding: resolvedPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ?header,
            Flexible(child: SingleChildScrollView(child: child)),
            ?footer,
          ],
        ),
      );
    } else {
      body = Padding(
        padding: resolvedPadding,
        child: Column(
          mainAxisSize: heightFraction != null
              ? MainAxisSize.max
              : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[?header, child, ?footer],
        ),
      );
    }

    if (maxWidth != null) {
      body = Center(
        heightFactor: heightFraction != null ? null : 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth!),
          child: body,
        ),
      );
    }

    if (heightFraction != null) {
      body = SizedBox(height: screenHeight * heightFraction!, child: body);
    } else if (maxHeightFraction != null) {
      body = ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: screenHeight * maxHeightFraction!,
        ),
        child: body,
      );
    }

    return SafeArea(top: false, child: body);
  }
}

class KeysiSheetSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  const KeysiSheetSurface({
    super.key,
    required this.child,
    this.margin,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final BorderSide borderSide = BorderSide(
      color: colors.outline.withValues(alpha: AppDimensions.alphaOutlineDialog),
      width: AppDimensions.borderWidthDefault,
    );

    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppStyle.bottomSheetTopRadius,
        border: Border(top: borderSide, left: borderSide, right: borderSide),
      ),
      child: child,
    );
  }
}
