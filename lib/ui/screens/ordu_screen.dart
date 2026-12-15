import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';

class OrduScreen extends ConsumerStatefulWidget {
  const OrduScreen({super.key});

  @override
  ConsumerState<OrduScreen> createState() => _OrduScreenState();
}

class _OrduScreenState extends ConsumerState<OrduScreen> {
  String _formation = 'Dengeli';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('ORDU \u2022 "Sancaklar\u0131n\u0131 haz\u0131rla. S\u0131n\u0131rlar\u0131n\u0131 koru."', style: TextStyle(color: AppTheme.textTitle, fontSize: 20, fontWeight: FontWeight.bold)),
                Text('TOPLAM G\u00dc\u00c7: 486.200', style: TextStyle(color: AppTheme.gold, fontSize: 15, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            _unitCard('P\u0130YADE', 'T III', 8800, 200400, 0.45, '500 birlik e\u011fitimde'),
            const SizedBox(height: 10),
            _unitCard('OK\u00c7U', 'T III', 5400, 132600, 0.32, '500 birlik e\u011fitimde'),
            const SizedBox(height: 10),
            _unitCard('S\u00dcVAR\u0130', 'T III', 3600, 115200, 0.28, null),
            const SizedBox(height: 10),
            _unitCard('KU\u015eATMA', 'T III', 650, 38000, 0.12, null),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('E\u011e\u0130T\u0130M KUYRU\u011eU', style: TextStyle(color: AppTheme.positive, fontWeight: FontWeight.bold, fontSize: 13)),
                      Text('2 / 3 s\u0131ra dolu', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(child: Text('500 Piyade \u2022 K\u0131\u015fla Sv. 12', style: TextStyle(color: AppTheme.textTitle, fontSize: 13))),
                      const Text('%60  00:08:42', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas, minimumSize: const Size(0, 30)),
                        child: const Text('H\u0131zland\u0131r', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
              child: Row(
                children: [
                  const Text('KOMUTANLAR', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 13)),
                  const Spacer(),
                  _chip('Sv. 24 \u2022 Ba\u015fkomutan \u2022 +%12 sald\u0131r\u0131', true),
                  const SizedBox(width: 8),
                  _chip('Sv. 21 \u2022 G\u00f6zc\u00fcba\u015f\u0131 \u2022 +%10 menzil', false),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
              child: Row(
                children: [
                  const Text('B\u0130RL\u0130K D\u0130Z\u0130L\u0130\u015e\u0130', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 13)),
                  const Spacer(),
                  ...['Dengeli', 'Sald\u0131r\u0131', 'Savunma'].map((mode) {
                    final sel = _formation == mode;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _formation = mode),
                        child: _chip(mode, sel),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _unitCard(String name, String tier, int count, int power, double ratio, String? badge) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 14)),
              Text(tier, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text('G\u00fc\u00e7  ', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: ratio, minHeight: 5, backgroundColor: AppTheme.border, color: AppTheme.positive),
                ),
              ),
              const SizedBox(width: 12),
              Text('$power', style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('Mevcut $count birlik', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              if (badge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppTheme.positive.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.positive)),
                  child: Text(badge, style: const TextStyle(color: AppTheme.positive, fontSize: 11)),
                ),
              ],
              const Spacer(),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas, minimumSize: const Size(0, 28)),
                child: const Text('E\u011fit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? AppTheme.gold.withValues(alpha: 0.15) : AppTheme.cardInner,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: active ? AppTheme.gold : AppTheme.border),
      ),
      child: Text(text, style: TextStyle(color: active ? AppTheme.gold : AppTheme.textSecondary, fontSize: 12)),
    );
  }
}