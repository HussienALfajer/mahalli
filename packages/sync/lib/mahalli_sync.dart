/// What the clients and the server share: identifiers, clocks, the outside of an operation, the exchange, and the one
/// way to open an encrypted database.
///
/// The inside of an operation is a text here. Only the clients read it, in `mahalli_data` (decision 0010).
library;

export 'src/clock.dart';
export 'src/encrypted_database.dart';
export 'src/exchange.dart';
export 'src/joining.dart';
export 'src/operation.dart';
export 'src/record_id.dart';
export 'src/series.dart';
