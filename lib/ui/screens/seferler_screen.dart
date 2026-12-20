import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/info_dialog.dart';

class SeferlerScreen extends ConsumerWidget {
  const SeferlerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          _buildProgressBar(context, ref),
          _buildTargetRegions(context, ref),
          _buildLootPreview(context, ref),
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
        'SEFERLER • Aktif Sefer',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => InfoDialog.show(
            context,
            title: 'Sefer İlerlemesi',
            status: '%65 tamamlandı',
            description:
                'Aktif seferin hedefe ulaşma oranı %65. Ordular yolda; ilerleme '
                'zamanla kendiliğinden artar.',
            details: {'İlerleme': '%65', 'Aktif hedef': '3 bölge'},
            actionLabel: 'Tamam',
          ),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('SEFER İLERLEME', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: 0.65,
              backgroundColor: AppTheme.border,
              color: AppTheme.gold,
            ),
            const SizedBox(height: 4),
            const Text('65% hedefe ulaşıldı', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          ],
          ),
        ),
      ),
    );
  }

  Widget _buildTargetRegions(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('HEDEF BÖLGELER', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
            const SizedBox(height: 8),
            _RegionCard('KUZEY DİYARI', 'Saldırı', 120, 'Çok Yakın'),
            const SizedBox(height: 6),
            _RegionCard('KUZEY GEÇİDİ', 'Savunma', 85, '2 gün kaldı'),
            const SizedBox(height: 6),
            _RegionCard('GÜNEY TARLA', 'Keşif', 45, '5 gün kaldı'),
          ],
        ),
      ),
    );
  }

  Widget _buildLootPreview(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('GANİMET ÖNİZLEME', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
            const SizedBox(height: 8),
            _LootCard('Odun', '15.000', true),
            const SizedBox(height: 4),
            _LootCard('Taş', '8.400', true),
            const SizedBox(height: 4),
            _LootCard('Demir', '2.600', false),
          ],
        ),
      ),
    );
  }
}

class _RegionCard extends StatelessWidget {
  final String region;
  final String status;
  final int distance;
  final String time;

  const _RegionCard(this.region, this.status, this.distance, this.time);

  @override
  Widget build(BuildContext context) {
    final color = status == 'Saldırı' ? AppTheme.danger : status == 'Savunma' ? AppTheme.positive : AppTheme.textSecondary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => InfoDialog.show(
        context,
        title: region,
        status: '$status • $time',
        description: switch (status) {
          'Saldırı' => '$region bölgesine saldırı seferin sürüyor. Hedefe $distance km kaldı.',
          'Savunma' => '$region bölgesinde savunma görevlisin. Surlar $distance km uzakta.',
          _ => '$region bölgesine keşif birliğin yolda. Hedefe $distance km kaldı.',
        },
        details: {
          'Görev': status,
          'Mesafe': '$distance km',
          'Varış': time,
        },
        actionLabel: 'Tamam',
      ),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.cardInner,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border, width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(region, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: color, width: 1),
              ),
              child: Text(status, style: TextStyle(fontSize: 10, color: color)),
            ),
            const SizedBox(width: 8),
            Text('$distance km', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
            const SizedBox(width: 4),
            Text(time, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _LootCard extends StatelessWidget {
  final String type;
  final String amount;
  final bool sufficient;

  const _LootCard(this.type, this.amount, this.sufficient);

  @override
  Widget build(BuildContext context) {
    final color = sufficient ? AppTheme.positive : AppTheme.danger;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => InfoDialog.show(
        context,
        title: '$type Ganimeti',
        status: sufficient ? 'Yeterli' : 'Eksik',
        description: sufficient
            ? 'Sefer sonunda ~$amount $type ganimet bekleniyor. Ganimet, ordu döndüğünde hazinenize eklenir.'
            : '~$amount $type hedefleniyor ama mevcut ordun bu miktara ulaşamıyor. Daha büyük bir sefer düzenle.',
        details: {
          'Kaynak': type,
          'Beklenen': amount,
          'Durum': sufficient ? 'Karşılanıyor' : 'Karşılanmıyor',
        },
        actionLabel: 'Tamam',
      ),
      child: Row(
        children: [
          Text(type, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const Spacer(),
          Text(amount, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}