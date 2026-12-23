/// The letter of a device's numbering series (decision 0008): A to Z without I and O, then AA.
abstract final class Series {
  static const _letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';

  static const first = 'A';

  static String after(String series) {
    final positions = [for (final letter in series.split('')) _letters.indexOf(letter)];
    if (positions.isEmpty || positions.contains(-1)) throw ArgumentError.value(series, 'series', 'Not a series');
    for (var i = positions.length - 1; i >= 0; i -= 1) {
      if (positions[i] + 1 < _letters.length) {
        positions[i] += 1;
        return [for (final position in positions) _letters[position]].join();
      }
      positions[i] = 0;
    }
    return _letters[0] + [for (final position in positions) _letters[position]].join();
  }
}

/// A document number as people write it: `A-000457`. The letter comes first because a number that starts with a digit
/// is drawn reversed after an Arabic word.
final class DocumentNumber {
  const DocumentNumber(this.series, this.counter);
  final String series;
  final int counter;

  @override
  bool operator ==(Object other) => other is DocumentNumber && other.series == series && other.counter == counter;

  @override
  int get hashCode => Object.hash(series, counter);

  @override
  String toString() => '$series-${'$counter'.padLeft(6, '0')}';
}
