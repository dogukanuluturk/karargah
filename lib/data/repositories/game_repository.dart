import '../../models/defs.dart';
import '../../models/player_save_state.dart';

/// Veri katmanı soyut arayüzü. UI asla Hive'a veya asset'e doğrudan erişmez.
/// İleride `SupabaseGameRepository` bu arayüzü uygulayarak online geçiş sağlar.
abstract class GameRepository {
  /// assets/data/*.json denge verisini yükler (belleklenir, idempotent).
  Future<BalanceData> loadBalance();

  /// Kayıtlı oyuncu durumu; yoksa null.
  Future<PlayerSaveState?> loadSave();

  /// Kaydı atomik yazar.
  Future<void> saveSave(PlayerSaveState state);

  /// Kaydı tamamen siler (yeni oyun).
  Future<void> deleteSave();

  /// Uygulama kapanırken kaynakları serbest bırakır.
  Future<void> dispose();
}
