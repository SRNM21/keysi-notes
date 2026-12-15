import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavigationUtils {
  const NavigationUtils._();

  static void pop<T>(BuildContext context, [T? result]) {
    if (GoRouter.maybeOf(context) != null) {
      context.pop<T>(result);
    } else {
      Navigator.of(context).pop<T>(result);
    }
  }

  static Future<T?> pushOrMaterial<T>(
    BuildContext context, {
    required String route,
    required WidgetBuilder fallbackBuilder,
  }) {
    if (GoRouter.maybeOf(context) != null) {
      return context.push<T>(route);
    }

    return Navigator.of(
      context,
    ).push<T>(MaterialPageRoute<T>(builder: fallbackBuilder));
  }

  static void popOrGo(BuildContext context, {required String fallbackRoute}) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      return;
    }

    final GoRouter? router = GoRouter.maybeOf(context);
    router?.go(fallbackRoute);
  }
}
