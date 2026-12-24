/// How a column travels inside an operation. Everything is a text or null: identifiers because JSON has no bytes, and
/// whole numbers because JSON promises them exactly only up to 2^53 (decision 0009).
enum ColumnKind { id, text, number }

/// The tables an operation may write, and the columns it carries. This is the form operations keep for ever: a column
/// is added with a new [bodyFormat], and none is renamed or taken away.
const syncedTables = <String, Map<String, ColumnKind>>{
  'shops': {
    'id': ColumnKind.id,
    'name': ColumnKind.text,
    'time_zone': ColumnKind.text,
    // Format 2.
    'devices': ColumnKind.number,
    'used': ColumnKind.number,
    'repair': ColumnKind.number,
    'software': ColumnKind.number,
    'topup': ColumnKind.number,
    // Format 3.
    'rate_in_use': ColumnKind.text,
    'cash_rounding': ColumnKind.text,
    'show_old_pounds': ColumnKind.number,
  },
  'branches': {
    'id': ColumnKind.id,
    'name': ColumnKind.text,
    // Format 3.
    'customer_sees': ColumnKind.text,
  },
  'employees': {
    'id': ColumnKind.id,
    'branch': ColumnKind.id,
    'name': ColumnKind.text,
    'is_owner': ColumnKind.number,
    'pin_check': ColumnKind.text,
    'pin_stopped': ColumnKind.number,
    // Format 2.
    'role': ColumnKind.text,
    'is_suspended': ColumnKind.number,
    'pin_is_temporary': ColumnKind.number,
    'see_cost': ColumnKind.number,
    'sell_below_price': ColumnKind.number,
    'discount_above_limit': ColumnKind.number,
    'change_invoice': ColumnKind.number,
    'refund': ColumnKind.number,
    'adjust_quantity': ColumnKind.number,
    'use_cash_box': ColumnKind.number,
    'see_others_sales': ColumnKind.number,
    'see_debts': ColumnKind.number,
    'change_exchange_rate': ColumnKind.number,
    'see_passcodes': ColumnKind.number,
    'export_data': ColumnKind.number,
  },
  // Format 2.
  'settled_changes': {'id': ColumnKind.id, 'branch': ColumnKind.id, 'employee': ColumnKind.id, 'field_change': ColumnKind.id},
  // Format 3.
  'exchange_rates': {
    'id': ColumnKind.id,
    'branch': ColumnKind.id,
    'kind': ColumnKind.text,
    'currency': ColumnKind.text,
    'millionths': ColumnKind.number,
    'recorded_by': ColumnKind.id,
  },
  'trial_entries': {
    'id': ColumnKind.id,
    'branch': ColumnKind.id,
    'series': ColumnKind.text,
    'counter': ColumnKind.number,
    'description': ColumnKind.text,
    'amount': ColumnKind.number,
    'currency': ColumnKind.text,
    'business_date': ColumnKind.text,
    'issued_by': ColumnKind.id,
    'reverses': ColumnKind.id,
  },
  'audit_log': {
    'id': ColumnKind.id,
    'branch': ColumnKind.id,
    'employee': ColumnKind.id,
    'event': ColumnKind.text,
    'record': ColumnKind.id,
    'old_value': ColumnKind.text,
    'new_value': ColumnKind.text,
  },
};

/// The version of what an operation holds. It grows with every new table or column in [syncedTables].
const bodyFormat = 3;

/// Fields of synced records that may change after the record was made. Everything else is written once.
const changeableFields = <String, Set<String>>{
  'shops': {'name', 'devices', 'used', 'repair', 'software', 'topup', 'rate_in_use', 'cash_rounding', 'show_old_pounds'},
  'branches': {'name', 'customer_sees'},
  'employees': {'name', 'pin_check', 'pin_stopped', 'pin_is_temporary', ...staffFields},
};

/// The fields of an employee whose differences between two people are shown to the owner.
const staffFields = {
  'role',
  'is_suspended',
  'see_cost',
  'sell_below_price',
  'discount_above_limit',
  'change_invoice',
  'refund',
  'adjust_quantity',
  'use_cash_box',
  'see_others_sales',
  'see_debts',
  'change_exchange_rate',
  'see_passcodes',
  'export_data',
};

/// Synced tables whose rows also keep the operation they came with.
const tablesWithOrigin = {'exchange_rates', 'trial_entries', 'audit_log', 'settled_changes'};

/// Triggers refuse every change of these (decision 0006). A correction is a new row.
const insertOnlyTables = {'operations', 'receipts', 'field_changes', 'exchange_rates', 'trial_entries', 'audit_log', 'settled_changes'};

/// Synced records that hold the latest value of each field; the history is in `field_changes`.
const currentValueTables = {'shops', 'branches', 'employees'};

/// Never leave the device.
const localTables = {'this_device', 'peers', 'sign_in_attempts', 'drafts'};

/// The written exceptions to "every table carries the branch".
const tablesWithoutBranch = {'shops', 'branches', 'operations', 'receipts', 'field_changes', ...localTables};
