import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';

// Top-level widget classes used by AyarlarScreen

class _SettingRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool enabled;

  const _SettingRow(this.title, this.subtitle, this.enabled);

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
    );
  }
}

class _AccountPackageItem extends StatelessWidget {
  final String title;
  final String benefit;
  final String action;

  const _AccountPackageItem(this.title, this.benefit, this.action);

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
        'AYARLAR. Audio / Notifications, Account Management, Royal Treasury',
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
              _SettingRow('Müzik ve ses efektleri', 'Ses ayarları', true),
              const Divider(color: AppTheme.border),
              _SettingRow('Bildirimler', 'Pact & region alerts', true),
              const Divider(color: AppTheme.border),
              _SettingRow('Görsel Kalite', 'High ? Medium ? Low', false),
              const Divider(color: AppTheme.border),
              _SettingRow('Oyun Hızı', 'Hızlı . Normal . Yavaş', true),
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
              _AccountPackageItem('Kraliye Paketi . Premium hesabiniz . Yenileme: 30 gün kaldi', 'Rekort: +%10', 'Yükselt'),
              const Divider(color: AppTheme.border),
              _AccountPackageItem('Asker Paketi . Ekstra birlik slotları', '3 bos slot . +%5 güv', 'Yükselt'),
              const Divider(color: AppTheme.border),
              const Text('ROYAL ARZENAL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              _TreasuryItem('Odun . 1.500', '+500 Odun . +%10 ormanlılık', 'Kalan: 0'),
              const SizedBox(height: 4),
              _TreasuryItem('Taş . 500', '+300 Taş . +%5 inşaat', 'Kalan: 0'),
              const SizedBox(height: 4),
              _TreasuryItem('Demir . 200', '+100 Demir . +%3 metal işleme', 'Kalan: 0'),
            ],
          ),
        ),
      ),
    );
  }
}