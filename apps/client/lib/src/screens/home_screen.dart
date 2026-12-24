import 'package:mahalli_data/mahalli_data.dart';
import 'package:material_ui/material_ui.dart';

import '../app/facts.dart';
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
import 'attention.dart';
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

/// A job somebody does many times a day.
final class HomeJob {
  const HomeJob({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

/// What to do now (decision 0016). A line stands here only when it counts something.
final class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.person,
    required this.facts,
    required this.onStaff,
    this.moreLines = const [],
    this.jobs = const [],
    this.bar,
    super.key,
  });

  final Employee person;
  final ShopFacts facts;

  /// Opens the list of employees.
  final VoidCallback onStaff;
  final List<HomeLine> moreLines;

  /// The main one first.
  final List<HomeJob> jobs;
  final Widget? bar;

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
            onTap: onStaff,
          );
    return [
      ...moreLines,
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
    final lines = _lines(strings);
    final waiting = switch (facts) {
      ShopFacts(hasFailed: true) => NoticeBand(title: strings.homeFailedTitle, body: strings.homeFailedBody),
      ShopFacts(isLoaded: false) => const LoadingRows(),
      _ when lines.isEmpty => Panel(
        child: EmptyState(
          icon: Icons.check,
          title: strings.nothingWaits,
          body: person.isOwner && facts.working.length == 1 ? strings.staffAreAddedIn(strings.placeSettings) : null,
        ),
      ),
      _ => Panel(
        child: Column(
          children: [
            for (final (index, line) in lines.indexed) ...[
              if (index > 0) const Divider(),
              LinkRow(
                icon: line.icon,
                kind: line.kind,
                title: line.title,
                about: line.about,
                count: line.count == null ? null : writer.count(line.count!),
                onTap: line.onTap,
              ),
            ],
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
              waiting,
            ],
          ),
        ),
      ),
    );
    if (look.isDesk) {
      return PlacePage(
        title: strings.placeHome,
        bands: const Attention(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (jobs.isNotEmpty)
              Wrap(
                spacing: AppSpace.s8,
                runSpacing: AppSpace.s8,
                children: [
                  for (final (index, job) in jobs.indexed)
                    AppButton(job.label, icon: job.icon, kind: index == 0 ? ButtonKind.main : ButtonKind.outlined, onPressed: job.onTap),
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
      bands: const Attention(),
      main: jobs.isEmpty ? null : _Jobs(jobs),
      bar: bar,
      child: list,
    );
  }
}

/// The jobs at the bottom of a phone, where the thumb is: the main one across, the others above it.
final class _Jobs extends StatelessWidget {
  const _Jobs(this.jobs);

  final List<HomeJob> jobs;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final [main, ...others] = jobs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.s12,
      children: [
        if (others.isNotEmpty)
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
        AppButton(main.label, icon: main.icon, onPressed: main.onTap),
      ],
    );
  }
}
