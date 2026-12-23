#!/usr/bin/env node
// Writes the other forms of the design tokens (decision 0014): the Dart theme values, the Android colour and the tables of
// docs/design/README.md. docs/design/tokens.json is the source; nothing else is edited by hand. The repository check calls
// `staleTokenFiles` and fails when they do not agree.
//
//   node scripts/tokens.mjs

import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join, relative } from 'node:path';
import { ROOT } from './catalogue.mjs';

const SOURCE = join(ROOT, 'docs/design/tokens.json');
const DART = join(ROOT, 'apps/client/lib/src/design/tokens.g.dart');
// The colour behind the first frame on Android, which is drawn before any Dart runs.
const ANDROID = join(ROOT, 'apps/client/android/app/src/main/res/values/colors.g.xml');
const GUIDE = join(ROOT, 'docs/design/README.md');

const tokens = () => JSON.parse(readFileSync(SOURCE, 'utf8'));
const stylesOf = (type) => Object.entries(type).filter(([, shape]) => shape.weight);
const sized = (name, shape, where) => shape.size ?? shape[where] ?? (() => { throw new Error(`tokens: ${name} has no size for ${where}`); })();

function dartTokens() {
  const { color, type, space, radius, size } = tokens();
  const styles = stylesOf(type);
  const sizes = Object.entries(size);
  const names = [...styles, ...sizes].map(([name]) => name);
  const density = (name, screen, hand) => [
    `  static const ${name} = Density._(`,
    ...styles.map(([style, shape]) => `    ${style}: ${sized(style, shape, screen)},`),
    ...sizes.map(([part, shape]) => `    ${part}: ${shape[hand]},`),
    '  );',
  ];
  return [
    '// Generated from docs/design/tokens.json by scripts/tokens.mjs. Do not edit.',
    '',
    "import 'dart:ui';",
    '',
    '/// Each colour has one job; docs/design/README.md says which.',
    'abstract final class AppColor {',
    ...Object.entries(color).map(([name, { value }]) => `  static const ${name} = Color(0xFF${value.slice(1)});`),
    '}',
    '',
    'abstract final class AppWeight {',
    ...styles.map(([style, shape]) => `  static const ${style} = FontWeight.w${shape.weight};`),
    '}',
    '',
    'abstract final class AppSpace {',
    ...Object.keys(space).map((value) => `  static const s${value} = ${value}.0;`),
    '}',
    '',
    'abstract final class AppRadius {',
    ...Object.entries(radius).map(([name, { value }]) => `  static const ${name} = ${value}.0;`),
    '}',
    '',
    `const appFontFamily = '${type.family}';`,
    `const appLineHeight = ${type.lineHeight};`,
    '',
    '/// The same components in two sizes: [touch] for phones and [desk] for Windows.',
    'final class Density {',
    '  const Density._({',
    ...names.map((name) => `    required this.${name},`),
    '  });',
    '',
    ...density('touch', 'phone', 'touch'),
    '',
    ...density('desk', 'desktop', 'desk'),
    '',
    ...names.map((name) => `  final double ${name};`),
    '}',
    '',
  ].join('\n');
}

const androidColours = () => [
  '<?xml version="1.0" encoding="utf-8"?>',
  '<!-- Generated from docs/design/tokens.json by scripts/tokens.mjs. Do not edit. -->',
  '<resources>',
  `    <color name="page">${tokens().color.page.value}</color>`,
  '</resources>',
  '',
].join('\n');

const table = (titles, rows) => [titles, titles.map(() => '---'), ...rows].map((cells) => `| ${cells.join(' | ')} |`.replaceAll('|  |', '| |')).join('\n');

const TABLES = {
  colour: ({ color }) => table(['Token', 'Value', 'For', 'Never for'], Object.entries(color).map(([name, shape]) => [`\`${name}\``, shape.value, shape.for, shape.never])),
  type: ({ type }) => table(['Token', 'Phone', 'Windows', 'Weight', 'For'], stylesOf(type).map(([name, shape]) => [`\`${name}\``, sized(name, shape, 'phone'), sized(name, shape, 'desktop'), shape.weight, shape.for])),
  space: ({ space }) => table(['Token', 'For'], Object.entries(space).map(([value, job]) => [`\`s${value}\``, job])),
  radius: ({ radius }) => table(['Token', 'Value', 'For'], Object.entries(radius).map(([name, shape]) => [`\`${name}\``, shape.value, shape.for])),
  size: ({ size }) => table(['Token', '`touch`', '`desk`', 'For'], Object.entries(size).map(([name, shape]) => [`\`${name}\``, shape.touch, shape.desk, shape.for])),
};

// The guide is written by hand, apart from the tables between its marks.
function guide() {
  const values = tokens();
  let text = readFileSync(GUIDE, 'utf8').replaceAll('\r', '');
  for (const [name, write] of Object.entries(TABLES)) {
    const marks = new RegExp(`(<!-- tokens:${name} -->)[\\s\\S]*?(<!-- /tokens:${name} -->)`);
    if (!marks.test(text)) throw new Error(`docs/design/README.md has lost the marks of the table "${name}"`);
    text = text.replace(marks, (_, open, close) => `${open}\n${write(values)}\n${close}`);
  }
  return text;
}

const FILES = [[DART, dartTokens], [ANDROID, androidColours], [GUIDE, guide]];

// The generated files that do not agree with the tokens, by their path in the repository.
export const staleTokenFiles = () =>
  FILES.filter(([file, write]) => !existsSync(file) || readFileSync(file, 'utf8').replaceAll('\r', '') !== write())
    .map(([file]) => relative(ROOT, file).replaceAll('\\', '/'));

if (process.argv[1]?.endsWith('tokens.mjs')) {
  for (const [file, write] of FILES) writeFileSync(file, write());
  console.log('tokens: the Dart and Android forms and the tables of the design guide are written');
}
