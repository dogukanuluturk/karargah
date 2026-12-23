import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/player_save_state.dart';
import '../../models/queue_item.dart';
import '../../models/queue_item.dart';
import '../../providers/game_providers.dart';
import '../../providers/game_state_provider.dart';

class EgitimDialog extends ConsumerStatefulWidget {
  const EgitimDialog({super.key});

  @override
  ConsumerState<EgitimDialog> createState() => _EgitimDialogState();
}

class _EgitimDialogState extends ConsumerState<EgitimDialog> {
  String? unitId;
  double amount = 1;

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(balanceProvider).value;
    final state = ref.watch(gameStateProvider).value;
    if (balance == null || state == null) return const SizedBox.shrink();

    unitId ??= balance.units.keys.first;

    return AlertDialog(
      backgroundColor: AppTheme.card,
      title: const Text('Asker Eğitimi', style: TextStyle(color: AppTheme.gold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<String>(
            value: unitId,
            isExpanded: true,
            items: balance.units.keys.map((id) => DropdownMenuItem(value: id, child: Text(balance.units[id]!.name))).toList(),
            onChanged: (v) => setState(() => unitId = v),
          ),
          const SizedBox(height: 12),
          Text('Adet: ${amount.toInt()}', style: const TextStyle(color: AppTheme.textTitle)),
          Slider(
            value: amount,
            min: 1,
            max: 100,
            onChanged: (v) => setState(() => amount = v),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: () {
            final qi = QueueItem(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              kind: QueueKind.training,
              refId: unitId!,
              amount: amount.toInt(),
              remainingSec: 60,
              totalSec: 60,
            );
            state.trainingQueue.add(qi);
            ref.read(gameRepositoryProvider).saveSave(state);
            Navigator.pop(context);
          },
          child: const Text('Eğitime Başla'),
        ),
      ],
    );
  }
}
