import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/engine/game_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../models/defs.dart';
import '../../models/player_save_state.dart';
import '../../models/queue_item.dart';
import '../../providers/game_providers.dart';
import '../../providers/game_state_provider.dart';
import '../../providers/game_clock_notifier.dart';
import '../widgets/info_dialog.dart';
import '../widgets/egitim_dialog.dart';
import '../widgets/komutan_dialog.dart';

class OrduScreen extends ConsumerStatefulWidget {
  const OrduScreen({super.key});

  @override
  ConsumerState<OrduScreen> createState() => _OrduScreenState();
}

class _OrduScreenState extends ConsumerState<OrduScreen> {
  @override
  Widget build(BuildContext context) {
    final saveAsync = ref.watch(gameStateProvider);
    // Rebuild every second
    ref.watch(gameClockProvider);
    final balance = ref.watch(balanceProvider).value;
    final save = saveAsync.value;
    if (save == null || balance == null) {
      return const Scaffold(
        backgroundColor: AppTheme.canvas,
        body: Center(child: CircularProgressIndicator(color: AppTheme.gold)),
      );
    }
    final engine = GameEngine(balance);

    final hqLevel = engine.hqLevel(save);
    final armyPower = _armyPower(save, balance);
    final totalPower = engine.totalPower(save);
    final troopCount = engine.troopCount(save);
    final troopCap = engine.troopCap(save);
    final expeditionCount = save.expeditionQueue.fold<int>(0, (a, q) => a + q.amount);
    final woundedCount = 0; // İleride revir mantığıyla güncellenecek
    final readyCount = (troopCount - expeditionCount - woundedCount).clamp(0, troopCap);

    final trainingCount = save.trainingQueue.fold<int>(
      0, (a, q) => a + q.amount,
    );

    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gridHeight = (constraints.maxHeight - 240).clamp(
              200.0, double.infinity,
            );

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderRow(
                      troopCount, troopCap, armyPower, totalPower,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: gridHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 64,
                            child: Column(
                              children: [
                                Expanded(
                                  flex: 25,
                                  child: _buildUnitCards(
                                    save, balance, engine, armyPower, troopCap,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  flex: 25,
                                  child: _buildGarnizonRevir(
                                    readyCount, trainingCount, troopCap,
                                    expeditionCount,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  flex: 50,
                                  child: _buildEgitimKuyrugu(
                                    save, balance, hqLevel,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 36,
                            child: Column(
                              children: [
                                Expanded(
                                  flex: 50,
                                  child: _buildKomutanlar(
                                    hqLevel, troopCount, troopCap,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  flex: 50,
                                  child: _buildBirlikDizilisi(),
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
          },
        ),
      ),
    );
  }

  Widget _buildHeaderRow(
    int troopCount, int troopCap, int armyPower, int totalPower,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ORDU & KIŞLA',
                style: TextStyle(
                  color: AppTheme.textTitle,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$troopCount / $troopCap Asker',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.gold.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.gold),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events,
                size: 16,
                color: AppTheme.gold,
              ),
              const SizedBox(width: 6),
              Text(
                'Toplam Ordu Gücü: $armyPower',
                style: const TextStyle(
                  color: AppTheme.gold,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUnitCards(
    PlayerSaveState save,
    BalanceData balance,
    GameEngine engine,
    int armyPower,
    int troopCap,
  ) {
    final unitCards = <Widget>[];
    for (final id in balance.units.keys) {
      final count = save.troopCounts[id] ?? 0;
      if (count <= 0) continue;
      final u = balance.units[id]!;
      final power = u.power * count;
      final ratio = armyPower == 0 ? 0.0 : (power / armyPower).clamp(0.0, 1.0);
      final training = save.trainingQueue
          .where((q) => q.refId == id)
          .fold(0, (a, q) => a + q.amount);
      unitCards.add(_unitCard(
        u,
        count,
        power,
        ratio,
        training > 0 ? '$training birlik eğitimde' : null,
      ));
    }
    if (unitCards.isEmpty) {
      unitCards.add(_emptyUnitCard(troopCap));
    }

    return GridView.count(
      crossAxisCount: 4,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 0.85,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: unitCards,
    );
  }

  Widget _unitCard(
    UnitDef u,
    int count,
    int power,
    double ratio,
    String? badge,
  ) {
    final name = u.name.toUpperCase();
    final tier = 'T ${u.tier}';
    final color = _unitColor(u.id);
    final icon = _unitIcon(u.id);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: AppTheme.textTitle,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                tier,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Flexible(
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: color.withValues(alpha: 0.5)),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        count.toString(),
                        style: const TextStyle(
                          color: AppTheme.textTitle,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Güç: $power',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (badge != null)
                        Text(
                          badge,
                          style: const TextStyle(
                            color: AppTheme.positive,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        )
                      else
                        const Text(
                          'Hazır',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 9,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 26,
            child: ElevatedButton(
              onPressed: () => showDialog(context: context, builder: (_) => const EgitimDialog()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.gold,
                foregroundColor: AppTheme.canvas,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'Eğit',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyUnitCard(int troopCap) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people,
            size: 32,
            color: AppTheme.textMuted,
          ),
          const SizedBox(height: 8),
          const Text(
            'ORDU YOK',
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Kapasite $troopCap',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 26,
            child: ElevatedButton(
              onPressed: () => InfoDialog.show(
                context,
                title: 'Birlik Yok',
                status: 'Ordu',
                description:
                    'Ordunda henüz birlik yok. Kışla ekranından ilk birliğinizi eğitmeye başlayabilirsiniz.',
                actionLabel: 'Tamam',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.gold,
                foregroundColor: AppTheme.canvas,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'Eğit',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGarnizonRevir(
    int readyCount, int trainingCount, int troopCap, int expeditionCount,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'GARNİZON & REVİR',
                style: TextStyle(
                  color: AppTheme.textTitle,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Toplam Kapasite: $troopCap Asker',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _statusBox(
                    Icons.shield,
                    AppTheme.positive,
                    'Kışlada Hazır',
                    readyCount.toString(),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _statusBox(
                    Icons.fort,
                    AppTheme.info,
                    'Seferde',
                    expeditionCount.toString(),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _statusBox(
                    Icons.local_hospital,
                    AppTheme.danger,
                    'Revirde Yaralı',
                    '0',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'İyileştirme Maliyeti: ',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
              Text(
                '0 Yiyecek',
                style: const TextStyle(
                  color: AppTheme.warning,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 30,
            child: ElevatedButton(
              onPressed: () => InfoDialog.show(
                context,
                title: 'Yaralıları İyileştir',
                status: 'Revir • 0 yaralı',
                description:
                    'Yaralı askarı iyileştirmek için yiyecek kaynaçı tüketilir. '
                    'Şu anda iyileştirilecek yaralı yok.',
                details: {
                  'Yaralı': '0',
                  'Maliyet': '0 Yiyecek',
                },
                actionLabel: 'Tamam',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.positive,
                foregroundColor: AppTheme.canvas,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.healing, size: 14, color: AppTheme.canvas),
                  SizedBox(width: 6),
                  Text(
                    'Yaralılı İyileştir',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBox(
    IconData icon, Color color, String label, String value,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color == AppTheme.danger
                      ? color
                      : AppTheme.textSecondary,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: color == AppTheme.danger ? color : AppTheme.textTitle,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEgitimKuyrugu(
    PlayerSaveState save,
    BalanceData balance,
    int hqLevel,
  ) {
    final trainItems = <Widget>[];
    for (final q in save.trainingQueue) {
      final name = balance.units[q.refId]?.name ?? q.refId;
      final pct = (q.progress * 100).toStringAsFixed(0);
      trainItems.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.cardInner,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.gold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.gold.withValues(alpha: 0.4)),
                  ),
                  child: const Icon(Icons.fort, size: 16, color: AppTheme.gold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$name • Sv. $hqLevel',
                        style: const TextStyle(
                          color: AppTheme.textTitle,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Text(
                            'Eğitim süryor',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '%$pct',
                            style: const TextStyle(
                              color: AppTheme.gold,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatDuration(q.remainingSec),
                      style: const TextStyle(
                        color: AppTheme.textTitle,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 70,
                      height: 24,
                      child: ElevatedButton(
                        onPressed: () => InfoDialog.show(
                          context,
                          title: '$name • Hızlandırma',
                          status: '%$pct tamamlandı',
                          description:
                              'Eğitimi hızlandırmak için hızlandırma kartı gerekir. '
                              'Envanterinde kullanılabilir hızlandırma yok.',
                          details: {
                            'İşleme': '%$pct',
                            'Kalan süre': formatDuration(q.remainingSec),
                          },
                          actionLabel: 'Tamam',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.gold,
                          foregroundColor: AppTheme.canvas,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        child: const Text(
                          'Hızlandır',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'EĞİTİM KUYRUĞU',
              style: TextStyle(
                color: AppTheme.positive,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            Text(
              '${save.trainingQueue.length} sıra dolu • 1 boş sıra',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (trainItems.isEmpty)
          const Expanded(
            child: Center(
              child: Text(
                'Eğitim kuyruğu boş.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          )
        else
          Expanded(child: Column(children: trainItems)),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 34,
          child: OutlinedButton(
            onPressed: () => InfoDialog.show(
              context,
              title: 'Yeni Eğitim Sırası',
              status: 'Eğitim Kuyruğu',
              description:
                  'Boş bir eğitim sırası açmak için kışla seviyenizi artırmalısı. '
                  'Mevcut sıra kapasitesiz.',
              actionLabel: 'Tamam',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.gold,
              side: const BorderSide(color: AppTheme.gold),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_circle, size: 16, color: AppTheme.gold),
                SizedBox(width: 6),
                Text(
                  '+ Boş Eğitim Sırası',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKomutanlar(
    int hqLevel,
    int troopCount,
    int troopCap,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'KOMUTAN KADROSU',
                style: TextStyle(
                  color: AppTheme.textTitle,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showDialog(context: context, builder: (_) => const KomutanDialog()),
                child: const Text(
                  '1 Boş Slot',
                  style: TextStyle(
                    color: AppTheme.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _komutanRow(
            Icons.fort,
            AppTheme.gold,
            'Komutan Timur',
            'Sv. 24 • +%12 Saldırı',
            'Seferde',
            AppTheme.warning,
          ),
          const SizedBox(height: 6),
          _komutanRow(
            Icons.gps_fixed,
            AppTheme.info,
            'Komutan Göktuğ',
            'Sv. 21 • +%10 Menzil',
            'Dönüyor',
            AppTheme.info,
          ),
          const SizedBox(height: 6),
          _komutanRow(
            Icons.fort,
            AppTheme.positive,
            'Komutan Aybars',
            'Sv. 19 • +%10 Kuşatma',
            'Hazır',
            AppTheme.positive,
          ),
        ],
      ),
    );
  }

  Widget _komutanRow(
    IconData icon,
    Color color,
    String name,
    String subtitle,
    String status,
    Color statusColor,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDialog(context: context, builder: (_) => KomutanDialog(komutanAdi: name)),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardInner,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: AppTheme.textTitle,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 9,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: statusColor.withValues(alpha: 0.5)),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBirlikDizilisi() {
    const positions = [
      ['Sol Flank', 'Merkez', 'Sağ Flank'],
      ['Arka Kafile', 'Komuta Merkezi', 'İleri Sırt'],
      ['Keçe', 'Reserve', 'Gözetleme'],
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'BIRLİK DİZİLİŞİ',
                style: TextStyle(
                  color: AppTheme.textTitle,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                '3x3',
                style: TextStyle(
                  color: AppTheme.gold,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: positions.expand((row) => row.map((pos) {
                return _formationSlot(pos);
              })).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _formationSlot(String position) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.people,
            size: 16,
            color: AppTheme.textMuted,
          ),
          const SizedBox(height: 4),
          Text(
            position,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            '—',
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Color _unitColor(String id) {
    final lower = id.toLowerCase();
    if (lower.contains('piyade') || lower.contains('infantry')) {
      return AppTheme.gold;
    }
    if (lower.contains('okcu') || lower.contains('archer')) {
      return AppTheme.positive;
    }
    if (lower.contains('suvari') || lower.contains('cavalry')) {
      return AppTheme.info;
    }
    if (lower.contains('kusatma') || lower.contains('siege')) {
      return AppTheme.danger;
    }
    return AppTheme.gold;
  }

  IconData _unitIcon(String id) {
    final lower = id.toLowerCase();
    if (lower.contains('piyade') || lower.contains('infantry')) {
      return Icons.fort;
    }
    if (lower.contains('okcu') || lower.contains('archer')) {
      return Icons.gps_fixed;
    }
    if (lower.contains('suvari') || lower.contains('cavalry')) {
      return Icons.shield;
    }
    if (lower.contains('kusatma') || lower.contains('siege')) {
      return Icons.fort;
    }
    return Icons.people;
  }

  /// Sadece birliklerden gelen güç (bina gücü hariç).
  static int _armyPower(PlayerSaveState s, BalanceData balance) {
    var p = 0;
    for (final e in s.troopCounts.entries) {
      p += (balance.units[e.key]?.power ?? 0) * e.value;
    }
    return p;
  }
}
