import 'package:flutter/material.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/extensions/theme.dart';
import 'package:keysi_notes/core/utils/logger.dart';

class Messenger {
  const Messenger._();

  static final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static GlobalKey<ScaffoldMessengerState> get scaffoldMessengerKey =>
      _scaffoldMessengerKey;

  static void showSnackBar({
    required Widget content,
    bool isError = false,
    Duration? duration,
    bool clearCurrent = false,
  }) {
    final ScaffoldMessengerState? state = _scaffoldMessengerKey.currentState;
    if (state == null) return;

    final ColorScheme? colors = state.context.mounted
        ? state.context.colors
        : null;

    try {
      if (clearCurrent) {
        state.clearSnackBars();
      }
      state.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: duration ?? AppDimensions.defaultSnackBarDuration,
          backgroundColor: isError ? colors?.errorContainer : null,
          closeIconColor: isError ? colors?.onErrorContainer : null,
          content: DefaultTextStyle.merge(
            style: isError && colors != null
                ? TextStyle(color: colors.onErrorContainer)
                : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[content],
            ),
          ),
          showCloseIcon: true,
        ),
      );
    } catch (e) {
      Logger.log('Error showing snackbar: $e');
    }
  }
}
