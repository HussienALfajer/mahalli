/// A group of features a shop may not have (decision 0015). The [key] is permanent: it will stand in activation codes.
enum FeatureSwitch {
  devices('devices'),
  used('used', needs: devices),
  repair('repair'),
  software('software'),
  topup('topup');

  const FeatureSwitch(this.key, {this.needs});

  final String key;

  /// A group that needs another is off while the other is off.
  final FeatureSwitch? needs;
}

/// What a shop has. Only a name of [FeatureSwitch] can be asked for, so a key that does not exist does not compile.
final class ShopFeatures {
  const ShopFeatures(this._switchedOn);

  static const all = ShopFeatures({...FeatureSwitch.values});

  final Set<FeatureSwitch> _switchedOn;

  bool has(FeatureSwitch group) => _switchedOn.contains(group) && (group.needs == null || has(group.needs!));

  @override
  bool operator ==(Object other) =>
      other is ShopFeatures && other._switchedOn.length == _switchedOn.length && other._switchedOn.containsAll(_switchedOn);

  @override
  int get hashCode => Object.hashAllUnordered(_switchedOn);
}
