/// A point on the hybrid logical clock (decision 0008): 48 bits of milliseconds, then 16 bits of a counter.
///
/// One whole number, so it is compared and stored as it is. When the counter is full, adding one moves into the
/// milliseconds, which is what the clock wants.
extension type const Stamp(int value) {
  Stamp.at(DateTime time) : value = time.millisecondsSinceEpoch << 16;

  static const zero = Stamp(0);

  bool operator <(Stamp other) => value < other.value;
  bool operator >(Stamp other) => value > other.value;

  DateTime get time => DateTime.fromMillisecondsSinceEpoch(value >> 16, isUtc: true);

  static Stamp latest(Stamp a, Stamp b) => a > b ? a : b;
  static Stamp earliest(Stamp a, Stamp b) => a < b ? a : b;
}

/// When an operation counts as made: no later than the server received it, so a clock that runs ahead cannot win for
/// ever (decision 0009). The original stamp is kept beside it.
Stamp effectiveStamp(Stamp made, Stamp? received) => received == null ? made : Stamp.earliest(made, received);

/// Gives stamps that only grow, whatever the wall clock does.
final class HybridClock {
  HybridClock({required this.now, this._last = Stamp.zero});

  final DateTime Function() now;
  Stamp _last;

  Stamp get last => _last;

  Stamp tick() => _last = Stamp.latest(Stamp(_last.value + 1), Stamp.at(now()));

  /// Takes note of a stamp seen elsewhere. The caller passes effective stamps only, so another device's fast clock
  /// does not drag this one along.
  void observe(Stamp seen) => _last = Stamp.latest(_last, seen);
}
