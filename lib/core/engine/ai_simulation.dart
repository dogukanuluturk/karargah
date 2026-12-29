import 'dart:math';

import '../../models/defs.dart';
import '../../models/player_save_state.dart';

/// Rakip devletler ve ittifak üyeleri.
class AiSimulation {
  AiSimulation(this.balance, {Random? rng}) : _rng = rng ?? Random();

  final BalanceData balance;
  final Random _rng;

  static const rivalStates = ['kizil_sancak'];
  static const allyMembers = [
    'Arslan Bey',
    'Selin Hatun',
    'Kutay Han',
    'Ece Kaya',
  ];

  /// Oyun günü bazlı hafif adım. `elapsedGameSec / 60` = gün indeksi (1 gün = 1 dk).
  /// Her gün 1 kez çağrılır (GameClockNotifier gün sınırını izler).
  void advanceDay(PlayerSaveState s, int dayIndex) {
    _strengthenRivals(s);
    if (dayIndex > 0 && dayIndex % 3 == 0) {
      _raid(s, dayIndex);
    }
    if (dayIndex > 0 && dayIndex % 4 == 0) {
      _allyReaction(s, dayIndex);
    }
  }

  void _strengthenRivals(PlayerSaveState s) {
    // Kızıl Sancak bölgeleri her gün hafif güçlenir (oyuncuya baskı).
    for (final r in s.regions) {
      if (r.owner == 'kizil_sancak') {
        r.power += (r.power * 0.004).ceil();
      }
    }
  }

  void _raid(PlayerSaveState s, int dayIndex) {
    final hostile = s.regions.where((r) => r.owner == 'kizil_sancak').toList();
    if (hostile.isEmpty) return;
    final source = hostile[_rng.nextInt(hostile.length)];

    final playerRegions = s.regions.where((r) => r.owner == 'player').toList();
    if (playerRegions.isEmpty) return;
    final target = playerRegions[_rng.nextInt(playerRegions.length)];

    // Zayıf bölgeleri nadiren baskınlar; güç farkına göre hasar.
    final dmg = max(0, (source.power * 0.02).floor() - target.power ~/ 20);
    if (dmg > 0) {
      target.power = max(10, target.power - dmg);
      s.allianceChat.add(ChatMessage(
        sender: 'İstihbarat',
        text:
            'Kızıl Sancak Devleti, ${balance.regions[target.regionId]?.name ?? target.regionId} '
            'bölgesine baskın düzenledi! Güç $dmg düştü.',
        dayTick: dayIndex,
      ));
    }
  }

  void _allyReaction(PlayerSaveState s, int dayIndex) {
    final member = allyMembers[_rng.nextInt(allyMembers.length)];
    final texts = [
      'Sınırda hareketlenme var, gözümüz üstlerinde.',
      'Yeni sefer için erzak topluyorum.',
      'Şu demir sevkiyatı gecikmesin, lütfen.',
      'Pazar yerinde fiyatlar yükseldi, haberin olsun.',
    ];
    s.allianceChat.add(ChatMessage(
      sender: member,
      text: texts[_rng.nextInt(texts.length)],
      dayTick: dayIndex,
    ));
  }
}
