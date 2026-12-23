import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:test/test.dart';

void main() {
  test('easy PINs are refused', () {
    for (final pin in ['1234', '0000', '4321', '7890', '1212', '1998', '2026']) {
      expect(checkNewPin(pin, PinOwner.staff), PinProblem.tooEasy, reason: pin);
    }
    for (final pin in ['123456', '111111', '654321', '121212', '123123']) {
      expect(checkNewPin(pin, PinOwner.owner), PinProblem.tooEasy, reason: pin);
    }
  });

  test('the length depends on who it belongs to, and a longer one is welcome', () {
    expect(checkNewPin('482', PinOwner.staff), PinProblem.wrongLength);
    expect(checkNewPin('4827', PinOwner.owner), PinProblem.wrongLength);
    expect(checkNewPin('48a7', PinOwner.staff), PinProblem.wrongLength);
    expect(checkNewPin('4827', PinOwner.staff), isNull);
    expect(checkNewPin('482751', PinOwner.staff), isNull);
    expect(checkNewPin('482751', PinOwner.owner), isNull);
  });

  test('waits follow the rule: 30 seconds after the fifth, doubling up to 15 minutes', () {
    expect([for (var f = 0; f <= 13; f += 1) waitAfter(f).inSeconds], [0, 0, 0, 0, 0, 30, 60, 120, 240, 480, 900, 900, 900, 900]);
    expect(isStopped(9, PinOwner.staff), isFalse);
    expect(isStopped(10, PinOwner.staff), isTrue);
    expect(isStopped(1000, PinOwner.owner), isFalse);
  });

  test('guessing for a whole day finds at most 1% of the staff PINs', () {
    var elapsed = Duration.zero;
    var attempts = 0;
    while (elapsed < const Duration(days: 1)) {
      attempts += 1;
      elapsed += waitAfter(attempts);
    }
    expect(attempts, lessThanOrEqualTo(105));
  });
}
