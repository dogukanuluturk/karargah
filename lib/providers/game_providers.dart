import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/game_repository.dart';
import '../data/repositories/local_game_repository.dart';
import '../models/defs.dart';

final gameRepositoryProvider = Provider<GameRepository>((ref) {
  final repo = LocalGameRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

/// assets/data/*.json statik denge verisi. Uygulama açılışında yüklenir.
final balanceProvider = FutureProvider<BalanceData>((ref) async {
  final repo = ref.watch(gameRepositoryProvider);
  return repo.loadBalance();
});
