// Rules of the decision records that a search through the source can hold. `scripts/verify.mjs` calls `checkSource`.
//
// Each rule carries a line that breaks it. Every run first makes sure that the rule still catches that line, so a rule
// that stopped working is noticed.

import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT } from './catalogue.mjs';
import { staleTokenFiles } from './tokens.mjs';

const CLIENT = 'apps/client/lib/';
const GENERATED = /\.g\.dart$|\/l10n\/generated\//;
const NOT_PRODUCT = /\/(?:test|integration_test|build|\.dart_tool|ephemeral)\//;

const RULES = [
  {
    record: '0012',
    says: 'Arabic text belongs in lib/src/l10n/app_ar.arb',
    where: /^(?:apps|packages)\//,
    finds: /[\u0600-\u06FF]/,
    broken: "Text('حفظ')",
  },
  {
    record: '0012',
    says: 'lay out with start and end, not with left and right',
    where: /^apps\/client\/lib\//,
    finds: /\bEdgeInsets\.(?:only|fromLTRB)\b|\b(?:Alignment|FractionalOffset)\.\w*(?:Left|Right)\b|\bTextAlign\.(?:left|right)\b|\b(?:top|bottom)(?:Left|Right):|\b(?:Positioned|Border)\([^)]*\b(?:left|right):/,
    broken: 'padding: const EdgeInsets.only(left: 8)',
  },
  {
    record: '0012',
    says: 'only the ValueWriter of packages/rules formats a number or a date',
    where: /^(?:apps\/client\/lib|packages\/data\/lib)\//,
    except: ['apps/client/lib/src/design/writing.dart'],
    finds: /\b(?:NumberFormat|DateFormat)\b|\.toStringAs(?:Fixed|Precision)\b|\.format(?:Decimal|ShortDate|MediumDate|FullDate|TimeOfDay|Hour|Year)\(/,
    broken: "NumberFormat('#,##0').format(total)",
  },
  {
    record: '0013',
    says: 'a colour or a text style comes from lib/src/design/, not from a screen',
    where: /^apps\/client\/lib\/(?!src\/design\/)/,
    finds: /\bColor(?:\.\w+)?\(|\bColors\.|\bfontSize:|\bTextStyle\(|\bFontWeight\./,
    broken: 'color: Color(0xFF1E4196)',
  },
  {
    record: '0013',
    says: 'a short message is shown by showMessage of lib/src/design/values.dart, which replaces the one before it',
    where: /^apps\/client\/lib\//,
    except: ['apps/client/lib/src/design/values.dart'],
    finds: /\bshowSnackBar\(/,
    broken: 'messenger.showSnackBar(SnackBar(content: Text(saved)));',
  },
  {
    record: '0006, 0010',
    says: 'only openEncryptedDatabase opens a database file',
    where: /^(?:apps|packages)\//,
    except: ['packages/sync/lib/src/encrypted_database.dart'],
    finds: /\bsqlite3\.open\w*\(|\bNativeDatabase(?:\.(?!opened\b)\w+)?\(|\bdriftDatabase\(/,
    broken: 'final db = sqlite3.open(path);',
  },
  {
    record: '0007',
    says: 'no floating point in the business rules',
    where: /^packages\/rules\/lib\//,
    withoutStrings: true,
    finds: /\b(?:double|num)\b|\.toDouble\(|\b\d+\.\d|[\w)\]]\s*(?<![/~])\/(?!\/)=?\s*[\w(]/,
    broken: 'final half = minor / 2;',
  },
  {
    record: '0003',
    says: 'the business rules know nothing of the interface toolkit or the device',
    where: /^packages\/rules\/lib\//,
    finds: /\bpackage:(?:flutter|material_ui|cupertino_ui)\b|'dart:(?:ui|io)'/,
    broken: "import 'package:flutter/widgets.dart';",
  },
  {
    record: '0010',
    says: 'the server knows nothing of what an operation means',
    where: /^apps\/server\/(?:lib|bin)\//,
    finds: /\bpackage:mahalli_(?:data|rules)\b/,
    broken: "import 'package:mahalli_rules/mahalli_rules.dart';",
  },
  {
    record: '0011',
    says: 'a device writes no log, so no PIN and no token can end up in one',
    where: /^(?:apps\/client\/lib|packages\/\w+\/lib)\//,
    finds: /\b(?:print|debugPrint|log)\(|\bstd(?:out|err)\b/,
    broken: "debugPrint('signing in with $pin');",
  },
  {
    record: '0011',
    says: 'no token, PIN or request body in the log of the server',
    where: /^apps\/server\/(?:lib|bin)\//,
    finds: /\b(?:print|_?log|write(?:ln)?)\([^;]*\b(?:token|pin|authorization|body|headers)\b/i,
    broken: "log('refused $token');",
  },
];

function dartFiles(dir) {
  if (!existsSync(join(ROOT, dir))) return [];
  return readdirSync(join(ROOT, dir)).flatMap((name) => {
    const path = `${dir}/${name}`;
    if (NOT_PRODUCT.test(`/${path}/`)) return [];
    if (statSync(join(ROOT, path)).isDirectory()) return dartFiles(path);
    return name.endsWith('.dart') && !GENERATED.test(path) ? [path] : [];
  });
}

const STRING = /'(?:[^'\\\n]|\\.)*'|"(?:[^"\\\n]|\\.)*"/g;

/** The line without its comment, and without what stands in strings when a rule asks for that. */
function code(line, withoutStrings) {
  const strings = [];
  const held = line.replace(STRING, (text) => `\u0000${strings.push(text) - 1}\u0000`);
  const bare = held.replace(/\/\/.*$/, '');
  return bare.replace(/\u0000(\d+)\u0000/g, (_, i) => (withoutStrings ? "''" : strings[i]));
}

/** What the source breaks, one line of text for each. */
export function checkSource() {
  const problems = [];
  for (const rule of RULES) {
    if (!rule.finds.test(code(rule.broken, rule.withoutStrings))) problems.push(`scripts/source-rules.mjs: the rule "${rule.says}" no longer catches: ${rule.broken}`);
  }
  for (const file of ['apps', 'packages'].flatMap(dartFiles)) {
    const rules = RULES.filter((rule) => rule.where.test(file) && !rule.except?.includes(file));
    readFileSync(join(ROOT, file), 'utf8').split(/\r?\n/).forEach((line, i) => {
      for (const rule of rules) {
        if (rule.finds.test(code(line, rule.withoutStrings))) problems.push(`${file}:${i + 1}: ${rule.says} (decision ${rule.record})`);
      }
    });
  }

  for (const file of staleTokenFiles()) problems.push(`${file} does not agree with docs/design/tokens.json; run: node scripts/tokens.mjs`);

  const read = (file) => readFileSync(join(ROOT, file), 'utf8');

  // The oldest systems the client runs on stand once each, in the files that build it.
  const oldest = {
    'apps/client/android/app/build.gradle.kts': ['Android 7.0 (minSdk = 24)', /\bminSdk\s*=\s*(.*)/g, '24'],
    'apps/client/windows/runner/runner.exe.manifest': ['Windows 10', /<supportedOS Id="([^"]*)"/g, '{8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a}'],
  };
  for (const [file, [system, finds, wanted]] of Object.entries(oldest)) {
    const found = [...read(file).matchAll(finds)].map((match) => match[1].trim());
    if (found.join() !== wanted) problems.push(`${file}: the oldest system is ${system} and stands once (decision 0003); found: ${found.join(', ') || 'nothing'}`);
  }

  // The product's name stands in three places that cannot read each other.
  const name = JSON.parse(read(`${CLIENT}src/l10n/app_ar.arb`)).appName;
  const others = {
    'apps/client/android/app/src/main/res/values/strings.xml': (text) => /<string name="app_name">([^<]*)</.exec(text)?.[1],
    'apps/client/windows/runner/main.cpp': (text) =>
      /window\.Create\(L"([^"]*)"/.exec(text)?.[1].replace(/\\u([0-9a-f]{4})/gi, (_, hex) => String.fromCharCode(parseInt(hex, 16))),
  };
  for (const [file, find] of Object.entries(others)) {
    if (find(read(file)) !== name) problems.push(`${file}: the product's name differs from "appName" in ${CLIENT}src/l10n/app_ar.arb`);
  }
  return problems;
}
