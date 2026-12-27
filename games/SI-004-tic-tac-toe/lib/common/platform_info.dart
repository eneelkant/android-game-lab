import 'package:flutter/foundation.dart';

/// Web-safe stand-in for `dart:io` Platform checks.
///
/// `dart:io` Platform throws on Flutter web (`Platform._operatingSystem`),
/// so UI and ad config must go through this helper instead.
class PlatformInfo {
  PlatformInfo._();

  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
}
