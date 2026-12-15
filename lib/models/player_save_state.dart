import 'resource_type.dart';
import 'queue_item.dart';

/// Bina çalışma durumu.
enum BuildingStatus { idle, building, upgrading }

class OwnedBuilding {
  String buildingId;
  int level; // 0 = henüz ayakta yok, kuyrukta
  BuildingStatus status;

  OwnedBuilding({
    required this.buildingId,
    required this.level,
    this.status = BuildingStatus.idle,
  });

  Map<String, dynamic> toJson() =>
      {'id': buildingId, 'level': level, 'status': status.name};

  factory OwnedBuilding.fromJson(Map<String, dynamic> j) => OwnedBuilding(
        buildingId: j['id'] as String,
        level: (j['level'] as num).toInt(),
        status: BuildingStatus.values
            .firstWhere((e) => e.name == j['status'],
                orElse: () => BuildingStatus.idle),
      );
}

class RegionState {
  final String regionId;
  String owner; // 'player' | 'neutral' | 'kizil_sancak'
  int power; // AI simülasyonu ile değişebilir

  RegionState({
    required this.regionId,
    required this.owner,
    required this.power,
  });

  Map<String, dynamic> toJson() =>
      {'id': regionId, 'owner': owner, 'power': power};

  factory RegionState.fromJson(Map<String, dynamic> j) => RegionState(
        regionId: j['id'] as String,
        owner: j['owner'] as String,
        power: (j['power'] as num).toInt(),
      );
}

class ChatMessage {
  final String sender;
  final String text;
  final int dayTick; // oyun günü*tick indeksi

  const ChatMessage({
    required this.sender,
    required this.text,
    required this.dayTick,
  });

  Map<String, dynamic> toJson() =>
      {'sender': sender, 'text': text, 'dayTick': dayTick};

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        sender: j['sender'] as String,
        text: j['text'] as String,
        dayTick: (j['dayTick'] as num).toInt(),
      );
}

/// Kök kayıt durumu — tek JSON yığını. Hive 'save_box' anahtarı altında durur.
class PlayerSaveState {
  int schemaVersion;
  Map<ResourceType, double> stocks;
  Map<ResourceType, double> baseCaps;

  /// buildingId -> seviye (1-based, inşa edilmiş).
  final Map<String, OwnedBuilding> buildings;

  final List<QueueItem> constructionQueue;
  final List<QueueItem> trainingQueue;
  final List<QueueItem> researchQueue;
  final List<QueueItem> expeditionQueue;

  /// unitId -> adet.
  final Map<String, int> troopCounts;

  /// Tamamlanmış araştırma id'leri.
  final Set<String> completedResearch;

  final List<RegionState> regions;
  final List<ChatMessage> allianceChat;

  /// Bildirim rozetleri (tamamlanan iş sayısı vb.).
  int notificationBadge;

  /// Oyun içi saat: 0 = GÜN 1 00:00:00.
  int elapsedGameSec;

  /// Uygulamanın son kaydedildiği gerçek zaman (ms epoch).
  int lastSavedAtMs;

  /// Verilen kuyruk türü için kalan süreyi saniye cinsinden döner.
  /// Kuyruk boşsa null döner.
  int? getQueueRemainingSec(QueueKind kind) {
    switch (kind) {
      case QueueKind.construction:
        return constructionQueue.isEmpty ? null : constructionQueue.first.remainingSec;
      case QueueKind.training:
        return trainingQueue.isEmpty ? null : trainingQueue.first.remainingSec;
      case QueueKind.research:
        return researchQueue.isEmpty ? null : researchQueue.first.remainingSec;
      case QueueKind.expedition:
        return expeditionQueue.isEmpty ? null : expeditionQueue.first.remainingSec;
    }
  }

  PlayerSaveState({
    required this.schemaVersion,
    required this.stocks,
    required this.baseCaps,
    required this.buildings,
    required this.constructionQueue,
    required this.trainingQueue,
    required this.researchQueue,
    required this.expeditionQueue,
    required this.troopCounts,
    required this.completedResearch,
    required this.regions,
    required this.allianceChat,
    required this.notificationBadge,
    required this.elapsedGameSec,
    required this.lastSavedAtMs,
  });

  factory PlayerSaveState.fresh({required int nowMs}) => PlayerSaveState(
        schemaVersion: 1,
        stocks: {
          ResourceType.food: 5000,
          ResourceType.wood: 4000,
          ResourceType.stone: 3000,
          ResourceType.iron: 800,
          ResourceType.gold: 1500,
        },
        baseCaps: {
          ResourceType.food: 60000,
          ResourceType.wood: 50000,
          ResourceType.stone: 50000,
          ResourceType.iron: 20000,
          ResourceType.gold: 10000,
        },
        buildings: {
          'karargah': OwnedBuilding(buildingId: 'karargah', level: 1),
          'tarla': OwnedBuilding(buildingId: 'tarla', level: 2),
          'kereste_atolyesi':
              OwnedBuilding(buildingId: 'kereste_atolyesi', level: 1),
          'kisla': OwnedBuilding(buildingId: 'kisla', level: 1),
        },
        constructionQueue: [],
        trainingQueue: [],
        researchQueue: [],
        expeditionQueue: [],
        troopCounts: {'asker': 25},
        completedResearch: {},
        regions: [],
        allianceChat: [],
        notificationBadge: 0,
        elapsedGameSec: 146 * 86400 + 14 * 3600 + 32 * 60 + 8,
        lastSavedAtMs: nowMs,
      );

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'stocks': stocks.toJson(),
        'baseCaps': baseCaps.toJson(),
        'buildings': buildings.map((k, v) => MapEntry(k, v.toJson())),
        'constructionQueue': constructionQueue.map((e) => e.toJson()).toList(),
        'trainingQueue': trainingQueue.map((e) => e.toJson()).toList(),
        'researchQueue': researchQueue.map((e) => e.toJson()).toList(),
        'expeditionQueue': expeditionQueue.map((e) => e.toJson()).toList(),
        'troopCounts': troopCounts,
        'completedResearch': completedResearch.toList(),
        'regions': regions.map((e) => e.toJson()).toList(),
        'allianceChat': allianceChat.map((e) => e.toJson()).toList(),
        'notificationBadge': notificationBadge,
        'elapsedGameSec': elapsedGameSec,
        'lastSavedAtMs': lastSavedAtMs,
      };

  factory PlayerSaveState.fromJson(Map<String, dynamic> j) => PlayerSaveState(
        schemaVersion: (j['schemaVersion'] as num?)?.toInt() ?? 1,
        stocks: ResourceMapUtils.fromJson(
            (j['stocks'] as Map).cast<String, dynamic>()),
        baseCaps: ResourceMapUtils.fromJson(
            (j['baseCaps'] as Map).cast<String, dynamic>()),
        buildings: (j['buildings'] as Map? ?? {})
            .map((k, v) => MapEntry(
                k as String, OwnedBuilding.fromJson(v as Map<String, dynamic>))),
        constructionQueue: _qList(j['constructionQueue']),
        trainingQueue: _qList(j['trainingQueue']),
        researchQueue: _qList(j['researchQueue']),
        expeditionQueue: _qList(j['expeditionQueue']),
        troopCounts: (j['troopCounts'] as Map? ?? {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
        completedResearch:
            ((j['completedResearch'] as List?) ?? []).cast<String>().toSet(),
        regions: ((j['regions'] as List?) ?? [])
            .map((e) => RegionState.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        allianceChat: ((j['allianceChat'] as List?) ?? [])
            .map((e) => ChatMessage.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        notificationBadge: (j['notificationBadge'] as num?)?.toInt() ?? 0,
        elapsedGameSec: (j['elapsedGameSec'] as num?)?.toInt() ?? 0,
        lastSavedAtMs: (j['lastSavedAtMs'] as num?)?.toInt() ?? 0,
      );

  static List<QueueItem> _qList(dynamic raw) => ((raw as List?) ?? [])
      .map((e) => QueueItem.fromJson((e as Map).cast<String, dynamic>()))
      .toList();
}
