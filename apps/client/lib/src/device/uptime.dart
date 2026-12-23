import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

/// How long this device has been on, time asleep included. The ordinary clocks of Dart stop while a phone sleeps, and
/// the wall clock can be set by hand, so neither can measure an absence (decision 0011).
Duration uptime() => Platform.isWindows ? Duration(milliseconds: _getTickCount64()) : _bootTime();

@Native<Uint64 Function()>(symbol: 'GetTickCount64', isLeaf: true)
external int _getTickCount64();

@Native<Int Function(Int, Pointer<Void>)>(symbol: 'clock_gettime', isLeaf: true)
external int _clockGetTime(int clock, Pointer<Void> time);

const _clockBootTime = 7;

Duration _bootTime() {
  // struct timespec: two C longs, which are 4 bytes each on a 32-bit phone.
  final (seconds, nanoseconds) = switch (sizeOf<Long>()) {
    4 => () {
      final time = Int32List(2);
      _check(_clockGetTime(_clockBootTime, time.address.cast()));
      return (time[0], time[1]);
    }(),
    _ => () {
      final time = Int64List(2);
      _check(_clockGetTime(_clockBootTime, time.address.cast()));
      return (time[0], time[1]);
    }(),
  };
  return Duration(seconds: seconds, microseconds: nanoseconds ~/ 1000);
}

void _check(int result) {
  if (result != 0) throw StateError('clock_gettime failed');
}
