import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:hive_flutter/hive_flutter.dart';

import '../../models/defs.dart';
import '../../models/player_save_state.dart';
import 'game_repository.dart';

/// Hive + rootBundle tabanli yerel uygulama.
class LocalGameRepository implements GameRepository {
  static const saveBoxName = 'kultac_save_box';
  static const saveKey = 'player_save';

  Box<dynamic>? _box;
  BalanceData? _cachedBalance;

  Future<Box<dynamic>> _boxOrFail() async {
    var b = _box;
    if (b == null) {
      await Hive.initFlutter();
      b = await Hive.openBox<dynamic>(saveBoxName);
      _box = b;
    }
    return b;
  }

  @override
  Future<BalanceData> loadBalance() async {
    final cached = _cachedBalance;
    if (cached != null) return cached;

    Future<Map<String, dynamic>> readAsset(String name) async =>
        jsonDecode(await rootBundle.loadString('assets/data/$name'))
            as Map<String, dynamic>;

    final bJson = await readAsset('buildings.json');
    final uJson = await readAsset('units.json');
    final rJson = await readAsset('regions.json');
    final resJson = await readAsset('researches.json');
    final sJson = await readAsset('shop_items.json');

    final data = BalanceData(
      buildings: {
        for (final e in (bJson['buildings'] as List))
          (e as Map)['id'] as String:
              BuildingDef.fromJson(e.cast<String, dynamic>())
      },
      units: {
        for (final e in (uJson['units'] as List))
          (e as Map)['id'] as String:
              UnitDef.fromJson(e.cast<String, dynamic>())
      },
      regions: {
        for (final e in (rJson['regions'] as List))
          (e as Map)['id'] as String:
              RegionDef.fromJson(e.cast<String, dynamic>())
      },
      researches: {
        for (final e in (resJson['researches'] as List))
          (e as Map)['id'] as String:
              ResearchDef.fromJson(e.cast<String, dynamic>())
      },
      shopItems: {
        for (final e in (sJson['items'] as List))
          (e as Map)['id'] as String:
              ShopItemDef.fromJson(e.cast<String, dynamic>())
      },
    );
    _cachedBalance = data;
    return data;
  }

  @override
  Future<PlayerSaveState?> loadSave() async {
    final box = await _boxOrFail();
    final raw = box.get(saveKey);
    if (raw == null) return null;
    return PlayerSaveState.fromJson(jsonDecode(jsonEncode(raw)) as Map<String, dynamic>);
  }

  @override
  Future<void> saveSave(PlayerSaveState state) async {
    final box = await _boxOrFail();
    await box.put(saveKey, jsonDecode(jsonEncode(state.toJson())));
  }

  @override
  Future<void> deleteSave() async {
    final box = await _boxOrFail();
    await box.delete(saveKey);
  }

  @override
  Future<void> dispose() async {
    await _box?.close();
    _box = null;
  }
}
