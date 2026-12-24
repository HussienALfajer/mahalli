/// Business rules of Mahalli: money, numbers, dates, the PIN, the staff, and what of the application a shop and a person see.
///
/// No floating-point type appears in this package (decision 0007); `node scripts/verify.mjs` checks it.
library;

export 'src/business_date.dart';
export 'src/cash_rounding.dart';
export 'src/customer_price.dart';
export 'src/feature_switches.dart';
export 'src/money.dart';
export 'src/number_reader.dart';
export 'src/pin.dart';
export 'src/places.dart';
export 'src/rate_entry.dart';
export 'src/rates.dart';
export 'src/staff.dart';
export 'src/value_writer.dart';
