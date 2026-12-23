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
  ShopClock({required this.deviceNow, required this.uptime, this.correction = Duration.zero, this.lastRecorded});

  final DateTime Function() deviceNow;

  /// How long the device has been on. Nobody can set it, so it carries the server's time on after the last contact.
  final Duration Function() uptime;

  /// Set by a person when the clock was wrong. Never set silently.
  Duration correction;

  /// The latest time this device has recorded since somebody last set its clock right.
  DateTime? lastRecorded;

  /// The server's time as last seen, and the uptime at that moment.
  ({DateTime time, Duration at})? _server;

  static const tolerance = Duration(minutes: 5);

  DateTime now() => deviceNow().toUtc().add(correction);

  /// The time the server would show now, when it is known. A device clock that was changed since does not move it.
  DateTime? get serverTime => switch (_server) {
    null => null,
    (:final time, :final at) => time.add(uptime() - at),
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

  void noteServerTime(DateTime server) => _server = (time: server.toUtc(), at: uptime());
}
