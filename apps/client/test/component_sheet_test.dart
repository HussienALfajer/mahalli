import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/design/controls.dart';
import 'package:mahalli/src/design/look.dart';
import 'package:mahalli/src/design/page.dart';
import 'package:mahalli/src/design/states.dart';
import 'package:mahalli/src/design/tokens.g.dart';
import 'package:mahalli/src/design/values.dart';
import 'package:mahalli/src/design/writing.dart';
import 'package:mahalli/src/l10n/generated/strings.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import 'support/device.dart';

/// Every component of the design system on one sheet, in both sizes (decision 0013). A change to a token or a component
/// shows here first, before the images of the screens. The sync line needs a shop and is in the images of the screens.
void main() {
  setUpAll(loadFonts);

  for (final (name, density, platform, height) in [
    ('touch', Density.touch, TargetPlatform.android, 1190.0),
    ('desk', Density.desk, TargetPlatform.windows, 1040.0),
  ]) {
    testWidgets('component sheet ($name)', (tester) async {
      tester.view
        ..physicalSize = Size(1240, height)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await correctFlutterArabic(strings);
      await tester.pumpWidget(
        Writing(
          writer: writerFrom(strings),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: appTheme(density).copyWith(platform: platform),
            locale: const Locale('ar'),
            supportedLocales: Strings.supportedLocales,
            localizationsDelegates: const [Strings.delegate, ...GlobalMaterialLocalizations.delegates],
            home: const Scaffold(body: _Sheet()),
          ),
        ),
      );
      showMessage(tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger)), 'حُفظ القيد A-000457');
      // The progress marks never come to rest, so the time is the same in every run instead.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      debugDisableShadows = false;
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('approved/components-$name.png'));
      debugDisableShadows = true;
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}

final class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsetsDirectional.all(AppSpace.s24),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.s24,
      children: [
        Expanded(child: _Column([_Texts(), _Values(), _Colours()])),
        Expanded(child: _Column([_Buttons(), _Fields(), _Pad()])),
        Expanded(child: _Column([_States()])),
      ],
    ),
  );
}

final class _Column extends StatelessWidget {
  const _Column(this.parts);
  final List<Widget> parts;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.s16,
    children: [
      for (final part in parts)
        Panel(
          child: Padding(padding: const EdgeInsetsDirectional.all(AppSpace.s16), child: part),
        ),
    ],
  );
}

final class _Group extends StatelessWidget {
  const _Group(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: AppSpace.s12, children: children);
}

final class _Texts extends StatelessWidget {
  const _Texts();

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return _Group([
      Text('عنوان الشاشة', style: look.screenTitle),
      Text('عنوان القسم', style: look.sectionTitle),
      Text('نص مؤكد', style: look.strong),
      Text('نص عادي يشرح ما في الشاشة', style: look.body),
      Text('نص ثانوي', style: look.body.muted),
      Text('نص صغير مساعد', style: look.small.muted),
    ]);
  }
}

final class _Values extends StatelessWidget {
  const _Values();

  @override
  Widget build(BuildContext context) => const _Group([
    Amount(Money(2551000, Currency.syp)),
    Amount(Money(-30026, Currency.syp)),
    Amount(Money(82550, Currency.usd)),
    Amount.inColumn(Money(126000, Currency.syp), decimals: false),
    Identifier('A-000457'),
    Identifier('356938035643809'),
  ]);
}

final class _Colours extends StatelessWidget {
  const _Colours();

  static const _pairs = [
    ('الأساسي', AppColor.primary, AppColor.onPrimary),
    ('الأساسي عند الضغط', AppColor.primaryPressed, AppColor.onPrimary),
    ('المختار', AppColor.selected, AppColor.onSelected),
    ('السطح', AppColor.surface, AppColor.text),
    ('الصفحة', AppColor.page, AppColor.textMuted),
    ('المعطّل', AppColor.sunken, AppColor.textMuted),
    ('قيد العمل', AppColor.workSoft, AppColor.work),
    ('سليم', AppColor.okSoft, AppColor.ok),
    ('تنبيه', AppColor.warnSoft, AppColor.warn),
    ('خطأ', AppColor.badSoft, AppColor.bad),
    ('إلغاء', AppColor.bad, AppColor.onBad),
  ];

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpace.s8,
    runSpacing: AppSpace.s8,
    children: [
      for (final (name, back, ink) in _pairs)
        Container(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s12, vertical: AppSpace.s8),
          decoration: BoxDecoration(
            color: back,
            border: Border.all(color: AppColor.line),
            borderRadius: BorderRadius.circular(AppRadius.chip),
          ),
          child: Text(name, style: Look.of(context).small.colored(ink)),
        ),
    ],
  );
}

final class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpace.s12,
    runSpacing: AppSpace.s12,
    children: [
      for (final kind in ButtonKind.values) ...[
        AppButton('حفظ', kind: kind, icon: Icons.check, onPressed: () {}),
        AppButton('حفظ', kind: kind, onPressed: null),
        AppButton('حفظ', kind: kind, busy: true, busyLabel: 'جارٍ الحفظ', onPressed: () {}),
      ],
      Row(
        children: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
          const IconButton(onPressed: null, icon: Icon(Icons.more_vert)),
        ],
      ),
    ],
  );
}

final class _Fields extends StatefulWidget {
  const _Fields();

  @override
  State<_Fields> createState() => _FieldsState();
}

final class _FieldsState extends State<_Fields> {
  final _empty = TextEditingController();
  final _filled = TextEditingController(text: 'شاحن سريع 25W');
  final _wrong = TextEditingController(text: '12.5.0');
  final _address = TextEditingController(text: 'sync.example.com');

  @override
  void dispose() {
    for (final controller in [_empty, _filled, _wrong, _address]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Group([
    AppField(label: 'اسم الموظف', controller: _empty, help: 'كما يظهر في الفواتير'),
    AppField(label: 'الوصف', controller: _filled, autofocus: true),
    AppField(label: 'المبلغ', controller: _wrong, error: 'اكتب المبلغ بفاصلة عشرية واحدة'),
    AppField(label: 'عنوان الخادم', controller: _address, isIdentifier: true),
  ]);
}

final class _Pad extends StatelessWidget {
  const _Pad();

  @override
  Widget build(BuildContext context) => DigitPad(onDigit: (_) {}, onDelete: () {});
}

final class _States extends StatelessWidget {
  const _States();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.s12,
    children: [
      NoticeBand(
        title: 'لم يُحفظ القيد',
        body: 'القرص ممتلئ. احذف ملفات لا تحتاجها ثم أعد المحاولة.',
        action: 'أعد المحاولة',
        onAction: () {},
      ),
      const NoticeBand(kind: BandKind.warn, title: 'الساعة غير مضبوطة', body: 'اضبط ساعة الجهاز قبل تسجيل البيع.'),
      const EmptyState(icon: Icons.receipt_long_outlined, title: 'لا قيود بعد', body: 'اضغط «قيد جديد» لتسجيل أول قيد.'),
      const WaitingState(title: 'جارٍ فتح بيانات المحل', body: 'قد يستغرق هذا دقيقة.'),
      const LoadingRows(),
    ],
  );
}
