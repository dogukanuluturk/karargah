import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/engine/ai_simulation.dart';
import '../core/engine/game_engine.dart';
import '../models/player_save_state.dart';
import 'game_clock_state.dart';
import 'game_providers.dart';
import 'game_state_provider.dart';

/// Gerçek zamanlı oyun saati. Riverpod 3 Notifier kullanır.
class GameClockNotifier extends Notifier<GameClockState> {
  PlayerSaveState? _save;
  GameEngine? _engine;
  AiSimulation? _ai;
  Timer? _timer;
  Timer? _saveDebounce;
  int _lastDay = -1;

  @override
  GameClockState build() {
    _timer?.cancel();
    _saveDebounce?.cancel();

    final save = ref.watch(gameStateProvider).value;
    final balance = ref.watch(balanceProvider).value;
    if (save == null || balance == null) {
      return GameClockState.initial();
    }

    _save = save;
    _engine = GameEngine(balance);
    _ai = AiSimulation(balance);

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    ref.onDispose(() {
      _timer?.cancel();
      _saveDebounce?.cancel();
    });
    return GameClockState.initial().copyWith(
      day: save.elapsedGameSec ~/ 86400 + 1,
      clockLabel: clockLabel,
    );
  }

  String get clockLabel {
    final save = _save;
    if (save == null) return 'GÜN 1 • 00:00:00';
    final d = save.elapsedGameSec ~/ 86400 + 1;
    final rem = save.elapsedGameSec % 86400;
    final h = rem ~/ 3600;
    final m = (rem % 3600) ~/ 60;
    final s = rem % 60;
    return 'GÜN $d • ${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _tick() {
    final save = _save;
    final engine = _engine;
    if (save == null || engine == null) return;

    final result = engine.tick(save);
    if (result.any) {
      state = state.copyWith(
        notificationBadge: save.notificationBadge,
        lastCompletedLabel: _describe(result),
      );
    }
    _maybeAiStep();
    _scheduleSave();
    state = state.copyWith(
      clockLabel: clockLabel,
      day: save.elapsedGameSec ~/ 86400 + 1,
    );
  }

  void _maybeAiStep() {
    final save = _save;
    final ai = _ai;
    if (save == null || ai == null) return;

    final day = save.elapsedGameSec ~/ 86400;
    if (day != _lastDay) {
      _lastDay = day;
      ai.advanceDay(save, day);
    }
  }

  String _describe(dynamic r) => switch (r) {
        _ when r.finishedBuilds > 0 => 'İnşaat tamamlandı!',
        _ when r.finishedTrains > 0 => 'Eğitim tamamlandı!',
        _ when r.finishedResearch > 0 => 'Araştırma tamamlandı!',
        _ when r.finishedExpeditions > 0 => 'Sefer döndü!',
        _ => '',
      };

  void _scheduleSave() {
    final save = _save;
    if (save == null) return;

    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(seconds: 3), () async {
      save.lastSavedAtMs = DateTime.now().millisecondsSinceEpoch;
      await ref.read(gameRepositoryProvider).saveSave(save);
    });
  }
}

final gameClockProvider = NotifierProvider<GameClockNotifier, GameClockState>(
  GameClockNotifier.new,
);
