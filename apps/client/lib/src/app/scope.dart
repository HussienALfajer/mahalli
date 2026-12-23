import 'package:flutter/widgets.dart';
import 'package:mahalli_data/mahalli_data.dart';

import '../l10n/generated/strings.dart';
import 'session.dart';

/// What every screen may reach: the open shop, who is working, and how to call this work device.
final class ShopScope extends InheritedWidget {
  const ShopScope({required this.shop, required this.session, required super.child, super.key});

  static ShopScope of(BuildContext context) => context.getInheritedWidgetOfExactType<ShopScope>()!;

  final Shop shop;
  final Session session;

  /// The person who is working. A screen that needs one is only ever shown to somebody who has signed in.
  Employee get person => session.person!;

  @override
  bool updateShouldNotify(ShopScope old) => old.shop != shop || old.session != session;
}

/// «هذا الهاتف» or «هذا الحاسوب».
String thisDevice(Strings strings, {required bool isDesk}) => isDesk ? strings.thisComputer : strings.thisPhone;
