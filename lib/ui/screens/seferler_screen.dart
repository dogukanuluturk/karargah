import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/queue_item.dart' show formatDuration;
import '../../providers/game_clock_notifier.dart';
import '../../providers/game_state_provider.dart';
import '../../providers/game_providers.dart';
import '../../core/engine/game_engine.dart';
import '../../ui/screens/karargah_screen.dart' show showExpeditionDialog;

class SeferlerScreen extends ConsumerWidget {
  const SeferlerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saveAsync = ref.watch(gameStateProvider);
    final balance = ref.watch(balanceProvider).value;
    final save = saveAsync.value;
    ref.watch(gameClockProvider);
    if (save == null || balance == null) {
      return const Scaffold(
        backgroundColor: AppTheme.canvas,
        body: Center(child: CircularProgressIndicator(color: AppTheme.gold)),
      );
    }
    final engine = GameEngine(balance);
    final army = engine.troopCount(save);
    final totalPower = engine.totalPower(save);
    final expeditions = save.expeditionQueue;
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 80,
            floating: true,
            pinned: true,
            backgroundColor: AppTheme.canvas,
            foregroundColor: AppTheme.textTitle,
            elevation: 0,
            title: const Text('SEFERLER • Aktif Sefer',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kışlada Hazır Ordu',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
                          Text('$army birim • ${_fmtPower(totalPower)} güç',
                              style: const TextStyle(color: AppTheme.textTitle, fontSize: 15, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => showExpeditionDialog(context, ref),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.gold,
                        foregroundColor: AppTheme.canvas,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('+ Yeni Sefer Başlat',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('AKTİF SEFERLER',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
                  const SizedBox(height: 8),
                  if (expeditions.isEmpty)
                    const Text('Aktif sefer bulunmuyor.',
                        style: TextStyle(color: AppTheme.textSecondary))
                  else
                    ...expeditions.map((q) {
                      final unitName = balance.units[q.refId]?.name ?? q.refId;
                      final goal = q.targetRegionId != null ? 'Fetih' : (q.phase == 'raid' ? 'Yiyecek' : 'Savaş');
                      final progress = q.progress;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.card,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$goal — $unitName x${q.amount}',
                                style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(value: progress, color: AppTheme.gold),
                            const SizedBox(height: 4),
                            Text('Kalan: ${formatDuration(q.remainingSec)}',
                                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _fmtPower(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}B';
    return '$v';
  }
}