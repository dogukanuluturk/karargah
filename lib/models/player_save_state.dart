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
  String owner; // 'player' | 'neutral' | 'kizil_sancak' | 'locked'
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

/// Oyun odak türü — başlangıç bonusu belirler.
enum FocusType { tarim, ithalatihracat, dengeli }

extension FocusTypeX on FocusType {
  String get labelTr => switch (this) {
        FocusType.tarim => 'Tarım Odaklı',
        FocusType.ithalatihracat => 'İthalat / İhracat',
        FocusType.dengeli => 'Dengeli',
      };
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

  /// Gerçek bildirim metinleri listesi (tamamlanan işler).
  final List<String> notifications;

  /// Oyun içi saat: 0 = GÜN 1 00:00:00.
  int elapsedGameSec;

  /// Uygulamanın son kaydedildiği gerçek zaman (ms epoch).
  int lastSavedAtMs;

  /// Oyun kurulumu: devlet adı ve odak seçimi.
  String stateName;
  FocusType focusType;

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
    this.notifications = const [],
    required this.elapsedGameSec,
    required this.lastSavedAtMs,
    required this.stateName,
    required this.focusType,
  });

  /// Odak bonusu ile taze başlangıç (GÜN 1). stateName boşsa 'Kültâc Devleti'.
  factory PlayerSaveState.fresh({
    required int nowMs,
    String? stateName,
    FocusType focusType = FocusType.dengeli,
  }) {
    final base = focusType == FocusType.tarim;
    final trade = focusType == FocusType.ithalatihracat;
    final stocks = <ResourceType, double>{
      ResourceType.food: _defaultStocks[ResourceType.food]!,
      ResourceType.wood: base ? (_defaultStocks[ResourceType.wood]! * 1.5) : _defaultStocks[ResourceType.wood]!,
      ResourceType.stone: base ? (_defaultStocks[ResourceType.stone]! * 1.5) : _defaultStocks[ResourceType.stone]!,
      ResourceType.iron: _defaultStocks[ResourceType.iron]!,
      ResourceType.gold: trade ? (_defaultStocks[ResourceType.gold]! * 1.5) : _defaultStocks[ResourceType.gold]!,
    };
    return PlayerSaveState(
      schemaVersion: 1,
      stocks: stocks,
      baseCaps: _defaultCaps,
      buildings: {
        'karargah': OwnedBuilding(buildingId: 'karargah', level: 1),
        'tarla': OwnedBuilding(buildingId: 'tarla', level: 1),
        'kereste_atolyesi':
            OwnedBuilding(buildingId: 'kereste_atolyesi', level: 1),
        'kisla': OwnedBuilding(buildingId: 'kisla', level: 1),
      },
      constructionQueue: [],
      trainingQueue: [],
      researchQueue: [],
      expeditionQueue: [],
      troopCounts: {'asker': 10},
      completedResearch: {},
      regions: [],
      allianceChat: [],
      notificationBadge: 0,
      notifications: [],
      elapsedGameSec: 0,
      lastSavedAtMs: nowMs,
      stateName: (stateName ?? 'Kültâc Devleti').trim().isEmpty ? 'Kültâc Devleti' : stateName!,
      focusType: focusType,
    );
  }

  static const Map<ResourceType, double> _defaultStocks = {
    ResourceType.food: 3000,
    ResourceType.wood: 2000,
    ResourceType.stone: 1500,
    ResourceType.iron: 500,
    ResourceType.gold: 1000,
  };

  static const Map<ResourceType, double> _defaultCaps = {
    ResourceType.food: 30000,
    ResourceType.wood: 25000,
    ResourceType.stone: 25000,
    ResourceType.iron: 10000,
    ResourceType.gold: 5000,
  };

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
        'notifications': notifications,
        'elapsedGameSec': elapsedGameSec,
        'lastSavedAtMs': lastSavedAtMs,
        'stateName': stateName,
        'focusType': focusType.name,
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
        notifications: ((j['notifications'] as List?) ?? []).cast<String>().toList(),
        elapsedGameSec: (j['elapsedGameSec'] as num?)?.toInt() ?? 0,
        lastSavedAtMs: (j['lastSavedAtMs'] as num?)?.toInt() ?? 0,
        stateName: j['stateName'] != null && (j['stateName'] as String).isNotEmpty
            ? j['stateName'] as String
            : 'Kültâc Devleti',
        focusType: FocusType.values.firstWhere(
          (e) => e.name == (j['focusType'] as String?),
          orElse: () => FocusType.dengeli,
        ),
      );

  static List<QueueItem> _qList(dynamic raw) => ((raw as List?) ?? [])
      .map((e) => QueueItem.fromJson((e as Map).cast<String, dynamic>()))
      .toList();
}
