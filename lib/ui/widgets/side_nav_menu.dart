import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../core/theme/app_theme.dart';
import '../../providers/game_clock_notifier.dart';

enum SideNavItem {
  karargah('Kararg�h', Icons.dashboard, 0),
  harita('D�nya Haritasi', Icons.map, 1),
  topraklarim('Topraklarim', Icons.terrain, 2),
  ordu('Ordu', Icons.groups, 3),
  seferler('Seferler', Icons.flag, 4),
  ittifak('Ittifak', Icons.handshake, 5),
  arastirma('Arastirma', Icons.science, 6),
  diplomasi('Diplomasi', Icons.text_snippet, 7),
  ayarlar('Ayarlar', Icons.settings, 8),
  magazza('Magaza', Icons.shopping_bag, 9);

  final String label;
  final IconData icon;
  final int navIndex;

  const SideNavItem(this.label, this.icon, this.navIndex);
}

class SideNavMenu extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const SideNavMenu({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: 220,
      color: AppTheme.card,
      child: Column(
        children: [
          const _Header(),
          const Divider(height: 1, color: AppTheme.border),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _SectionLabel('DEVLET KONSEYI'),
                ...SideNavItem.values
                    .where((e) => e.index < 8)
                    .map((e) => _NavTile(
                          item: e,
                          isActive: currentIndex == e.index,
                          onTap: () => onTap(e.index),
                        )),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                ...SideNavItem.values
                    .where((e) => e.index >= 8)
                    .map((e) => _NavTile(
                          item: e,
                          isActive: currentIndex == e.index,
                          onTap: () => onTap(e.index),
                        )),
                const SizedBox(height: 16),
                Text('S�R�M 1.4.2 . TR-07',
                    style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.goldSoft,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.gold, width: 1.5),
            ),
            child: const Icon(Icons.workspace_premium, size: 20, color: AppTheme.gold),
          ),
          const SizedBox(width: 10),
          Text('K�LTA�',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.gold,
                    fontWeight: FontWeight.w700,
                  )),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Text(label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppTheme.textMuted,
                letterSpacing: 0.5,
              )),
    );
  }
}

class _NavTile extends StatelessWidget {
  final SideNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  const _NavTile({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isActive ? AppTheme.goldSoft : Colors.transparent;
    final border = isActive ? AppTheme.gold : Colors.transparent;
    final fg = isActive ? AppTheme.gold : AppTheme.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: isActive ? 1.5 : 0),
        ),
        child: Row(
          children: [
            Icon(item.icon, size: 20, color: fg),
            const SizedBox(width: 12),
            Expanded(
              child: Text(item.label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: fg,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      )),
            ),
          ],
        ),
      ),
    );
  }
}
