import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mahalli_data/mahalli_data.dart';

/// Who is working now. Nobody after [limit] without a touch or a key, wherever the application was meanwhile.
final class Session extends ChangeNotifier {
  Session({required this.uptime});

  final Duration Function() uptime;
  Duration limit = const Duration(minutes: 5);

  Employee? _person;
  Duration _lastTouch = Duration.zero;

  Employee? get person => _person;

  /// They came in with a temporary PIN, so nothing opens before they have chosen their own. A temporary PIN given while
  /// somebody works asks for that the next time.
  bool get mustChoosePin => _mustChoosePin;
  var _mustChoosePin = false;

  void signIn(Employee person) {
    _person = person;
    _mustChoosePin = person.pinIsTemporary;
    _lastTouch = uptime();
    notifyListeners();
  }

  void ownPinChosen() {
    _mustChoosePin = false;
    notifyListeners();
  }

  /// What the shop knows about the person now: their name, role and permissions may change while they work.
  void update(Employee person) {
    if (_person?.id != person.id) return;
    _person = person;
    notifyListeners();
  }

  void signOut() {
    if (_person == null) return;
    _person = null;
    notifyListeners();
  }

  /// Notes that somebody is there. A touch after the time has run out comes too late.
  void touch() {
    check();
    if (_person != null) _lastTouch = uptime();
  }

  void check() {
    if (_person != null && uptime() - _lastTouch >= limit) signOut();
  }
}

/// Watches every touch and key of the application, and the time while it is in the background.
final class SessionWatch extends StatefulWidget {
  const SessionWatch({required this.session, required this.child, super.key});

  final Session session;
  final Widget child;

  @override
  State<SessionWatch> createState() => _SessionWatchState();
}

final class _SessionWatchState extends State<SessionWatch> {
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => widget.session.check());
    // Checked before the first frame after a return, so the old screen is not shown to the next person.
    _lifecycle = AppLifecycleListener(onStateChange: (_) => widget.session.check());
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    widget.session.touch();
    return false;
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => widget.session.touch(),
    onPointerMove: (_) => widget.session.touch(),
    onPointerSignal: (_) => widget.session.touch(),
    // Typing on the screen's keyboard reaches the application as a change of text only.
    child: NotificationListener<TypedNotification>(
      onNotification: (_) {
        widget.session.touch();
        return true;
      },
      child: widget.child,
    ),
  );
}

/// Sent up by a field whenever its text changes.
final class TypedNotification extends Notification {
  const TypedNotification();
}
