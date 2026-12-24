import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';

/// The words of the staff, the places and the rates. One form of a role for everybody: no record says how somebody wants to be
/// addressed.
extension RoleWords on Strings {
  String role(Role role) => switch (role) {
    Role.owner => roleOwner,
    Role.branchManager => roleManager,
    Role.seller => roleSeller,
    Role.technician => roleTechnician,
    Role.accountant => roleAccountant,
  };

  String roleAbout(Role role) => switch (role) {
    Role.owner => ownerHoldsAll,
    Role.branchManager => roleManagerAbout,
    Role.seller => roleSellerAbout,
    Role.technician => roleTechnicianAbout,
    Role.accountant => roleAccountantAbout,
  };

  String permission(Permission permission) => switch (permission) {
    Permission.seeCost => permissionSeeCost,
    Permission.sellBelowPrice => permissionSellBelowPrice,
    Permission.discountAboveLimit => permissionDiscountAboveLimit,
    Permission.changeInvoice => permissionChangeInvoice,
    Permission.refund => permissionRefund,
    Permission.adjustQuantity => permissionAdjustQuantity,
    Permission.useCashBox => permissionUseCashBox,
    Permission.seeOthersSales => permissionSeeOthersSales,
    Permission.seeDebts => permissionSeeDebts,
    Permission.changeExchangeRate => permissionChangeExchangeRate,
    Permission.seePasscodes => permissionSeePasscodes,
    Permission.exportData => permissionExportData,
  };

  String place(Place place) => switch (place) {
    Place.home => placeHome,
    Place.sales => placeSales,
    Place.repairs => placeRepairs,
    Place.stock => placeStock,
    Place.topup => placeTopup,
    Place.customers => placeCustomers,
    Place.purchases => placePurchases,
    Place.cashBoxes => placeCashBoxes,
    Place.reports => placeReports,
    Place.settings => placeSettings,
  };

  String rateKind(RateKind kind) => kind == RateKind.market ? marketRate : officialRate;

  String yesOrNo(bool value) => value ? yes : no;

  /// One difference between two people, in one line.
  String difference(StaffDifference difference, {required String Function(StaffDifference, {required bool isLater}) person}) {
    final (what, write) = switch (difference.what) {
      RoleField() => (roleTitle, (String value) => role(Role.of(value))),
      SuspensionField() => (suspension, (String value) => yesOrNo(value == '1')),
      PermissionField(permission: final about) => (permission(about), (String value) => yesOrNo(value == '1')),
    };
    return differenceLine(
      what,
      write(difference.earlier),
      person(difference, isLater: false),
      write(difference.later),
      person(difference, isLater: true),
      write(difference.counting),
    );
  }
}

IconData placeIcon(Place place) => switch (place) {
  Place.home => Icons.home_outlined,
  Place.sales => Icons.receipt_long_outlined,
  Place.repairs => Icons.build_outlined,
  Place.stock => Icons.smartphone_outlined,
  Place.topup => Icons.sim_card_outlined,
  Place.customers => Icons.menu_book_outlined,
  Place.purchases => Icons.shopping_cart_outlined,
  Place.cashBoxes => Icons.account_balance_wallet_outlined,
  Place.reports => Icons.bar_chart_outlined,
  Place.settings => Icons.settings_outlined,
};

/// A name inside a sentence. A Latin one would otherwise carry the marks beside it to its other side.
String named(String name) => '\u2068$name\u2069';
