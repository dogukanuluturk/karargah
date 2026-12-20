import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Tema renkleriyle uyumlu, bilgi amaçlı Türkçe bilgi penceresi.
/// Kart / buton / satır gibi görünüp deyim yerindeyse "boş" kalan
/// öğelere dokununca isim, seviye-durum, kısa açıklama ve buton gösterir.
class InfoDialog extends StatelessWidget {
  const InfoDialog({
    super.key,
    required this.title,
    required this.status,
    required this.description,
    this.details,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String status;
  final String description;

  /// Ek gösterim satırları: etiket -> değer.
  final Map<String, String>? details;

  final String? actionLabel;
  final VoidCallback? onAction;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String status,
    required String description,
    Map<String, String>? details,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => InfoDialog(
        title: title,
        status: status,
        description: description,
        details: details,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.card,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.gold, width: 1.2),
      ),
      icon: const Icon(Icons.info_outline, color: AppTheme.gold),
      titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      title: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppTheme.gold,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.gold),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: AppTheme.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            if (details != null && details!.isNotEmpty) ...[
              const SizedBox(height: 14),
              for (final e in details!.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: AppTheme.cardInner,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            e.key,
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Text(
                          e.value,
                          style: const TextStyle(
                            color: AppTheme.textTitle,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Kapat'),
        ),
        if (actionLabel != null)
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onAction?.call();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.gold,
              foregroundColor: AppTheme.canvas,
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
