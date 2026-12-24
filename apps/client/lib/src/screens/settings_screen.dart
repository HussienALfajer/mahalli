import 'dart:async';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../app/facts.dart';
import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/rows.dart';
import '../design/tokens.g.dart';
import '../design/values.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'currency_screens.dart';
import 'entries_screen.dart';
import 'exchange_rate_screen.dart';
import 'form_support.dart';
import 'joining_code_screen.dart';
import 'staff_screen.dart';
import 'start_screen.dart';
import 'words.dart';

Route<void> staffRoute() => MaterialPageRoute<void>(
  settings: const RouteSettings(name: StaffScreen.name),
  builder: (_) => const StaffScreen(),
);

/// What the owner and a branch manager set. Everything opens a page of its own.
final class SettingsList extends StatelessWidget {
  const SettingsList({required this.person, required this.facts, super.key});

  final Employee person;
  final ShopFacts facts;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final sync = ShopScope.of(context).shop.sync;
    void open(Route<void> route) => unawaited(Navigator.of(context).push(route));
    void openPage(Widget page) => open(MaterialPageRoute(builder: (_) => page));
    final count = facts.working.length;
    return StreamBuilder(
      stream: sync.states,
      initialData: sync.state,
      builder: (context, state) {
        final rows = [
          LinkRow(
            icon: Icons.people_outline,
            title: strings.staff,
            about: count == 1 ? strings.staffAlone : strings.staffCount(Writing.of(context).count(count)),
            onTap: () => open(staffRoute()),
          ),
          if (person.currencyRights.changesSettings)
            LinkRow(
              icon: Icons.payments_outlined,
              title: strings.currency,
              about: switch (facts.currency) {
                null => null,
                final ShopCurrency currency => strings.currencyAbout(
                  strings.rateKind(currency.inUse),
                  cashRounding(context, currency.rounding),
                ),
              },
              onTap: () => openPage(const CurrencyScreen()),
            ),
          LinkRow(
            icon: Icons.timer_outlined,
            title: strings.signOutAfter,
            about: switch (facts.signOutAfter) {
              null => null,
              final int minutes => signOutTime(context, minutes),
            },
            onTap: () => openPage(const SignOutTimeScreen()),
          ),
          if (person.isOwner)
            if (state.requireData.isConnected)
              LinkRow(icon: Icons.add_to_queue_outlined, title: strings.addWorkDevice, onTap: () => openPage(const JoiningCodeScreen()))
            else
              LinkRow(icon: Icons.cloud_outlined, title: strings.connectShop, onTap: () => openPage(const ConnectScreen())),
          LinkRow(
            icon: Icons.receipt_long_outlined,
            title: strings.entries,
            about: strings.entriesAbout,
            onTap: () => openPage(const EntriesScreen()),
          ),
          LinkRow(
            icon: Icons.description_outlined,
            title: strings.licences,
            onTap: () => showLicensePage(context: context, applicationName: strings.appName),
          ),
        ];
        return SingleChildScrollView(
          padding: look.isDesk ? null : const EdgeInsetsDirectional.all(AppSpace.s16),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: look.isDesk ? AppPage.panelWidth : double.infinity),
              child: Panel(
                child: Column(
                  children: [
                    for (final (index, row) in rows.indexed) ...[if (index > 0) const Divider(), row],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

String signOutTime(BuildContext context, int minutes) {
  final strings = Strings.of(context);
  final count = Writing.of(context).count(minutes);
  return switch (minutes) {
    1 => strings.oneMinute,
    2 => strings.twoMinutes,
    60 => strings.oneHour,
    <= 10 => strings.fewMinutes(count),
    _ => strings.manyMinutes(count),
  };
}

/// After how long this work device signs out by itself. A choice is saved at once.
final class SignOutTimeScreen extends StatefulWidget {
  const SignOutTimeScreen({super.key});

  @override
  State<SignOutTimeScreen> createState() => _SignOutTimeScreenState();
}

final class _SignOutTimeScreenState extends State<SignOutTimeScreen> with Working {
  Future<void> _choose(Employee person, int minutes) async {
    final shop = ShopScope.of(context).shop;
    final strings = Strings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final device = thisDevice(strings, isDesk: Look.of(context).isDesk);
    await work(() async {
      await shop.setSignOutAfter(by: person, minutes: minutes);
      showMessage(messenger, strings.saved);
    }, explain: (error) => explainStaff(strings, error, device));
  }

  @override
  Widget build(BuildContext context) => PersonBuilder(
    builder: (context, person, facts) {
      final look = Look.of(context);
      final strings = Strings.of(context);
      return AppPage(
        title: strings.signOutAfter,
        children: [
          Text(strings.signOutAfterAbout(thisDevice(strings, isDesk: look.isDesk)), style: look.body),
          if (failure case final String failure) FailureBand(title: strings.notSavedYet, body: failure),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpace.s8,
            children: [
              for (final minutes in signOutChoices)
                OptionTile(
                  title: signOutTime(context, minutes),
                  isChosen: minutes == facts.signOutAfter,
                  onTap: () => _choose(person, minutes),
                ),
            ],
          ),
        ],
      );
    },
  );
}
