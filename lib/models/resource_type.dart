/// Beş temel kaynak türü. JSON anahtarları `assets/data/*.json` ile birebir.
enum ResourceType { food, wood, stone, iron, gold }

extension ResourceTypeX on ResourceType {
  String get key => name;

  String get labelTr => switch (this) {
        ResourceType.food => 'Yiyecek',
        ResourceType.wood => 'Odun',
        ResourceType.stone => 'Taş',
        ResourceType.iron => 'Demir',
        ResourceType.gold => 'Altın',
      };

  static ResourceType fromKey(String k) =>
      ResourceType.values.firstWhere((e) => e.name == k,
          orElse: () => throw FormatException('Bilinmeyen kaynak: $k'));
}

/// Map<`ResourceType`, `double`> yardımcıları.
extension ResourceMapUtils on Map<ResourceType, double> {
  static Map<ResourceType, double> fromJson(Map<String, dynamic> j) {
    final out = <ResourceType, double>{
      for (final t in ResourceType.values) t: 0.0,
    };
    for (final entry in j.entries) {
      out[ResourceTypeX.fromKey(entry.key)] = (entry.value as num).toDouble();
    }
    return out;
  }

  Map<String, dynamic> toJson() => {for (final e in entries) e.key.name: e.value};

  double get total => values.fold(0.0, (a, b) => a + b);
}

Map<ResourceType, double> zeroResources() => {
      for (final t in ResourceType.values) t: 0.0,
    };
