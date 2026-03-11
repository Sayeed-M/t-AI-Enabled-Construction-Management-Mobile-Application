import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/worker_timer_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

final timerServiceProvider =
    StateNotifierProvider<TimerService, WorkerTimerModel?>((ref) {
  return TimerService(ref);
});

class TimerService extends StateNotifier<WorkerTimerModel?> {
  final Ref _ref;
  Timer? _ticker;

  TimerService(this._ref) : super(null) {
    _init();
  }

  Future<void> _init() async {
    final user = _ref.read(authProvider).value;
    if (user == null) return;

    final box = await Hive.openBox<WorkerTimerModel>('workerTimerBox');
    // Find active timer for this worker
    try {
      final activeTimer = box.values.firstWhere(
        (t) => t.workerId == user.id && t.isRunning,
      );
      state = activeTimer;
      _startTicker();
    } catch (_) {
      // No active timer
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state == null || !state!.isRunning) {
        timer.cancel();
        return;
      }

      final now = DateTime.now();
      // Calculate delta since last update
      final diff = now.difference(state!.lastUpdated).inSeconds;

      if (diff > 0) {
        final newState = state!.copyWith(
          durationSeconds: state!.durationSeconds + diff,
          lastUpdated: now,
        );
        state = newState;
        // Optimization: Don't write to Hive every second, maybe every minute or on pause
        // For precision in this demo, we write every 10s or 30s.
        if (state!.durationSeconds % 10 == 0) {
          _updateHive(newState);
        }
      }
    });
  }

  Future<void> _updateHive(WorkerTimerModel timer) async {
    final box = Hive.box<WorkerTimerModel>('workerTimerBox');
    // We used a String ID, but Hive might autofill int keys if we used add().
    // If we used add(), we don't know the key easily unless we stored it.
    // Assuming 'id' field is unique enough to find the key.
    final key = box.keys.firstWhere((k) {
      final val = box.get(k);
      return val?.id == timer.id;
    }, orElse: () => null);

    if (key != null) {
      await box.put(key, timer);
    }
  }

  Future<void> stopTimer() async {
    if (state == null) return;

    final newState = state!.copyWith(
      isRunning: false,
      endTime: DateTime.now(),
      lastUpdated: DateTime.now(),
    );

    await _updateHive(newState);
    state = null; // Clear UI timer
    _ticker?.cancel();

    // Here we should also update the Attendance Record with total hours
    // But we'll leave that for the Controller layer or do it here if simple.
  }
}
