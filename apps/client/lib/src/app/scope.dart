import 'package:flutter/widgets.dart';
import 'package:mahalli_data/mahalli_data.dart';

import '../l10n/generated/strings.dart';
import 'facts.dart';
import 'session.dart';

/// What every screen may reach: the open shop, who is working, and how to call this work device.
final class ShopScope extends InheritedWidget {
  const ShopScope({required this.shop, required this.session, required this.facts, required super.child, super.key});

  static ShopScope of(BuildContext context) => context.getInheritedWidgetOfExactType<ShopScope>()!;

  final Shop shop;
  final Session session;
  final ShopFacts facts;

  /// The person who is working. A screen that needs one is only ever shown to somebody who has signed in.
  Employee get person => session.person!;

  @override
  bool updateShouldNotify(ShopScope old) => old.shop != shop || old.session != session || old.facts != facts;
}

/// «هذا الهاتف» or «هذا الحاسوب».
String thisDevice(Strings strings, {required bool isDesk}) => isDesk ? strings.thisComputer : strings.thisPhone;

/// Builds with the person who is working, and again when what they are or may do changes.
final class PersonBuilder extends StatefulWidget {
  const PersonBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context, Employee person, ShopFacts facts) builder;

  @override
  State<PersonBuilder> createState() => _PersonBuilderState();
}

final class _PersonBuilderState extends State<PersonBuilder> {
  /// Kept for the moment in which they are signed out and the screen is still there.
  late Employee _person;

  @override
  Widget build(BuildContext context) {
    final ShopScope(:session, :facts) = ShopScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([session, facts]),
      builder: (context, _) {
        if (session.person case final Employee person) _person = person;
        return widget.builder(context, _person, facts);
      },
    );
  }
}
