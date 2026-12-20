import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/info_dialog.dart';

class DiplomasiScreen extends ConsumerWidget {
  const DiplomasiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        'DIPLOMASİ • Saldırmazlık Paktı, Ticaret Antlaşması, Savaş İlanı',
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
              _DiplomacyCard('Saldırmazlık Paktı', 'Ortak tehditlere karşı birlikte savunma', '+10 ay ilişki bonusu', true, onTap: () => InfoDialog.show(
                context,
                title: 'Saldırmazlık Paktı',
                status: 'İşlem yapılıyor',
                description: 'Ortak tehditlere karşı birlikte savunma yolu açıldı.',
                actionLabel: 'Tamam',
              )),
              const SizedBox(height: 8),
              _DiplomacyCard('Ticaret Antlaşması', 'Karşılıklı ticaret yollarını açar', '+%15 kaynak değişimi', false, onTap: () => InfoDialog.show(
                context,
                title: 'Ticaret Antlaşması',
                status: 'Müzakerede',
                description: 'Karşılıklı ticaret yollarını açmak için müzakereler başlatıldı.',
                actionLabel: 'Tamam',
              )),
              const SizedBox(height: 8),
              _DiplomacyCard('Savaş İlanı', 'Komşu bölgelere savaş aç', 'Durum: İttifak gerektirir', true, onTap: () => InfoDialog.show(
                context,
                title: 'Savaş İlanı',
                status: 'İttifak gerektirir',
                description: 'Savaş açmadan önce ittifakınızı sağlamalısınız.',
                actionLabel: 'Tamam',
              )),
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
              const Text('PAKT KUYRUĞU', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
              const SizedBox(height: 8),
              _PactItem('Saldırmazlık Paktı • KUZEY DİYARI • Durum: Sürüyor', '+10 ay ilişki bonusu', '00:12:34 kaldı', onTap: () => InfoDialog.show(
                context,
                title: 'Saldırmazlık Paktı',
                status: 'Sürüyor',
                description: 'Ortak tehditlere karşı juntos savunma aktif.',
                actionLabel: 'Tamam',
              )),
              const Divider(color: AppTheme.border),
              _PactItem('Ticaret Antlaşması • GÜNEY TARLA • Durum: Müzakerede', '+%15 ticaret faydası bekleniyor', '15:23:45 kaldı', onTap: () => InfoDialog.show(
                context,
                title: 'Ticaret Antlaşması',
                status: 'Müzakerede',
                description: 'Ticaret yolları açılması için müzakereler yapılıyor.',
                actionLabel: 'Tamam',
              )),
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
  final VoidCallback? onTap;

  const _DiplomacyCard(this.title, this.description, this.benefit, this.unlocked, {this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = unlocked ? AppTheme.gold : AppTheme.textMuted;
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                  child: const Text('AKTİF', style: TextStyle(fontSize: 8, color: AppTheme.positive)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(description, style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          Text(benefit, style: TextStyle(fontSize: 10, color: AppTheme.gold)),
        ],
      ),
      ),
    );
  }
}

class _PactItem extends StatelessWidget {
  final String name;
  final String benefit;
  final String time;
  final VoidCallback? onTap;

  const _PactItem(this.name, this.benefit, this.time, {this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
      ),
    );
  }
}