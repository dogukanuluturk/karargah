import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/game_state_provider.dart';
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

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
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

    final expeditionCount = ref.watch(gameStateProvider).value?.expeditionQueue.length ?? 0;

    return Container(
      width: 64,
      decoration: const BoxDecoration(
        color: AppTheme.card,
        border: Border(right: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          ...mainItems.map((item) => _navTile(item.$1, item.$2, item.$3,
              badge: item.$3 == 4 ? expeditionCount : 0)),
          const Spacer(),
          _navTile(Icons.settings_outlined, 'Ayarlar', 8),
          _navTile(Icons.shopping_bag_outlined, 'Ma\u011faza', 9),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _navTile(IconData icon, String label, int index, {int badge = 0}) {
    final active = _selectedIndex == index;
    return Tooltip(
      message: label,
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        child: Container(
          width: 48,
          height: 48,
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          decoration: BoxDecoration(
            color: active ? AppTheme.gold.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: active ? AppTheme.gold : Colors.transparent),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 22, color: active ? AppTheme.gold : AppTheme.textSecondary),
              if (badge > 0)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(color: AppTheme.danger, shape: BoxShape.circle),
                    child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}