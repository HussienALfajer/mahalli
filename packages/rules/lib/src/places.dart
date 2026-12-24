import 'feature_switches.dart';
import 'staff.dart';

/// The main places, always in this order (decision 0016).
enum Place {
  home,
  sales,
  repairs(needs: FeatureSwitch.repair),
  stock,
  topup(needs: FeatureSwitch.topup),
  customers,
  purchases,
  cashBoxes,
  reports,
  settings;

  const Place({this.needs});
  final FeatureSwitch? needs;

  /// Work places follow the role, money places follow a permission.
  bool _isFor(Role role, Set<Permission> permissions) => switch (this) {
    home || stock => true,
    sales || topup => const {Role.owner, Role.branchManager, Role.seller}.contains(role),
    repairs => role != Role.accountant,
    customers => permissions.contains(Permission.seeDebts),
    purchases || reports => permissions.contains(Permission.seeCost),
    cashBoxes => permissions.contains(Permission.useCashBox),
    settings => role == Role.owner || role == Role.branchManager,
  };
}

/// The places somebody finds, in their order. One that is not [built], not in the shop or not theirs is absent.
List<Place> openPlaces({
  required Role role,
  required Set<Permission> permissions,
  required ShopFeatures features,
  required Set<Place> built,
}) => [
  for (final place in Place.values)
    if (built.contains(place) && (place.needs == null || features.has(place.needs!)) && place._isFor(role, permissions)) place,
];

/// The places in the bar of a phone. «More» follows them and is no place. [open] comes from [openPlaces].
List<Place> barPlaces(Role role, List<Place> open) {
  final wanted = switch (role) {
    Role.owner || Role.branchManager || Role.seller => const [Place.sales, Place.repairs, Place.stock],
    Role.technician => const [Place.repairs, Place.stock],
    Role.accountant => const [Place.customers, Place.cashBoxes, Place.reports],
  };
  final bar = {Place.home, ...wanted.where(open.contains)};
  for (final absent in wanted.where((place) => !open.contains(place))) {
    final left = open.where((place) => !bar.contains(place));
    final next = left.where((place) => place.index > absent.index).firstOrNull ?? left.firstOrNull;
    if (next != null) bar.add(next);
  }
  return open.where(bar.contains).toList();
}
