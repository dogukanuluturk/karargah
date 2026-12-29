import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/player_save_state.dart';
import '../../providers/game_providers.dart';
import 'main_shell.dart';

/// Yeni oyun kurulum ekranı: devlet adı + odak seçimi.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _nameCtrl = TextEditingController();
  FocusType? _selected;
  bool _saving = false;

  Future<void> _complete() async {
    final name = _nameCtrl.text.trim().isEmpty ? 'Kültâc Devleti' : _nameCtrl.text.trim();
    if (_selected == null) return;

    setState(() => _saving = true);
    try {
      final repo = ref.read(gameRepositoryProvider);
      final now = DateTime.now().millisecondsSinceEpoch;
      final save = PlayerSaveState.fresh(
        nowMs: now,
        stateName: name,
        focusType: _selected!,
      );
      await repo.saveSave(save);
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainShell()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kayıt hatası: $e'), backgroundColor: AppTheme.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo / başlık
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppTheme.goldSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.gold, width: 2),
                    ),
                    child: const Icon(Icons.shield_rounded, size: 40, color: AppTheme.gold),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'KARARGÂH',
                    style: TextStyle(
                      color: AppTheme.gold,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Yeni bir devlet kur.',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                  ),
                  const SizedBox(height: 32),

                  // Devlet adı
                  TextField(
                    controller: _nameCtrl,
                    style: const TextStyle(color: AppTheme.textTitle, fontSize: 15),
                    decoration: InputDecoration(
                      labelText: 'Devlet Adı',
                      hintText: 'Kültâc Devleti',
                      labelStyle: TextStyle(color: AppTheme.textSecondary),
                      prefixIcon: const Icon(Icons.admin_panel_settings_outlined, color: AppTheme.gold),
                    ),
                    autocorrect: true,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 28),

                  // Odak seçimi
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Odak Alanı',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final ft in FocusType.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _FocusCard(
                        type: ft,
                        selected: _selected == ft,
                        onTap: () => setState(() => _selected = ft),
                      ),
                    ),

                  const SizedBox(height: 32),

                  // Başlat butonu
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _selected != null && !_saving ? _complete : null,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _saving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppTheme.canvas),
                            )
                          : const Text('BAŞLAT', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FocusCard extends StatelessWidget {
  final FocusType type;
  final bool selected;
  final VoidCallback onTap;

  const _FocusCard({required this.type, required this.selected, required this.onTap});

  IconData _iconFor(FocusType t) => switch (t) {
        FocusType.tarim => Icons.grass,
        FocusType.ithalatihracat => Icons.shopify_outlined,
        FocusType.dengeli => Icons.scale,
      };

  String _desc(FocusType t) => switch (t) {
        FocusType.tarim => 'Odun +50%, Taş +50% başlangıç bonusu',
        FocusType.ithalatihracat => 'Yiyecek +50%, Altın +50% başlangıç bonusu',
        FocusType.dengeli => 'Her kaynak normal seviyede başlar',
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppTheme.gold.withValues(alpha: 0.1) : AppTheme.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppTheme.gold : AppTheme.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(_iconFor(type), size: 22, color: selected ? AppTheme.gold : AppTheme.textSecondary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type.labelTr,
                    style: TextStyle(
                      color: selected ? AppTheme.gold : AppTheme.textTitle,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _desc(type),
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
            RadioIndicator(value: selected),
          ],
        ),
      ),
    );
  }
}

// Mini radio yerine kendi yuvarlak göstergesi
class RadioIndicator extends StatelessWidget {
  final bool value;
  const RadioIndicator({required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: value ? AppTheme.gold : AppTheme.cardInner,
        shape: BoxShape.circle,
        border: Border.all(color: value ? AppTheme.gold : AppTheme.border, width: 1.5),
      ),
      child: value
          ? const Icon(Icons.check, size: 14, color: AppTheme.canvas)
          : null,
    );
  }
}
