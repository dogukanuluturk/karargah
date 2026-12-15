import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/engine/game_engine.dart';
import '../models/defs.dart';
import '../models/player_save_state.dart';
import 'game_providers.dart';

/// Açılışta kaydı yükler, ilk kez ise taze başlangıç kurar,
/// bölge durumlarını seed'ler ve offline progress uygular.
class GameStateNotifier extends AsyncNotifier<PlayerSaveState> {
  late final GameEngine _engine;
  @override
  Future<PlayerSaveState> build() async {
    final repo = ref.read(gameRepositoryProvider);
    final balance = await ref.read(balanceProvider.future);

    _engine = GameEngine(balance);

    var save = await repo.loadSave();
    if (save == null) {
      save = PlayerSaveState.fresh(nowMs: DateTime.now().millisecondsSinceEpoch);
      _seedRegions(save, balance);
      await repo.saveSave(save);
    } else if (save.regions.isEmpty) {
      _seedRegions(save, balance);
      await repo.saveSave(save);
    }

    // Offline progress: geçen süre > 1 dk ise uygula ve özet modalı için işaretle.
    final now = DateTime.now().millisecondsSinceEpoch;
    final goneSec = ((now - save.lastSavedAtMs) / 1000).floor();
    if (goneSec > 60) {
      final result = _engine.advanceBy(save, goneSec);
      if (result.any) {
        save.notificationBadge +=
            result.finishedBuilds + result.finishedTrains +
                result.finishedResearch + result.finishedExpeditions;
      }
      offlineSummary = OfflineSummary(goneSec: goneSec, result: result);
    }
    save.lastSavedAtMs = now;
    await repo.saveSave(save);
    return save;
  }

  OfflineSummary? offlineSummary;

  void _seedRegions(PlayerSaveState save, BalanceData balance) {
    save.regions.clear();
    balance.regions.forEach((id, def) {
      save.regions.add(RegionState(
        regionId: id,
        owner: def.initialOwner,
        power: def.basePower,
      ));
    });
  }

  void clearOfflineSummary() => offlineSummary = null;
}

class OfflineSummary {
  final int goneSec;
  final GameTickResult result;

  const OfflineSummary({required this.goneSec, required this.result});
}

final gameStateProvider =
    AsyncNotifierProvider<GameStateNotifier, PlayerSaveState>(
        GameStateNotifier.new);
