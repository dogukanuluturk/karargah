import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/engine/game_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../models/player_save_state.dart';
import '../../models/resource_type.dart';
import '../../providers/game_clock_notifier.dart';
import '../../providers/game_clock_state.dart';
import '../../providers/game_providers.dart';
import '../../providers/game_state_provider.dart';

class TopResourceBar extends ConsumerWidget {
  const TopResourceBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clock = ref.watch(gameClockProvider);
    final saveAsync = ref.watch(gameStateProvider);
    final save = saveAsync.value;

    if (save == null) {
      return const _TopResourceBarSkeleton();
    }

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: AppTheme.card,
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        children: [
          _StateInfo(save: save),
          const SizedBox(width: 16),
          Expanded(child: _ResourceRow(save: save)),
          const SizedBox(width: 16),
          _RightCluster(clock: clock, save: save),
        ],
      ),
    );
  }
}

class _StateInfo extends StatelessWidget {
  final PlayerSaveState save;
  const _StateInfo({required this.save});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppTheme.goldSoft,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.gold, width: 1.5),
          ),
          child: const Icon(Icons.shield, size: 18, color: AppTheme.gold),
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(save.stateName.toUpperCase(),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppTheme.gold,
                      fontWeight: FontWeight.w700,
                    )),
            Text('Karargâh Sv. ${save.buildings['karargah']?.level ?? 1}',
                style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ],
    );
  }
}

class _ResourceRow extends StatelessWidget {
  final PlayerSaveState save;
  const _ResourceRow({required this.save});

  @override
  Widget build(BuildContext context) {
    final resources = ResourceType.values;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: resources.map((r) => _ResourceChip(save: save, type: r)).toList(),
      ),
    );
  }
}

class _ResourceChip extends ConsumerWidget {
  final PlayerSaveState save;
  final ResourceType type;
  const _ResourceChip({required this.save, required this.type});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stocks = save.stocks[type] ?? 0;
    final production = _calcHourly(save, type);
    final cap = _capacity(save, type);
    final pct = cap > 0 ? (stocks / cap).clamp(0.0, 1.0) : 0.0;

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () => _showDetail(context, ref, type, stocks, production, cap, pct),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.cardInner,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_iconFor(type), size: 14, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Text(_fmt(stocks), style: Theme.of(context).textTheme.labelMedium),
              if (production > 0) ...[
                const SizedBox(width: 4),
                Text('+${_fmt(production)}/sa',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: AppTheme.positive)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static double _calcHourly(PlayerSaveState save, ResourceType type) {
    var hourly = 0.0;
    for (final b in save.buildings.values) {
      if (b.level <= 0) continue;
    }
    return hourly;
  }

  static double _capacity(PlayerSaveState save, ResourceType type) {
    var cap = save.baseCaps[type] ?? 0;
    for (final b in save.buildings.values) {
      if (b.level <= 0) continue;
    }
    return cap;
  }

  static IconData _iconFor(ResourceType t) => switch (t) {
        ResourceType.food => Icons.restaurant,
        ResourceType.wood => Icons.terrain,
        ResourceType.stone => Icons.terrain,
        ResourceType.iron => Icons.motorcycle,
        ResourceType.gold => Icons.monetization_on,
      };

  static String _fmt(double v) {
    if (v >= 1_000_000) return '${(v / 1_000_000).toStringAsFixed(1)}M';
    if (v >= 1_000) return '${(v / 1_000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(v >= 100 ? 0 : 1);
  }

  void _showDetail(BuildContext context, WidgetRef ref, ResourceType type,
      double stocks, double prod, double cap, double pct) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_iconFor(type), color: AppTheme.gold, size: 24),
                const SizedBox(width: 8),
                Text(type.labelTr,
                    style: Theme.of(context).textTheme.headlineSmall),
              ],
            ),
            const SizedBox(height: 16),
            _DetailRow(label: 'Mevcut Stok', value: _fmt(stocks)),
            _DetailRow(label: 'Saatlik Üretim', value: '+${_fmt(prod)}/sa', color: AppTheme.positive),
            _DetailRow(label: 'Depo Kapasitesi', value: _fmt(cap)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: pct,
              minHeight: 6,
              backgroundColor: AppTheme.border,
              valueColor: const AlwaysStoppedAnimation(AppTheme.gold),
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 4),
            Text('${(pct * 100).toStringAsFixed(1)}% dolu',
                style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('KAPAT'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _DetailRow({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: color ?? AppTheme.textTitle)),
        ],
      ),
    );
  }
}

class _RightCluster extends ConsumerWidget {
  final GameClockState clock;
  final PlayerSaveState save;
  const _RightCluster({required this.clock, required this.save});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider).value;
    final power = balance == null ? 0 : GameEngine(balance).totalPower(save);
    return Row(
      children: [
        _PowerBadge(power: power),
        const SizedBox(width: 8),
        _NotificationBell(badge: save.notificationBadge),
        const SizedBox(width: 8),
        _ClockLabel(label: clock.clockLabel),
      ],
    );
  }
}

class _PowerBadge extends StatelessWidget {
  final int power;
  const _PowerBadge({required this.power});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.cardInner,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 14, color: AppTheme.gold),
            const SizedBox(width: 4),
            Text(_fmt(power),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppTheme.gold,
                      fontWeight: FontWeight.w700,
                    )),
          ],
        ),
      ),
    );
  }

  static String _fmt(int v) =>
      v >= 1_000_000 ? '${(v / 1_000_000).toStringAsFixed(1)}M' : v.toString();
}

class _NotificationBell extends ConsumerWidget {
  final int badge;
  const _NotificationBell({required this.badge});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        InkWell(
          onTap: () {
            final saveAsync = ref.read(gameStateProvider);
            final save = saveAsync.value;
            final items = save?.notifications.reversed.take(20).toList() ?? [];
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Bildirimler'),
                content: SizedBox(
                  width: 320,
                  child: items.isEmpty
                      ? const Text('Henüz bildirim yok.')
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: items.length,
                          itemBuilder: (_, i) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0B1018),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFD4AF37), width: 1),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.notifications, size: 16, color: Color(0xFFD4AF37)),
                                const SizedBox(width: 8),
                                Expanded(child: Text(items[i], style: const TextStyle(color: Color(0xFFD4AF37)))),
                              ],
                            ),
                          ),
                        ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Tamam'),
                  ),
                ],
              ),
            );
            if (save != null) {
              save.notificationBadge = 0;
              ref.read(gameRepositoryProvider).saveSave(save);
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.cardInner,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.border),
            ),
            child: const Icon(Icons.notifications, size: 20, color: AppTheme.textSecondary),
          ),
        ),
        if (badge > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: AppTheme.danger,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Center(
                child: Text(
                  badge > 9 ? '9+' : '$badge',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ClockLabel extends StatelessWidget {
  final String label;
  const _ClockLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
                color: AppTheme.gold,
              )),
    );
  }
}

class _TopResourceBarSkeleton extends StatelessWidget {
  const _TopResourceBarSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      color: AppTheme.card,
      child: Row(
        children: [
          Container(
            width: 160,
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.cardInner,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              itemBuilder: (context, _) => Container(
                width: 100,
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.cardInner,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Container(
            width: 120,
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.cardInner,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }
}