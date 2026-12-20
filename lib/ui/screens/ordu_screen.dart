import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/engine/game_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../models/defs.dart';
import '../../models/player_save_state.dart';
import '../../models/queue_item.dart';
import '../../providers/game_providers.dart';
import '../../providers/game_state_provider.dart';
import '../widgets/info_dialog.dart';

class OrduScreen extends ConsumerStatefulWidget {
  const OrduScreen({super.key});

  @override
  ConsumerState<OrduScreen> createState() => _OrduScreenState();
}

class _OrduScreenState extends ConsumerState<OrduScreen> {
  String _formation = 'Dengeli';

  @override
  Widget build(BuildContext context) {
    final saveAsync = ref.watch(gameStateProvider);
    final balance = ref.watch(balanceProvider).value;
    final save = saveAsync.value;
    if (save == null || balance == null) {
      return const Scaffold(
        backgroundColor: AppTheme.canvas,
        body: Center(child: CircularProgressIndicator(color: AppTheme.gold)),
      );
    }
    final engine = GameEngine(balance);

    final hqLevel = engine.hqLevel(save);
    final armyPower = _armyPower(save, balance);
    final totalPower = engine.totalPower(save);
    final troopCount = engine.troopCount(save);
    final troopCap = engine.troopCap(save);

    // Birlik kartlar\u0131: state.troopCounts \u00fczerinden.
    final unitRows = <Widget>[];
    for (final id in balance.units.keys) {
      final count = save.troopCounts[id] ?? 0;
      if (count <= 0) continue;
      final u = balance.units[id]!;
      final power = u.power * count;
      final ratio = armyPower == 0 ? 0.0 : (power / armyPower).clamp(0.0, 1.0);
      final training = save.trainingQueue
          .where((q) => q.refId == id)
          .fold(0, (a, q) => a + q.amount);
      if (unitRows.isNotEmpty) unitRows.add(const SizedBox(height: 10));
      unitRows.add(_unitCard(
        u,
        count,
        power,
        ratio.toDouble(),
        training > 0 ? '$training birlik e\u011fitimde' : null,
      ));
    }
    if (unitRows.isEmpty) {
      unitRows.add(_unitCard(null, 0, 0, 0,
          '\u0130lk birli\u011fini e\u011fit \u2022 Kapasite $troopCap'));
    }

    // E\u011fitim kuyru\u011fu kartlar\u0131.
    final trainItems = <Widget>[];
    for (final q in save.trainingQueue) {
      final name = balance.units[q.refId]?.name ?? q.refId;
      final pct = (q.progress * 100).toStringAsFixed(0);
      trainItems.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: Text('$name \u2022 Sv. $hqLevel',
                  style: const TextStyle(
                      color: AppTheme.textTitle, fontSize: 13)),
            ),
            Text('%$pct  ${formatDuration(q.remainingSec)}',
                style:
                    const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: () => InfoDialog.show(
                context,
                title: '$name \u2022 H\u0131zland\u0131rma',
                status: '%$pct tamamland\u0131',
                description:
                    'E\u011fitimi h\u0131zland\u0131rmak i\u00e7in h\u0131zland\u0131rma kart\u0131 gerekir. '
                    'Envanterinde kullan\u0131labilir h\u0131zland\u0131rma yok.',
                details: {'\u0130lerleme': '%$pct', 'Kalan s\u00fcre': formatDuration(q.remainingSec)},
                actionLabel: 'Tamam',
              ),
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  foregroundColor: AppTheme.canvas,
                  minimumSize: const Size(0, 30)),
              child: const Text('H\u0131zland\u0131r',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ));
    }

    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('ORDU \u2022 "Sancaklar\u0131n\u0131 haz\u0131rla. S\u0131n\u0131rlar\u0131n\u0131 koru."', style: TextStyle(color: AppTheme.textTitle, fontSize: 20, fontWeight: FontWeight.bold)),
                Text('TOPLAM G\u00dc\u00c7: $totalPower \u2022 ORDU G\u00dcC\u00dc: $armyPower', style: const TextStyle(color: AppTheme.gold, fontSize: 15, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            ...unitRows,
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('E\u011e\u0130T\u0130M KUYRU\u011eU', style: TextStyle(color: AppTheme.positive, fontWeight: FontWeight.bold, fontSize: 13)),
                      Text('${save.trainingQueue.length} s\u0131ra \u2022 $troopCount/$troopCap kapasite', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (trainItems.isEmpty)
                    const Text('E\u011fitim kuyru\u011fu bo\u015f.',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12))
                  else
                    ...trainItems,
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
              child: Row(
                children: [
                  const Text('KOMUTANLAR', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 13)),
                  const Spacer(),
                  _chip('Sv. $hqLevel \u2022 Ba\u015fkomutan', true),
                  const SizedBox(width: 8),
                  _chip('Ordu: $troopCount/$troopCap', false),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
              child: Row(
                children: [
                  const Text('B\u0130RL\u0130K D\u0130Z\u0130L\u0130\u015e\u0130', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 13)),
                  const Spacer(),
                  ...['Dengeli', 'Sald\u0131r\u0131', 'Savunma'].map((mode) {
                    final sel = _formation == mode;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _formation = mode),
                        child: _chip(mode, sel),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Sadece birliklerden gelen güç (bina gücü hariç).
  static int _armyPower(PlayerSaveState s, BalanceData balance) {
    var p = 0;
    for (final e in s.troopCounts.entries) {
      p += (balance.units[e.key]?.power ?? 0) * e.value;
    }
    return p;
  }

  Widget _unitCard(UnitDef? u, int count, int power, double ratio, String? badge) {
    final name = u?.name.toUpperCase() ?? 'ORDU YOK';
    final tier = u == null ? 'T I' : 'T ${u.tier}';
    final pct = (ratio * 100).toStringAsFixed(0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => InfoDialog.show(
        context,
        title: name,
        status: u == null ? 'Birlik yok' : '$tier • Mevcut $count birlik',
        description: u == null
            ? 'Ordunda henüz birlik yok. Kışla ekranından ilk birliğini eğitmeye başlayabilirsin.'
            : (u.desc.isNotEmpty
                ? u.desc
                : '${u.name} birliğinin gücü tek başına ${u.power}. Ordu güç dağılımında payın %$pct.'),
        details: {
          if (u != null) 'Birlik başına güç': '${u.power}',
          'Toplam güç': '$power',
          'Güç payı': '%$pct',
          if (badge != null) 'Eğitimde': badge,
        },
        actionLabel: u == null ? null : 'Eğit',
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 14)),
                Text(tier, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Text('G\u00fc\u00e7  ', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: ratio, minHeight: 5, backgroundColor: AppTheme.border, color: AppTheme.positive),
                  ),
                ),
                const SizedBox(width: 12),
                Text('$power', style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text('Mevcut $count birlik', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                if (badge != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: AppTheme.positive.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.positive)),
                    child: Text(badge, style: const TextStyle(color: AppTheme.positive, fontSize: 11)),
                  ),
                ],
                const Spacer(),
                ElevatedButton(
                  onPressed: () => InfoDialog.show(
                    context,
                    title: '$name \u2022 E\u011fitim',
                    status: u == null ? 'Birlik tan\u0131ms\u0131z' : '$tier \u2022 Mevcut $count birlik',
                    description: u == null
                        ? 'E\u011fitilecek birlik tan\u0131m\u0131 bulunamad\u0131.'
                        : '${u.name} birli\u011fini e\u011fitmek i\u00e7in ${u.trainBuilding} gerekir. '
                            'E\u011fitim kaynaklar\u0131 t\u00fcketir ve kuyru\u011fa s\u0131raya girer.',
                    details: {
                      if (u != null) 'E\u011fitim binas\u0131': u.trainBuilding,
                      if (u != null) 'E\u011fitim s\u00fcresi': '${u.trainTimeSec} sn / birlik',
                      'Mevcut': '$count birlik',
                    },
                    actionLabel: 'Tamam',
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas, minimumSize: const Size(0, 28)),
                  child: const Text('E\u011fit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? AppTheme.gold.withValues(alpha: 0.15) : AppTheme.cardInner,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: active ? AppTheme.gold : AppTheme.border),
      ),
      child: Text(text, style: TextStyle(color: active ? AppTheme.gold : AppTheme.textSecondary, fontSize: 12)),
    );
  }
}