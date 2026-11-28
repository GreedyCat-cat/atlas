import 'dart:async';

import 'package:flutter/services.dart';

enum AppLifecycleSignal { backgrounded, foregrounded }

/// 原生前后台事件（`atlas/lifecycle` 通道）。
///
/// 原生使用 `onStart` / `onStop`，因此系统权限弹窗不会被误判为切后台。
final class LifecycleBridge {
  LifecycleBridge({EventChannel? channel})
    : _channel = channel ?? const EventChannel('atlas/lifecycle');

  final EventChannel _channel;

  Stream<AppLifecycleSignal> get signals => _channel
      .receiveBroadcastStream()
      .map<AppLifecycleSignal?>((event) {
        return switch (event) {
          'backgrounded' => AppLifecycleSignal.backgrounded,
          'foregrounded' => AppLifecycleSignal.foregrounded,
          _ => null,
        };
      })
      .where((signal) => signal != null)
      .cast<AppLifecycleSignal>()
      .handleError((Object _) {});
}
