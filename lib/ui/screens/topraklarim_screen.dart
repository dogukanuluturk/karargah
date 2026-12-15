import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';

class TopraklarimScreen extends ConsumerStatefulWidget {
  const TopraklarimScreen({super.key});

  @override
  ConsumerState<TopraklarimScreen> createState() => _TopraklarimScreenState();
}

class _TopraklarimScreenState extends ConsumerState<TopraklarimScreen> {
  int _selectedPlot = 0;

  static const _plots = [
    {'name': 'Kararg\u00e2h Kalesi (Merkez)', 'lvl': 'Sv. 24', 'prod': '+420 G\u00fc\u00e7 / saat', 'status': 'Ba\u015fkent'},
    {'name': 'Demir Oca\u011f\u0131', 'lvl': 'Sv. 8', 'prod': '+180 Demir / saat', 'status': 'Y\u00fckseltiliyor'},
    {'name': 'Kuzey \u00c7iftli\u011fi', 'lvl': 'Sv. 11', 'prod': '+340 Tah\u0131l / saat', 'status': 'Aktif'},
    {'name': 'Ta\u015f Oca\u011f\u0131', 'lvl': 'Sv. 9', 'prod': '+210 Ta\u015f / saat', 'status': 'Aktif'},
    {'name': 'Kereste At\u00f6lyesi', 'lvl': 'Sv. 10', 'prod': '+260 Odun / saat', 'status': 'Aktif'},
    {'name': 'Kuzey Surlar\u0131', 'lvl': 'Sv. 5', 'prod': '+%18 Savunma', 'status': 'Y\u00fckseltiliyor'},
  ];

  @override
  Widget build(BuildContext context) {
    final active = _plots[_selectedPlot];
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
                      Text('TOPRAKLARIM', style: TextStyle(color: AppTheme.textTitle, fontSize: 22, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('Kararg\u00e2h Kalesi \u2022 Ba\u015fkent b\u00f6lgesi \u2022 12 toprak', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.gold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.gold),
                  ),
                  child: const Text('BA\u015eKENT / Sv. 24 \u2022 9 / 16 ARSA', style: TextStyle(color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 260,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: CustomPaint(painter: _CastleIsometricPainter()),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _plots.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.5,
              ),
              itemBuilder: (context, i) {
                final item = _plots[i];
                final sel = _selectedPlot == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedPlot = i),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: sel ? AppTheme.gold : AppTheme.border, width: sel ? 1.8 : 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(item['name']!, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 13)),
                            Text(item['lvl']!, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('${item['prod']} \u2022 ${item['status']}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Se\u00e7ili Yap\u0131: ${active['name']} (${active['lvl']}) \u2022 ${active['prod']}', style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.w600)),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas),
                    child: const Text('Yap\u0131y\u0131 Geli\u015ftir', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CastleIsometricPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final fill = Paint()..color = AppTheme.cardInner..style = PaintingStyle.fill;
    final stroke = Paint()..color = AppTheme.gold.withValues(alpha: 0.65)..strokeWidth = 2..style = PaintingStyle.stroke;

    final castle = Path()
      ..moveTo(cx, cy - 95)
      ..lineTo(cx + 190, cy)
      ..lineTo(cx, cy + 95)
      ..lineTo(cx - 190, cy)
      ..close();

    canvas.drawPath(castle, fill);
    canvas.drawPath(castle, stroke);

    final inner = Path()
      ..moveTo(cx, cy - 45)
      ..lineTo(cx + 90, cy)
      ..lineTo(cx, cy + 45)
      ..lineTo(cx - 90, cy)
      ..close();
    canvas.drawPath(inner, Paint()..color = AppTheme.gold.withValues(alpha: 0.14));
    canvas.drawPath(inner, stroke);

    void label(String text, Offset pos) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: const TextStyle(color: AppTheme.textTitle, fontSize: 12, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    label('KARARG\u00c2H KALES\u0130', Offset(cx, cy));
    label('Kuzey Surlar\u0131', Offset(cx, cy - 72));
    label('Demir Oca\u011f\u0131', Offset(cx + 125, cy));
    label('\u00c7iftlik', Offset(cx - 125, cy));
    label('K\u0131\u015fla & Talimhane', Offset(cx, cy + 72));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}