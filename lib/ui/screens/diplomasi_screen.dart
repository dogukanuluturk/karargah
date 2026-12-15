import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/game_state_provider.dart';

class DiplomasiScreen extends ConsumerWidget {
  const DiplomasiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameStateProvider);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          _buildDiplomacyOptions(context, ref),
          _buildPactQueue(context, ref),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 80,
      floating: true,
      pinned: true,
      backgroundColor: AppTheme.canvas,
      foregroundColor: AppTheme.textTitle,
      elevation: 0,
      title: const Text(
        'DIPLOMASİ • Non-Aggression Pact, Trade Agreement, War Declaration',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildDiplomacyOptions(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: Container(
          color: AppTheme.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('DIPLOMATİK SEÇENEKLER', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
              const SizedBox(height: 8),
              _DiplomacyCard('Non-Aggression Pact', 'Defend together against common threats', '+10 months relationship', true),
              const SizedBox(height: 8),
              _DiplomacyCard('Trade Agreement', 'Enable mutual trade routes', '+15% resource exchange', false),
              const SizedBox(height: 8),
              _DiplomacyCard('War Declaration', 'Declare war on neighboring regions', 'Status: Alliances require', true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPactQueue(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: Container(
          color: AppTheme.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('PACT KUYRUĞU', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
              const SizedBox(height: 8),
              _PactItem('Non-Aggression Pact • KUZEY DİYARI • Status: Ongoing', '+10 months relationship bonus', '00:12:34 kaldı'),
              const Divider(color: AppTheme.border),
              _PactItem('Trade Agreement • GÜNEY TARLA • Status: Negotiation', '+15% trade benefits expected', '15:23:45 kaldı'),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiplomacyCard extends StatelessWidget {
  final String title;
  final String description;
  final String benefit;
  final bool unlocked;

  const _DiplomacyCard(this.title, this.description, this.benefit, this.unlocked);

  @override
  Widget build(BuildContext context) {
    final color = unlocked ? AppTheme.gold : AppTheme.textMuted;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
              const Spacer(),
              if (unlocked)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.positive.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: AppTheme.positive, width: 1),
                  ),
                  child: const Text('ACTIVE', style: TextStyle(fontSize: 8, color: AppTheme.positive)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(description, style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          Text(benefit, style: TextStyle(fontSize: 10, color: AppTheme.gold)),
        ],
      ),
    );
  }
}

class _PactItem extends StatelessWidget {
  final String name;
  final String benefit;
  final String time;

  const _PactItem(this.name, this.benefit, this.time);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                Text(benefit, style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
              ],
            ),
          ),
          Text(time, style: TextStyle(fontSize: 9, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}