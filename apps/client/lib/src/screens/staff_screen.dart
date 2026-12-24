import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:material_ui/material_ui.dart';

import '../app/facts.dart';
import '../app/keys.dart';
import '../app/scope.dart';
import '../design/controls.dart';
import '../design/dialog.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/rows.dart';
import '../design/states.dart';
import '../design/status.dart';
import '../design/tokens.g.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'form_support.dart';
import 'frame.dart';
import 'words.dart';

/// Everybody who works in the shop, and those who did.
final class StaffScreen extends StatelessWidget {
  const StaffScreen({super.key});

  static const name = 'staff';

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, facts) {
      final look = Look.of(context);
      final strings = Strings.of(context);
      void open(Widget page) => unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)));
      void add() => open(const NewEmployeeScreen());

      bool asks(Employee employee) =>
          employee.isStopped && !employee.isSuspended || person.isOwner && facts.differencesOf(employee.id).isNotEmpty;
      int order(Employee a, Employee b) {
        int rank(Employee employee) => asks(employee)
            ? 0
            : employee.isOwner
            ? 1
            : 2;
        final byRank = rank(a) - rank(b);
        return byRank != 0 ? byRank : a.name.compareTo(b.name);
      }

      Widget rows(Iterable<Employee> employees) => Panel(
        child: Column(
          children: [
            for (final (index, employee) in (employees.toList()..sort(order)).indexed) ...[
              if (index > 0) const Divider(),
              LinkRow(
                title: employee.name,
                about: strings.role(employee.role),
                chips: [
                  if (employee.isStopped && !employee.isSuspended) StatusChip(strings.chipPinStopped, kind: StatusKind.bad),
                  if (person.isOwner && facts.differencesOf(employee.id).isNotEmpty)
                    StatusChip(strings.chipLookAtPermissions, kind: StatusKind.waiting),
                  if (employee.pinIsTemporary && !employee.isSuspended) StatusChip(strings.chipNotYetIn, kind: StatusKind.quiet),
                ],
                onTap: () => open(EmployeeScreen(employee.id)),
              ),
            ],
          ],
        ),
      );
      final suspended = facts.people.where((employee) => employee.isSuspended);
      final Widget list;
      if (facts.hasFailed) {
        list = NoticeBand(title: strings.staffFailedTitle, body: strings.staffFailedBody);
      } else if (!facts.isLoaded) {
        list = const LoadingRows();
      } else {
        list = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.s8,
          children: [
            rows(facts.working),
            if (facts.people.length == 1)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s16),
                child: Text(strings.noStaffYet, style: look.body.muted, textAlign: TextAlign.center),
              ),
            if (suspended.isNotEmpty) ...[
              const SizedBox(height: AppSpace.s8),
              Semantics(header: true, child: Text(strings.suspendedStaff, style: look.sectionTitle)),
              rows(suspended),
            ],
          ],
        );
      }
      return OnKey(
        LogicalKeyboardKey.f3,
        onPressed: add,
        child: PlacePage(
          title: strings.staff,
          main: AppButton(strings.addEmployee, icon: Icons.add, shortcut: 'F3', onPressed: add),
          child: SingleChildScrollView(padding: look.isDesk ? null : const EdgeInsetsDirectional.all(AppSpace.s16), child: list),
        ),
      );
    },
  );
}

/// What somebody typed and switched in the form of an employee.
mixin _StaffForm<T extends StatefulWidget> on Working<T> {
  final name = TextEditingController();
  final nameFocus = FocusNode();
  Role? role;

  /// The permissions that differ from where the form starts.
  final switches = <Permission, bool>{};

  @override
  void dispose() {
    name.dispose();
    nameFocus.dispose();
    super.dispose();
  }

  void chooseRole(Role chosen, {Role? present}) => setState(() {
    role = chosen == present ? null : chosen;
    switches.clear();
  });

  void _switch(Permission permission, bool value, {required bool usual}) => setState(() {
    if (value == usual) {
      switches.remove(permission);
    } else {
      switches[permission] = value;
    }
  });

  /// What is wrong with the name; null as well while it is empty, which the button says.
  NameProblem? nameProblem(ShopFacts facts, {Employee? of}) => name.text.trim() == of?.name
      ? null
      : checkEmployeeName(
          name.text,
          others: [
            for (final employee in facts.working)
              if (employee.id != of?.id) employee.name,
          ],
        );

  Widget nameField(BuildContext context, NameProblem? problem, {bool autofocus = false}) {
    final strings = Strings.of(context);
    return AppField(
      key: const ValueKey('employeeName'),
      label: strings.employeeName,
      help: strings.employeeNameHelp,
      error: switch (problem) {
        NameProblem.tooLong => strings.employeeNameTooLong(Writing.of(context).count(longestEmployeeName)),
        NameProblem.taken => strings.employeeNameTaken,
        NameProblem.empty || null => null,
      },
      controller: name,
      focusNode: nameFocus,
      autofocus: autofocus,
      action: TextInputAction.done,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget roleTiles(BuildContext context, {required StaffManager manager, required Role? chosen, Role? present}) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    Widget tile(Role role) => ChoiceTile(
      isChosen: role == chosen,
      onTap: () => chooseRole(role, present: present),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.s8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(strings.role(role), style: look.strong, textAlign: TextAlign.center),
            Text(strings.roleAbout(role), style: look.small.muted, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
    final roles = manager.rolesToGive;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s8,
      children: [
        Semantics(header: true, child: Text(strings.roleTitle, style: look.strong)),
        for (var i = 0; i < roles.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpace.s8,
              children: [
                Expanded(child: tile(roles[i])),
                Expanded(child: i + 1 < roles.length ? tile(roles[i + 1]) : const SizedBox.shrink()),
              ],
            ),
          ),
      ],
    );
  }

  /// The permissions with their switches. [start] is where the form starts; [manager] null shows them without switches.
  Widget permissionRows(BuildContext context, ShopFacts facts, {required Set<Permission> start, StaffManager? manager}) {
    final strings = Strings.of(context);
    return _Permissions(
      child: Column(
        children: [
          for (final (index, permission) in Permission.values.where(facts.shows).indexed) ...[
            if (index > 0) const Divider(),
            SwitchRow(
              label: strings.permission(permission),
              value: switches[permission] ?? start.contains(permission),
              onChanged: manager != null && manager.maySwitch(permission)
                  ? (value) => _switch(permission, value, usual: start.contains(permission))
                  : null,
              note: manager != null && !manager.maySwitch(permission) ? strings.onlyOwnerGrants : null,
            ),
          ],
        ],
      ),
    );
  }
}

/// The heading of the permissions, and what stands below it.
final class _Permissions extends StatelessWidget {
  const _Permissions({required this.child, this.isPanel = true});

  final Widget child;
  final bool isPanel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.s8,
    children: [
      Semantics(header: true, child: Text(Strings.of(context).permissionsTitle, style: Look.of(context).strong)),
      if (isPanel) RowGroup(child: child) else child,
    ],
  );
}

final class NewEmployeeScreen extends StatefulWidget {
  const NewEmployeeScreen({super.key});

  @override
  State<NewEmployeeScreen> createState() => _NewEmployeeScreenState();
}

final class _NewEmployeeScreenState extends State<NewEmployeeScreen> with Working, _StaffForm {
  Future<void> _add(Employee person, ShopFacts facts) async {
    if (nameProblem(facts) != null) return nameFocus.requestFocus();
    final people = ShopScope.of(context).shop.people;
    final strings = Strings.of(context);
    final navigator = Navigator.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    await work(() async {
      final bare = name.text.trim();
      final pin = await people.add(by: person, name: bare, role: role!, switches: {...switches});
      // Whoever was signed out meanwhile sees no PIN.
      if (mounted) unawaited(navigator.pushReplacement(temporaryPinRoute(name: bare, pin: pin)));
    }, explain: (error) => explainStaff(strings, error, device));
  }

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, facts) {
      final look = Look.of(context);
      final strings = Strings.of(context);
      final manager = person.asManager;
      final whyNot = name.text.trim().isEmpty
          ? strings.employeeNameMissing
          : role == null
          ? strings.roleMissing
          : null;
      return LeaveGuard(
        isDirty: name.text.isNotEmpty || role != null,
        child: AppPage(
          title: strings.addEmployee,
          main: AppButton(
            strings.addTheEmployee,
            busy: working,
            busyLabel: strings.saving,
            whyNot: whyNot,
            onPressed: whyNot == null ? () => _add(person, facts) : null,
          ),
          children: [
            if (failure case final String failure) FailureBand(title: strings.employeeNotAdded, body: failure),
            nameField(context, nameProblem(facts), autofocus: true),
            roleTiles(context, manager: manager, chosen: role),
            if (role case final Role role)
              permissionRows(context, facts, start: manager.startOf(role), manager: manager)
            else
              _Permissions(isPanel: false, child: Text(strings.chooseRoleFirst, style: look.body.muted)),
          ],
        ),
      );
    },
  );
}

/// One employee: what they are and may do, and what can be done about them.
final class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen(this.employee, {super.key});

  final RecordId employee;

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

final class _EmployeeScreenState extends State<EmployeeScreen> with Working, _StaffForm {
  /// The name the field was filled with. It follows a change from another device while nobody has typed here.
  String? _filledWith;

  Future<void> _do(Employee person, Future<void> Function(People people) job, {String? message}) async {
    final people = ShopScope.of(context).shop.people;
    final strings = Strings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    await work(() async {
      await job(people);
      if (message != null) showMessage(messenger, message);
    }, explain: (error) => explainStaff(strings, error, device));
  }

  Future<void> _save(Employee person, Employee employee, ShopFacts facts) async {
    if (nameProblem(facts, of: employee) != null) return nameFocus.requestFocus();
    final bare = name.text.trim();
    final isRenamed = bare != employee.name;
    await _do(person, (people) async {
      await people.change(by: person, employee: employee.id, name: isRenamed ? bare : null, role: role, switches: {...switches});
      name.text = _filledWith = bare;
      role = null;
      switches.clear();
    }, message: Strings.of(context).changesSaved);
  }

  /// Shows the new PIN in the place of this page.
  Future<void> _showPin(Employee person, Employee employee, Future<String> Function(People people) make) async {
    final navigator = Navigator.of(context);
    await _do(person, (people) async {
      final pin = await make(people);
      if (mounted) unawaited(navigator.pushReplacement(temporaryPinRoute(name: employee.name, pin: pin)));
    });
  }

  Future<void> _givePin(Employee person, Employee employee, {required bool isDirty}) async {
    final strings = Strings.of(context);
    if (isDirty && !await askToLeave(context) || !mounted) return;
    final isSure = await askFirst(
      context,
      QuestionDialog(
        question: strings.giveTemporaryPinQuestion(named(employee.name)),
        explanation: strings.giveTemporaryPinBody,
        yes: strings.giveTemporaryPin,
      ),
    );
    if (isSure && mounted) await _showPin(person, employee, (people) => people.giveTemporaryPin(by: person, employee: employee.id));
  }

  Future<void> _suspend(Employee person, Employee employee) async {
    final strings = Strings.of(context);
    final isSure = await askFirst(
      context,
      QuestionDialog(
        question: strings.suspendQuestion(named(employee.name)),
        explanation: strings.suspendBody,
        yes: strings.suspendEmployee,
        isDestructive: true,
      ),
    );
    if (!isSure || !mounted) return;
    await _do(person, (people) async {
      await people.suspend(by: person, employee: employee.id);
      name.text = _filledWith = employee.name;
      role = null;
      switches.clear();
    }, message: strings.changesSaved);
  }

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, facts) {
      final employee = facts.personOf(widget.employee);
      if (employee == null) return const Scaffold(body: LoadingRows());
      // Setting the same text again would move the cursor away from whoever is typing.
      if (_filledWith != employee.name && (_filledWith == null || name.text == _filledWith)) name.text = _filledWith = employee.name;

      final strings = Strings.of(context);
      final manager = person.asManager;
      final isOwnersPage = employee.isOwner && person.isOwner;
      final mayManage = manager.manages(employee.role);
      final mayChange = mayManage && !employee.isSuspended;
      final start = role == null ? employee.permissions : manager.startOf(role!);
      final isDirty = (mayChange || isOwnersPage) && (name.text.trim() != employee.name || role != null || switches.isNotEmpty);
      final whyNot = !isDirty
          ? strings.nothingChanged
          : name.text.trim().isEmpty
          ? strings.employeeNameMissing
          : null;
      final differences = person.isOwner ? facts.differencesOf(employee.id) : const <StaffDifference>[];
      String who(StaffDifference difference, {required bool isLater}) =>
          named(facts.personOf(isLater ? difference.laterBy : difference.earlierBy)?.name ?? '');

      return LeaveGuard(
        isDirty: isDirty,
        child: AppPage(
          title: employee.name,
          main: mayChange || isOwnersPage
              ? AppButton(
                  strings.saveChanges,
                  busy: working,
                  busyLabel: strings.saving,
                  whyNot: whyNot,
                  onPressed: whyNot == null ? () => _save(person, employee, facts) : null,
                )
              : mayManage
              ? AppButton(
                  strings.bringBackEmployee,
                  busy: working,
                  busyLabel: strings.saving,
                  onPressed: () => _showPin(person, employee, (people) => people.bringBack(by: person, employee: employee.id)),
                )
              : null,
          children: [
            if (failure case final String failure) FailureBand(title: strings.notSavedYet, body: failure),
            if (employee.isStopped && mayChange)
              NoticeBand(
                title: strings.pinStoppedTitle(named(employee.name)),
                body: strings.pinStoppedBody,
                action: strings.giveTemporaryPin,
                onAction: () => _givePin(person, employee, isDirty: isDirty),
              ),
            if (differences.isNotEmpty)
              NoticeBand(
                kind: BandKind.warn,
                title: strings.differenceTitle(named(employee.name)),
                body: differences.map((difference) => strings.difference(difference, person: who)).join('\n'),
                action: strings.lookedAt,
                onAction: () => _do(person, (people) => people.lookedAt(by: person, employee: employee.id, seen: differences)),
              ),
            if (mayChange || isOwnersPage)
              nameField(context, nameProblem(facts, of: employee))
            else
              _WhatTheyAre(employee, note: mayManage ? null : strings.onlyOwnerChanges),
            if (mayChange) ...[
              roleTiles(context, manager: manager, chosen: role ?? employee.role, present: employee.role),
              if (role case final Role role) Text(strings.roleChangesPermissions(strings.role(role)), style: Look.of(context).body),
            ],
            // A forgotten PIN is the most frequent reason to come here.
            if (mayChange && !employee.isStopped)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(
                  strings.giveTemporaryPin,
                  kind: ButtonKind.outlined,
                  onPressed: () => _givePin(person, employee, isDirty: isDirty),
                ),
              ),
            if (employee.isOwner)
              Text(strings.ownerHoldsAll, style: Look.of(context).body)
            else
              permissionRows(context, facts, start: start, manager: mayChange ? manager : null),
            if (mayChange)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(strings.suspendEmployee, kind: ButtonKind.danger, onPressed: () => _suspend(person, employee)),
              ),
          ],
        ),
      );
    },
  );
}

/// The role of somebody who cannot be changed here, and why.
final class _WhatTheyAre extends StatelessWidget {
  const _WhatTheyAre(this.employee, {required this.note});

  final Employee employee;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.s8,
      children: [
        Wrap(
          spacing: AppSpace.s12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(strings.role(employee.role), style: look.strong),
            if (employee.isSuspended) StatusChip(strings.chipSuspended, kind: StatusKind.work, icon: Icons.block),
          ],
        ),
        if (note case final String note) Text(note, style: look.body.muted),
      ],
    );
  }
}

Route<void> temporaryPinRoute({required String name, required String pin}) => MaterialPageRoute<void>(
  builder: (_) => _TemporaryPinScreen(name: name, pin: pin),
);

/// The PIN somebody is told. It is here once and can be read only.
final class _TemporaryPinScreen extends StatelessWidget {
  const _TemporaryPinScreen({required this.name, required this.pin});

  final String name;
  final String pin;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    return AppPage(
      title: strings.temporaryPin,
      main: AppButton(strings.done, onPressed: () => Navigator.of(context).pop()),
      children: [
        Text(strings.temporaryPinFor(named(name)), style: look.sectionTitle, textAlign: TextAlign.center),
        Text(pin.split('').join(' '), style: look.amount, textDirection: TextDirection.ltr, textAlign: TextAlign.center),
        Text(strings.temporaryPinAbout, style: look.body),
      ],
    );
  }
}
