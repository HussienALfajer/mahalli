import 'package:mahalli_data/mahalli_data.dart';
import 'package:material_ui/material_ui.dart';

import '../app/facts.dart';
import '../app/scope.dart';
import '../design/controls.dart';
import '../design/look.dart';
import '../design/page.dart';
import '../design/rows.dart';
import '../design/states.dart';
import '../design/status.dart';
import '../design/sync_line.dart';
import '../design/tokens.g.dart';
import '../design/writing.dart';
import '../l10n/generated/strings.dart';
import 'exchange_rate_screen.dart';
import 'form_support.dart';
import 'words.dart';

/// Something that waits for the person: what, whom it is about, how many, and where to go.
final class HomeLine {
  const HomeLine({required this.icon, required this.kind, required this.title, required this.onTap, this.about, this.count});

  final IconData icon;
  final StatusKind kind;
  final String title;
  final String? about;
  final int? count;
  final VoidCallback onTap;
}

/// A job that is begun from the home.
final class HomeJob {
  const HomeJob({required this.label, required this.icon, required this.onTap, this.isMain = false});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  /// What this role does most often: the one black button.
  final bool isMain;
}

/// What to do now (decision 0016). A line stands here only when it counts something.
final class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.person,
    required this.facts,
    required this.onStaff,
    required this.onRate,
    this.moreLines = const [],
    this.jobs = const [],
    this.bar,
    super.key,
  });

  final Employee person;
  final ShopFacts facts;

  /// Opens the list of employees.
  final VoidCallback onStaff;

  /// Opens the page of the exchange rate.
  final VoidCallback onRate;
  final List<HomeLine> moreLines;
  final List<HomeJob> jobs;
  final Widget? bar;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

final class _HomeScreenState extends State<HomeScreen> with Working, ConfirmsRate {
  Employee get person => widget.person;
  ShopFacts get facts => widget.facts;

  /// The rate of today is missing: for whoever may record it (S-002, screen 1).
  LinkRow? _rateLine(Strings strings) {
    final currency = facts.currency;
    if (currency == null || facts.hasCurrencyFailed || !person.currencyRights.recordsRates || facts.isRateOfToday) return null;
    final writer = Writing.of(context);
    final rate = currency.rateInUse;
    return LinkRow(
      icon: Icons.swap_horiz,
      kind: StatusKind.waiting,
      onTap: widget.onRate,
      title: rate != null
          ? strings.rateNotToday
          : currency.latest.isEmpty
          ? strings.noRateYet
          : strings.rateOfKindMissing(strings.rateKind(currency.inUse)),
      about: rate == null
          ? strings.rateIsFor
          : strings.lastRate(rateWithCurrency(writer, rate.rate), writer.date(ShopScope.of(context).shop.zone.dateOf(rate.at))),
      button: rate == null
          ? null
          : AppButton(
              strings.rateUnchanged,
              kind: ButtonKind.outlined,
              busy: working,
              busyLabel: strings.saving,
              onPressed: () => confirmRate(person),
            ),
    );
  }

  List<HomeLine> _lines(Strings strings) {
    final manager = person.asManager;
    HomeLine? line(IconData icon, StatusKind kind, String title, List<Employee> who) => who.isEmpty
        ? null
        : HomeLine(
            icon: icon,
            kind: kind,
            title: title,
            about: who.length == 1 ? who.single.name : strings.nameAndOthers(named(who.first.name)),
            count: who.length,
            onTap: widget.onStaff,
          );
    return [
      ...widget.moreLines,
      ?line(Icons.lock_outline, StatusKind.bad, strings.stoppedPins, [
        for (final employee in facts.working)
          if (employee.isStopped && manager.manages(employee.role)) employee,
      ]),
      if (person.isOwner)
        ?line(Icons.people_outline, StatusKind.waiting, strings.staffDifferences, [
          for (final employee in facts.people)
            if (facts.differencesOf(employee.id).isNotEmpty) employee,
        ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final strings = Strings.of(context);
    final writer = Writing.of(context);
    final jobs = widget.jobs;
    final rows = [
      for (final line in _lines(strings))
        LinkRow(
          icon: line.icon,
          kind: line.kind,
          title: line.title,
          about: line.about,
          count: line.count == null ? null : writer.count(line.count!),
          onTap: line.onTap,
        ),
      ?_rateLine(strings),
    ];
    // Without the rates only their line is missing, and only for whoever has one.
    final lacksRates = person.currencyRights.recordsRates && facts.hasCurrencyFailed;
    final isLoading = !facts.isLoaded || person.currencyRights.recordsRates && facts.currency == null && !lacksRates;
    final waiting = switch (facts) {
      ShopFacts(hasFailed: true) => const SizedBox.shrink(),
      _ when isLoading => const LoadingRows(),
      _ when rows.isEmpty && lacksRates => const SizedBox.shrink(),
      _ when rows.isEmpty => Panel(
        child: EmptyState(
          icon: Icons.check,
          title: strings.nothingWaits,
          body: person.isOwner && facts.working.length == 1 ? strings.staffAreAddedIn(strings.placeSettings) : null,
        ),
      ),
      _ => Panel(
        child: Column(
          children: [
            for (final (index, row) in rows.indexed) ...[if (index > 0) const Divider(), row],
          ],
        ),
      ),
    };
    final list = SingleChildScrollView(
      padding: look.isDesk ? null : const EdgeInsetsDirectional.all(AppSpace.s16),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: look.isDesk ? AppPage.panelWidth : double.infinity),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpace.s8,
            children: [
              if (look.isDesk && jobs.isNotEmpty) const SizedBox(height: AppSpace.s8),
              Semantics(header: true, child: Text(strings.waitingToday, style: look.sectionTitle)),
              if (facts.hasFailed || lacksRates) NoticeBand(title: strings.homeFailedTitle, body: strings.homeFailedBody),
              waiting,
            ],
          ),
        ),
      ),
    );
    final bands = rateAttention(strings, facts);
    if (look.isDesk) {
      return PlacePage(
        title: strings.placeHome,
        bands: bands,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (jobs.isNotEmpty)
              Wrap(
                spacing: AppSpace.s8,
                runSpacing: AppSpace.s8,
                children: [
                  for (final job in jobs)
                    AppButton(job.label, icon: job.icon, kind: job.isMain ? ButtonKind.main : ButtonKind.outlined, onPressed: job.onTap),
                ],
              ),
            Expanded(child: list),
          ],
        ),
      );
    }
    return PlacePage(
      title: facts.shopName ?? '',
      about: Text(strings.personAndRole(named(person.name), strings.role(person.role)), style: look.small.muted),
      sync: const SyncLine(),
      bands: bands,
      main: jobs.isEmpty ? null : _Jobs(jobs),
      bar: widget.bar,
      child: list,
    );
  }
}

/// The jobs at the bottom of a phone, where the thumb is: the main one across, the others above it. While there is no main
/// one, the others have the whole width.
final class _Jobs extends StatelessWidget {
  const _Jobs(this.jobs);

  final List<HomeJob> jobs;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final main = jobs.where((job) => job.isMain).firstOrNull;
    final others = jobs.where((job) => !job.isMain).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.s12,
      children: [
        if (main == null)
          for (final job in others) AppButton(job.label, icon: job.icon, kind: ButtonKind.outlined, onPressed: job.onTap)
        else if (others.isNotEmpty)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpace.s8,
              children: [
                for (final job in others)
                  Expanded(
                    child: ChoiceTile(
                      onTap: job.onTap,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(job.icon, color: AppColor.text),
                            Text(job.label, style: look.small, textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (main != null) AppButton(main.label, icon: main.icon, onPressed: main.onTap),
      ],
    );
  }
}
