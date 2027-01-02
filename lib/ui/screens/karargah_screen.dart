import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/engine/game_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/game_state_provider.dart';
import '../../providers/game_clock_notifier.dart';
import '../../providers/game_providers.dart';
import '../../models/defs.dart';
import '../../models/player_save_state.dart';
import '../../models/queue_item.dart';
import '../../models/resource_type.dart';
import '../widgets/info_dialog.dart';
import '../widgets/cephanelik_dialog.dart';

/// Sefer amacı: gıda toplama (yiyecek) ya da bölge savaşı.
enum _ExpeditionGoal { raid, war }

class KarargahScreen extends ConsumerStatefulWidget {
  const KarargahScreen({super.key});

  @override
  ConsumerState<KarargahScreen> createState() => _KarargahScreenState();
}

class _KarargahScreenState extends ConsumerState<KarargahScreen> {
  /// Son saatlik üretim örneklemeleri (Yiyecek, Odun).
  final List<double> _foodSamples = [];
  final List<double> _woodSamples = [];
  static const int _maxSamples = 24;

  double _lastFood = -1;
  double _lastWood = -1;

  /// Üretim değiştiğinde ya da örnek yoksa yeni örnek ekler.
  void _recordProduction(double food, double wood) {
    if (_foodSamples.isEmpty || food != _lastFood || wood != _lastWood) {
      _foodSamples.add(food);
      _woodSamples.add(wood);
      _lastFood = food;
      _lastWood = wood;
      while (_foodSamples.length > _maxSamples) {
        _foodSamples.removeAt(0);
        _woodSamples.removeAt(0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final stateAsync = ref.watch(gameStateProvider);
    final state = stateAsync.value!;
    final day = ref.watch(gameClockProvider.select((c) => c.day));
    // Rebuild every second
    ref.watch(gameClockProvider);
    final balance = ref.watch(balanceProvider).value;
    final engine = balance == null ? null : GameEngine(balance);

    final hqLevel = engine?.hqLevel(state) ?? 1;
    final totalPower = engine?.totalPower(state) ?? 0;
    final army = engine?.troopCount(state) ?? 0;
    var armyCap = engine?.troopCap(state) ?? 0;
    if (armyCap <= 0) armyCap = 100;
    final ownedRegions = engine?.ownedRegions(state) ?? 0;
    final capPct = ((army / armyCap) * 100).clamp(0, 999).toStringAsFixed(0);
    final hourly = engine?.hourlyProduction(state);
    final foodProd = hourly?[ResourceType.food] ?? 0;
    final woodProd = hourly?[ResourceType.wood] ?? 0;
    _recordProduction(foodProd, woodProd);

    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('KARARGĀH', style: TextStyle(color: AppTheme.textTitle, fontSize: 24, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('Devletinin nabzı, tek bakışta.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.gold),
                  ),
                  child: Text('GÜN $day • KOMUTA MERKEZİ', style: const TextStyle(color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('DEVLET DURUMU', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: AppTheme.positive.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.positive)),
                                    child: const Text('İSTİKRARLI', style: TextStyle(color: AppTheme.positive, fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.shield, color: AppTheme.gold, size: 32),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(_fmtPower(totalPower), style: const TextStyle(color: AppTheme.gold, fontSize: 28, fontWeight: FontWeight.bold)),
                                      Text('Toplam güç • Karargâh Sv. $hqLevel', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  _statBox('TOPRAK', ownedRegions.toString(), '${state.regions.length - ownedRegions} bölge fethedilmeyi bekliyor'),
                                  _statBox('ORDU', '$army / $armyCap', 'Kapasite %$capPct'),
                                  _statBox('KUYRUK', _activeQueueCount(state).toString(), 'aktif iş'),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('ÜRETİM (SAATLİK)', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _prodLegendDot(AppTheme.positive, 'Yiyecek +${foodProd.round()}/sa'),
                                      const SizedBox(width: 12),
                                      _prodLegendDot(AppTheme.gold, 'Odun +${woodProd.round()}/sa'),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 85,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _ProductionChartPainter(
                                    food: List.of(_foodSamples),
                                    wood: List.of(_woodSamples),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => InfoDialog.show(
                                    context,
                                    title: 'Devlet Odaklanması',
                                    status: state.focusType.labelTr,
                                    description:
                                        'Devlet odağı, kaynak üretimini yönlendirdiğin siyasettir. '
                                        'Odak değiştirmek için Ayarlar ekranını kullanabilirsin.',
                                    details: {
                                      'Karargâh Seviyesi': 'Sv. $hqLevel',
                                      'Aktif kuyruk': '${_activeQueueCount(state)} iş',
                                    },
                                    actionLabel: 'Daha Sonra',
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(color: AppTheme.cardInner, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.gold)),
                                    child: Text(state.focusType.labelTr.toUpperCase(), style: const TextStyle(color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.w600)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('HIZLI KOMUTLAR', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  _quickCard(
                                    context,
                                    Icons.groups,
                                    'Kışla',
                                    'Birim yetiştir',
                                    'Kışla',
                                    'Birimler ${state.trainingQueue.length} sırada',
                                    'Kışlada yeni birlikler eğitirsin. Ordu ekranından eğitim kuyruğunu hızlandırabilir ya da yeni birlik ekleyebilirsin.',
                                    {'Eğitimde': '${state.trainingQueue.length} sıra', 'Kapasite': '$army / $armyCap'},
                                    'Tamam',
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => showDialog(context: context, builder: (_) => const CephanelikDialog()),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                                        decoration: BoxDecoration(color: AppTheme.cardInner, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
                                        child: Column(
                                          children: [
                                            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppTheme.gold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.build, color: AppTheme.gold, size: 22)),
                                            const SizedBox(height: 10),
                                            const Text('Cephanelik', style: TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 13)),
                                            const SizedBox(height: 4),
                                            Text(hqLevel >= 2 ? 'Aktif' : 'Beklemede', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  _quickCard(
                                    context,
                                    Icons.flag,
                                    'Sefer Emirleri',
                                    '${state.expeditionQueue.length} aktif hareket',
                                    'Sefer Emirleri',
                                    '${state.expeditionQueue.length} aktif hareket',
                                    'Sefer emirleri ordularının hareketlerini yönetir. Seferler ekranından hedef bölgeleri ve ilerlemeyi görebilirsin.',
                                    {'Toplam güç': _fmtPower(totalPower)},
                                    'Tamam',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('GELİŞTİRMELER', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                                    Text('${state.constructionQueue.length + state.trainingQueue.length + state.researchQueue.length + state.expeditionQueue.length} sırada', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: _queueWidgets(context, state, balance),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _showConstructionDialog(context, ref),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(vertical: 18),
                                    decoration: BoxDecoration(color: AppTheme.cardInner, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
                                    child: const Column(
                                      children: [
                                        Icon(Icons.add, color: AppTheme.textSecondary),
                                        SizedBox(height: 4),
                                        Text('+ Yeni inşaat', style: TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.w600, fontSize: 13)),
                                        Text('Boş sıranı geliştir', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () => _showConstructionDialog(context, ref),
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Geliştir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ),
                        ),
                      ],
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

  static void _showConstructionDialog(BuildContext context, WidgetRef ref) {
    final state = ref.read(gameStateProvider).value!;
    final balance = ref.read(balanceProvider).value!;
    String? selected = balance.buildings.keys.first;
    int amount = 1;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setState) {
        final def = selected == null ? null : balance.buildings[selected!];
        final owned = state.buildings[selected!];
        final level = owned?.level ?? 0;
        final cost = def?.costForLevel(level + 1);
        final time = def?.buildTimeSecForLevel(level + 1);
        return AlertDialog(
          backgroundColor: AppTheme.card,
          title: const Text('Yeni İnşaat', style: TextStyle(color: AppTheme.gold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: selected,
                isExpanded: true,
                items: balance.buildings.keys.map((id) => DropdownMenuItem(value: id, child: Text(balance.buildings[id]!.name))).toList(),
                onChanged: (v) => setState(() => selected = v),
              ),
              const SizedBox(height: 12),
              if (def != null) ...[
                Text('Mevcut Sv. $level → ${level + 1}', style: const TextStyle(color: AppTheme.textTitle)),
                const SizedBox(height: 8),
                Text('Maliyet:', style: const TextStyle(color: AppTheme.textSecondary)),
                for (final e in cost!.entries) Text('${e.key.labelTr}: ${e.value}', style: const TextStyle(color: AppTheme.textTitle, fontSize: 12)),
                const SizedBox(height: 8),
                Text('Süre: ${time}s', style: const TextStyle(color: AppTheme.gold)),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
            ElevatedButton(
              onPressed: () {
                if (selected == null || cost == null) return;
                // Maliyeti mevcut stoklardan kontrol et.
                final missing = <String>[];
                for (final e in cost.entries) {
                  if ((state.stocks[e.key] ?? 0) < e.value) {
                    missing.add('${e.key.labelTr} ${(e.value - (state.stocks[e.key] ?? 0)).round()}');
                  }
                }
                if (missing.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Kaynak yetersiz: ${missing.join(", ")}'),
                      backgroundColor: AppTheme.danger,
                    ),
                  );
                  return;
                }
                for (final e in cost.entries) {
                  final v = (state.stocks[e.key] ?? 0) - e.value;
                  state.stocks[e.key] = v < 0 ? 0 : v;
                }
                final qi = QueueItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  kind: QueueKind.construction,
                  refId: selected!,
                  amount: amount,
                  remainingSec: time ?? 60,
                  totalSec: time ?? 60,
                );
                state.constructionQueue.add(qi);
                state.lastSavedAtMs = DateTime.now().millisecondsSinceEpoch;
                ref.read(gameRepositoryProvider).saveSave(state);
                Navigator.pop(ctx);
              },
              child: const Text('Kuyruğa Ekle'),
            ),
          ],
        );
      }),
    );
  }

  static String _goalLabel(_ExpeditionGoal g) => switch (g) {
        _ExpeditionGoal.raid => 'Yiyecek',
        _ExpeditionGoal.war => 'Savaş',
      };

  /// Gerçek AlertDialog: amaç + asker türü + sayı (Slider) seçilir.
  /// Onayda expeditionQueue'ya QueueItem ekler ve repository'ye kaydeder.
  static void showExpeditionDialog(BuildContext context, WidgetRef ref) {
    final state = ref.read(gameStateProvider).value!;
    final balance = ref.read(balanceProvider).value!;

    var goal = _ExpeditionGoal.raid;
    String? unitId = state.troopCounts.keys.isEmpty
        ? null
        : state.troopCounts.keys.first;
    var amount = 1;

    final availableUnits = state.troopCounts.keys.toList();
    int unitCount(String id) => state.troopCounts[id] ?? 0;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setState) {
        // Mevcut birim listesini tazele (dialog açıkken ordu değişebilir).
        final unitIds = availableUnits.isEmpty
            ? state.troopCounts.keys.toList()
            : availableUnits;
        if (unitId == null || !unitIds.contains(unitId)) {
          unitId = unitIds.isEmpty ? null : unitIds.first;
        }
        final maxCount = unitId == null ? 0 : unitCount(unitId!);
        if (amount > maxCount) amount = maxCount;
        if (amount < 1) amount = 1;
        final goalLabel = _goalLabel(goal);

        return AlertDialog(
          backgroundColor: AppTheme.card,
          title: const Text('Seferi Başlat', style: TextStyle(color: AppTheme.gold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Amaç seçimi
              Row(
                children: [
                  for (final g in _ExpeditionGoal.values) ...[
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => goal = g),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: goal == g ? AppTheme.gold.withValues(alpha: 0.18) : AppTheme.cardInner,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: goal == g ? AppTheme.gold : AppTheme.border),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                g == _ExpeditionGoal.raid ? Icons.agriculture : Icons.local_fire_department,
                                color: goal == g ? AppTheme.gold : AppTheme.textSecondary,
                                size: 22,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _goalLabel(g),
                                style: TextStyle(
                                  color: goal == g ? AppTheme.gold : AppTheme.textTitle,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (g != _ExpeditionGoal.values.last) const SizedBox(width: 10),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              // Asker türü
              DropdownButton<String>(
                value: unitId ?? (unitIds.isEmpty ? null : unitIds.first),
                isExpanded: true,
                items: unitIds.map((id) => DropdownMenuItem(value: id, child: Text(balance.units[id]?.name ?? id))).toList(),
                onChanged: (v) => setState(() {
                  unitId = v;
                  amount = 1;
                }),
              ),
              const SizedBox(height: 12),
              // Asker sayısı
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Asker sayısı', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  Text(
                    maxCount == 0 ? '0 hazır' : '$amount / $maxCount',
                    style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
              Slider(
                value: maxCount == 0 ? 0.0 : amount.toDouble().clamp(1.0, maxCount.toDouble()),
                min: 0,
                max: maxCount == 0 ? 1 : maxCount.toDouble(),
                divisions: maxCount == 0 ? null : maxCount,
                activeColor: AppTheme.gold,
                inactiveColor: AppTheme.border,
                onChanged: maxCount == 0
                    ? null
                    : (v) => setState(() => amount = v.round().clamp(1, maxCount)),
              ),
              const SizedBox(height: 8),
              Text(
                goal == _ExpeditionGoal.raid
                    ? '$goalLabel seferi: gıda getirisi için bölgeye baskın. Mevcut orduyla $amount birlik gönderilir.'
                    : '$goalLabel seferi: bölgeyi fethetmek için savaş. Mevcut orduyla $amount birlik gönderilir.',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
            ElevatedButton(
              onPressed: maxCount == 0
                  ? null
                  : () {
                      final finalUnitId = unitId;
                      if (finalUnitId == null || amount < 1) return;
                      // Ordudan birlikleri düş.
                      state.troopCounts[finalUnitId] = unitCount(finalUnitId) - amount;
                      if (state.troopCounts[finalUnitId]! <= 0) {
                        state.troopCounts.remove(finalUnitId);
                      }
                      // Hedef yoksa kısa bir sefer süresi (ör. gıda baskını için).
                      final durationSec = goal == _ExpeditionGoal.raid ? 90 : 180;
                      final qi = QueueItem(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        kind: QueueKind.expedition,
                        refId: finalUnitId,
                        amount: amount,
                        remainingSec: durationSec,
                        totalSec: durationSec,
                        phase: goal == _ExpeditionGoal.raid ? 'raid' : 'attack',
                      );
                      state.expeditionQueue.add(qi);
                      ref.read(gameRepositoryProvider).saveSave(state);
                      Navigator.pop(ctx);
                    },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.canvas),
              child: const Text('Seferi Başlat', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }),
    );
  }

  static String _fmtPower(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}B';
    return '$v';
  }

  static int _activeQueueCount(PlayerSaveState s) =>
      s.constructionQueue.length +
      s.trainingQueue.length +
      s.researchQueue.length +
      s.expeditionQueue.length;

  /// Grafik legendi: renkli nokta + kaynak adı ve canlı saatlik üretim.
  static Widget _prodLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }

  static List<Widget> _queueWidgets(
      BuildContext context, PlayerSaveState s, BalanceData? balance) {
    final entries = <(QueueItem, String)>[
      for (final q in s.constructionQueue)
        (q, balance?.buildings[q.refId]?.name ?? q.refId),
      for (final q in s.trainingQueue)
        (q, balance?.units[q.refId]?.name ?? q.refId),
      for (final q in s.researchQueue)
        (q, balance?.researches[q.refId]?.name ?? q.refId),
      for (final q in s.expeditionQueue)
        (q, 'Sefer: ${balance?.units[q.refId]?.name ?? q.refId}'),
    ];
    if (entries.isEmpty) {
      return [
        const SizedBox(height: 30),
        const Center(
          child: Text('Kuyruk boş', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        ),
      ];
    }
    return [
      for (final (q, name) in entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildQueueItem(
            context,
            name,
            formatDuration(q.remainingSec),
            q.progress,
          ),
        ),
    ];
  }

  static Widget _statBox(String title, String val, String sub) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(val, style: const TextStyle(color: AppTheme.textTitle, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }

  static Widget _quickCard(
    BuildContext context,
    IconData icon,
    String title,
    String sub,
    String dlgTitle,
    String dlgStatus,
    String dlgDesc,
    Map<String, String> dlgDetails,
    String actionLabel,
  ) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => InfoDialog.show(
          context,
          title: dlgTitle,
          status: dlgStatus,
          description: dlgDesc,
          details: dlgDetails,
          actionLabel: actionLabel,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          decoration: BoxDecoration(color: AppTheme.cardInner, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppTheme.gold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: AppTheme.gold, size: 22),
              ),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Text(sub, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildQueueItem(
      BuildContext context, String name, String time, double progress) {
    final pct = (progress * 100).toStringAsFixed(0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => InfoDialog.show(
        context,
        title: name,
        status: 'Kuyrukta • %$pct tamamlandı',
        description:
            '$name geliştirmesi sürüyor. Kalan süre bitince yapı otomatik olarak '
            'bir üst seviyeye çıkar.',
        details: {'Kalan süre': time, 'İlerleme': '%$pct'},
        actionLabel: 'Tamam',
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppTheme.cardInner, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.bold, fontSize: 13)),
                Text(time, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: progress, minHeight: 5, backgroundColor: AppTheme.border, color: AppTheme.gold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => InfoDialog.show(
                  context,
                  title: '$name • Hızlandırma',
                  status: 'Kalan süre $time',
                  description:
                      'Kuyruğu hızlandırmak için hızlandırma kartı gerekir. '
                      'Envanterinde yeterli hızlandırma yok; Mağaza ekranından bakabilirsin.',
                  details: {'İlerleme': '%$pct'},
                  actionLabel: 'Tamam',
                ),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.gold), foregroundColor: AppTheme.gold, minimumSize: const Size(0, 30)),
                child: const Text('Hızlandır', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

/// Canlı çift çizgili üretim grafiği: Yiyecek (yeşil) ve Odun (altın).
/// Sefer başlatma diyaloğunu açar (Seferler ekranından erişim için).
void showExpeditionDialog(BuildContext context, WidgetRef ref) {
  _KarargahScreenState.showExpeditionDialog(context, ref);
}

class _ProductionChartPainter extends CustomPainter {
  _ProductionChartPainter({required this.food, required this.wood});

  final List<double> food;
  final List<double> wood;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // Yatay ızgara çizgileri.
    final grid = Paint()
      ..color = AppTheme.borderSubtle.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = size.height * (i / 2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final maxVal = [
      ...food,
      ...wood,
    ].fold<double>(0, (m, v) => v > m ? v : m);
    if (maxVal <= 0) return;

    _drawSeries(canvas, size, food, AppTheme.positive, maxVal);
    _drawSeries(canvas, size, wood, AppTheme.gold, maxVal);
  }

  void _drawSeries(Canvas canvas, Size size, List<double> values, Color color, double maxVal) {
    if (values.isEmpty) return;
    final topPad = 6.0;
    final bottomPad = 6.0;
    final usableH = size.height - topPad - bottomPad;

    Offset pointAt(int i, double v) {
      final x = values.length == 1 ? size.width : size.width * (i / (values.length - 1));
      final y = topPad + usableH * (1 - v / maxVal);
      return Offset(x, y);
    }

    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final p = pointAt(i, values[i]);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }

    // Altı doldurma.
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.0)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fill, fillPaint);

    final line = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, line);

    // Son örnek noktası.
    final last = pointAt(values.length - 1, values.last);
    canvas.drawCircle(last, 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ProductionChartPainter oldDelegate) {
    if (oldDelegate.food.length != food.length || oldDelegate.wood.length != wood.length) {
      return true;
    }
    for (var i = 0; i < food.length; i++) {
      if (oldDelegate.food[i] != food[i]) return true;
    }
    for (var i = 0; i < wood.length; i++) {
      if (oldDelegate.wood[i] != wood[i]) return true;
    }
    return false;
  }
}