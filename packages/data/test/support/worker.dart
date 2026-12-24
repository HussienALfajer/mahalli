import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';

import 'support.dart';

/// The product's storage and sync in a program of its own, for the tests that kill it.
///
///     worker.dart issue <folder>      issues, cancels and renames without a pause, and syncs when it is connected
///     worker.dart wrong-pin <folder>  tries one wrong PIN, and speaks while the PIN is still being checked
///     worker.dart own-pin <folder>    gives the seller a temporary PIN and chooses their own, again and again
///     worker.dart rates <folder>      records a market and an official rate in one save, again and again
///
/// The folder holds `secrets.json`, the stand-in for the key store. It says `pid <n>` first, as the server does: the
/// tests end a program by its number.
Future<void> main(List<String> arguments) async {
  stdout.writeln('pid $pid');
  final [command, path] = arguments;
  final secrets = MemorySecrets();
  secrets.values.addAll((jsonDecode(File('$path/secrets.json').readAsStringSync()) as Map).cast<String, String>());
  final opening = await DeviceStore(
    folder: Directory(path),
    secrets: secrets,
    uptime: testUptime,
    pinCheck: command == 'own-pin' ? quickPinCheck : const PinCheck(),
  ).open();
  final shop = (opening as ShopReady).shop;
  final person = (await shop.people.watch().first).firstWhere((employee) => employee.isOwner);

  if (command == 'wrong-pin') {
    Future<int> failures() async => (await shop.database.select(shop.database.signInAttempts).getSingleOrNull())?.failures ?? 0;
    final before = await failures();
    unawaited(shop.people.signIn(person.id, '000000'));
    while (await failures() == before) {}
    stdout.writeln('counted');
    return;
  }

  if (command == 'own-pin') {
    final seller = (await shop.people.watch().first).firstWhere((employee) => !employee.isOwner);
    while (true) {
      stdout.writeln('temporary ${await shop.people.giveTemporaryPin(by: person, employee: seller.id)}');
      await shop.people.chooseOwnPin(by: seller, pin: '7315');
      stdout.writeln('own');
    }
  }

  if (command == 'rates') {
    for (var i = 1; ; i += 1) {
      final rates = [for (final kind in RateKind.values) ExchangeRate(Currency.syp, 157500000 + i % 100 * 10000, kind)];
      await shop.currency.record(by: person, rates: rates, accepted: [for (final rate in rates) FirstOfItsKind(rate)]);
      stdout.writeln('recorded $i');
    }
  }

  shop.sync.start();
  for (var i = 1; ; i += 1) {
    await shop.entries.issue(by: person, description: 'شاحن $i', amount: Money(i, Currency.syp));
    if (i % 4 == 0) {
      final open = (await shop.entries.watch().first).where((entry) => !entry.isReversal && !entry.isReversed);
      if (open.isNotEmpty) await shop.entries.reverse(by: person, entry: open.first.id);
    }
    if (i % 5 == 0) await shop.people.change(by: person, employee: person.id, name: 'أحمد $i');
    stdout.writeln('issued $i');
  }
}
