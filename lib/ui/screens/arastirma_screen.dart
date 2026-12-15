import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/game_state_provider.dart';

class ArastirmaScreen extends ConsumerWidget {
  const ArastirmaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameStateProvider);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          _buildTechTree(context, ref),
          _buildResearchQueue(context, ref),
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
        'ARAŞTIRMA • Ekonomi / Askeri / Devlet',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildTechTree(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: Container(
          color: AppTheme.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('TEKNOLOJİ AĞACI', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
              const SizedBox(height: 8),
              _TechNode('EKONOMİ', [
                _TechLeaf('Odun Toplama', 'Seviye 1'),
                _TechLeaf('Taş Ocak', 'Seviye 2'),
                _TechLeaf('Demir Madeni', 'Seviye 3'),
              ], true),
              const SizedBox(height: 8),
              _TechNode('ASKERİ', [
                _TechLeaf('Piyade Eğitimi', 'Seviye 1'),
                _TechLeaf('Okçu Yetiştirme', 'Seviye 2'),
                _TechLeaf('Süvari Taktikleri', 'Seviye 3'),
              ], true),
              const SizedBox(height: 8),
              _TechNode('DEVLET', [
                _TechLeaf('Kışla Seviyesi', 'Seviye 2'),
                _TechLeaf('Gözetleme Kulesi', 'Seviye 3'),
                _TechLeaf('Demir Yolları', 'Seviye 4'),
              ], false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResearchQueue(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: Container(
          color: AppTheme.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ARAŞTIRMA KUYRUĞU', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
              const SizedBox(height: 8),
              _ResearchItem('Kışla Seviyesi 3', 'Gerekli: 5.000 Odun, 3.000 Taş', 'Devam Ediyor'),
              const Divider(color: AppTheme.border),
              _ResearchItem('Gözetleme Kulesi', 'Gerekli: 2.000 Demir, 1.500 Taş', 'Kuyrukta'),
            ],
          ),
        ),
      ),
    );
  }
}

class _TechNode extends StatelessWidget {
  final String category;
  final List<Widget> children;
  final bool isUnlocked;

  const _TechNode(this.category, this.children, [this.isUnlocked = false]);

  @override
  Widget build(BuildContext context) {
    final color = isUnlocked ? AppTheme.gold : AppTheme.textMuted;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(category, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
              const Spacer(),
              if (isUnlocked)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.positive.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: AppTheme.positive, width: 1),
                  ),
                  child: const Text('UNLOCKED', style: TextStyle(fontSize: 8, color: AppTheme.positive)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Column(children: children),
        ],
      ),
    );
  }
}

class _ResearchItem extends StatelessWidget {
  final String name;
  final String requirements;
  final String status;
  final bool isActive;

  const _ResearchItem(this.name, this.requirements, this.status, [this.isActive = false]);

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppTheme.gold : AppTheme.textSecondary;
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
                Text(requirements, style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: color, width: 1),
            ),
            child: Text(status, style: TextStyle(fontSize: 9, color: color)),
          ),
        ],
      ),
    );
  }
}
class _TechLeaf extends StatelessWidget {
  final String title;
  final String level;
  const _TechLeaf(this.title, this.level);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: AppTheme.textTitle, fontSize: 13)),
          Text(level, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}