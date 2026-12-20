import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/info_dialog.dart';

// Top-level widget classes used by AyarlarScreen

class _SettingRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback? onTap;

  const _SettingRow(this.title, this.subtitle, this.enabled, {this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          bottom: BorderSide(color: AppTheme.border),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                Text(subtitle, style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: enabled ? AppTheme.positive.withValues(alpha: 0.20) : AppTheme.danger.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: enabled ? AppTheme.positive : AppTheme.danger),
            ),
            child: Text(enabled ? 'AÇIK' : 'KAPALI', style: TextStyle(fontSize: 8, color: enabled ? AppTheme.positive : AppTheme.danger)),
          ),
        ],
      ),
      ),
    );
  }
}

class _AccountPackageItem extends StatelessWidget {
  final String title;
  final String benefit;
  final String action;
  final VoidCallback? onTap;

  const _AccountPackageItem(this.title, this.benefit, this.action, {this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          bottom: BorderSide(color: AppTheme.border),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                Text(benefit, style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.gold,
              foregroundColor: AppTheme.canvas,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              minimumSize: const Size(0, 0),
            ),
            child: Text(action, style: const TextStyle(fontSize: 9)),
          ),
        ],
      ),
      ),
    );
  }
}

class _TreasuryItem extends StatelessWidget {
  final String resource;
  final String detail;
  final String remaining;

  const _TreasuryItem(this.resource, this.detail, this.remaining);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          bottom: BorderSide(color: AppTheme.border),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(resource, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                Text(detail, style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
              ],
            ),
          ),
          Text(remaining, style: TextStyle(fontSize: 9, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

class AyarlarScreen extends ConsumerWidget {
  const AyarlarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          _buildSettingsSections(context, ref),
          _buildAccountSection(context, ref),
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
        'AYARLAR • Ses, Bildirimler, Hesap ve Hazine',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildSettingsSections(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: Container(
          color: AppTheme.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('GENEL AYARLAR', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
              const SizedBox(height: 8),
              _SettingRow('Müzik ve ses efektleri', 'Ses ayarları', true, onTap: () => InfoDialog.show(
                context,
                title: 'Müzik ve ses efektleri',
                status: 'Açık',
                description: 'Sessizlik, müzik ve efekt sesini ayrı ayrı ayarlayabilirsiniz.',
                actionLabel: 'Tamam',
              )),
              const Divider(color: AppTheme.border),
              _SettingRow('Bildirimler', 'Pakt ve bölge bildirimleri', true, onTap: () => InfoDialog.show(
                context,
                title: 'Bildirimler',
                status: 'Açık',
                description: 'Pakt ve bölge bildirimleri açık.',
                actionLabel: 'Tamam',
              )),
              const Divider(color: AppTheme.border),
              _SettingRow('Görsel Kalite', 'Yüksek • Orta • Düşük', false, onTap: () => InfoDialog.show(
                context,
                title: 'Görsel Kalite',
                status: 'Kapalı',
                description: 'Görsel kalite ayarı: Yüksek • Orta • Düşük.',
                actionLabel: 'Tamam',
              )),
              const Divider(color: AppTheme.border),
              _SettingRow('Oyun Hızı', 'Hızlı • Normal • Yavaş', true, onTap: () => InfoDialog.show(
                context,
                title: 'Oyun Hızı',
                status: 'Açık',
                description: 'Oyun hızı: Hızlı • Normal • Yavaş seçenekleri.',
                actionLabel: 'Tamam',
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountSection(BuildContext context, WidgetRef ref) {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverToBoxAdapter(
        child: Container(
          color: AppTheme.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('HESAP YÖNETİMİ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.gold)),
              const SizedBox(height: 8),
              _AccountPackageItem('Kraliyet Paketi • Premium hesabın • Yenileme: 30 gün kaldı', 'Rütbe: +%10', 'Yükselt', onTap: () => InfoDialog.show(
                context,
                title: 'Kraliyet Paketi',
                status: 'Aktif',
                description: 'Premium hesabınız için yenileme: 30 gün kaldı.',
                actionLabel: 'Yükselt',
              )),
              const Divider(color: AppTheme.border),
              _AccountPackageItem('Asker Paketi • Ekstra birlik slotları', '3 boş slot • +%5 güç', 'Yükselt', onTap: () => InfoDialog.show(
                context,
                title: 'Asker Paketi',
                status: 'Aktif',
                description: 'Ekstra birlik slotları için paket satın alabilirsiniz.',
                actionLabel: 'Yükselt',
              )),
              const Divider(color: AppTheme.border),
              const Text('KRAL CEPHANELİĞİ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              _TreasuryItem('Odun . 1.500', '+500 Odun • +%10 orman verimi', 'Kalan: 0'),
              const SizedBox(height: 4),
              _TreasuryItem('Taş . 500', '+300 Taş • +%5 inşaat hızı', 'Kalan: 0'),
              const SizedBox(height: 4),
              _TreasuryItem('Demir . 200', '+100 Demir • +%3 metal işleme', 'Kalan: 0'),
            ],
          ),
        ),
      ),
    );
  }
}