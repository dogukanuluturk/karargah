import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/player_save_state.dart';
import '../../models/queue_item.dart' show QueueItem, formatDuration;
import '../../providers/game_clock_notifier.dart';
import '../../providers/game_state_provider.dart';
import '../../providers/game_providers.dart';
import '../widgets/info_dialog.dart';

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
          SliverPadding(
            padding: const EdgeInsets.all(12),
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
                      final goal = q.phase == 'raid' ? 'Yiyecek' : 'Savaş';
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
}