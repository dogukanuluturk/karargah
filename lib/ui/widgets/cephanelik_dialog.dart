import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';

class CephanelikDialog extends StatefulWidget {
  const CephanelikDialog({super.key});

  @override
  State<CephanelikDialog> createState() => _CephanelikDialogState();
}

class _CephanelikDialogState extends State<CephanelikDialog> {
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
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Üret / Kuşan')),
      ],
    );
  }
}

class _CephaneItem {
  final String name;
  final String cost;
  final String bonus;
  const _CephaneItem(this.name, this.cost, this.bonus);
}
