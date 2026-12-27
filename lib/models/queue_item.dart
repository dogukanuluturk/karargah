/// Kuyruk türleri: inşaat, eğitim, araştırma, sefer.
enum QueueKind { construction, training, research, expedition }

/// Tek bir zamanlayıcılı iş. Kalan süre saniye olarak tutulur
/// (GameClockNotifier her tikte 1 azaltır; offline progress aynı alanı kullanır).
class QueueItem {
  final String id;
  final QueueKind kind;

  /// buildings.json / units.json / researches.json / regions.json id'si.
  final String refId;

  /// İnşaat: hedef bina seviyesi. Eğitim: adet. Sefer: gönderilen kuvvet.
  final int amount;

  int remainingSec;
  final int totalSec;

  /// Sefer için: 'attack' | 'raid' | 'return'.
  final String phase;

  /// Sefer hedefi: regions.json id'si (fetih/kontrol değişimi için).
  final String? targetRegionId;

  QueueItem({
    required this.id,
    required this.kind,
    required this.refId,
    required this.amount,
    required this.remainingSec,
    required this.totalSec,
    this.phase = 'idle',
    this.targetRegionId,
  });

  bool get isDone => remainingSec <= 0;
  double get progress =>
      totalSec <= 0 ? 1 : (1 - remainingSec / totalSec).clamp(0.0, 1.0);

  QueueItem copyWith({int? remainingSec}) => QueueItem(
        id: id,
        kind: kind,
        refId: refId,
        amount: amount,
        remainingSec: remainingSec ?? this.remainingSec,
        totalSec: totalSec,
        phase: phase,
        targetRegionId: targetRegionId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'refId': refId,
        'amount': amount,
        'remainingSec': remainingSec,
        'totalSec': totalSec,
        'phase': phase,
        if (targetRegionId != null) 'targetRegionId': targetRegionId,
      };

  factory QueueItem.fromJson(Map<String, dynamic> j) => QueueItem(
        id: j['id'] as String,
        kind: QueueKind.values.firstWhere((e) => e.name == j['kind']),
        refId: j['refId'] as String,
        amount: (j['amount'] as num).toInt(),
        remainingSec: (j['remainingSec'] as num).toInt(),
        totalSec: (j['totalSec'] as num).toInt(),
        phase: j['phase'] as String? ?? 'idle',
        targetRegionId: j['targetRegionId'] as String?,
      );
}

/// HH:MM:SS biçiminde geri sayım etiketi.
String formatDuration(int totalSec) {
  if (totalSec < 0) totalSec = 0;
  final h = totalSec ~/ 3600;
  final m = (totalSec % 3600) ~/ 60;
  final s = totalSec % 60;
  return '${h.toString().padLeft(2, '0')}:'
      '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}
