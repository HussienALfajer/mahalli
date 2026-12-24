/// What a customer sees of the two currencies (C-03, F-CSH-003). The price and the sale are in pounds in both. The [key] is
/// what is stored.
enum CustomerSees {
  poundsOnly('syp'),
  withUsd('syp_and_usd');

  const CustomerSees(this.key);
  final String key;

  static CustomerSees of(String key) =>
      values.firstWhere((sees) => sees.key == key, orElse: () => throw ArgumentError.value(key, 'key', 'Unknown choice'));
}
