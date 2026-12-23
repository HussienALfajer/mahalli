/// How a column travels inside an operation. Everything is a text or null: identifiers because JSON has no bytes, and
/// whole numbers because JSON promises them exactly only up to 2^53 (decision 0009).
enum ColumnKind { id, text, number }

/// The tables an operation may write, and the columns it carries. This is the form operations keep for ever: a column
/// is added with a new [bodyFormat], and none is renamed or taken away.
const syncedTables = <String, Map<String, ColumnKind>>{
  'shops': {'id': ColumnKind.id, 'name': ColumnKind.text, 'time_zone': ColumnKind.text},
  'branches': {'id': ColumnKind.id, 'name': ColumnKind.text},
  'employees': {
    'id': ColumnKind.id,
    'branch': ColumnKind.id,
    'name': ColumnKind.text,
    'is_owner': ColumnKind.number,
    'pin_check': ColumnKind.text,
    'pin_stopped': ColumnKind.number,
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
const bodyFormat = 1;

/// Fields of synced records that may change after the record was made. Everything else is written once.
const changeableFields = <String, Set<String>>{
  'shops': {'name'},
  'branches': {'name'},
  'employees': {'name', 'pin_check', 'pin_stopped'},
};

/// Synced tables whose rows also keep the operation they came with.
const tablesWithOrigin = {'trial_entries', 'audit_log'};

/// Triggers refuse every change of these (decision 0006). A correction is a new row.
const insertOnlyTables = {'operations', 'receipts', 'field_changes', 'trial_entries', 'audit_log'};

/// Synced records that hold the latest value of each field; the history is in `field_changes`.
const currentValueTables = {'shops', 'branches', 'employees'};

/// Never leave the device.
const localTables = {'this_device', 'peers', 'sign_in_attempts', 'drafts'};

/// The written exceptions to "every table carries the branch".
const tablesWithoutBranch = {'shops', 'branches', 'operations', 'receipts', 'field_changes', ...localTables};
