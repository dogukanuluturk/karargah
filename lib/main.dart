import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/local_game_repository.dart';
import 'ui/screens/main_shell.dart';
import 'ui/screens/setup_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(
    const ProviderScope(
      child: KultacStrategyApp(),
    ),
  );
}

class KultacStrategyApp extends ConsumerStatefulWidget {
  const KultacStrategyApp({super.key});

  @override
  ConsumerState<KultacStrategyApp> createState() => _KultacStrategyAppState();
}

class _KultacStrategyAppState extends ConsumerState<KultacStrategyApp> {
  Widget? _home;

  @override
  void initState() {
    super.initState();
    _checkExistingSave();
  }

  Future<void> _checkExistingSave() async {
    final repo = LocalGameRepository();
    try {
      final hasSave = (await repo.loadSave()) != null;
      if (!mounted) return;
      setState(() {
        _home = hasSave ? const MainShell() : const SetupScreen();
      });
    } finally {
      await repo.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Karargâh',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: _home ?? const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.gold)),
      ),
    );
  }
}
