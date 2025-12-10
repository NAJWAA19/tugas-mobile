// lib/services/notification_service.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static const _keyNotifyEnabled = 'notify_enabled';
  static const _keyNotifyHour = 'notify_hour';
  static const _keyNotifyMinute = 'notify_minute';

  final SharedPreferences prefs;
  Timer? _timer;
  VoidCallback? onNotify; // callback untuk men-trigger UI (SnackBar)

  NotificationService(this.prefs);

  bool get isEnabled => prefs.getBool(_keyNotifyEnabled) ?? false;

  TimeOfDay? get scheduledTime {
    final h = prefs.getInt(_keyNotifyHour);
    final m = prefs.getInt(_keyNotifyMinute);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  Future<void> setSchedule({required bool enabled, TimeOfDay? time}) async {
    await prefs.setBool(_keyNotifyEnabled, enabled);
    if (time != null) {
      await prefs.setInt(_keyNotifyHour, time.hour);
      await prefs.setInt(_keyNotifyMinute, time.minute);
    }
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (!isEnabled) return;
    final t = scheduledTime;
    if (t == null) return;

    final now = DateTime.now();
    DateTime next = DateTime(now.year, now.month, now.day, t.hour, t.minute);
    if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
      next = next.add(const Duration(days: 1));
    }
    final diff = next.difference(now);
    _timer = Timer(diff, () {
      // trigger callback
      onNotify?.call();
      // schedule next (daily)
      _restartTimer();
    });
  }

  void start(VoidCallback notifyCallback) {
    onNotify = notifyCallback;
    _restartTimer();
  }

  void stop() {
    _timer?.cancel();
    onNotify = null;
  }
}
