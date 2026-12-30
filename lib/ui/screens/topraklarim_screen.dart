import 'dart:math' as math show cos, pi, sin;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/defs.dart';
import '../../models/player_save_state.dart';
import '../../models/queue_item.dart';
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
        BuildingStatus.building => 'İnşa ediliyor',
        BuildingStatus.upgrading => 'Yükseltiliyor',
        BuildingStatus.idle => 'Aktif',
      };

  /// Seçili yapının bir sonraki seviye maliyetini ve süresini gösteren onay
  /// penceresi. Onayda kaynakları düşürür, inşaat kuyruğuna QueueItem ekler
  /// ve kaydı yazar (karargah_screen'deki inşaat akışıyla aynı desen).
  void _showUpgradeDialog(OwnedBuilding b, BuildingDef? def) {
    final save = ref.read(gameStateProvider).value;
    if (save == null) return;
    if (def == null) {
      InfoDialog.show(
        context,
        title: b.buildingId,
        status: _levelLabel(b),
        description: 'Bu yapı için geliştirme tanımı bulunamadı.',
        actionLabel: 'Tamam',
      );
      return;
    }
    final next = b.level + 1;
    if (b.level >= def.maxLevel) {
      InfoDialog.show(
        context,
        title: '${def.name} • ${_levelLabel(b)}',
        status: 'En yüksek seviye',
        description:
            '${def.name} zaten Sv. ${def.maxLevel} seviyesinde, daha fazla '
            'geliştirilemez.',
        actionLabel: 'Tamam',
      );
      return;
    }
    // Sv. b.level -> b.level+1 geçişinin maliyeti ve süresi
    // (karargah_screen'deki inşaat formülüyle aynı konvansiyon).
    final cost = def.costForLevel(b.level + 1);
    final time = def.buildTimeSecForLevel(b.level + 1);
    final missing = <String>[];
    for (final e in cost.entries) {
      if (e.value <= 0) continue;
      final have = save.stocks[e.key] ?? 0;
      if (have < e.value) {
        missing.add('${e.key.labelTr} ${(e.value - have).ceil()}');
      }
    }
    InfoDialog.show(
      context,
      title: '${def.name} • Sv. ${b.level} → $next',
      status: missing.isEmpty ? 'Onay bekliyor' : 'Kaynak yetersiz',
      description: missing.isEmpty
          ? 'Geliştirme inşaat kuyruğuna eklenir, maliyet anında düşülür.'
          : 'Kaynak yetersiz: ${missing.join(", ")}. '
              'Önce üretimi veya depoyu güçlendir.',
      details: {
        for (final e in cost.entries.where((e) => e.value > 0))
          e.key.labelTr: '${e.value.round()} / elde ${((save.stocks[e.key] ?? 0)).round()}',
        'Süre': formatDuration(time),
      },
      actionLabel: missing.isEmpty ? 'Geliştir' : null,
      onAction: () => _queueUpgrade(save, b, def, cost, time),
    );
  }

  /// Onaylanan geliştirmeyi uygular: stok düşümü + kuyruk kaydı + save.
  void _queueUpgrade(
    PlayerSaveState save,
    OwnedBuilding b,
    BuildingDef def,
    Map<ResourceType, double> cost,
    int time,
  ) {
    for (final e in cost.entries) {
      final v = (save.stocks[e.key] ?? 0) - e.value;
      save.stocks[e.key] = v < 0 ? 0 : v;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final qi = QueueItem(
      id: 'up_${now}_${b.buildingId}',
      kind: QueueKind.construction,
      refId: b.buildingId,
      amount: b.level + 1,
      remainingSec: time,
      totalSec: time,
    );
    save.constructionQueue.add(qi);
    save.lastSavedAtMs = now;
    ref.read(gameRepositoryProvider).saveSave(save);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${def.name} Sv. ${b.level + 1} kuyruğa eklendi.')),
    );
    setState(() {});
  }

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
      body: Padding(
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
                      Text('Karargâh Sv. ${save.buildings['karargah']?.level ?? 1} • ${owned.length} yapılı arsa', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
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
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(child: CustomPaint(painter: _CastleIsometricPainter())),
                    ...List.generate(owned.length, (i) {
                      final b = owned[i];
                      final def = balance.buildings[b.buildingId];
                      final name = def?.name ?? b.buildingId;
                      // Etiketler kalenin dış çemberinde (elips halkasında)
                      // dağıtılır; merkez bandı boş kalır, böylece ortadaki
                      // 'KARARGÂH KALESİ' yazısıyla hiçbir etiket çakışmaz.
                      final t = 2 * math.pi * i / owned.length - math.pi / 2;
                      final fx = 0.86 * math.cos(t);
                      final fy = 0.84 * math.sin(t);
                      return Align(
                        alignment: Alignment(fx, fy),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedPlot = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.cardInner,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _selectedPlot == i ? AppTheme.gold : AppTheme.borderSubtle, width: _selectedPlot == i ? 2 : 1),
                            ),
                            child: Text('$name Sv.${b.level}', style: const TextStyle(color: AppTheme.textTitle, fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: owned.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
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
                          Text('$itemProd • $itemStatus', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  );
                },
              ),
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
                    child: Text('Seçili Yapı: $activeName ($activeLvl) • $activeProd', style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.w600)),
                  ),
                  ElevatedButton(
                    onPressed: () => _showUpgradeDialog(activeBuilding, activeDef),
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas),
                    child: const Text('Yapıyı Geliştir', style: TextStyle(fontWeight: FontWeight.bold)),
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

    label('KARARGÂH KALESİ', Offset(cx, cy));
    label('Kuzey Surları', Offset(cx, cy - 72));
    label('Demir Ocağı', Offset(cx + 125, cy));
    label('Çiftlik', Offset(cx - 125, cy));
    label('Kışla & Talimhane', Offset(cx, cy + 72));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
