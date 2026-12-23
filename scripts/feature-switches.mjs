// Every feature has one place: the core, one switch, or "later" (decision 0015).

import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const FILE = 'docs/product/feature-switches.json';

/** Problems in the placement of features, given the parsed file and the features of the catalogue. */
export function placementProblems({ switches, core, later }, features) {
  const problems = [];
  const places = new Map();
  const place = (id, where) => places.set(id, [...(places.get(id) ?? []), where]);
  for (const id of core) place(id, 'core');
  for (const id of later) place(id, 'later');
  for (const [key, group] of Object.entries(switches)) {
    if (!/^[a-z]+(_[a-z]+)*$/.test(key)) problems.push(`${FILE}: the key "${key}" is not lower case with underscores`);
    if (!group.name) problems.push(`${FILE}: "${key}" has no Arabic name`);
    for (const id of group.features) place(id, key);
    for (const other of group.needs) {
      if (!switches[other]) problems.push(`${FILE}: "${key}" needs "${other}", which is no switch`);
      else if (switches[other].needs.length) problems.push(`${FILE}: "${key}" needs "${other}", which needs another switch itself; decision 0015 has one level`);
      else if (switches[other].release > group.release) problems.push(`${FILE}: "${key}" needs "${other}", which comes in a later release`);
    }
  }
  const known = new Map(features.map((feature) => [feature.id, feature]));
  for (const { id, phase } of features) {
    const where = places.get(id) ?? [];
    if (!where.length) problems.push(`${FILE}: ${id} has no place; put it in the core or in a switch`);
    if (where.length > 1) problems.push(`${FILE}: ${id} has more than one place: ${where.join(', ')}`);
    if (where.includes('later') && phase !== 3) problems.push(`${FILE}: ${id} is under "later" but belongs to release ${phase}`);
    for (const key of where) {
      if (switches[key] && phase < switches[key].release) problems.push(`${FILE}: ${id} belongs to release ${phase}, but its switch "${key}" comes in release ${switches[key].release}`);
    }
  }
  for (const id of places.keys()) if (!known.has(id)) problems.push(`${FILE}: ${id} is not in the catalogue`);
  return problems;
}

export function switchProblems(root, features) {
  const file = join(root, FILE);
  if (!existsSync(file)) return [`${FILE} is missing (decision 0015)`];
  return placementProblems(JSON.parse(readFileSync(file, 'utf8')), features);
}
