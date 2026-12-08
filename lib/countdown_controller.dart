import 'dart:async';

import 'package:flutter/foundation.dart';

/// Tracks a deadline, so delayed timer ticks do not extend the cooldown.
class CountdownController extends ChangeNotifier {
  CountdownController({
    required this.duration,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    if (duration.inMilliseconds <= 0) {
      throw ArgumentError.value(duration, 'duration', 'Must be positive');
    }
  }

  final Duration duration;
  final DateTime Function() _now;
  DateTime? _deadline;
  Timer? _timer;
  int _remainingSeconds = 0;

  int get remainingSeconds => _remainingSeconds;
  bool get canResend => _remainingSeconds == 0;

  void start() {
    _timer?.cancel();
    _deadline = _now().add(duration);
    refresh();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => refresh());
  }

  /// Call on app resume to immediately catch up with the real deadline.
  void refresh() {
    final milliseconds = _deadline?.difference(_now()).inMilliseconds ?? 0;
    final remaining = milliseconds <= 0 ? 0 : (milliseconds / 1000).ceil();
    if (remaining == 0) {
      _timer?.cancel();
      _timer = null;
    }
    if (_remainingSeconds != remaining) {
      _remainingSeconds = remaining;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
