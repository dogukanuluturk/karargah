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

    // Pasif saniyelik kaynak üretimi kapatıldı (Faz 1).
    finishedBuilds += _countdownBuilds(s, s.constructionQueue);
    finishedTrains += _countdownTrains(s, s.trainingQueue);
    _countdown(s.researchQueue, () => finishedResearch++);
    finishedExpeditions += _countdownExpeditions(s, s.expeditionQueue);

    s.elapsedGameSec++;
    final total =
        finishedBuilds +
        finishedTrains +
        finishedResearch +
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

  /// Bölgenin henüz oyuncu kontrolünde olmadığını döner (kilitli veya düşman).
  bool isRegionLocked(PlayerSaveState s, String regionId) {
    for (final r in s.regions) {
      if (r.regionId == regionId && r.owner != 'player') return true;
    }
    return false;
  }

  /// Bir bölgeyi devralır: kilit/karşı taraf kontrolleri kaldırır.
  /// Sefer tamamlandığında (hedef bölge tanımıyla) çağrılır.
  bool captureRegion(PlayerSaveState s, String regionId) {
    for (final r in s.regions) {
      if (r.regionId != regionId) continue;
      if (r.owner == 'player') return false;
      r.owner = 'player';
      s.notifications.add('Bölge fethedildi: $regionId');
      return true;
    }
    return false;
  }

  /// İnşaat kuyruğunu ilerletir; tamamlanan işlerde binayı oluşturur veya
  /// seviyesini 1 artırır (status = idle) ve gerçek adla bildirim yazar.
  int _countdownBuilds(PlayerSaveState s, List<QueueItem> list) {
    var done = 0;
    for (var i = list.length - 1; i >= 0; i--) {
      final item = list[i];
      list[i] = item.copyWith(remainingSec: item.remainingSec - 1);
      if (list[i].isDone) {
        list.removeAt(i);
        final b = s.buildings.putIfAbsent(
          item.refId,
          () => OwnedBuilding(buildingId: item.refId, level: 0),
        );
        b.level++;
        b.status = BuildingStatus.idle;
        final name = balance.buildings[item.refId]?.name ?? item.refId;
        s.notifications.add('İnşaat tamamlandı: $name Sv. ${b.level}');
        done++;
      }
    }
    return done;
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

  /// Eğitim kuyruğunu ilerletir; tamamlanan birimleri state.troopCounts'a ekler.
  int _countdownTrains(PlayerSaveState s, List<QueueItem> list) {
    var done = 0;
    for (var i = list.length - 1; i >= 0; i--) {
      final item = list[i];
      list[i] = item.copyWith(remainingSec: item.remainingSec - 1);
      if (list[i].isDone) {
        list.removeAt(i);
        s.troopCounts[item.refId] = (s.troopCounts[item.refId] ?? 0) + item.amount;
        final unitName = balance.units[item.refId]?.name ?? item.refId;
        s.notifications.add('Eğitim tamamlandı: ${item.amount} $unitName.');
        done++;
      }
    }
    return done;
  }

  /// Sefer kuyruğunu ilerletir; tamamlanan seferlerde askerleri geri döndürür,
  /// yağma (raid) için yiyecek ödülü verir ve bildirim rozetini artırır.
  int _countdownExpeditions(PlayerSaveState s, List<QueueItem> list) {
    var done = 0;
    for (var i = list.length - 1; i >= 0; i--) {
      final item = list[i];
      list[i] = item.copyWith(remainingSec: item.remainingSec - 1);
      if (list[i].isDone) {
        list.removeAt(i);
        // Askerleri geri döndür.
        s.troopCounts[item.refId] =
            (s.troopCounts[item.refId] ?? 0) + item.amount;
        // Sefer hedefi bir bölgeyse, tamamlanınca o bölgeyi fethedir.
        final target = item.targetRegionId;
        if (item.phase != 'return' && target != null) {
          captureRegion(s, target);
        }
        // Yağma seferinde yiyecek ödülü.
        if (item.phase == 'raid') {
          final reward = item.amount * 50.0;
          s.stocks[ResourceType.food] =
              (s.stocks[ResourceType.food] ?? 0) + reward;
          final cap = s.baseCaps[ResourceType.food] ?? 0;
          if (cap > 0 && s.stocks[ResourceType.food]! > cap) {
            s.stocks[ResourceType.food] = cap.toDouble();
          }
          s.notifications.add(
              'Sefer tamamlandı: $reward yiyecek kazanıldı, ${item.amount} asker döndü.');
        } else {
          s.notifications.add('Sefer tamamlandı: ${item.amount} asker döndü.');
        }
        done++;
      }
    }
    return done;
  }

  /// Toplam saniye sayısı kadar toplu ilerleme (offline progress).
  /// Uygulama gerçekten araya girdiyse kullanılır; hızı sabit tutmak için
  /// döngü sınırlıdır (aşırı uzun yokluklarda 24 saatlik tavan).
  GameTickResult advanceBy(PlayerSaveState s, int seconds) {
    var builds = 0, trains = 0, research = 0, expeditions = 0;
    final capped = seconds.clamp(0, 86400);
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

  bool get any =>
      finishedBuilds + finishedTrains + finishedResearch + finishedExpeditions >
      0;
}
