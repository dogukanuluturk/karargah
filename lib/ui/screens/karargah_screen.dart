import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/game_state_provider.dart';
import '../../providers/game_clock_notifier.dart';
import '../../models/player_save_state.dart';
import '../../models/queue_item.dart';
import '../../models/resource_type.dart';

class KarargahScreen extends ConsumerWidget {
  const KarargahScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(gameStateProvider);
    final state = stateAsync.value!;
    final clock = ref.watch(gameClockProvider);
    final army = state.troopCounts['total'] ?? 0;
    final armyCap = state.baseCaps[ResourceType.iron] ?? 24000;
    final capPct = ((army / armyCap) * 100).toStringAsFixed(0);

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
                  child: const Text('GÜN 147 • KOMUTA MERKEZİ', style: TextStyle(color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.bold)),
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
                            const Row(
                              children: [
                                Icon(Icons.shield, color: AppTheme.gold, size: 32),
                                SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('1.3M', style: TextStyle(color: AppTheme.gold, fontSize: 28, fontWeight: FontWeight.bold)),
                                    Text('Güç +12.4% bu hafta', style: TextStyle(color: AppTheme.positive, fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                _statBox('TOPRAK', state.regions.length.toString(), '+2 yeni bölge'),
                                _statBox('ORDU', '$army / $armyCap', 'Kapasite %$capPct'),
                                _statBox('MORAL', state.notificationBadge > 0 ? '92%' : '88%', 'Yüksek başarılıklık'),
                              ],
                            ),
                            const SizedBox(height: 18),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('GÜLİM GELİŞİMİ', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                                Text('Son 7 gün +141.200', style: TextStyle(color: AppTheme.positive, fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(height: 140, width: double.infinity, child: CustomPaint(painter: _PowerChartPainter())),
                            const SizedBox(height: 12),
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(color: AppTheme.cardInner, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.gold)),
                                child: const Text('KULTAĞ EMİLİ ÇAĞI • Demir Çağı • Kuzey Vadisi', style: TextStyle(color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.w600)),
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
                                _quickCard(Icons.flag, 'Sefer Emirleri', '2 aktif hareket'),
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
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('GELİŞTİRMELER', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                                Text('2 / 3 inşaat süresi', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildQueueItem('Demir Ocağı', 'Seviye 8 → 9', _formatDuration(state.getQueueRemainingSec(QueueKind.construction) ?? 480), 0.72),
                            const SizedBox(height: 10),
                            _buildQueueItem('Surlar', 'Seviye 5 → 6', _formatDuration(state.getQueueRemainingSec(QueueKind.training) ?? 1680), 0.41),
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

  static Widget _buildQueueItem(String name, String lvl, String time, double progress) {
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
          const SizedBox(height: 2),
          Text(lvl, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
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

  static String _formatDuration(int? seconds) {
    if (seconds == null || seconds <= 0) return '00:00:00';
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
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