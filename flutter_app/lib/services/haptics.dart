import 'dart:async';

import 'package:flutter/services.dart';

/// Getaran ringan sebagai umpan balik (bisa dimatikan di Pengaturan).
class Haptics {
  Haptics._();

  static bool enabled = true;

  static void tap() {
    if (enabled) unawaited(HapticFeedback.selectionClick());
  }

  static void soft() {
    if (enabled) unawaited(HapticFeedback.lightImpact());
  }

  static void success() {
    if (!enabled) return;
    unawaited(HapticFeedback.mediumImpact());
    Timer(const Duration(milliseconds: 120), () => unawaited(HapticFeedback.lightImpact()));
  }
}
