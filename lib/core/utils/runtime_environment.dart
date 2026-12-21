import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:keysi_notes/core/config/security_config.dart';

class RuntimeEnvironment {
  const RuntimeEnvironment._();

  static bool get isTest =>
      !kIsWeb &&
      Platform.environment.containsKey(SecurityConfig.flutterTestEnvKey);
}
