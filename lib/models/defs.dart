import 'resource_type.dart';

/// assets/data/buildings.json -> statik bina tanımı.
class BuildingDef {
  final String id;
  final String name;
  final String category;
  final int maxLevel;
  final Map<ResourceType, double> baseCost;
  final double costGrowth;
  final int buildTimeBaseSec;
  final double buildTimeGrowth;
  final Map<ResourceType, double> productionPerLevel;
  final Map<ResourceType, double> storagePerLevel;
  final int powerPerLevel;
  final int? troopCapPerLevel;
  final int? defensePerLevel;
  final int? researchSpeedPerLevel;
  final int? healRatePerLevel;
  final String? requires;
  final String desc;

  const BuildingDef({
    required this.id,
    required this.name,
    required this.category,
    required this.maxLevel,
    required this.baseCost,
    required this.costGrowth,
    required this.buildTimeBaseSec,
    required this.buildTimeGrowth,
    required this.productionPerLevel,
    required this.storagePerLevel,
    required this.powerPerLevel,
    this.troopCapPerLevel,
    this.defensePerLevel,
    this.researchSpeedPerLevel,
    this.healRatePerLevel,
    this.requires,
    required this.desc,
  });

  factory BuildingDef.fromJson(Map<String, dynamic> j) => BuildingDef(
        id: j['id'] as String,
        name: j['name'] as String,
        category: j['category'] as String,
        maxLevel: j['maxLevel'] as int,
        baseCost: ResourceMapUtils.fromJson(
            (j['baseCost'] as Map).cast<String, dynamic>()),
        costGrowth: (j['costGrowth'] as num).toDouble(),
        buildTimeBaseSec: (j['buildTimeBaseSec'] as num).toInt(),
        buildTimeGrowth: (j['buildTimeGrowth'] as num).toDouble(),
        productionPerLevel: ResourceMapUtils.fromJson(
            (j['productionPerLevel'] as Map).cast<String, dynamic>()),
        storagePerLevel: ResourceMapUtils.fromJson(
            (j['storagePerLevel'] as Map).cast<String, dynamic>()),
        powerPerLevel: (j['powerPerLevel'] as num).toInt(),
        troopCapPerLevel: (j['troopCapPerLevel'] as num?)?.toInt(),
        defensePerLevel: (j['defensePerLevel'] as num?)?.toInt(),
        researchSpeedPerLevel: (j['researchSpeedPerLevel'] as num?)?.toInt(),
        healRatePerLevel: (j['healRatePerLevel'] as num?)?.toInt(),
        requires: j['requires'] as String?,
        desc: j['desc'] as String? ?? '',
      );

  /// level'dan level+1'e maliyet (formül JSON içinde tanımlı).
  Map<ResourceType, double> costForLevel(int level) => {
        for (final e in baseCost.entries)
          e.key: e.value == 0
              ? 0.0
              : (e.value * _pow(costGrowth, level)).ceilToDouble(),
      };

  int buildTimeSecForLevel(int level) =>
      (buildTimeBaseSec * _pow(buildTimeGrowth, level)).ceil();
}

double _pow(double b, int e) {
  var r = 1.0;
  for (var i = 0; i < e; i++) {
    r *= b;
  }
  return r;
}

/// assets/data/units.json -> birim tanımı.
class UnitDef {
  final String id;
  final String name;
  final int tier;
  final String branch;
  final String trainBuilding;
  final String? requiredResearch;
  final Map<ResourceType, double> baseCost;
  final int trainTimeSec;
  final int power;
  final int upgradePowerPerLevel;
  final int maxLevel;
  final double? bonusVsCavalry;
  final double? bonusVsArcher;
  final double? bonusVsDefense;
  final double? speed;
  final int upkeepFoodPerHour;
  final String desc;

  const UnitDef({
    required this.id,
    required this.name,
    required this.tier,
    required this.branch,
    required this.trainBuilding,
    required this.requiredResearch,
    required this.baseCost,
    required this.trainTimeSec,
    required this.power,
    required this.upgradePowerPerLevel,
    required this.maxLevel,
    this.bonusVsCavalry,
    this.bonusVsArcher,
    this.bonusVsDefense,
    this.speed,
    required this.upkeepFoodPerHour,
    required this.desc,
  });

  factory UnitDef.fromJson(Map<String, dynamic> j) => UnitDef(
        id: j['id'] as String,
        name: j['name'] as String,
        tier: (j['tier'] as num).toInt(),
        branch: j['branch'] as String,
        trainBuilding: j['trainBuilding'] as String,
        requiredResearch: j['requiredResearch'] as String?,
        baseCost: ResourceMapUtils.fromJson(
            (j['baseCost'] as Map).cast<String, dynamic>()),
        trainTimeSec: (j['trainTimeSec'] as num).toInt(),
        power: (j['power'] as num).toInt(),
        upgradePowerPerLevel: (j['upgradePowerPerLevel'] as num).toInt(),
        maxLevel: (j['maxLevel'] as num).toInt(),
        bonusVsCavalry: (j['bonusVsCavalry'] as num?)?.toDouble(),
        bonusVsArcher: (j['bonusVsArcher'] as num?)?.toDouble(),
        bonusVsDefense: (j['bonusVsDefense'] as num?)?.toDouble(),
        speed: (j['speed'] as num?)?.toDouble(),
        upkeepFoodPerHour: (j['upkeepFoodPerHour'] as num?)?.toInt() ?? 0,
        desc: j['desc'] as String? ?? '',
      );

  int powerAtLevel(int level) => power + upgradePowerPerLevel * level;
}

/// assets/data/regions.json -> bölge tanımı.
class RegionDef {
  final String id;
  final String name;
  final int tier;
  final String initialOwner;
  final int basePower;
  final Map<String, int> garrison;
  final Map<ResourceType, double> hourlyYield;
  final int marchTimeSec;
  final String desc;

  const RegionDef({
    required this.id,
    required this.name,
    required this.tier,
    required this.initialOwner,
    required this.basePower,
    required this.garrison,
    required this.hourlyYield,
    required this.marchTimeSec,
    required this.desc,
  });

  factory RegionDef.fromJson(Map<String, dynamic> j) => RegionDef(
        id: j['id'] as String,
        name: j['name'] as String,
        tier: (j['tier'] as num).toInt(),
        initialOwner: j['owner'] as String,
        basePower: (j['power'] as num).toInt(),
        garrison: (j['garrison'] as Map? ?? {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
        hourlyYield: ResourceMapUtils.fromJson(
            (j['hourlyYield'] as Map).cast<String, dynamic>()),
        marchTimeSec: (j['marchTimeSec'] as num).toInt(),
        desc: j['desc'] as String? ?? '',
      );
}

/// assets/data/researches.json -> araştırma tanımı.
class ResearchDef {
  final String id;
  final String name;
  final String category;
  final Map<ResourceType, double> cost;
  final int timeSec;
  final int minAcademyLevel;
  final String? requires;
  final Map<String, dynamic> effect;
  final String desc;

  const ResearchDef({
    required this.id,
    required this.name,
    required this.category,
    required this.cost,
    required this.timeSec,
    required this.minAcademyLevel,
    required this.requires,
    required this.effect,
    required this.desc,
  });

  factory ResearchDef.fromJson(Map<String, dynamic> j) => ResearchDef(
        id: j['id'] as String,
        name: j['name'] as String,
        category: j['category'] as String,
        cost: ResourceMapUtils.fromJson(
            (j['cost'] as Map).cast<String, dynamic>()),
        timeSec: (j['timeSec'] as num).toInt(),
        minAcademyLevel: (j['minAcademyLevel'] as num).toInt(),
        requires: j['requires'] as String?,
        effect: (j['effect'] as Map).cast<String, dynamic>(),
        desc: j['desc'] as String? ?? '',
      );
}

/// assets/data/shop_items.json -> mağaza eşyası tanımı.
class ShopItemDef {
  final String id;
  final String name;
  final String type;
  final int? pricePremium;
  final int? priceFree;
  final int dailyFreeCount;
  final Map<ResourceType, double> grant;
  final Map<String, dynamic>? effect;
  final String desc;

  const ShopItemDef({
    required this.id,
    required this.name,
    required this.type,
    required this.pricePremium,
    required this.priceFree,
    required this.dailyFreeCount,
    required this.grant,
    required this.effect,
    required this.desc,
  });

  factory ShopItemDef.fromJson(Map<String, dynamic> j) => ShopItemDef(
        id: j['id'] as String,
        name: j['name'] as String,
        type: j['type'] as String,
        pricePremium: (j['pricePremium'] as num?)?.toInt(),
        priceFree: (j['priceFree'] as num?)?.toInt(),
        dailyFreeCount: (j['dailyFreeCount'] as num?)?.toInt() ?? 0,
        grant: ResourceMapUtils.fromJson(
            (j['grant'] as Map? ?? {}).cast<String, dynamic>()),
        effect: (j['effect'] as Map?)?.cast<String, dynamic>(),
        desc: j['desc'] as String? ?? '',
      );
}

/// Tüm statik denge verisi tek yerde.
class BalanceData {
  final Map<String, BuildingDef> buildings;
  final Map<String, UnitDef> units;
  final Map<String, RegionDef> regions;
  final Map<String, ResearchDef> researches;
  final Map<String, ShopItemDef> shopItems;

  const BalanceData({
    required this.buildings,
    required this.units,
    required this.regions,
    required this.researches,
    required this.shopItems,
  });
}
