import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter/foundation.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:stack_trace/stack_trace.dart';

class Logger {
  const Logger._();

  static void log(
    String message, {
    DateTime? time,
    int? sequenceNumber,
    int level = 0,
    String? name,
    Zone? zone,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode) {
      return;
    }

    dev.log(
      message,
      time: time,
      sequenceNumber: sequenceNumber,
      level: level,
      name: name ?? _trace(),
      zone: zone,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static String _trace() {
    final List<Frame> frames = Trace.current().frames;
    if (frames.isEmpty) {
      return AppStrings.appTitle;
    }

    final int index = frames.length > AppDimensions.loggerStackFrameIndex
        ? AppDimensions.loggerStackFrameIndex
        : frames.length - 1;
    final Frame frame = frames[index];
    return '${frame.member}:${frame.line}';
  }
}
