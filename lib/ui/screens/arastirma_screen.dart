import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/defs.dart';
import '../../models/player_save_state.dart';
import '../../models/queue_item.dart';
import '../../models/resource_type.dart';
import '../../providers/game_providers.dart';
import '../../providers/game_state_provider.dart';

class ArastirmaScreen extends ConsumerStatefulWidget {
  const ArastirmaScreen({super.key});

  @override
  ConsumerState<ArastirmaScreen> createState() => _ArastirmaScreenState();
}

class _ArastirmaScreenState extends ConsumerState<ArastirmaScreen> {
  String _selectedCat = 'tum';
  String _selectedId = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final balance = ref.read(balanceProvider).value;
      if (balance == null || balance.researches.isEmpty) return;
      final first = balance.researches.values.toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      setState(() => _selectedId = first.first.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeaderBar(),
            const SizedBox(height: 12),
            _CategoryChips(
              selected: _selectedCat,
              onChanged: (c) => setState(() => _selectedCat = c),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: _ResearchBody(
                      selectedId: _selectedId,
                      selectedCat: _selectedCat,
                      onTap: (id) => setState(() => _selectedId = id),
                    ),
                  ),
                  const VerticalDivider(width: 1, color: AppTheme.border),
                  Expanded(
                    flex: 1,
                    child: _DetailPanel(
                      selectedId: _selectedId,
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
}

class _HeaderBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saveAsync = ref.watch(gameStateProvider);
    final save = saveAsync.value;
    final active = save == null
        ? null
        : (save.researchQueue.isNotEmpty ? save.researchQueue.first : null);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: const Text(
              'ARAŞTIRMA',
              style: TextStyle(
                color: AppTheme.textTitle,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (active != null) ...[
            const SizedBox(width: 12),
            SizedBox(
              width: 260,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'AKTİF ARAŞTIRMA',
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: active.progress,
                      minHeight: 8,
                      backgroundColor: AppTheme.borderSubtle,
                      valueColor: const AlwaysStoppedAnimation(AppTheme.gold),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${active.refId}  •  ${formatDuration(active.remainingSec)}',
                    style: const TextStyle(
                      color: AppTheme.textTitle,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryChips extends ConsumerStatefulWidget {
  final ValueChanged<String> onChanged;
  final String selected;

  const _CategoryChips({required this.onChanged, required this.selected});

  @override
  ConsumerState<_CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends ConsumerState<_CategoryChips> {
  static const _categories = <(String key, String label)>[
    ('tum', 'Tümü'),
    ('ekonomi', 'Ekonomi'),
    ('askeri', 'Askeri'),
    ('savunma', 'Savunma'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _categories.map((c) {
          final active = widget.selected == c.$1;
          return FilterChip(
            label: Text(c.$2,
                style: TextStyle(
                  color: active ? AppTheme.canvas : AppTheme.textTitle,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                )),
            selected: active,
            onSelected: (_) => widget.onChanged(c.$1),
            backgroundColor: AppTheme.cardInner,
            selectedColor: AppTheme.gold,
            checkmarkColor: AppTheme.canvas,
            side: BorderSide(
              color: active ? AppTheme.gold : AppTheme.border,
              width: active ? 1.5 : 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ResearchBody extends ConsumerWidget {
  final String selectedId;
  final String selectedCat;
  final ValueChanged<String> onTap;

  const _ResearchBody({
    required this.selectedId,
    required this.selectedCat,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(balanceProvider);
    final saveAsync = ref.watch(gameStateProvider);
    final balance = balanceAsync.value;
    final save = saveAsync.value;
    if (balance == null || save == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.gold),
      );
    }

    final researches = balance.researches.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final filtered = selectedCat == 'tum'
        ? researches
        : researches.where((r) => r.category == selectedCat).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ARAŞTIRMA KARTLARI (${filtered.length})',
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final r = filtered[i];
                final done = save.completedResearch.contains(r.id);
                final queued = save.researchQueue.any(
                    (q) => q.kind == QueueKind.research && q.refId == r.id);
                final sel = selectedId == r.id;
                return _ResearchCard(
                  research: r,
                  save: save,
                  done: done,
                  queued: queued,
                  selected: sel,
                  onTap: () => onTap(r.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


class _ResearchCard extends StatelessWidget {
  final ResearchDef research;
  final PlayerSaveState save;
  final bool done;
  final bool queued;
  final bool selected;
  final VoidCallback onTap;

  const _ResearchCard({
    required this.research,
    required this.save,
    required this.done,
    required this.queued,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final academy = save.buildings['akademi']?.level ?? 0;
    final unlocked = academy >= research.minAcademyLevel &&
        (research.requires == null ||
            save.completedResearch.contains(research.requires));
    final color = selected
        ? AppTheme.gold
        : (done
            ? AppTheme.positive
            : (queued ? AppTheme.info : (unlocked ? AppTheme.border : AppTheme.textMuted)));
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.cardInner,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppTheme.gold : AppTheme.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color, width: 1),
              ),
              child: Icon(
                done ? Icons.check : Icons.science_outlined,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        research.name,
                        style: TextStyle(
                          color: AppTheme.textTitle,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        research.category.toUpperCase(),
                        style: TextStyle(
                          color: color,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    research.desc,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (done)
                        const Text('TAMAMLANDI',
                            style: TextStyle(
                                color: AppTheme.positive,
                                fontSize: 10,
                                fontWeight: FontWeight.w700)),
                      if (queued)
                        const Text('KUYRUKTA',
                            style: TextStyle(
                                color: AppTheme.info,
                                fontSize: 10,
                                fontWeight: FontWeight.w700)),
                      if (!done && !queued) ...[
                        Text(
                          'Akademi Sv.${research.minAcademyLevel}',
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${research.timeSec ~/ 60} dk',
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ],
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

class _DetailPanel extends ConsumerWidget {
  final String selectedId;

  const _DetailPanel({required this.selectedId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(balanceProvider);
    final saveAsync = ref.watch(gameStateProvider);
    final balance = balanceAsync.value;
    final save = saveAsync.value;
    final def = selectedId.isEmpty || balance == null
        ? null
        : balance.researches[selectedId];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DETAY',
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: def == null || save == null || balance == null
                ? const Center(
                    child: Text('Bir araştırma seçin.',
                        style: TextStyle(color: AppTheme.textMuted)))
                : _DetailContent(
                    research: def,
                    save: save,
                    balance: balance,
                  ),
          ),
        ],
      ),
    );
  }
}

class _DetailContent extends ConsumerWidget {
  final ResearchDef research;
  final PlayerSaveState save;
  final BalanceData balance;

  const _DetailContent({
    required this.research,
    required this.save,
    required this.balance,
  });

  bool get done => save.completedResearch.contains(research.id);
  bool get queued => save.researchQueue.any(
      (q) => q.kind == QueueKind.research && q.refId == research.id);
  int get academyLevel => save.buildings['akademi']?.level ?? 0;
  bool get canStart =>
      !done &&
      !queued &&
      academyLevel >= research.minAcademyLevel &&
      (research.requires == null ||
          save.completedResearch.contains(research.requires)) &&
      _resourcesSufficient;

  bool get _resourcesSufficient {
    for (final e in research.cost.entries) {
      if (e.value <= 0) continue;
      if ((save.stocks[e.key] ?? 0) < e.value) return false;
    }
    return true;
  }

  String? get blockReason {
    if (done) return 'Zaten tamamlandı.';
    if (queued) return 'Zaten kuyrukta.';
    if (academyLevel < research.minAcademyLevel) {
      return 'Akademi seviyesi yetersiz (gerekli Sv.${research.minAcademyLevel}).';
    }
    if (research.requires != null &&
        !save.completedResearch.contains(research.requires)) {
      return 'Önkoşul eksik: ${balance.researches[research.requires]?.name ?? research.requires}.';
    }
    if (!_resourcesSufficient) {
      final missing = <String>[];
      for (final e in research.cost.entries) {
        if (e.value <= 0) continue;
        final have = save.stocks[e.key] ?? 0;
        if (have < e.value) {
          missing.add('${e.key.labelTr} -${(e.value - have).ceil()}');
        }
      }
      return 'Kaynak yetersiz: ${missing.join(", ")}.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final costEntries = research.cost.entries.where((e) => e.value > 0).toList();
    final time = formatDuration(research.timeSec);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(research.name,
                        style: const TextStyle(
                          color: AppTheme.textTitle,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        )),
                    const SizedBox(height: 4),
                    Text(
                      '${research.category.toUpperCase()}  •  Akademi Sv.${research.minAcademyLevel}  •  $time',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: done
                      ? AppTheme.positive.withValues(alpha: 0.15)
                      : AppTheme.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: done ? AppTheme.positive : AppTheme.gold,
                  ),
                ),
                child: Text(
                  done ? 'TAMAMLANDI' : queued ? 'KUYRUKTA' : 'HAZIR',
                  style: TextStyle(
                    color: done ? AppTheme.positive : AppTheme.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('AÇIKLAMA',
              style: TextStyle(
                color: AppTheme.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 6),
          Text(research.desc,
              style: const TextStyle(
                color: AppTheme.textTitle,
                fontSize: 13,
                height: 1.5,
              )),
          if (research.requires != null) ...[
            const SizedBox(height: 12),
            const Text('ÖNKOŞUL',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                )),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.cardInner,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline,
                      size: 14, color: AppTheme.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${balance.researches[research.requires]?.name ?? research.requires} tamamlanmalı.',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Text('MALİYET',
              style: TextStyle(
                color: AppTheme.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: costEntries.map((e) {
              final have = save.stocks[e.key] ?? 0;
              final enough = have >= e.value;
              return _CostChip(
                label: e.key.labelTr,
                need: e.value.round(),
                have: have.round(),
                enough: enough,
              );
            }).toList(),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: canStart ? () => _startResearch(context, ref) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: canStart ? AppTheme.gold : AppTheme.borderSubtle,
                foregroundColor: canStart ? AppTheme.canvas : AppTheme.textMuted,
                disabledBackgroundColor: AppTheme.borderSubtle,
              ),
              child: Text(
                blockReason ?? 'Araştırmayı Başlat',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (blockReason != null) ...[
            const SizedBox(height: 8),
            Text(blockReason!,
                style: const TextStyle(
                  color: AppTheme.danger,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                )),
          ],
        ],
      ),
    );
  }

  void _startResearch(BuildContext context, WidgetRef ref) {
    if (!canStart) return;
    for (final e in research.cost.entries) {
      if (e.value <= 0) continue;
      final v = (save.stocks[e.key] ?? 0) - e.value;
      save.stocks[e.key] = v < 0 ? 0 : v;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    save.researchQueue.add(QueueItem(
      id: 'rs_${now}_${research.id}',
      kind: QueueKind.research,
      refId: research.id,
      amount: 1,
      remainingSec: research.timeSec,
      totalSec: research.timeSec,
    ));
    save.lastSavedAtMs = now;
    final messenger = ScaffoldMessenger.of(context);
    ref.read(gameRepositoryProvider).saveSave(save).then((_) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('${research.name} araştırma kuyruğuna eklendi.'),
          backgroundColor: AppTheme.gold,
        ),
      );
    });
  }
}

class _CostChip extends StatelessWidget {
  final String label;
  final int need;
  final int have;
  final bool enough;
  const _CostChip({
    required this.label,
    required this.need,
    required this.have,
    required this.enough,
  });

  @override
  Widget build(BuildContext context) {
    final color = enough ? AppTheme.textTitle : AppTheme.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.cardInner,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label ', style: TextStyle(color: color, fontSize: 11)),
          Text('$need / $have',
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              )),
        ],
      ),
    );
  }
}
