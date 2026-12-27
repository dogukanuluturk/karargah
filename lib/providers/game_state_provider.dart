import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/engine/game_engine.dart';
import '../models/defs.dart';
import '../models/player_save_state.dart';
import '../models/queue_item.dart';
import 'game_providers.dart';

/// Bölge durumlarını seed'ler (setup ekranı da kullanabilir).
void seedRegions(PlayerSaveState save, BalanceData balance) {
  save.regions.clear();
  balance.regions.forEach((id, def) {
    save.regions.add(RegionState(
      regionId: id,
      owner: def.initialOwner,
      power: def.basePower,
    ));
  });
}

class GameStateNotifier extends AsyncNotifier<PlayerSaveState> {
  late final GameEngine _engine;
  @override
  Future<PlayerSaveState> build() async {
    final repo = ref.read(gameRepositoryProvider);
    final balance = await ref.read(balanceProvider.future);
    _engine = GameEngine(balance);

    var save = await repo.loadSave();
    if (save == null) {
      // Kayıt yoksa taze başlangıç kurar.
      save = PlayerSaveState.fresh(
        nowMs: DateTime.now().millisecondsSinceEpoch,
      );
      seedRegions(save, balance);
      await repo.saveSave(save);
    } else if (save.regions.isEmpty) {
      seedRegions(save, balance);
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

  /// Bölge fetih: kilit/düşman kontrolünü kaldırır, save'ye yazar.
  Future<bool> captureRegion(String regionId) async {
    final save = state.value;
    if (save == null) return false;
    if (!_engine.captureRegion(save, regionId)) return false;
    await ref.read(gameRepositoryProvider).saveSave(save);
    state = AsyncData(save);
    return true;
  }

  /// Sefer kuyruğuna bir hedef bölgeye sefer ekler (kilitli bölge için de).
  /// Dönen hata sebebi, UI'a gösterilir; [ok] false ise [error] doludur.
  Future<(bool, String)> queueRegionCapture({
    required String regionId,
    required String unitId,
    required int amount,
  }) async {
    final save = state.value;
    if (save == null) return (false, 'Kayıt bulunamadı. Sayfayı yenile.');
    final balance = _engine.balance;
    final regionDef = balance.regions[regionId];
    if (regionDef == null) {
      return (false, 'Hedef bölge bulunamadı: $regionId');
    }

    // 1. Asker düşümü: yetersizse sefer başlatma.
    final available = save.troopCounts[unitId] ?? 0;
    if (available < amount) {
      return (false, '$amount birlik için yetersiz ordu. Mevcut: $available.');
    }
    if (amount <= 0) {
      return (false, 'Gönderilecek birlik sayısı geçersiz.');
    }

    final marchSec = regionDef.marchTimeSec;
    final now = DateTime.now().millisecondsSinceEpoch;

    // 2. Aynı bölgeye çifte fetih engeli (yürürlükteki seferler).
    for (final q in save.expeditionQueue) {
      if (q.targetRegionId == regionId && q.phase != 'return') {
        return (false, 'Bu bölgeye zaten aktif bir fetih seferi var. Sefer bitene kadar bekleyin.');
      }
    }

    final isRaid = regionDef.initialOwner != 'player' || _engine.isRegionLocked(save, regionId);
    final qi = QueueItem(
      id: 'exp_${now}_${regionId}_$unitId',
      kind: QueueKind.expedition,
      refId: unitId,
      amount: amount,
      remainingSec: marchSec,
      totalSec: marchSec,
      phase: isRaid ? 'raid' : 'attack',
      targetRegionId: regionId,
    );
    save.troopCounts[unitId] = available - amount;
    save.expeditionQueue.add(qi);
    save.lastSavedAtMs = now;
    await ref.read(gameRepositoryProvider).saveSave(save);
    state = AsyncData(save);
    return (true, '');
  }

  OfflineSummary? offlineSummary;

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
