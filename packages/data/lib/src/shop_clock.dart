/// Why the device's clock is not believed (decision 0008).
enum ClockProblem {
  /// It shows a time before something this device has already recorded.
  behindOwnRecords,

  /// It differs from the server's.
  differsFromServer,
}

/// Thrown instead of issuing a document while the clock is wrong. The interface asks for the right date and time.
final class WrongClock implements Exception {
  const WrongClock(this.problem);
  final ClockProblem problem;

  @override
  String toString() => 'WrongClock: ${problem.name}';
}

/// The shop's time on this device: the device's clock plus the correction a person made.
final class ShopClock {
  ShopClock({required this.deviceNow, this.correction = Duration.zero, this.lastRecorded});

  final DateTime Function() deviceNow;

  /// Set by a person when the clock was wrong. Never set silently.
  Duration correction;

  /// The latest time this device has recorded since somebody last set its clock right.
  DateTime? lastRecorded;

  /// How far the server's clock is ahead of the device's own, as last seen while connected.
  Duration? serverAhead;

  static const tolerance = Duration(minutes: 5);

  DateTime now() => deviceNow().toUtc().add(correction);

  /// The time the server would show now, when it is known.
  DateTime? get serverTime => switch (serverAhead) {
    null => null,
    final Duration ahead => deviceNow().toUtc().add(ahead),
  };

  ClockProblem? get problem {
    final server = serverTime;
    if (server != null && server.difference(now()).abs() > tolerance) return ClockProblem.differsFromServer;
    final last = lastRecorded;
    if (last != null && last.difference(now()) > tolerance) return ClockProblem.behindOwnRecords;
    return null;
  }

  void requireRight() {
    if (problem case final ClockProblem found) throw WrongClock(found);
  }

  /// The latest time counts, not the last one: something recorded while the clock was behind must not hide the problem.
  void noteRecorded(DateTime madeAt) {
    final last = lastRecorded;
    if (last == null || madeAt.isAfter(last)) lastRecorded = madeAt;
  }

  void noteServerTime(DateTime server) => serverAhead = server.toUtc().difference(deviceNow().toUtc());
}
