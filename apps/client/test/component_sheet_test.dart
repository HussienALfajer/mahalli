import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/design/controls.dart';
import 'package:mahalli/src/design/dialog.dart';
import 'package:mahalli/src/design/look.dart';
import 'package:mahalli/src/design/page.dart';
import 'package:mahalli/src/design/places.dart';
import 'package:mahalli/src/design/rows.dart';
import 'package:mahalli/src/design/states.dart';
import 'package:mahalli/src/design/status.dart';
import 'package:mahalli/src/design/tokens.g.dart';
import 'package:mahalli/src/design/values.dart';
import 'package:mahalli/src/design/writing.dart';
import 'package:mahalli/src/l10n/generated/strings.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import 'support/device.dart';

/// Every component in every state it has, in both sizes (decision 0014). The images are the pictures of the pages in
/// docs/design/components/, under the same names. The sync line needs a shop and is in the images of the screens.
void main() {
  setUpAll(loadFonts);

  for (final MapEntry(key: name, value: sheet) in _sheets.entries) {
    testWidgets('component: $name', (tester) async {
      addTearDown(tester.view.reset);
      await correctFlutterArabic(strings);
      // The images show the keyboard ring on both sizes, whatever was used last.
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
      for (final (size, density, platform) in [
        ('touch', Density.touch, TargetPlatform.android),
        ('desk', Density.desk, TargetPlatform.windows),
      ]) {
        final content = GlobalKey();
        Future<void> show(double height) async {
          tester.view
            ..physicalSize = Size(sheet.width, height)
            ..devicePixelRatio = 1;
          await tester.pumpWidget(
            Writing(
              writer: writerFrom(strings),
              child: MaterialApp(
                key: ValueKey(size),
                debugShowCheckedModeBanner: false,
                theme: appTheme(density).copyWith(platform: platform),
                locale: const Locale('ar'),
                supportedLocales: Strings.supportedLocales,
                localizationsDelegates: const [Strings.delegate, ...GlobalMaterialLocalizations.delegates],
                home: Scaffold(
                  backgroundColor: AppColor.surface,
                  body: SingleChildScrollView(
                    child: Padding(key: content, padding: const EdgeInsetsDirectional.all(AppSpace.s24), child: sheet.child),
                  ),
                ),
              ),
            ),
          );
          // The progress marks never come to rest, so the time is the same in every run instead.
          await tester.pump(const Duration(milliseconds: 400));
        }

        await show(2000);
        final height = tester.renderObject<RenderBox>(find.byKey(content)).size.height;
        await show(height < sheet.least ? sheet.least : height);
        if (sheet.open case final open?) {
          await open(tester);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        }
        expect(tester.takeException(), isNull);
        debugDisableShadows = false;
        tester.renderObject(find.byType(MaterialApp)).visitAll((object) => object.markNeedsPaint());
        await tester.pump();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('approved/components/$name-$size.png'));
        debugDisableShadows = true;
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
}

extension on RenderObject {
  void visitAll(void Function(RenderObject) visit) {
    visit(this);
    visitChildren((child) => child.visitAll(visit));
  }
}

final class _Sheet {
  const _Sheet(this.child, {this.width = 720, this.least = 0, this.open});

  final Widget child;
  final double width;

  /// Room for what opens above the sheet.
  final double least;
  final Future<void> Function(WidgetTester tester)? open;
}

final _sheets = <String, _Sheet>{
  'button': const _Sheet(_Buttons(), width: 960),
  'icon-button': const _Sheet(_IconButtons()),
  'choice-tile': const _Sheet(_Choices()),
  'text-field': const _Sheet(_Fields()),
  'side-menu': const _Sheet(_Menu()),
  'place-bar': const _Sheet(_Bars()),
  'link-row': const _Sheet(_Links()),
  'switch-row': const _Sheet(_Switches()),
  'digit-pad': _Sheet(
    _States([
      ('عادية', DigitPad(onDigit: (_) {}, onDelete: () {})),
      ('لا تقبل الآن', DigitPad(onDigit: (_) {}, onDelete: () {}, enabled: false)),
    ], width: 320),
  ),
  'amount': const _Sheet(_Amounts()),
  'identifier': const _Sheet(
    _States([
      ('رقم مستند', Identifier('A-000457')),
      ('IMEI', Identifier('356938035643809')),
      ('هاتف', Identifier('0944 123 456')),
      ('يُنقل إلى جهاز آخر', _Shown()),
    ]),
  ),
  'status-chip': const _Sheet(
    _States([
      ('معتاد، أو لم يبدأ', StatusChip('مستلَم', kind: StatusKind.quiet)),
      ('قيد العمل', StatusChip('قيد الإصلاح', kind: StatusKind.work)),
      ('ينتظر', StatusChip('بانتظار قطعة', kind: StatusKind.waiting)),
      ('انتهى', StatusChip('جاهز للتسليم', kind: StatusKind.done)),
      ('متأخر أو ناقص', StatusChip('متأخر', kind: StatusKind.bad)),
      ('بأيقونة خاصة', StatusChip('عند ورشة خارجية', kind: StatusKind.waiting, icon: Icons.local_shipping_outlined)),
    ]),
  ),
  'list-row': const _Sheet(_Rows()),
  'page-and-panel': _Sheet(SizedBox(height: 420, child: _Page()), width: 560),
  'notice-band': _Sheet(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s16,
      children: [
        NoticeBand(
          title: 'لم تُحفظ الحركة',
          body: 'لا توجد مساحة كافية. احذف ملفات لا تحتاجها، ثم حاول مجددًا.',
          action: 'حاول مجددًا',
          onAction: () {},
        ),
        NoticeBand(
          title: 'لم تصل بيانات المحل بعد',
          body: 'الإنترنت مقطوع أو الخادم لا يردّ.',
          action: 'حاول مجددًا',
          busy: true,
          busyLabel: 'جارٍ المحاولة',
          onAction: () {},
        ),
        const NoticeBand(kind: BandKind.warn, title: 'الوقت غير مضبوط', body: 'اضبط الوقت قبل تسجيل الحركة.'),
      ],
    ),
    width: 560,
  ),
  'empty-waiting-loading': const _Sheet(
    _States([
      ('فارغة', EmptyState(icon: Icons.receipt_long_outlined, title: 'لا حركات بعد', body: 'سجّل أول حركة، وستظهر هنا.')),
      ('انتظار', WaitingState(title: 'جارٍ إحضار بيانات المحل', body: 'يحدث هذا مرة واحدة.')),
      ('تحميل', LoadingRows()),
    ]),
  ),
  'dialog': _Sheet(
    const SizedBox.shrink(),
    least: 320,
    open: (tester) async {
      const dialog = QuestionDialog(
        question: 'هل تحذف المسودة؟',
        explanation: 'فيها 3 أصناف لم تُبَع بعد. لا يمكن استرجاعها.',
        yes: 'حذف المسودة',
        isDestructive: true,
      );
      askFirst(tester.element(find.byType(Scaffold)), dialog).ignore();
    },
  ),
  'short-message': _Sheet(
    const SizedBox.shrink(),
    width: 560,
    least: 140,
    open: (tester) async => showMessage(tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger)), 'حُفظت الحركة A-000457'),
  ),
};

/// Each state with its name beside it.
final class _States extends StatelessWidget {
  const _States(this.states, {this.width});

  final List<(String, Widget)> states;
  final double? width;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.s24,
    children: [
      for (final (name, state) in states)
        Row(
          children: [
            SizedBox(width: 160, child: Text(name, style: Look.of(context).small.muted)),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: width == null ? state : SizedBox(width: width, child: state),
              ),
            ),
          ],
        ),
    ],
  );
}

final class _Shown extends StatelessWidget {
  const _Shown();

  @override
  Widget build(BuildContext context) => ShownValue(label: 'رمز الانضمام', value: 'K7QM-4XRD', style: Look.of(context).amount);
}

/// The states a pointer or a keyboard brings, held still.
final _held = [
  ('عادي', <WidgetState>{}),
  ('تحت المؤشر', {WidgetState.hovered}),
  ('مضغوط', {WidgetState.pressed}),
  ('لوحة المفاتيح', {WidgetState.focused}),
];

final class _Buttons extends StatelessWidget {
  const _Buttons();

  static const _kinds = {
    ButtonKind.main: ('الأساسي', 'حفظ'),
    ButtonKind.outlined: ('الثانوي', 'طباعة'),
    ButtonKind.text: ('كلام فقط', 'التفاصيل'),
    ButtonKind.danger: ('الإلغاء', 'حذف'),
    ButtonKind.dangerConfirm: ('تأكيد الإلغاء', 'حذف'),
  };

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    Widget cell(Widget child) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s8),
      child: Align(alignment: AlignmentDirectional.centerStart, child: child),
    );
    Widget name(String text) => cell(Text(text, style: look.small.muted));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s24,
      children: [
        Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: const {5: FlexColumnWidth(1.3)},
          children: [
            TableRow(
              children: [
                for (final title in ['', for (final (title, _) in _held) title, 'مشغول', 'معطّل']) name(title),
              ],
            ),
            for (final MapEntry(key: kind, value: (title, label)) in _kinds.entries)
              TableRow(
                children: [
                  name(title),
                  for (final (_, states) in _held)
                    cell(AppButton(label, kind: kind, states: WidgetStatesController(states), onPressed: () {})),
                  cell(AppButton(label, kind: kind, busy: true, busyLabel: 'جارٍ', onPressed: () {})),
                  cell(AppButton(label, kind: kind, onPressed: null)),
                ],
              ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton('إضافة موظف', icon: Icons.add, shortcut: 'F3', onPressed: () {}),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.s24,
          children: [
            Expanded(
              child: FinishArea(
                child: AppButton('إتمام البيع', icon: Icons.check, onPressed: () {}),
              ),
            ),
            const Expanded(
              child: FinishArea(child: AppButton('إتمام البيع', whyNot: 'أضف صنفًا واحدًا على الأقل.', onPressed: null)),
            ),
          ],
        ),
      ],
    );
  }
}

final class _IconButtons extends StatelessWidget {
  const _IconButtons();

  @override
  Widget build(BuildContext context) => _States([
    for (final (name, states) in _held)
      (name, IconButton(onPressed: () {}, statesController: WidgetStatesController(states), icon: const Icon(Icons.copy_outlined))),
    ('معطّل', const IconButton(onPressed: null, icon: Icon(Icons.copy_outlined))),
  ]);
}

final class _Choices extends StatelessWidget {
  const _Choices();

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    Widget face(String name) => Padding(
      padding: const EdgeInsetsDirectional.all(AppSpace.s8),
      child: Column(
        children: [
          Text(name, style: look.strong),
          Text('موظف', style: look.small.muted),
        ],
      ),
    );
    return _States([
      for (final (name, states) in _held)
        (
          name,
          SizedBox(
            width: 160,
            child: ChoiceTile(onTap: () {}, states: WidgetStatesController(states), child: face('سامر')),
          ),
        ),
      (
        'مختار',
        SizedBox(
          width: 160,
          child: ChoiceTile(onTap: () {}, isChosen: true, child: face('سامر')),
        ),
      ),
      ('بعرض الصفحة', OptionTile(title: 'ليرة فقط', about: '15,750 ل.س', isChosen: false, onTap: () {})),
      ('بعرض الصفحة، مختار', OptionTile(title: 'ليرة ومعها المعادل بالدولار', about: r'15,750 ل.س (100 $)', isChosen: true, onTap: () {})),
      (
        'لا يُختار الآن',
        const OptionTile(title: 'السعر الرسمي', about: '134.50 ل.س', isChosen: false, onTap: null, whyNot: 'سجّل هذا السعر أولًا.'),
      ),
      ('المعتمد ولا سعر له بعد', const OptionTile(title: 'سعر السوق', isChosen: true, onTap: null, whyNot: 'سجّل هذا السعر أولًا.')),
    ]);
  }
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
  final _secret = TextEditingController(text: '482751');
  final _rate = TextEditingController(text: '157.50');

  @override
  void dispose() {
    for (final controller in [_empty, _filled, _wrong, _address, _secret, _rate]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _States([
    ('فارغ مع مساعدة', AppField(label: 'اسم الموظف', controller: _empty, help: 'كما يظهر في الفواتير')),
    ('يُكتب فيه الآن', AppField(label: 'الوصف', controller: _filled, autofocus: true)),
    ('خطأ', AppField(label: 'المبلغ (ل.س)', controller: _wrong, error: strings.amountAmbiguous('1500'))),
    ('عنوان أو رمز', AppField(label: 'عنوان الخادم', controller: _address, isIdentifier: true)),
    ('مخفي', AppField(label: 'رمز الدخول', controller: _secret, isIdentifier: true, isSecret: true)),
    (
      'يقول ما فُهم منه',
      AppField(label: r'سعر السوق (ل.س لكل 1 $)', controller: _rate, reading: '15,750 بالليرة القديمة', help: 'السعر الآن: 156.80'),
    ),
  ]);
}

final class _Amounts extends StatelessWidget {
  const _Amounts();

  @override
  Widget build(BuildContext context) => const _States([
    ('المبلغ الأهم', Amount.total(Money(2551000, Currency.syp))),
    ('وحده في لوحة', Amount(Money(2551000, Currency.syp))),
    ('فيه قروش', Amount(Money(30026, Currency.syp))),
    ('سالب', Amount(Money(-30026, Currency.syp))),
    ('بالدولار', Amount(Money(82550, Currency.usd))),
    ('سعر صرف', Amount.total(Money(15800, Currency.syp), decimals: true)),
    ('معه الليرة القديمة', Amount.total(Money(15750, Currency.syp), decimals: true, inOldPounds: true)),
    (
      'في عمود',
      Column(
        // Digits run left to right, so their last one is on the right, where an Arabic line starts.
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Amount.inColumn(Money(126000, Currency.syp), decimals: true),
          Amount.inColumn(Money(2425500, Currency.syp), decimals: true),
          Amount.inColumn(Money(29926, Currency.syp), decimals: true),
        ],
      ),
    ),
  ]);
}

final class _Rows extends StatelessWidget {
  const _Rows();

  static const _items = [
    ('Samsung Galaxy A15 128GB', '356938035643809', StatusChip('جاهز للتسليم', kind: StatusKind.done), Money(2425500, Currency.syp)),
    ('iPhone 11 تغيير بطارية', '352099001761481', StatusChip('بانتظار قطعة', kind: StatusKind.waiting), Money(540000, Currency.syp)),
    ('Redmi 12 شاشة', '490154203237518', StatusChip('مستلَم', kind: StatusKind.quiet), Money(361500, Currency.syp)),
  ];

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    Widget line({required Widget what, required Widget number, required Widget status, required Widget amount}) => Row(
      spacing: AppSpace.s16,
      children: [
        if (look.isDesk) ...[
          Expanded(flex: 3, child: what),
          Expanded(
            flex: 2,
            child: Align(alignment: AlignmentDirectional.centerStart, child: number),
          ),
        ] else
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.s8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [what, number]),
            ),
          ),
        SizedBox(
          width: 130,
          child: Align(alignment: AlignmentDirectional.centerStart, child: status),
        ),
        SizedBox(
          width: 80,
          child: Align(alignment: AlignmentDirectional.centerStart, child: amount),
        ),
      ],
    );
    Text title(String text) => Text(text, style: look.small.muted);
    return Panel(
      child: Column(
        children: [
          ListHead(
            child: line(
              what: title('الجهاز'),
              number: look.isDesk ? title('IMEI') : const SizedBox.shrink(),
              status: title('الحالة'),
              amount: title('المبلغ (ل.س)'),
            ),
          ),
          for (final (index, (what, number, status, amount)) in _items.indexed) ...[
            if (index > 0) const Divider(),
            ListRow(
              isChosen: index == 1,
              child: line(
                what: Text(what, style: look.strong),
                number: Identifier(number, style: look.isDesk ? null : look.small.muted),
                status: status,
                amount: Amount.inColumn(amount, decimals: false),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class _Page extends StatelessWidget {
  final _name = TextEditingController(text: 'شاحن سريع 25W');

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'حركة جديدة',
    main: AppButton('حفظ الحركة', onPressed: () {}),
    children: [AppField(label: 'الوصف', controller: _name, help: 'مثل: شاحن سريع 25W')],
  );
}

PlaceEntry _place(String label, IconData icon, {bool isOpen = false}) => PlaceEntry(label: label, icon: icon, isOpen: isOpen, onTap: () {});

final class _Menu extends StatelessWidget {
  const _Menu();

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpace.s32,
    children: [
      // The second is too low for its places: they scroll, and the person stays.
      for (final height in [620.0, 320.0])
        SizedBox(
          height: height,
          child: SideMenu(
            shopName: 'النور للموبايل',
            entries: [
              _place('الرئيسية', Icons.home_outlined, isOpen: true),
              _place('البيع', Icons.receipt_long_outlined),
              _place('الصيانة', Icons.build_outlined),
              _place('المخزون', Icons.smartphone_outlined),
              _place('الشحن', Icons.sim_card_outlined),
              _place('الزبائن', Icons.menu_book_outlined),
              _place('الإعدادات', Icons.settings_outlined),
            ],
            person: 'أحمد',
            role: 'المالك',
            onPerson: () {},
            onSignOut: () {},
            sync: Text('آخر مزامنة: الآن', style: Look.of(context).small.muted),
          ),
        ),
    ],
  );
}

final class _Bars extends StatelessWidget {
  const _Bars();

  @override
  Widget build(BuildContext context) => _States([
    (
      'خمسة',
      PlaceBar(
        entries: [
          _place('الرئيسية', Icons.home_outlined, isOpen: true),
          _place('البيع', Icons.receipt_long_outlined),
          _place('الصيانة', Icons.build_outlined),
          _place('المخزون', Icons.smartphone_outlined),
          _place('المزيد', Icons.more_horiz),
        ],
      ),
    ),
    ('اثنان', PlaceBar(entries: [_place('الرئيسية', Icons.home_outlined), _place('المزيد', Icons.more_horiz, isOpen: true)])),
  ], width: 360);
}

final class _Links extends StatelessWidget {
  const _Links();

  @override
  Widget build(BuildContext context) => _States([
    for (final (name, states) in _held)
      (
        name,
        Panel(
          child: LinkRow(
            title: 'رموز دخول متوقفة',
            icon: Icons.lock_outline,
            kind: StatusKind.bad,
            about: 'سامر وغيره',
            count: '2',
            states: WidgetStatesController(states),
            onTap: () {},
          ),
        ),
      ),
    (
      'اسم فقط',
      Panel(
        child: LinkRow(title: 'تراخيص البرمجيات', icon: Icons.description_outlined, onTap: () {}),
      ),
    ),
    (
      'يفعل شيئًا فورًا',
      Panel(
        child: LinkRow(title: 'تسجيل الخروج', icon: signOutIcon, isAction: true, onTap: () {}),
      ),
    ),
    (
      'فيه حالة',
      Panel(
        child: LinkRow(
          title: 'سامر',
          about: 'بائع',
          chips: const [
            StatusChip('رمز الدخول متوقف', kind: StatusKind.bad),
            StatusChip('راجع الصلاحيات', kind: StatusKind.waiting),
          ],
          onTap: () {},
        ),
      ),
    ),
    (
      'يُجاب عنه في مكانه',
      Panel(
        child: LinkRow(
          title: 'سعر الصرف لم يُحدَّث اليوم',
          icon: Icons.swap_horiz,
          kind: StatusKind.waiting,
          about: 'آخر سعر: 157.50 ل.س، 22/12/2026',
          button: AppButton('السعر لم يتغيّر', kind: ButtonKind.outlined, onPressed: () {}),
          onTap: () {},
        ),
      ),
    ),
  ], width: 460);
}

final class _Switches extends StatelessWidget {
  const _Switches();

  @override
  Widget build(BuildContext context) => _States([
    (
      'مُطفأ',
      Panel(
        child: SwitchRow(label: 'الاسترجاع', value: false, onChanged: (_) {}),
      ),
    ),
    (
      'مُشغّل',
      Panel(
        child: SwitchRow(label: 'رؤية الديون', value: true, onChanged: (_) {}),
      ),
    ),
    (
      'لا يغيّره هذا الشخص',
      const Panel(
        child: SwitchRow(label: 'رؤية رموز القفل', value: false, onChanged: null, note: 'يمنحها المالك فقط'),
      ),
    ),
    (
      'يشرح نفسه',
      Panel(
        child: SwitchRow(
          label: 'أظهر المعادل بالليرة القديمة',
          value: true,
          onChanged: (_) {},
          note: 'على الشاشة فقط، تحت المبلغ الكبير. لا يُطبع.',
        ),
      ),
    ),
    ('للقراءة', const Panel(child: SwitchRow(label: 'رؤية الكلفة والربح', value: true, onChanged: null))),
  ], width: 460);
}
