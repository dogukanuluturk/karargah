import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/info_dialog.dart';

class HaritaScreen extends ConsumerStatefulWidget {
  const HaritaScreen({super.key});

  @override
  ConsumerState<HaritaScreen> createState() => _HaritaScreenState();
}

class _HaritaScreenState extends ConsumerState<HaritaScreen> {
  String _selectedFilter = 'T\u00fcm\u00fc';
  int _selectedIdx = 0;

  static const _regions = [
    {'name': 'KIZILH\u0130SAR', 'type': 'D\u00dc\u015eMAN TOPRA\u011eI \u2022 B\u00f6lge Sv. 18', 'owner': 'K\u0131z\u0131l Sancak Devleti', 'coord': 'X: 428  Y: 176', 'bonus': '+%15 Demir \u00dcretimi'},
    {'name': 'KUZEY VAD\u0130S\u0130', 'type': 'KARARG\u00c2H EGEMENL\u0130\u011e\u0130 \u2022 B\u00f6lge Sv. 24', 'owner': 'Kararg\u00e2h (Sen)', 'coord': 'X: 312  Y: 204', 'bonus': '+%20 Tah\u0131l & Odun'},
    {'name': 'AKKALE GE\u00c7\u0130D\u0130', 'type': 'M\u00dcTTEF\u0130K B\u00d6LGE \u2022 B\u00f6lge Sv. 21', 'owner': 'Kuzey Muhaf\u0131zlar\u0131', 'coord': 'X: 390  Y: 142', 'bonus': '+%10 Ticaret Yolu'},
    {'name': 'DEM\u0130R BO\u011eAZI', 'type': 'KAYNAK B\u00d6LGES\u0130 \u2022 B\u00f6lge Sv. 15', 'owner': 'Tarafs\u0131z Garnizon', 'coord': 'X: 465  Y: 230', 'bonus': '+%25 Maden H\u0131z\u0131'},
  ];

  @override
  Widget build(BuildContext context) {
    final active = _regions[_selectedIdx];
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('D\u00dcNYA HAR\u0130TASI', style: TextStyle(color: AppTheme.textTitle, fontSize: 22, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('Kuzey Diyar\u0131 \u2022 42 / 68 b\u00f6lge ke\u015ffedildi', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.positive.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.positive),
                  ),
                  child: const Text('KE\u015e\u0130F ORANI: %62 \u2022 2 ordu hareket h\u00e2linde', style: TextStyle(color: AppTheme.positive, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['T\u00fcm\u00fc', 'Kaynak B\u00f6lgeleri', 'D\u00fc\u015fmanlar', 'M\u00fcttefikler'].map((f) {
                final sel = _selectedFilter == f;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = f),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? AppTheme.gold.withValues(alpha: 0.15) : AppTheme.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? AppTheme.gold : AppTheme.border),
                    ),
                    child: Text(f, style: TextStyle(color: sel ? AppTheme.gold : AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Container(
              height: 360,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: _WorldGridPainter())),
                  _mapPin(0, 0.28, 0.32, 'K\u0131z\u0131lhisar', AppTheme.danger),
                  _mapPin(1, 0.52, 0.48, 'Kuzey Vadisi (Ba\u015fkent)', AppTheme.gold),
                  _mapPin(2, 0.72, 0.26, 'Akkale Ge\u00e7idi', AppTheme.ally),
                  _mapPin(3, 0.66, 0.68, 'Demir Bo\u011faz\u0131', AppTheme.gold),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SE\u00c7\u0130L\u0130 B\u00d6LGE \u2022 ${active['coord']}', style: const TextStyle(color: AppTheme.gold, fontSize: 11, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(active['name']!, style: const TextStyle(color: AppTheme.textTitle, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('${active['type']} \u2022 H\u00e2kim: ${active['owner']} \u2022 ${active['bonus']}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => InfoDialog.show(
                      context,
                      title: '${active['name']} \u2022 Ke\u015fif',
                      status: active['type']!,
                      description:
                          'Ke\u015fif birli\u011fi g\u00f6ndererek b\u00f6lgenin savunma g\u00fcc\u00fcn\u00fc ve '
                          'kaynaklar\u0131n\u0131 \u00f6\u011frenirsin. Ke\u015fif, sefer d\u00fczenlemeden \u00f6nce '
                          'istihbarat toplaman\u0131 sa\u011flar.',
                      details: {
                        'H\u00e2kim': active['owner']!,
                        'Koordinat': active['coord']!,
                        'B\u00f6lge bonusu': active['bonus']!,
                      },
                      actionLabel: 'Ke\u015fif G\u00f6nder',
                    ),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.gold), foregroundColor: AppTheme.gold),
                    child: const Text('Ke\u015fif G\u00f6nder'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => InfoDialog.show(
                      context,
                      title: '${active['name']} \u2022 Sefer',
                      status: active['type']!,
                      description:
                          'Bu b\u00f6lgeye sefer d\u00fczenlemek i\u00e7in ordundan bir komutan ve '
                          'yeterli birlik se\u00e7men gerekir. Sefer ba\u015flad\u0131ktan sonra '
                          'ilerlemeyi Seferler ekran\u0131ndan izleyebilirsin.',
                      details: {
                        'H\u00e2kim': active['owner']!,
                        'Koordinat': active['coord']!,
                        'B\u00f6lge bonusu': active['bonus']!,
                      },
                      actionLabel: 'Sefer D\u00fczenle',
                    ),
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas),
                    child: const Text('Sefer D\u00fczenle', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mapPin(int idx, double fx, double fy, String title, Color color) {
    final sel = _selectedIdx == idx;
    final r = _regions[idx];
    return Align(
      alignment: Alignment(fx * 2 - 1, fy * 2 - 1),
      child: GestureDetector(
        onTap: () => setState(() => _selectedIdx = idx),
        onLongPress: () => InfoDialog.show(
          context,
          title: r['name']!,
          status: r['type']!,
          description: '${r['owner']} kontrolündeki bölge bonusu: ${r['bonus']}.',
          details: {
            'Hâkim': r['owner']!,
            'Koordinat': r['coord']!,
          },
          actionLabel: 'Tamam',
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: sel ? AppTheme.gold : color, width: sel ? 2 : 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shield, color: color, size: 16),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(color: AppTheme.textTitle, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorldGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = AppTheme.border.withValues(alpha: 0.45)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    final route = Paint()..color = AppTheme.gold.withValues(alpha: 0.4)..strokeWidth = 2..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(size.width * 0.52, size.height * 0.48), Offset(size.width * 0.28, size.height * 0.32), route);
    canvas.drawLine(Offset(size.width * 0.52, size.height * 0.48), Offset(size.width * 0.72, size.height * 0.26), route);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}