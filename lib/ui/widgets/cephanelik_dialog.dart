import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/queue_item.dart';
import '../../providers/game_providers.dart';
import '../../providers/game_state_provider.dart';

class CephanelikDialog extends ConsumerStatefulWidget {
  const CephanelikDialog({super.key});

  @override
  ConsumerState<CephanelikDialog> createState() => _CephanelikDialogState();
}

class _CephanelikDialogState extends ConsumerState<CephanelikDialog> {
  int selected = 0;

  static const _items = [
    _CephaneItem('Demir Kılıç', '10 Kaynak', '+%5 Saldırı'),
    _CephaneItem('Çelik Zırh', '15 Kaynak', '+%8 Savunma'),
    _CephaneItem('Uzun Yay', '12 Kaynak', '+%6 Menzil'),
    _CephaneItem('Kuşatma Koçbaşı', '20 Kaynak', '+%10 Kuşatma'),
  ];

  @override
  Widget build(BuildContext context) {
    final item = _items[selected];
    final state = ref.watch(gameStateProvider).value;
    final cost = _costAmount(item.cost);
    final enough = state != null
        ? state.stocks.values.any((v) => v >= cost)
        : false;

    return AlertDialog(
      backgroundColor: AppTheme.card,
      title: const Text('Cephanelik', style: TextStyle(color: AppTheme.gold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<int>(
            value: selected,
            isExpanded: true,
            items: List.generate(_items.length, (i) => DropdownMenuItem(value: i, child: Text(_items[i].name))),
            onChanged: (v) => setState(() => selected = v ?? 0),
          ),
          const SizedBox(height: 12),
          Text('Maliyet: ${item.cost}', style: const TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          Text('Bonus: ${item.bonus}', style: const TextStyle(color: AppTheme.textTitle)),
          if (state == null) ...[
            const SizedBox(height: 8),
            const Text('Durum yükleniyor...', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
          ] else if (!enough) ...[
            const SizedBox(height: 8),
            const Text('Yeterli kaynak yok.', style: TextStyle(color: AppTheme.danger, fontSize: 11)),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: state == null || !enough ? null : () => _produce(context, item),
          child: const Text('Üret / Kuşan'),
        ),
      ],
    );
  }

  int _costAmount(String cost) => int.tryParse(cost.split(' ').first) ?? 0;

  void _produce(BuildContext context, _CephaneItem item) {
    final state = ref.read(gameStateProvider).value;
    if (state == null) return;
    final qi = QueueItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      kind: QueueKind.construction,
      refId: item.name,
      amount: 1,
      remainingSec: 60,
      totalSec: 60,
    );
    state.constructionQueue.add(qi);
    ref.read(gameRepositoryProvider).saveSave(state);
    Navigator.pop(context);
  }
}

class _CephaneItem {
  final String name;
  final String cost;
  final String bonus;
  const _CephaneItem(this.name, this.cost, this.bonus);
}
