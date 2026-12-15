import 'package:flutter/material.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class AppPageHeader extends StatelessWidget {
  final Widget? leading;
  final String? title;
  final Widget? titleWidget;
  final Widget? trailing;
  final Color? titleColor;
  final bool centerTitle;
  final EdgeInsetsGeometry? padding;

  const AppPageHeader({
    super.key,
    this.leading,
    this.title,
    this.titleWidget,
    this.trailing,
    this.titleColor,
    this.centerTitle = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final Widget resolvedTitle =
        titleWidget ??
        Text(
          title ?? '',
          textAlign: centerTitle ? TextAlign.center : TextAlign.start,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.titleLarge?.copyWith(
            color: titleColor ?? context.colors.primary,
          ),
        );

    final Widget row = Row(
      spacing: AppStyle.s3,
      children: <Widget>[
        ?leading,
        Expanded(child: Semantics(header: true, child: resolvedTitle)),
        ?trailing,
      ],
    );

    if (padding != null) {
      return Padding(padding: padding!, child: row);
    }

    return row;
  }
}
