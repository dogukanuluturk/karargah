import 'package:flutter/foundation.dart';

@immutable
class GameClockState {
  final String clockLabel;
  final int notificationBadge;
  final String lastCompletedLabel;

  const GameClockState({
    required this.clockLabel,
    required this.notificationBadge,
    required this.lastCompletedLabel,
  });

  factory GameClockState.initial() => const GameClockState(
        clockLabel: 'GÜN 1 • 00:00:00',
        notificationBadge: 0,
        lastCompletedLabel: '',
      );

  GameClockState copyWith({
    String? clockLabel,
    int? notificationBadge,
    String? lastCompletedLabel,
  }) =>
      GameClockState(
        clockLabel: clockLabel ?? this.clockLabel,
        notificationBadge: notificationBadge ?? this.notificationBadge,
        lastCompletedLabel: lastCompletedLabel ?? this.lastCompletedLabel,
      );
}
