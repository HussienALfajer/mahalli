/// Why the device's clock is not believed (decision 0008).
enum ClockProblem {
  /// It shows a time before something this device has already recorded.
  behindOwnRecords,

  /// It differs from the server's.
  differsFromServer,

  /// A person corrected it, and since then the device was restarted or its own clock was changed. The correction no
  /// longer fits, and nobody has said what the time is now.
  correctionOutdated,
}

/// Thrown instead of issuing a document while the clock is wrong. The interface asks for the right date and time.
final class WrongClock implements Exception {
  const WrongClock(this.problem);
  final ClockProblem problem;

  @override
  String toString() => 'WrongClock: ${problem.name}';
}

/// What a person added to the device's clock, and when the device was turned on by that clock. The second value stays the
/// same as long as nobody touches the clock and the device stays on.
typedef ClockCorrection = ({Duration added, DateTime bootedAt});

/// The shop's time on this device: the device's clock plus the correction a person made.
final class ShopClock {
  ShopClock({required this.deviceNow, required this.uptime, this.correction, this.lastRecorded});

  final DateTime Function() deviceNow;

  /// How long the device has been on. Nobody can set it, so it carries the server's time on after the last contact.
  final Duration Function() uptime;

  /// Set by a person when the clock was wrong. Never set silently.
  ClockCorrection? correction;

  /// The latest time this device has recorded since somebody last set its clock right.
  DateTime? lastRecorded;

  /// The server's time as last seen, and the uptime at that moment.
  ({DateTime time, Duration at})? _server;

  static const tolerance = Duration(minutes: 5);

  /// A phone often finds the right time by itself after somebody corrected it here. Adding the correction to that would
  /// make the shop's time wrong by the whole of it, so an outdated correction is not added.
  DateTime now() => switch (correction) {
    (:final added, bootedAt: _) when !_isOutdated => deviceNow().toUtc().add(added),
    _ => deviceNow().toUtc(),
  };

  DateTime get _bootedAt => deviceNow().toUtc().subtract(uptime());

  bool get _isOutdated => switch (correction) {
    null => false,
    (added: _, :final bootedAt) => _bootedAt.difference(bootedAt).abs() > tolerance,
  };

  /// The correction that makes this clock show [right]; none when the device's own clock is right to the minute.
  ClockCorrection? correctionFor(DateTime right) {
    final added = right.toUtc().difference(deviceNow().toUtc());
    return added.abs() < const Duration(minutes: 1) ? null : (added: added, bootedAt: _bootedAt);
  }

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
    // When the server agrees with the device's own clock, nobody has to be asked.
    if (server == null && _isOutdated) return ClockProblem.correctionOutdated;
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
