import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/info_dialog.dart';

class MagazaScreen extends StatelessWidget {
  const MagazaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('H\u00fck\u00fcmdar Sand\u0131\u011f\u0131', '5.000 Tah\u0131l \u2022 4.000 Odun \u2022 3.000 Ta\u015f \u2022 1.200 Demir', '450 Alt\u0131n', Icons.inventory_2_outlined),
      ('Usta Mimar H\u0131zland\u0131rmas\u0131', 'Aktif in\u015faat s\u00fcrelerini an\u0131nda 30 dakika k\u0131salt\u0131r', '200 Alt\u0131n', Icons.bolt_outlined),
      ('Sancak Muhaf\u0131z Paketi', '+1.000 Elit Piyade ve +500 Ok\u00e7u takviyesi', '600 Alt\u0131n', Icons.shield_outlined),
      ('Kervan Bereketi (24 Saat)', 'T\u00fcm kaynak \u00fcretimine +%25 verimlilik bonusu', '350 Alt\u0131n', Icons.trending_up_outlined),
    ];

    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('MA\u011eAZA \u2022 Kraliyet Hazinesi & Takviyeler', style: TextStyle(color: AppTheme.textTitle, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Devlet hazinesindeki alt\u0131nlar\u0131nla kaynak sand\u0131klar\u0131 ve h\u0131zland\u0131rma fermanlar\u0131 edin.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 2.6,
              ),
              itemBuilder: (context, i) {
                final it = items[i];
                return GestureDetector(
                  onTap: () => InfoDialog.show(
                    context,
                    title: it.$1,
                    status: it.$3,
                    description: it.$2,
                    actionLabel: 'Tamam',
                  ),
                  child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.gold.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(it.$4, color: AppTheme.gold, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(it.$1, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 15)),
                            const SizedBox(height: 4),
                            Text(it.$2, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas),
                        child: Text(it.$3, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}