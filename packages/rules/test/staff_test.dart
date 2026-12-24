import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:test/test.dart';

/// The combinations of decision 0015, point 11: all on, all off, and each off alone.
final combinations = {
  'all on': ShopFeatures.all,
  'all off': const ShopFeatures({}),
  for (final off in FeatureSwitch.values) '${off.key} off': ShopFeatures({...FeatureSwitch.values}..remove(off)),
};

void main() {
  test('AC-1: a role starts with the values of the table, and only the owner with all', () {
    // The rows of BR-3: branch manager, seller, technician, accountant.
    const table = {
      Permission.seeCost: 'yes no no yes',
      Permission.sellBelowPrice: 'yes no no no',
      Permission.discountAboveLimit: 'yes no no no',
      Permission.changeInvoice: 'yes no no no',
      Permission.refund: 'yes no no no',
      Permission.adjustQuantity: 'yes no no no',
      Permission.useCashBox: 'yes no no yes',
      Permission.seeOthersSales: 'yes no no yes',
      Permission.seeDebts: 'yes yes no yes',
      Permission.changeExchangeRate: 'yes no no no',
      Permission.seePasscodes: 'no no yes no',
      Permission.exportData: 'no no no no',
    };
    expect(table.keys, Permission.values);
    for (final MapEntry(key: permission, value: row) in table.entries) {
      final roles = [Role.branchManager, Role.seller, Role.technician, Role.accountant];
      expect([for (final role in roles) usualPermissions(role).contains(permission) ? 'yes' : 'no'].join(' '), row, reason: permission.key);
    }
    expect(usualPermissions(Role.owner), Permission.values.toSet());
  });

  test('AC-4: a manager hands on only what they hold', () {
    final manager = StaffManager(Role.branchManager, usualPermissions(Role.branchManager));
    expect(manager.rolesToGive, [Role.seller, Role.technician, Role.accountant]);
    expect(manager.startOf(Role.technician), isEmpty);
    expect(manager.startOf(Role.accountant), usualPermissions(Role.accountant));
    expect(manager.maySwitch(Permission.seePasscodes), isFalse);
    expect(const StaffManager(Role.owner, {}).startOf(Role.technician), {Permission.seePasscodes});
  });

  test('AC-6: a name has 1 to 40 characters and is not taken', () {
    expect(checkEmployeeName('  ', others: []), NameProblem.empty);
    expect(checkEmployeeName('س' * 40, others: []), isNull);
    expect(checkEmployeeName('س' * 41, others: []), NameProblem.tooLong);
    expect(checkEmployeeName(' ${'س' * 40} ', others: []), isNull);
    expect(checkEmployeeName(' سامر ', others: ['سامر']), NameProblem.taken);
  });

  test('AC-8: a thousand temporary PINs pass the rule for easy ones, and at least 800 differ', () {
    // A secure source, as in the product: about 950 of 1,000 differ, so 800 is far from chance.
    final random = Random.secure();
    final pins = [for (var i = 0; i < 1000; i += 1) makeTemporaryPin(random)];
    expect(pins, everyElement(matches(RegExp(r'^\d{4}$'))));
    expect([for (final pin in pins) checkNewPin(pin, PinOwner.staff)], everyElement(isNull));
    expect(pins.toSet().length, greaterThanOrEqualTo(800));
  });

  group('AC-14: with every place built', () {
    List<Place> open(Role role, ShopFeatures features) =>
        openPlaces(role: role, permissions: usualPermissions(role), features: features, built: {...Place.values});

    const names = {
      Place.home: 'الرئيسية',
      Place.sales: 'البيع',
      Place.repairs: 'الصيانة',
      Place.stock: 'المخزون',
      Place.topup: 'الشحن',
      Place.customers: 'الزبائن',
      Place.purchases: 'المشتريات',
      Place.cashBoxes: 'الصناديق',
      Place.reports: 'التقارير',
      Place.settings: 'الإعدادات',
    };
    String written(Iterable<Place> places) => places.map((place) => names[place]).join('، ');

    // The table of BR-23. A combination that is not named has the row "all on".
    const manager = {
      'all on': ('البيع، الصيانة، المخزون', 'الشحن، الزبائن، المشتريات، الصناديق، التقارير، الإعدادات'),
      'repair off': ('البيع، المخزون، الشحن', 'الزبائن، المشتريات، الصناديق، التقارير، الإعدادات'),
      'topup off': ('البيع، الصيانة، المخزون', 'الزبائن، المشتريات، الصناديق، التقارير، الإعدادات'),
      'all off': ('البيع، المخزون، الزبائن', 'المشتريات، الصناديق، التقارير، الإعدادات'),
    };
    const table = {
      Role.owner: manager,
      Role.branchManager: manager,
      Role.seller: {
        'all on': ('البيع، الصيانة، المخزون', 'الشحن، الزبائن'),
        'repair off': ('البيع، المخزون، الشحن', 'الزبائن'),
        'topup off': ('البيع، الصيانة، المخزون', 'الزبائن'),
        'all off': ('البيع، المخزون، الزبائن', ''),
      },
      Role.technician: {'all on': ('الصيانة، المخزون', ''), 'repair off': ('المخزون', ''), 'all off': ('المخزون', '')},
      Role.accountant: {'all on': ('الزبائن، الصناديق، التقارير', 'المخزون، المشتريات')},
    };

    for (final MapEntry(key: role, value: rows) in table.entries) {
      for (final MapEntry(key: name, value: features) in combinations.entries) {
        test('the bar and what is left of it: ${role.key}, $name', () {
          final places = open(role, features);
          final bar = barPlaces(role, places);
          final (inBar, underMore) = rows[name] ?? rows['all on']!;
          expect(bar.first, Place.home);
          expect(written(bar.skip(1)), inBar);
          expect(written(places.where((place) => !bar.contains(place))), underMore);
          expect(places, [...places]..sort((a, b) => a.index - b.index));
        });
      }
    }
  });

  test('AC-15: a place of money comes and goes with its permission, for that person alone', () {
    List<Place> seller(Set<Permission> permissions) =>
        openPlaces(role: Role.seller, permissions: permissions, features: ShopFeatures.all, built: {...Place.values});
    final usual = usualPermissions(Role.seller);
    expect(seller(usual), isNot(contains(Place.cashBoxes)));
    expect(seller({...usual, Permission.useCashBox}), containsAll([Place.cashBoxes, Place.customers]));
    expect(seller({}), isNot(contains(Place.customers)));
  });

  test('AC-16: of the two places that exist, each role finds its own', () {
    for (final role in Role.values) {
      final places = openPlaces(
        role: role,
        permissions: usualPermissions(role),
        features: ShopFeatures.all,
        built: {Place.home, Place.settings},
      );
      final expected = role == Role.owner || role == Role.branchManager ? [Place.home, Place.settings] : [Place.home];
      expect(places, expected);
      expect(barPlaces(role, places), expected);
    }
  });

  test('AC-20: the keys are those of release 1 in the product file, and need what it says', () {
    final file = jsonDecode(File('../../docs/product/feature-switches.json').readAsStringSync()) as Map<String, Object?>;
    final switches = (file['switches']! as Map<String, Object?>).cast<String, Map<String, Object?>>();
    expect(
      {
        for (final group in FeatureSwitch.values) group.key: [?group.needs?.key],
      },
      {
        for (final MapEntry(:key, :value) in switches.entries)
          if (value['release'] == 1) key: value['needs'],
      },
    );
    expect(const ShopFeatures({FeatureSwitch.used}).has(FeatureSwitch.used), isFalse);
  });
}
