#!/usr/bin/env node
// Writes the Dart form of the design tokens (decision 0013). docs/design/tokens.json is the source; nothing else is
// edited by hand. The repository check calls `staleTokenFiles` and fails when they do not agree.
//
//   node scripts/tokens.mjs

import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join, relative } from 'node:path';
import { ROOT } from './catalogue.mjs';

const SOURCE = join(ROOT, 'docs/design/tokens.json');
const TARGET = join(ROOT, 'apps/client/lib/src/design/tokens.g.dart');
// The colour behind the first frame on Android, which is drawn before any Dart runs.
const ANDROID = join(ROOT, 'apps/client/android/app/src/main/res/values/colors.g.xml');

const number = (value) => String(value);
const weight = (value) => `FontWeight.w${value}`;

export function dartTokens() {
  const { color, type, space, radius, size } = JSON.parse(readFileSync(SOURCE, 'utf8'));
  const sized = (name, shape, where) => shape.size ?? shape[where] ?? (() => { throw new Error(`tokens: ${name} has no size for ${where}`); })();
  const styles = ['amount', 'screenTitle', 'sectionTitle', 'body', 'strong', 'button', 'small'];
  const density = (name, where, controls) => [
    `  static const ${name} = Density._(`,
    ...styles.map((style) => `    ${style}: ${number(sized(style, type[style], where))},`),
    ...['control', 'smallestTarget', 'row', 'head'].map((key, i) => `    ${key}: ${number(controls[i])},`),
    '  );',
  ];
  return [
    '// Generated from docs/design/tokens.json by scripts/tokens.mjs. Do not edit.',
    '',
    "import 'dart:ui';",
    '',
    '/// Each colour has one job; docs/design/README.md says which.',
    'abstract final class AppColor {',
    ...Object.entries(color).map(([name, value]) => `  static const ${name} = Color(0xFF${value.slice(1)});`),
    '}',
    '',
    'abstract final class AppWeight {',
    ...styles.map((style) => `  static const ${style} = ${weight(type[style].weight)};`),
    '}',
    '',
    'abstract final class AppSpace {',
    ...space.map((value) => `  static const s${value} = ${value}.0;`),
    '}',
    '',
    'abstract final class AppRadius {',
    ...Object.entries(radius).map(([name, value]) => `  static const ${name} = ${value}.0;`),
    '}',
    '',
    `const appFontFamily = '${type.family}';`,
    `const appLineHeight = ${type.lineHeight};`,
    '',
    '/// The same components in two sizes: [touch] for phones and [desk] for Windows.',
    'final class Density {',
    '  const Density._({',
    ...[...styles, 'control', 'smallestTarget', 'row', 'head'].map((name) => `    required this.${name},`),
    '  });',
    '',
    ...density('touch', 'phone', [size.touch.control, size.touch.smallestTarget, size.touch.listRow, size.desk.tableHead]),
    '',
    ...density('desk', 'desktop', [size.desk.control, size.desk.control, size.desk.tableRow, size.desk.tableHead]),
    '',
    ...[...styles, 'control', 'smallestTarget', 'row', 'head'].map((name) => `  final double ${name};`),
    '}',
    '',
  ].join('\n');
}

const androidColours = () => {
  const { color } = JSON.parse(readFileSync(SOURCE, 'utf8'));
  return [
    '<?xml version="1.0" encoding="utf-8"?>',
    '<!-- Generated from docs/design/tokens.json by scripts/tokens.mjs. Do not edit. -->',
    '<resources>',
    `    <color name="page">${color.page}</color>`,
    '</resources>',
    '',
  ].join('\n');
};

// The generated files that do not agree with the tokens, by their path in the repository.
export const staleTokenFiles = () =>
  [[TARGET, dartTokens()], [ANDROID, androidColours()]]
    .filter(([file, text]) => !existsSync(file) || readFileSync(file, 'utf8').replaceAll('\r', '') !== text)
    .map(([file]) => relative(ROOT, file).replaceAll('\\', '/'));

if (process.argv[1]?.endsWith('tokens.mjs')) {
  writeFileSync(TARGET, dartTokens());
  writeFileSync(ANDROID, androidColours());
  console.log('tokens: the Dart and Android forms are written');
}
