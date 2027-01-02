import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/player_save_state.dart';
import '../../providers/game_providers.dart';
import '../../providers/game_state_provider.dart';
import '../widgets/info_dialog.dart';

class HaritaScreen extends ConsumerStatefulWidget {
  const HaritaScreen({super.key});

  @override
  ConsumerState<HaritaScreen> createState() => _HaritaScreenState();
}

class _HaritaScreenState extends ConsumerState<HaritaScreen> {
  String _selectedFilter = 'Tümü';
  int _selectedIdx = 0;

  /// Harita kaydırma / yakınlaştırma kontrolcüsü.
  final TransformationController _transformationController = TransformationController();
  Size _viewportSize = Size.zero;

  static const double _minScale = 0.8;
  static const double _maxScale = 2.5;
  static const double _zoomFactor = 1.25;

  /// Pinlerin görünüm alanına göre oransal konumları.
  static const List<Offset> _pinPositions = [
    Offset(0.28, 0.32),
    Offset(0.52, 0.48),
    Offset(0.72, 0.26),
    Offset(0.66, 0.68),
  ];

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  /// Mevcut matrisi merkez etrafında `factor` katına ölçekler.
  void _zoomBy(double factor) {
    final current = _transformationController.value;
    final currentScale = current.getMaxScaleOnAxis();
    final target = (currentScale * factor).clamp(_minScale, _maxScale).toDouble();
    if ((target - currentScale).abs() < 1e-6) return;
    final ratio = target / currentScale;
    final focal = Offset(_viewportSize.width / 2, _viewportSize.height / 2);
    final zoom = Matrix4.identity()
      ..setEntry(0, 0, ratio)
      ..setEntry(1, 1, ratio)
      ..setEntry(0, 3, focal.dx * (1 - ratio))
      ..setEntry(1, 3, focal.dy * (1 - ratio));
    _transformationController.value = zoom.multiplied(current);
  }

  /// Seçili bölge pinini ekranın ortasına getirir.
  void _focusOnPin(int idx) {
    if (_viewportSize.isEmpty) return;
    final pos = _pinPositions[idx];
    final pinScene = Offset(pos.dx * _viewportSize.width, pos.dy * _viewportSize.height);
    final center = Offset(_viewportSize.width / 2, _viewportSize.height / 2);
    const targetScale = 1.5;
    _transformationController.value = Matrix4.identity()
      ..setEntry(0, 0, targetScale)
      ..setEntry(1, 1, targetScale)
      ..setEntry(0, 3, center.dx - pinScene.dx * targetScale)
      ..setEntry(1, 3, center.dy - pinScene.dy * targetScale);
  }

  static const _regions = [
    {
      'id': 'kizil_cep',
      'name': 'Kızıl Cephe',
      'type': 'DÜŞMAN TOPRAĞI • Bölge Sv. 2',
      'owner': 'Kızıl Sancak Devleti',
      'coord': 'X: 428  Y: 176',
      'bonus': '+%15 Demir Üretimi',
      'power': '2.600',
      'yield': '+180/sa Demir',
      'distance': '18 km • 00:10:00',
      'tier': '2',
    },
    {
      'id': 'kuzey_diyari',
      'name': 'KUZEY DİYARI',
      'type': 'KİLİTLİ BÖLGE • Bölge Sv. 10',
      'owner': 'Kilitli',
      'coord': 'X: 100  Y: 100',
      'bonus': '+%50 Nadir Kaynak',
      'power': '20.000',
      'yield': 'Fetih gerek',
      'distance': '33 km • 00:33:20',
      'tier': '10',
    },
    {
      'id': 'akkale',
      'name': 'Ak Kale',
      'type': 'DÜŞMAN TOPRAĞI • Bölge Sv. 3',
      'owner': 'Kızıl Sancak Devleti',
      'coord': 'X: 390  Y: 142',
      'bonus': '+%10 Ticaret Yolu',
      'power': '9.500',
      'yield': '+350/sa Altın',
      'distance': '25 km • 00:25:00',
      'tier': '3',
    },
    {
      'id': 'demir_gecidi',
      'name': 'Demir Geçidi',
      'type': 'KAYNAK BÖLGESİ • Bölge Sv. 2',
      'owner': 'Tarafsız Garnizon',
      'coord': 'X: 465  Y: 230',
      'bonus': '+%25 Maden Hızı',
      'power': '3.800',
      'yield': '+520/sa Demir',
      'distance': '15 km • 00:15:00',
      'tier': '2',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final save = ref.watch(gameStateProvider).value;
    final savedOwner = save == null
        ? null
        : _ownerOf(save, _regions[_selectedIdx]['id']!);
    final active = savedOwner == null
        ? _regions[_selectedIdx]
        : {
            ..._regions[_selectedIdx],
            'owner': _ownerLabel(savedOwner),
            if (savedOwner == 'player') ...{
              'type': _regions[_selectedIdx]['type']!.replaceFirst('KİLİTLİ BÖLGE • ', 'BÖLGE • '),
              'yield': _regions[_selectedIdx]['yield'] == 'Fetih gerek'
                  ? 'Aktif üretim'
                  : _regions[_selectedIdx]['yield']!,
            },
          };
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
                          SizedBox(width: 300, child: _buildSidePanel(active, savedOwner)),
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
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                _viewportSize = constraints.biggest;
                return ClipRect(
                  child: InteractiveViewer(
                    transformationController: _transformationController,
                    constrained: false,
                    minScale: _minScale,
                    maxScale: _maxScale,
                    boundaryMargin: const EdgeInsets.all(double.infinity),
                    clipBehavior: Clip.none,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      height: constraints.maxHeight,
                      child: Stack(
                        children: [
                          Positioned.fill(child: CustomPaint(painter: _WorldGridPainter())),
                          ..._buildPins(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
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
      _mapPin(0, 0.28, 0.32, 'Kızıl Cephe', AppTheme.danger),
      _mapPin(1, 0.52, 0.48, 'Kuzey Diyarı', AppTheme.gold),
      _mapPin(2, 0.72, 0.26, 'Ak Kale', AppTheme.danger),
      _mapPin(3, 0.66, 0.68, 'Demir Geçidi', AppTheme.gold),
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
              onTap: () => _focusOnPin(_selectedIdx),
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
        onPressed: () => _zoomBy(isFirst ? _zoomFactor : 1 / _zoomFactor),
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
    );
  }

  // 4. SAľ PANEL — Seçili bölge detayı + eylem butonları
  Widget _buildSidePanel(Map<String, String> active, String? savedOwner) {
    final isEnemy = savedOwner == 'kizil_sancak';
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
          _statRow(Icons.directions_walk, AppTheme.gold, 'Mesafe & Yürüyüş', active['distance']!),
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
                    _marchNote(active['distance']!),
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Alt eylem butonları
          if (savedOwner != null && savedOwner != 'player')
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _startCapture(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.gold,
                      foregroundColor: AppTheme.canvas,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.flag, size: 20),
                        SizedBox(width: 8),
                        Text('Fetih Seferi Başlat', style: TextStyle(fontWeight: FontWeight.bold)),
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
            )
          else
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

  String? _ownerOf(PlayerSaveState save, String regionId) {
    for (final r in save.regions) {
      if (r.regionId == regionId) return r.owner;
    }
    return null;
  }

  String _ownerLabel(String owner) => switch (owner) {
        'player' => 'Bizim',
        'locked' => 'Kilitli',
        'neutral' => 'Tarafsız',
        'kizil_sancak' => 'Kızıl Sancak Devleti',
        _ => owner,
      };

  Future<void> _startCapture(BuildContext context) async {
    final save = ref.read(gameStateProvider).value;
    final balance = ref.read(balanceProvider).value;
    if (save == null || balance == null) return;
    final sel = _regions[_selectedIdx];
    final region = balance.regions[sel['id']];
    if (region == null) return;
    // Hazır birliği olan ilk birim türünü seç.
    final ready = save.troopCounts.entries.where((e) => e.value > 0);
    if (ready.isEmpty) {
      InfoDialog.show(
        context,
        title: 'Ordun boş',
        status: 'FETİH YETERSİZ',
        description: 'Önce karargâhta birim eğitip orduna birlik ekle, sonra fetih seferini düzenleyebilirsin.',
        actionLabel: 'Tamam',
      );
      return;
    }
    final unitId = ready.first.key;
    final amount = save.troopCounts[unitId] ?? 0;
    if (amount <= 0) {
      InfoDialog.show(
        context,
        title: 'Ordun boş',
        status: 'FETİH YETERSİZ',
        description: 'Bu bölgeyi fethetmek için en az 1 birlik gerekir.',
        actionLabel: 'Tamam',
      );
      return;
    }
    InfoDialog.show(
      context,
      title: 'Fetih Seferi • ${sel['name']}',
      status: sel['type']!,
      description:
          '${sel['name']} ${sel['bonus']}. ${balance.units[unitId]?.name ?? unitId} '
          '$amount birliği hedefe gönder. Sefer bittiğinde bölge oyuncuya geçer.',
      details: {
        'Hâkim': sel['owner']!,
        'Koordinat': sel['coord']!,
        'Bölge bonusu': sel['bonus']!,
        'Asker': '$amount $unitId',
      },
      actionLabel: 'Seferi Başlat',
      onAction: () => _queueCapture(region.id, unitId, amount, context),
    );
  }

  Future<void> _queueCapture(String regionId, String unitId, int amount, BuildContext context) async {
    final (ok, error) = await ref.read(gameStateProvider.notifier).queueRegionCapture(
          regionId: regionId,
          unitId: unitId,
          amount: amount,
        );
    if (!context.mounted) return;
    InfoDialog.show(
      context,
      title: ok ? 'Sefer kuyruğa eklendi' : 'Sefer eklenemedi',
      status: ok ? 'KUYRUĞA EKLENDİ' : 'HATA',
      description: ok
          ? '$amount birlik $regionId seferine eklendi. Süre bittiğinde bölge fethedilir.'
          : error,
      actionLabel: 'Tamam',
    );
  }

  String _marchNote(String distance) {
    final parts = distance.split('•').map((e) => e.trim()).toList();
    final km = parts.isNotEmpty ? parts[0] : '';
    final sure = parts.length > 1 ? parts[1] : '';
    return 'Kültaç Kalesi üzerinden giden kesikli yürüyüş hattı açık. Kuşatma birlikleri $km ($sure) surlara ulaşır.';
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
