import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/engine/game_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/game_state_provider.dart';
import '../../providers/game_clock_notifier.dart';
import '../../providers/game_providers.dart';
import '../../models/defs.dart';
import '../../models/player_save_state.dart';
import '../../models/queue_item.dart';
import '../../models/resource_type.dart';

class KarargahScreen extends ConsumerWidget {
  const KarargahScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(gameStateProvider);
    final state = stateAsync.value!;
    final day = ref.watch(gameClockProvider.select((c) => c.day));
    final balance = ref.watch(balanceProvider).value;
    final engine = balance == null ? null : GameEngine(balance);

    final hqLevel = engine?.hqLevel(state) ?? 1;
    final totalPower = engine?.totalPower(state) ?? 0;
    final army = engine?.troopCount(state) ?? 0;
    var armyCap = engine?.troopCap(state) ?? 0;
    if (armyCap <= 0) armyCap = 100;
    final ownedRegions = engine?.ownedRegions(state) ?? 0;
    final capPct = ((army / armyCap) * 100).clamp(0, 999).toStringAsFixed(0);

    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('KARARGĀH', style: TextStyle(color: AppTheme.textTitle, fontSize: 24, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('Devletinin nabzı, tek bakışta.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.gold),
                  ),
                  child: Text('GÜN $day • KOMUTA MERKEZİ', style: const TextStyle(color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('DEVLET DURUMU', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: AppTheme.positive.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.positive)),
                                  child: const Text('İSTİKRARLI', style: TextStyle(color: AppTheme.positive, fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(Icons.shield, color: AppTheme.gold, size: 32),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_fmtPower(totalPower), style: const TextStyle(color: AppTheme.gold, fontSize: 28, fontWeight: FontWeight.bold)),
                                    Text('Toplam güç • Karargâh Sv. $hqLevel', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                _statBox('TOPRAK', ownedRegions.toString(), '${state.regions.length - ownedRegions} bölge fethedilmeyi bekliyor'),
                                _statBox('ORDU', '$army / $armyCap', 'Kapasite %$capPct'),
                                _statBox('KUYRUK', _activeQueueCount(state).toString(), 'aktif iş'),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('ÜRETİM (SAATLİK)', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                                Text(_prodSummary(engine, state), style: const TextStyle(color: AppTheme.positive, fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(height: 140, width: double.infinity, child: CustomPaint(painter: _PowerChartPainter())),
                            const SizedBox(height: 12),
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(color: AppTheme.cardInner, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.gold)),
                                child: Text(state.focusType.labelTr.toUpperCase(), style: const TextStyle(color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('HIZLI KOMUTLAR', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                _quickCard(Icons.groups, 'Kışla', 'Birim yetiştir'),
                                const SizedBox(width: 12),
                                _quickCard(Icons.build, 'Cephanelik', 'Teçhizat geliştir'),
                                const SizedBox(width: 12),
                                _quickCard(Icons.flag, 'Sefer Emirleri', '${state.expeditionQueue.length} aktif hareket'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Seferi Başlat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('GELİŞTİRMELER', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                                Text('${state.constructionQueue.length} sırada', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ..._queueWidgets(state, balance),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              decoration: BoxDecoration(color: AppTheme.cardInner, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
                              child: const Column(
                                children: [
                                  Icon(Icons.add, color: AppTheme.textSecondary),
                                  SizedBox(height: 4),
                                  Text('+ Yeni inşaat', style: TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.w600, fontSize: 13)),
                                  Text('Boş sıranı geliştir', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Geliştir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _fmtPower(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}B';
    return '$v';
  }

  static int _activeQueueCount(PlayerSaveState s) =>
      s.constructionQueue.length +
      s.trainingQueue.length +
      s.researchQueue.length +
      s.expeditionQueue.length;

  /// En yüksek iki saatlik üretimi özetler: "Tahıl +900/sa • Odun +760/sa".
  static String _prodSummary(GameEngine? engine, PlayerSaveState s) {
    if (engine == null) return '•';
    final hourly = engine.hourlyProduction(s);
    final nonZero = hourly.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (nonZero.isEmpty) return 'Üretim yok';
    return nonZero
        .take(2)
        .map((e) => '${e.key.labelTr} +${e.value.round()}/sa')
        .join(' • ');
  }

  static List<Widget> _queueWidgets(
      PlayerSaveState s, BalanceData? balance) {
    final entries = <(QueueItem, String)>[
      for (final q in s.constructionQueue)
        (q, balance?.buildings[q.refId]?.name ?? q.refId),
      for (final q in s.trainingQueue)
        (q, balance?.units[q.refId]?.name ?? q.refId),
    ];
    if (entries.isEmpty) {
      return [
        const SizedBox(height: 30),
        const Center(
          child: Text('Kuyruk boş', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        ),
      ];
    }
    return [
      for (final (q, name) in entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildQueueItem(name, formatDuration(q.remainingSec), q.progress),
        ),
    ];
  }

  static Widget _statBox(String title, String val, String sub) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(val, style: const TextStyle(color: AppTheme.textTitle, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }

  static Widget _quickCard(IconData icon, String title, String sub) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(color: AppTheme.cardInner, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppTheme.gold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: AppTheme.gold, size: 22),
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 4),
            Text(sub, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  static Widget _buildQueueItem(String name, String time, double progress) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppTheme.cardInner, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 13)),
              Text(time, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: progress, minHeight: 5, backgroundColor: AppTheme.border, color: AppTheme.gold),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.gold), foregroundColor: AppTheme.gold, minimumSize: const Size(0, 30)),
              child: const Text('Hızlandır', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  static String formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

class _PowerChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = AppTheme.positive..strokeWidth = 2.5..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0, size.height * 0.85)
      ..lineTo(size.width * 0.2, size.height * 0.72)
      ..lineTo(size.width * 0.4, size.height * 0.60)
      ..lineTo(size.width * 0.6, size.height * 0.48)
      ..lineTo(size.width * 0.8, size.height * 0.34)
      ..lineTo(size.width, size.height * 0.20);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}