import '../../models/defs.dart';
import '../../models/player_save_state.dart';
import '../../models/queue_item.dart';
import '../../models/resource_type.dart';

/// Tek bir saniyelik simülasyon adımı: üretim + geri sayım + tamamlama.
/// `GameClockNotifier` her tikte çağırır; offline progress aynı mantığı
/// döngüyle (veya toplu) işler. Saf fonksiyon — state'i yerinde mutasyonla işler,
/// tamamlanan işlerin rozetini döndürür.
class GameEngine {
  GameEngine(this.balance);

  final BalanceData balance;

  /// Bir saniye ilerlet. Dönen [GameTickResult] tamamlanan işleri bildirir.
  GameTickResult tick(PlayerSaveState s) {
    var finishedBuilds = 0;
    var finishedTrains = 0;
    var finishedResearch = 0;
    var finishedExpeditions = 0;

    _produce(s);
    _countdown(s.constructionQueue, () => finishedBuilds++);
    _countdown(s.trainingQueue, () => finishedTrains++);
    _countdown(s.researchQueue, () => finishedResearch++);
    _countdown(s.expeditionQueue, () => finishedExpeditions++);

    s.elapsedGameSec++;
    final total = finishedBuilds + finishedTrains + finishedResearch +
        finishedExpeditions;
    if (total > 0) {
      s.notificationBadge += total;
    }
    return GameTickResult(
      finishedBuilds: finishedBuilds,
      finishedTrains: finishedTrains,
      finishedResearch: finishedResearch,
      finishedExpeditions: finishedExpeditions,
    );
  }

  /// Karargâh seviyesi (bina yoksa 1).
  int hqLevel(PlayerSaveState s) => s.buildings['karargah']?.level ?? 1;

  /// Bina + birim güçlerinin toplamı.
  int totalPower(PlayerSaveState s) {
    var p = 0;
    for (final b in s.buildings.values) {
      p += (balance.buildings[b.buildingId]?.powerPerLevel ?? 0) * b.level;
    }
    for (final e in s.troopCounts.entries) {
      p += (balance.units[e.key]?.power ?? 0) * e.value;
    }
    return p;
  }

  /// Ordu büyüklüğü (tüm birlik adetleri toplamı).
  int troopCount(PlayerSaveState s) =>
      s.troopCounts.values.fold(0, (a, v) => a + v);

  /// Birlik kapasitesi: asker yatıran binaların toplamı.
  int troopCap(PlayerSaveState s) {
    var cap = 0;
    for (final b in s.buildings.values) {
      final per = balance.buildings[b.buildingId]?.troopCapPerLevel;
      if (per == null) continue;
      cap += per * b.level;
    }
    return cap;
  }

  /// Binalardan gelen saatlik üretim (araştırma bonusu hariç).
  Map<ResourceType, double> hourlyProduction(PlayerSaveState s) {
    final out = <ResourceType, double>{
      for (final t in ResourceType.values) t: 0.0,
    };
    for (final b in s.buildings.values) {
      if (b.level <= 0) continue;
      final def = balance.buildings[b.buildingId];
      if (def == null) continue;
      for (final e in def.productionPerLevel.entries) {
        out[e.key] = out[e.key]! + e.value * b.level;
      }
    }
    return out;
  }

  /// Oyuncunun elindeki bölge sayısı.
  int ownedRegions(PlayerSaveState s) =>
      s.regions.where((r) => r.owner == 'player').length;

  void _produce(PlayerSaveState s) {
    // Bina başına saatlik üretim, saniyeye bölünür; depo kapasitesi aşılmaz.
    final hourly = <ResourceType, double>{
      for (final t in ResourceType.values) t: 0.0,
    };
    for (final b in s.buildings.values) {
      if (b.level <= 0) continue;
      final def = balance.buildings[b.buildingId];
      if (def == null) continue;
      for (final entry in def.productionPerLevel.entries) {
        hourly[entry.key] = hourly[entry.key]! + entry.value * b.level;
      }
    }

    final researchBonus = _productionBonus(s);
    for (final entry in hourly.entries) {
      if (entry.value <= 0) continue;
      var gain = entry.value * researchBonus[entry.key]! / 3600.0;
      final cap = _effectiveCap(s, entry.key);
      final room = cap - s.stocks[entry.key]!;
      if (room <= 0) continue;
      if (gain > room) gain = room;
      s.stocks[entry.key] = s.stocks[entry.key]! + gain;
    }
  }

  Map<ResourceType, double> _productionBonus(PlayerSaveState s) {
    final out = <ResourceType, double>{
      for (final t in ResourceType.values) t: 1.0,
    };
    for (final id in s.completedResearch) {
      final def = balance.researches[id];
      if (def == null) continue;
      final eff = def.effect;
      if (eff['type'] == 'production_percent') {
        final res = ResourceTypeX.fromKey(eff['resource'] as String);
        out[res] = out[res]! + (eff['value'] as num).toDouble() / 100.0;
      }
    }
    return out;
  }

  double _effectiveCap(PlayerSaveState s, ResourceType res) {
    var cap = s.baseCaps[res]!;
    for (final b in s.buildings.values) {
      final def = balance.buildings[b.buildingId];
      if (def == null) continue;
      for (final res in ResourceType.values) {
        cap += def.storagePerLevel[res]! * b.level;
      }
    }
    // Araştırma %'si kapasiteyi de artırır.
    for (final id in s.completedResearch) {
      final eff = balance.researches[id]?.effect;
      if (eff != null && eff['type'] == 'storage_percent') {
        cap *= 1 + (eff['value'] as num).toDouble() / 100.0;
      }
    }
    return cap;
  }

  void _countdown(List<QueueItem> list, void Function() onDone) {
    for (var i = list.length - 1; i >= 0; i--) {
      final item = list[i];
      list[i] = item.copyWith(remainingSec: item.remainingSec - 1);
      if (list[i].isDone) {
        list.removeAt(i);
        onDone();
      }
    }
  }

  /// Toplam saniye sayısı kadar toplu ilerleme (offline progress).
  /// Uygulama gerçekten araya girdiyse kullanılır; hızı sabit tutmak için
  /// döngü sınırlıdır (aşırı uzun yokluklarda 24 saatlik tavan).
  GameTickResult advanceBy(PlayerSaveState s, int seconds) {
    var builds = 0, trains = 0, research = 0, expeditions = 0;
    final capped = seconds.clamp(0, 86400 * 30);
    for (var i = 0; i < capped; i++) {
      final r = tick(s);
      builds += r.finishedBuilds;
      trains += r.finishedTrains;
      research += r.finishedResearch;
      expeditions += r.finishedExpeditions;
    }
    return GameTickResult(
      finishedBuilds: builds,
      finishedTrains: trains,
      finishedResearch: research,
      finishedExpeditions: expeditions,
    );
  }
}

class GameTickResult {
  final int finishedBuilds;
  final int finishedTrains;
  final int finishedResearch;
  final int finishedExpeditions;

  const GameTickResult({
    required this.finishedBuilds,
    required this.finishedTrains,
    required this.finishedResearch,
    required this.finishedExpeditions,
  });

  bool get any => finishedBuilds + finishedTrains + finishedResearch +
          finishedExpeditions >
      0;
}
