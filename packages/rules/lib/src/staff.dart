/// What somebody is in the shop. The [key] is what is stored.
enum Role {
  owner('owner'),
  branchManager('branch_manager'),
  seller('seller'),
  technician('technician'),
  accountant('accountant');

  const Role(this.key);
  final String key;

  static Role of(String key) =>
      values.firstWhere((role) => role.key == key, orElse: () => throw ArgumentError.value(key, 'key', 'Unknown role'));
}

/// What somebody may do, in the order it is shown (F-EMP-002). The [key] names its column and is permanent.
enum Permission {
  seeCost('see_cost'),
  sellBelowPrice('sell_below_price'),
  discountAboveLimit('discount_above_limit'),
  changeInvoice('change_invoice'),
  refund('refund'),
  adjustQuantity('adjust_quantity'),
  useCashBox('use_cash_box'),
  seeOthersSales('see_others_sales'),
  seeDebts('see_debts'),
  changeExchangeRate('change_exchange_rate'),
  seePasscodes('see_passcodes'),
  exportData('export_data');

  const Permission(this.key);
  final String key;
}

/// What a role starts with. A change of this table changes nobody who has a role already: their own values are stored.
Set<Permission> usualPermissions(Role role) => switch (role) {
  Role.owner => {...Permission.values},
  Role.branchManager => {...Permission.values}.difference({Permission.seePasscodes, Permission.exportData}),
  Role.seller => {Permission.seeDebts},
  Role.technician => {Permission.seePasscodes},
  Role.accountant => {Permission.seeCost, Permission.useCashBox, Permission.seeOthersSales, Permission.seeDebts},
};

/// Somebody who changes the staff, and how far they may go. The same answers draw the form and guard the save.
final class StaffManager {
  const StaffManager(this.role, this.permissions);

  final Role role;
  final Set<Permission> permissions;

  /// Whether they manage anybody at all.
  bool get managesStaff => role == Role.owner || role == Role.branchManager;

  /// Nobody manages the owner or, as only the owner manages managers, themselves.
  bool manages(Role other) => switch (role) {
    Role.owner => other != Role.owner,
    Role.branchManager => other != Role.owner && other != Role.branchManager,
    _ => false,
  };

  /// The roles they may give. There is one owner, so nobody gives that one.
  List<Role> get rolesToGive => [
    for (final other in Role.values)
      if (manages(other)) other,
  ];

  /// Nobody hands on what they do not hold themselves, and nobody takes it away either.
  bool maySwitch(Permission permission) => role == Role.owner || (role == Role.branchManager && permissions.contains(permission));

  /// What somebody has when this manager gives them [role].
  Set<Permission> startOf(Role role) => usualPermissions(role).where(maySwitch).toSet();
}

const longestEmployeeName = 40;

enum NameProblem { empty, tooLong, taken }

/// Checks the name of an employee against the names of the others who work here. Spaces at its ends do not count.
NameProblem? checkEmployeeName(String name, {required Iterable<String> others}) {
  final bare = name.trim();
  if (bare.isEmpty) return NameProblem.empty;
  if (bare.runes.length > longestEmployeeName) return NameProblem.tooLong;
  return others.any((other) => other.trim() == bare) ? NameProblem.taken : null;
}

/// After how many minutes without a touch a work device may sign out by itself.
const signOutChoices = [1, 2, 5, 10, 15, 30, 60];
