import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class KomutanDialog extends StatelessWidget {
  final String? komutanAdi;
  const KomutanDialog({super.key, this.komutanAdi});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.card,
      title: Text(komutanAdi ?? 'Yeni Komutan Çağır', style: const TextStyle(color: AppTheme.gold)),
      content: Text(
        komutanAdi == null ? 'Yeni bir komutan atamak için saray kaynaklarını kullan.' : 'Seviye atlatmak için talim ettir.',
        style: const TextStyle(color: AppTheme.textSecondary),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(komutanAdi == null ? 'Çağır' : 'Talim Ettir'),
        ),
      ],
    );
  }
}
