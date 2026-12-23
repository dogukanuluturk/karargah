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
  String _selectedFilter = 'Tümü';
  int _selectedIdx = 0;

  static const _regions = [
    {
      'name': 'KIZILHİSAR',
      'type': 'DÜŞMAN TOPRAĞI • Bölge Sv. 18',
      'owner': 'Kızıl Sancak Devleti',
      'coord': 'X: 428  Y: 176',
      'bonus': '+%15 Demir Üretimi',
      'power': '86.400',
      'yield': '+640/sa Demir',
      'distance': '18 km • 00:14:20',
      'tier': '18',
    },
    {
      'name': 'KUZEY VADİSİ',
      'type': 'KARARGÂH EGEMENLİĞİ • Bölge Sv. 24',
      'owner': 'Karargâh (Sen)',
      'coord': 'X: 312  Y: 204',
      'bonus': '+%20 Tahıl & Odun',
      'power': '–',
      'yield': 'Başlangıç yurdu',
      'distance': '–',
      'tier': '24',
    },
    {
      'name': 'AKKALE GEÇİDİ',
      'type': 'MÜTTEFİK BÖLGE • Bölge Sv. 21',
      'owner': 'Kuzey Muhafızları',
      'coord': 'X: 390  Y: 142',
      'bonus': '+%10 Ticaret Yolu',
      'power': '–',
      'yield': '–',
      'distance': '–',
      'tier': '21',
    },
    {
      'name': 'DEMİR BOĞAZI',
      'type': 'KAYNAK BÖLGESİ • Bölge Sv. 15',
      'owner': 'Tarafsız Garnizon',
      'coord': 'X: 465  Y: 230',
      'bonus': '+%25 Maden Hızı',
      'power': '–',
      'yield': '–',
      'distance': '–',
      'tier': '15',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final active = _regions[_selectedIdx];
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 8,
                            child: _buildMapSection(),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(width: 300, child: _buildSidePanel(active)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 1. SOL RAIL — 64px dikey ikon şeridi
  Widget _buildMapSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _WorldGridPainter())),
          ..._buildPins(),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Expanded(child: _buildFilterChips()),
                const SizedBox(width: 12),
                _buildMapTitle('Aster Kıtası'),
              ],
            ),
          ),
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Expanded(child: _buildLegend()),
                const SizedBox(width: 12),
                _buildMapControls(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPins() {
    return [
      _mapPin(0, 0.28, 0.32, 'Kızılhisar', AppTheme.danger),
      _mapPin(1, 0.52, 0.48, 'Kuzey Vadisi (Başkent)', AppTheme.gold),
      _mapPin(2, 0.72, 0.26, 'Akkale Geçidi', AppTheme.ally),
      _mapPin(3, 0.66, 0.68, 'Demir Boğazı', AppTheme.gold),
    ];
  }

  Widget _buildFilterChips() {
    return Wrap(
      spacing: 8,
      children: [
        _filterChip('Tümü'),
        _filterChip('Kaynaklar'),
        _filterChip('Düşmanlar'),
        _filterChip('Müttefikler'),
      ],
    );
  }

  Widget _filterChip(String label) {
    final sel = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: sel ? AppTheme.gold : AppTheme.card.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: sel ? AppTheme.gold : AppTheme.borderSubtle),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: sel ? AppTheme.canvas : AppTheme.textTitle,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildMapTitle(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.card.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.gold,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.card.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _legendItem(AppTheme.gold, 'Bizim'),
          const SizedBox(width: 12),
          _legendItem(AppTheme.ally, 'Müttefik'),
          const SizedBox(width: 12),
          _legendItem(AppTheme.danger, 'Düşman'),
          const SizedBox(width: 12),
          _legendItem(AppTheme.borderSubtle, 'Tarafsız'),
          const SizedBox(width: 12),
          _legendItem(AppTheme.canvas, 'Keşfedilmemiş', border: true),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label, {bool border = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
            border: border ? Border.all(color: AppTheme.borderSubtle) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: AppTheme.textTitle, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildMapControls() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppTheme.card.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Row(
            children: [
              _zoomButton(Icons.add, 'Haritayı yakınlaştır', true),
              _zoomButton(Icons.remove, 'Haritayı uzaklaştır', false),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.card.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.gold),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.my_location, color: AppTheme.gold, size: 16),
                    const SizedBox(width: 6),
                    const Text(
                      'Başkente Odaklan',
                      style: TextStyle(color: AppTheme.gold, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _zoomButton(IconData icon, String tooltip, bool isFirst) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppTheme.card,
        border: isFirst ? null : Border(left: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: IconButton(
        icon: Icon(icon, color: AppTheme.textTitle, size: 22),
        onPressed: () {},
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
    );
  }

  // 4. SAľ PANEL — Seçili bölge detayı + eylem butonları
  Widget _buildSidePanel(Map<String, String> active) {
    final isEnemy = active['name'] == 'KIZILHİSAR';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bölge başlığı
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isEnemy ? AppTheme.dangerContainer : AppTheme.gold.withValues(alpha: 0.15),
                  border: Border.all(color: isEnemy ? AppTheme.danger : AppTheme.gold),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.military_tech, color: AppTheme.gold, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      isEnemy ? 'DÜŞMAN KALESİ' : 'BÖLGE',
                      style: const TextStyle(
                        color: AppTheme.textTitle,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                active['coord']!,
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${active['name']} • Bölge Sv. ${active['tier']}',
            style: const TextStyle(
              color: AppTheme.textTitle,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 16),
          // İstatistikler
          _statRow(Icons.flag, AppTheme.danger, 'Sahibi', active['owner']!),
          const SizedBox(height: 10),
          _statRow(Icons.shield, AppTheme.warning, 'Savunma Güçü', active['power']!),
          const SizedBox(height: 10),
          _statRow(Icons.hardware, AppTheme.info, 'Kaynak', active['yield']!),
          const SizedBox(height: 10),
          _statRow(Icons.directions_walk, AppTheme.gold, 'Mesafe & Yürüyõş', active['distance']!),
          const SizedBox(height: 16),
          // Taktik not
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.gold.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info, color: AppTheme.gold, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Kültaç Kalesi üzerinden giden kesikli yürüyõü hattı açık. Kuşatma bölkeleri 14 dakika 20 saniyede surlara ulaşır.',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Alt eylem butonları
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => InfoDialog.show(
                    context,
                    title: '${active['name']} • Sefer',
                    status: active['type']!,
                    description:
                        'Bu bölgeye sefer düzenlemek için ordunuzdan bir komutan ve '
                        'yeterli birlik seçmen gerekir. Sefer başladıktan sonra '
                        'ilerlemeyi Seferler ekranından izleyebilirsin.',
                    details: {
                      'Hâkim': active['owner']!,
                      'Koordinat': active['coord']!,
                      'Bölge bonusu': active['bonus']!,
                    },
                    actionLabel: 'Sefer Düzenle',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.gold,
                    foregroundColor: AppTheme.canvas,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.military_tech, size: 20),
                      SizedBox(width: 8),
                      Text('Sefer Düzenle →', style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => InfoDialog.show(
                    context,
                    title: '${active['name']} • Keşif',
                    status: active['type']!,
                    description:
                        'Keşif birliği göndererek bölgenin savunma gücünü ve '
                        'kaynaklarını öğrenirsin. Keşif, sefer düzenlemeden önce '
                        'istihbarat toplamını sağlar.',
                    details: {
                      'Hâkim': active['owner']!,
                      'Koordinat': active['coord']!,
                      'Bölge bonusu': active['bonus']!,
                    },
                    actionLabel: 'Keşif Gönder',
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.gold),
                    foregroundColor: AppTheme.gold,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.visibility, size: 18),
                      SizedBox(width: 8),
                      Text('Keşif / Casus Gönder'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statRow(IconData icon, Color color, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(color: AppTheme.textTitle, fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'monospace'),
          ),
        ],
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
          description: '${r['owner']} kontrolünüdeki bölge bonusu: ${r['bonus']}.',
          details: {
            'Hâkim': r['owner']!,
            'Koordinat': r['coord']!,
          },
          actionLabel: 'Tamam',
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.card.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: sel ? AppTheme.gold : color, width: sel ? 2 : 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shield, color: color, size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(color: AppTheme.textTitle, fontSize: 12, fontWeight: FontWeight.w600),
              ),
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
