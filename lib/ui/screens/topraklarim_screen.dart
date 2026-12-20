import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/defs.dart';
import '../../models/player_save_state.dart';
import '../../models/resource_type.dart';
import '../../providers/game_providers.dart';
import '../../providers/game_state_provider.dart';
import '../widgets/info_dialog.dart';

class TopraklarimScreen extends ConsumerStatefulWidget {
  const TopraklarimScreen({super.key});

  @override
  ConsumerState<TopraklarimScreen> createState() => _TopraklarimScreenState();
}

class _TopraklarimScreenState extends ConsumerState<TopraklarimScreen> {
  int _selectedPlot = 0;

  String _levelLabel(OwnedBuilding b) => 'Sv. ${b.level}';

  String _statusLabel(OwnedBuilding b) => switch (b.status) {
        BuildingStatus.building => '\u0130n\u015fa ediliyor',
        BuildingStatus.upgrading => 'Y\u00fckseltiliyor',
        BuildingStatus.idle => 'Aktif',
      };

  /// En yüksek iki saatlik üretim: "Yiyecek +900/sa • Odun +760/sa".
  String _prodText(BuildingDef def, int level) {
    final per = def.productionPerLevel.entries
        .where((e) => e.value > 0 && level > 0)
        .toList()
      ..sort((a, b) => (b.value * level).compareTo(a.value * level));
    if (per.isEmpty) {
      if (def.powerPerLevel > 0 && level > 0) {
        return '+${def.powerPerLevel * level} Güç';
      }
      return def.desc.isEmpty ? 'Pasif' : def.desc;
    }
    return per
        .take(2)
        .map((e) => '${e.key.labelTr} +${(e.value * level).round()}/sa')
        .join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final saveAsync = ref.watch(gameStateProvider);
    final balance = ref.watch(balanceProvider).value;
    final save = saveAsync.value;
    if (save == null || balance == null) {
      return const Scaffold(
        backgroundColor: AppTheme.canvas,
        body: Center(child: CircularProgressIndicator(color: AppTheme.gold)),
      );
    }
    final owned = save.buildings.values.where((b) => b.level > 0).toList()
      ..sort((a, b) => b.level.compareTo(a.level));
    if (owned.isEmpty) {
      owned.add(OwnedBuilding(buildingId: 'karargah', level: 1));
    }
    if (_selectedPlot >= owned.length) _selectedPlot = 0;

    final hqLevel = save.buildings['karargah']?.level ?? 1;
    final totalPlots = balance.buildings.length;
    final activeBuilding = owned[_selectedPlot];
    final activeDef = balance.buildings[activeBuilding.buildingId];
    final activeProd = activeDef == null
        ? ''
        : _prodText(activeDef, activeBuilding.level);
    final activeName = activeDef?.name ?? activeBuilding.buildingId;
    final activeLvl = _levelLabel(activeBuilding);
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('TOPRAKLARIM', style: TextStyle(color: AppTheme.textTitle, fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Kararg\u00e2h Sv. $hqLevel \u2022 ${owned.length} yap\u0131l\u0131 arsa', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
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
                  child: Text('${owned.where((b) => b.level > 0).length} / $totalPlots ARSA', style: const TextStyle(color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.w600)),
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
              itemCount: owned.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.5,
              ),
              itemBuilder: (context, i) {
                final b = owned[i];
                final def = balance.buildings[b.buildingId];
                final itemName = def?.name ?? b.buildingId;
                final itemProd = def == null ? '—' : _prodText(def, b.level);
                final itemStatus = _statusLabel(b);
                final itemDesc = def?.desc ?? '';
                final sel = _selectedPlot == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedPlot = i),
                  onLongPress: () => InfoDialog.show(
                    context,
                    title: itemName,
                    status: 'Sv. ${b.level} • $itemStatus',
                    description: itemDesc.isNotEmpty
                        ? itemDesc
                        : '$itemName arsada Sv. ${b.level} seviyesinde. '
                            'Şu anki getiri: $itemProd.',
                    details: {
                      'Üretim': itemProd,
                      'Durum': itemStatus,
                      'Seviye': 'Sv. ${b.level}',
                    },
                    actionLabel: 'Tamam',
                  ),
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
                            Expanded(
                              child: Text(itemName, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 13)),
                            ),
                            Text('Sv. ${b.level}', style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('$itemProd \u2022 $itemStatus', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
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
                    child: Text('Se\u00e7ili Yap\u0131: $activeName ($activeLvl) \u2022 $activeProd', style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.w600)),
                  ),
                  ElevatedButton(
                    onPressed: () => InfoDialog.show(
                      context,
                      title: '$activeName \u2022 Geli\u015ftirme',
                      status: '$activeLvl \u2022 ${_statusLabel(activeBuilding)}',
                      description: activeDef == null
                          ? '$activeName i\u00e7in geli\u015ftirme tan\u0131m\u0131 bulunamad\u0131.'
                          : '${activeDef.name} bir sonraki seviyeye ta\u015f\u0131nd\u0131\u011f\u0131nda '
                              'getirisi artar. Geli\u015ftirme, in\u015faat kuyru\u011funda s\u0131raya girer.',
                      details: {
                        'Mevcut getiri': activeProd.isEmpty ? '\u2014' : activeProd,
                        'Seviye': '$activeLvl / Sv. ${activeDef?.maxLevel ?? '-'}',
                      },
                      actionLabel: 'Tamam',
                    ),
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