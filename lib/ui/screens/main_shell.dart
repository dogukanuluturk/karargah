import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/top_resource_bar.dart';
import '../screens/karargah_screen.dart';
import '../screens/harita_screen.dart';
import '../screens/topraklarim_screen.dart';
import '../screens/ordu_screen.dart';
import '../screens/seferler_screen.dart';
import '../screens/ittifak_screen.dart';
import '../screens/arastirma_screen.dart';
import '../screens/diplomasi_screen.dart';
import '../screens/ayarlar_screen.dart';
import '../screens/magaza_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    KarargahScreen(),
    HaritaScreen(),
    TopraklarimScreen(),
    OrduScreen(),
    SeferlerScreen(),
    IttifakScreen(),
    ArastirmaScreen(),
    DiplomasiScreen(),
    AyarlarScreen(),
    MagazaScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: Column(
        children: [
          const TopResourceBar(),
          Expanded(
            child: Row(
              children: [
                _buildSidebar(),
                Expanded(
                  child: ClipRect(child: _screens[_selectedIndex]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    final mainItems = [
      (Icons.grid_view_rounded, 'Kararg\u00e2h', 0),
      (Icons.map_outlined, 'D\u00fcnya Haritas\u0131', 1),
      (Icons.terrain_outlined, 'Topraklar\u0131m', 2),
      (Icons.groups_outlined, 'Ordu', 3),
      (Icons.flag_outlined, 'Seferler', 4),
      (Icons.handshake_outlined, '\u0130ttifak', 5),
      (Icons.science_outlined, 'Ara\u015ft\u0131rma', 6),
      (Icons.description_outlined, 'Diplomasi', 7),
    ];

    return Container(
      width: 210,
      decoration: const BoxDecoration(
        color: AppTheme.card,
        border: Border(right: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.gold),
              ),
              child: const Row(
                children: [
                  Icon(Icons.workspace_premium, color: AppTheme.gold, size: 20),
                  SizedBox(width: 8),
                  Text('KARARG\u00c2H', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text('DEVLET KONSEY\u0130', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: mainItems.map((item) => _navTile(item.$1, item.$2, item.$3)).toList(),
            ),
          ),
          const Divider(color: AppTheme.border, height: 1),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                _navTile(Icons.settings_outlined, 'Ayarlar', 8),
                _navTile(Icons.shopping_bag_outlined, 'Ma\u011faza', 9),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text('S\u00dcR\u00dcM 1.4.2 \u2022 TR-07', style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),
          ),
        ],
      ),
    );
  }

  Widget _navTile(IconData icon, String label, int index) {
    final active = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppTheme.gold.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? AppTheme.gold : Colors.transparent),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: active ? AppTheme.gold : AppTheme.textSecondary),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: active ? AppTheme.gold : AppTheme.textSecondary,
                fontSize: 13,
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}