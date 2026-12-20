import 'package:flutter/foundation.dart';

@immutable
class GameClockState {
  final String clockLabel;
  final int notificationBadge;
  final String lastCompletedLabel;

  /// Canlı oyun günü (1 tabanlı).
  final int day;

  const GameClockState({
    required this.clockLabel,
    required this.notificationBadge,
    required this.lastCompletedLabel,
    this.day = 1,
  });

  factory GameClockState.initial() => const GameClockState(
        clockLabel: 'GÜN 1 • 00:00:00',
        notificationBadge: 0,
        lastCompletedLabel: '',
        day: 1,
      );

  GameClockState copyWith({
    String? clockLabel,
    int? notificationBadge,
    String? lastCompletedLabel,
    int? day,
  }) =>
      GameClockState(
        clockLabel: clockLabel ?? this.clockLabel,
        notificationBadge: notificationBadge ?? this.notificationBadge,
        lastCompletedLabel: lastCompletedLabel ?? this.lastCompletedLabel,
        day: day ?? this.day,
      );
}
