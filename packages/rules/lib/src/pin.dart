import 'dart:math';

/// Who a PIN belongs to. The owner's is longer and is never stopped for good (decision 0011).
enum PinOwner {
  staff(length: 4),
  owner(length: 6);

  const PinOwner({required this.length});
  final int length;
}

enum PinProblem { wrongLength, tooEasy }

/// Checks a PIN while it is being chosen. Returns null when it may be used.
PinProblem? checkNewPin(String pin, PinOwner owner) {
  if (pin.length < owner.length || !RegExp(r'^[0-9]+$').hasMatch(pin)) return PinProblem.wrongLength;
  return _isEasy(pin) ? PinProblem.tooEasy : null;
}

/// A PIN the application makes for somebody who then chooses their own. Any that passes the rules may come.
String makeTemporaryPin(Random random) {
  while (true) {
    final pin = [for (var i = 0; i < PinOwner.staff.length; i += 1) random.nextInt(10)].join();
    if (checkNewPin(pin, PinOwner.staff) == null) return pin;
  }
}

bool _isEasy(String pin) {
  final digits = [for (final unit in pin.codeUnits) unit - 0x30];
  bool steps(int step) {
    for (var i = 1; i < digits.length; i += 1) {
      if ((digits[i - 1] + step) % 10 != digits[i]) return false;
    }
    return true;
  }

  // One digit repeated, a run up or down (1234, 987654), or a short block repeated (1212, 123123).
  if (steps(0) || steps(1) || steps(-1)) return true;
  for (var size = 2; size <= pin.length ~/ 2; size += 1) {
    if (pin.length % size == 0 && pin == pin.substring(0, size) * (pin.length ~/ size)) return true;
  }
  // A year.
  return pin.length == 4 && (pin.startsWith('19') || pin.startsWith('20'));
}

/// How long a name waits after [failures] wrong attempts in a row: 30 seconds after the fifth, doubling up to 15 minutes.
Duration waitAfter(int failures) {
  if (failures < 5) return Duration.zero;
  final seconds = 30 << (failures - 5).clamp(0, 5);
  return Duration(seconds: seconds > 900 ? 900 : seconds);
}

/// After ten wrong attempts in a row a staff PIN stops until somebody sets a new one. The owner's never does, so that
/// the shop is not locked out of its own data.
bool isStopped(int failures, PinOwner owner) => owner == PinOwner.staff && failures >= 10;
