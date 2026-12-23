/// A calendar day, without a time and without a time zone.
final class BusinessDate implements Comparable<BusinessDate> {
  const BusinessDate(this.year, this.month, this.day);

  factory BusinessDate.parse(String text) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
    if (match == null) throw FormatException('Not a business date', text);
    final [year, month, day] = [for (var i = 1; i <= 3; i += 1) int.parse(match.group(i)!)];
    final check = DateTime.utc(year, month, day);
    if (check.month != month || check.day != day) throw FormatException('No such day', text);
    return BusinessDate(year, month, day);
  }

  final int year;
  final int month;
  final int day;

  @override
  int compareTo(BusinessDate other) => toString().compareTo(other.toString());

  @override
  bool operator ==(Object other) => other is BusinessDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  /// The stored form, `2026-12-23`. What a person sees is written by `ValueWriter`.
  @override
  String toString() => '${'$year'.padLeft(4, '0')}-${'$month'.padLeft(2, '0')}-${'$day'.padLeft(2, '0')}';
}

/// The shop's time zone. It decides the business date, whatever zone the device is set to (decision 0008).
///
/// Syria has kept one offset, three hours, since October 2022; nothing in the product is older than that.
final class ShopTimeZone {
  const ShopTimeZone._(this.name, this.offset);

  static const damascus = ShopTimeZone._('Asia/Damascus', Duration(hours: 3));

  static ShopTimeZone of(String name) =>
      name == damascus.name ? damascus : throw ArgumentError.value(name, 'name', 'Unknown time zone');

  final String name;
  final Duration offset;

  /// The instant as the shop's clock shows it. Only its fields are meaningful.
  DateTime wallClock(DateTime instant) => instant.toUtc().add(offset);

  /// The instant at which the shop's clock shows this day and time.
  DateTime instantAt(BusinessDate date, int hour, int minute) =>
      DateTime.utc(date.year, date.month, date.day, hour, minute).subtract(offset);

  BusinessDate dateOf(DateTime instant) {
    final local = wallClock(instant);
    return BusinessDate(local.year, local.month, local.day);
  }
}
