import 'package:flutter/foundation.dart';

/// Global reference-counted tracker for active cloud sync operations
/// (background auto-sync, manual backup, plan sync, cloud restore).
///
/// Any `DemoPage` header listens to [SyncActivity.instance] and shows a
/// spinning sync icon whenever [isSyncing] is `true`, hiding it automatically
/// once all in-flight sync operations finish.
class SyncActivity extends ValueNotifier<int> {
  SyncActivity._() : super(0);

  static final SyncActivity instance = SyncActivity._();

  bool get isSyncing => value > 0;

  void begin() {
    value = value + 1;
  }

  void end() {
    if (value > 0) value = value - 1;
  }

  /// Tracks an async sync [action], guaranteeing [end] runs even on error.
  Future<T> track<T>(Future<T> Function() action) async {
    begin();
    try {
      return await action();
    } finally {
      end();
    }
  }
}
