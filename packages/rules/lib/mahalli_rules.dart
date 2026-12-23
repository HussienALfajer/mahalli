/// Business rules of Mahalli: money, numbers, dates and the rules of the PIN.
///
/// No floating-point type appears in this package (decision 0007); `node scripts/verify.mjs` checks it.
library;

export 'src/business_date.dart';
export 'src/money.dart';
export 'src/number_reader.dart';
export 'src/pin.dart';
export 'src/rates.dart';
export 'src/value_writer.dart';
