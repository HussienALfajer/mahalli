import 'dart:async';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/states.dart';
import '../design/tokens.g.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'form_support.dart';

/// Somebody says what the right time is. It changes the shop's time on this device, not the clock of the device.
final class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key});

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

final class _ClockScreenState extends State<ClockScreen> with Working {
  late final _shop = ShopScope.of(context).shop;
  late final _person = ShopScope.of(context).person;
  late final Timer _tick;

  /// Chosen by the person. They start empty: the screen opens because the time shown is wrong, so it offers no answer.
  BusinessDate? _date;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  /// Where the pickers open: as near to the truth as this device knows it. Pressing twice without looking must not store a
  /// time that is a year old.
  DateTime get _near {
    final ShopClock(:serverTime, :lastRecorded) = _shop.clock;
    final now = _shop.clock.now();
    final latest = lastRecorded != null && lastRecorded.isAfter(now) ? lastRecorded : now;
    return _shop.zone.wallClock(serverTime ?? latest);
  }

  /// A doubt, not a refusal: what was recorded last may be the wrong one of the two.
  String? _doubt(DateTime chosen) {
    final strings = Strings.of(context);
    final ShopClock(:serverTime, :lastRecorded) = _shop.clock;
    if (serverTime != null && serverTime.difference(chosen).abs() > ShopClock.tolerance) return strings.chosenNotServer;
    if (lastRecorded != null && lastRecorded.difference(chosen) > ShopClock.tolerance) return strings.chosenBeforeLast;
    return null;
  }

  Future<void> _chooseDate() async {
    final strings = Strings.of(context);
    final (first, last) = (DateTime(2026), DateTime(2100));
    final today = DateTime(_near.year, _near.month, _near.day);
    final open = switch (_date) {
      null => today,
      final BusinessDate date => DateTime(date.year, date.month, date.day),
    };
    final chosen = await showDatePicker(
      context: context,
      // An empty battery sets a clock back by years, to before the first date that can be chosen.
      initialDate: open.isBefore(first) || open.isAfter(last) ? first : open,
      firstDate: first,
      lastDate: last,
      // Otherwise the picker marks the day of the clock that is in doubt.
      currentDate: today,
      confirmText: strings.choose,
      cancelText: strings.back,
    );
    if (chosen != null && mounted) setState(() => _date = BusinessDate(chosen.year, chosen.month, chosen.day));
  }

  Future<void> _chooseTime() async {
    final strings = Strings.of(context);
    final chosen = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay(hour: _near.hour, minute: _near.minute),
      // Typed, not turned: on the dial 10 and 22 lie side by side.
      initialEntryMode: TimePickerEntryMode.inputOnly,
      confirmText: strings.choose,
      cancelText: strings.back,
      builder: (context, picker) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: _HourFirst(child: picker!),
      ),
    );
    if (chosen != null && mounted) setState(() => _time = chosen);
  }

  Future<void> _set(DateTime right) async {
    final strings = Strings.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    await work(() async {
      await _shop.setRightTime(by: _person, right: right);
      navigator.pop();
      showMessage(messenger, strings.clockSaved);
    }, explain: (_) => strings.notSaved(device));
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final writer = Writing.of(context);
    final device = thisDevice(strings, isDesk: look.isDesk);
    final now = _shop.clock.now();
    final server = _shop.clock.serverTime;
    final last = _shop.clock.lastRecorded;
    String moment(DateTime time) => strings.moment(writer.longDate(_shop.zone.dateOf(time)), writer.time(time, _shop.zone));
    final typed = switch ((_date, _time)) {
      (final BusinessDate date, final TimeOfDay time) => _shop.zone.instantAt(date, time.hour, time.minute),
      _ => null,
    };

    // The server's time is the answer until somebody begins to give another one.
    final offersServer = server != null && _date == null && _time == null;
    final isOutdated = _shop.clock.problem == ClockProblem.correctionOutdated;
    void useServer() => _set(_shop.clock.serverTime!);

    Widget labelled(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s4,
      children: [
        Text(label, style: look.strong),
        child,
      ],
    );
    return AppPage(
      title: strings.setClock,
      main: offersServer
          ? AppButton(strings.useServerTime, busy: working, busyLabel: strings.saving, onPressed: useServer)
          : AppButton(
              strings.saveClock,
              busy: working,
              busyLabel: strings.saving,
              whyNot: isOutdated && _date == null && _time == null ? strings.clockNotConfirmed : strings.clockNotChosen,
              onPressed: typed == null ? null : () => _set(typed),
            ),
      children: [
        if (failure case final String failure) FailureBand(title: strings.clockNotSavedTitle, body: failure),
        labelled(strings.shownNow, Text(moment(now), style: look.body)),
        // Not the main button: a time nobody looked at would go into every record that follows.
        if (isOutdated)
          AppButton(strings.shownIsRight, kind: ButtonKind.outlined, onPressed: working ? null : () => _set(_shop.clock.now())),
        if (server == null && last != null) labelled(strings.lastRecordedHere, Text(moment(last), style: look.body)),
        if (server != null) ...[
          labelled(strings.serverTime, Text(moment(server), style: look.body)),
          if (!offersServer) AppButton(strings.useServerTime, kind: ButtonKind.outlined, onPressed: working ? null : useServer),
        ],
        labelled(
          strings.rightDate,
          AppButton(
            switch (_date) {
              null => strings.chooseDate,
              final BusinessDate date => writer.longDate(date),
            },
            icon: Icons.calendar_today_outlined,
            kind: ButtonKind.outlined,
            onPressed: _chooseDate,
          ),
        ),
        labelled(
          strings.rightTime,
          AppButton(
            switch (_time) {
              null => strings.chooseTime,
              final TimeOfDay time => writer.time(
                _shop.zone.instantAt(_date ?? _shop.zone.dateOf(now), time.hour, time.minute),
                _shop.zone,
              ),
            },
            icon: Icons.schedule_outlined,
            kind: ButtonKind.outlined,
            onPressed: _chooseTime,
          ),
        ),
        if (typed != null)
          if (_doubt(typed) case final String doubt) NoticeBand(kind: BandKind.warn, title: strings.chosenDoubtful, body: doubt),
        Text(strings.clockScreenAbout(strings.appName, device), style: look.small.muted),
      ],
    );
  }
}

/// The picker opens ready to type the hour. By itself it shows two boxes and says nothing about where typing goes.
final class _HourFirst extends StatefulWidget {
  const _HourFirst({required this.child});

  final Widget child;

  @override
  State<_HourFirst> createState() => _HourFirstState();
}

final class _HourFirstState extends State<_HourFirst> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Built first of all, whatever the direction of the text.
      final hour = FocusScope.of(context).traversalDescendants.firstOrNull?..requestFocus();
      // The digits typed take the place of those shown, which are only a guess.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => hour?.context?.findAncestorStateOfType<EditableTextState>()?.selectAll(SelectionChangedCause.keyboard),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
