import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:keysi_notes/core/style/app_style.dart';

class ScrollableStatePlaceholder extends StatelessWidget {
  final Widget child;

  const ScrollableStatePlaceholder({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double minHeight = math.max(
          0,
          constraints.maxHeight - AppStyle.s12,
        );

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: <Widget>[SizedBox(height: minHeight, child: child)],
        );
      },
    );
  }
}
