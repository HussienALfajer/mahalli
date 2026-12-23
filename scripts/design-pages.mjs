// Every component of the design system has a page that agrees with the code (decision 0014). The repository check calls it.

import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT } from './catalogue.mjs';

const DESIGN = 'apps/client/lib/src/design';
const PAGES = 'docs/design/components';
const PICTURES = 'apps/client/test/approved/components';
const SECTIONS = ['When to use it', 'When not to', 'Properties', 'States', 'Words', 'How it is checked'];
// It hands the number format down and shows nothing.
const NOT_A_COMPONENT = new Set(['Writing']);

const read = (file) => readFileSync(join(ROOT, file), 'utf8').replaceAll('\r', '');
const filesIn = (folder, ending) => (existsSync(join(ROOT, folder)) ? readdirSync(join(ROOT, folder)).filter((name) => name.endsWith(ending)) : []);
const ticked = (text) => new Set([...text.matchAll(/`([^`\n]+)`/g)].map((match) => match[1]));

/** The components in a source file: name and properties. A function counts when it puts something on the screen. */
export function componentsIn(source) {
  const classes = [...source.matchAll(/^(?:final |abstract |base )*class ([A-Z]\w*) extends (\w*)Widget\b[^{]*\{([\s\S]*?)^\}/gm)].map(([, name, , body]) => ({
    name,
    properties: [...new Set([...body.matchAll(new RegExp(`^  const ${name}(?:\\.\\w+)?\\(([\\s\\S]*?)\\)(?:;| :)`, 'gm'))].flatMap((made) => [...made[1].matchAll(/\bthis\.(\w+)/g)].map((match) => match[1])))],
  }));
  const functions = [...source.matchAll(/^[\w<>?]+ ([a-z]\w*)\((?:BuildContext|ScaffoldMessengerState) /gm)].map(([, name]) => ({ name, properties: [] }));
  return [...classes, ...functions].filter(({ name }) => !NOT_A_COMPONENT.has(name));
}

/** What is missing or left over, one line of text for each. */
export function designPageProblems() {
  const problems = [];
  const pages = filesIn(PAGES, '.md').map((name) => {
    const text = read(`${PAGES}/${name}`);
    return { file: `${PAGES}/${name}`, name, text, code: ticked(/^Code: .*$/m.exec(text)?.[0] ?? ''), words: ticked(text) };
  });
  if (!pages.length) return [`${PAGES}: no pages found`];

  for (const file of filesIn(DESIGN, '.dart')) {
    for (const { name, properties } of componentsIn(read(`${DESIGN}/${file}`))) {
      const [page, ...more] = pages.filter(({ code }) => code.has(name));
      if (!page) problems.push(`${DESIGN}/${file}: ${name} has no page; name it in the line "Code:" of a page in ${PAGES}`);
      if (more.length) problems.push(`${more[0].file}: ${name} already has the page ${page.name}`);
      const missing = page ? properties.filter((property) => !page.words.has(property)) : [];
      if (missing.length) problems.push(`${page.file}: does not explain ${missing.join(', ')} of ${name}`);
    }
  }

  const client = readdirSync(join(ROOT, 'apps/client/lib'), { recursive: true })
    .map((path) => String(path).replaceAll('\\', '/'))
    .filter((path) => path.endsWith('.dart'))
    .map((path) => read(`apps/client/lib/${path}`))
    .join('\n');
  const guide = read('docs/design/README.md');
  for (const { file, name, text, code } of pages) {
    for (const section of SECTIONS) if (!text.includes(`\n## ${section}\n`)) problems.push(`${file}: the section "${section}" is missing`);
    if (!/^!\[/m.test(text)) problems.push(`${file}: has no picture`);
    if (!guide.includes(`(components/${name})`)) problems.push(`docs/design/README.md: does not list ${name}`);
    for (const word of code) if (/^\w+$/.test(word) && !new RegExp(`\\b${word}\\b`).test(client)) problems.push(`${file}: ${word} is not in the client any more`);
  }
  for (const picture of filesIn(PICTURES, '.png')) {
    if (!pages.some(({ text }) => text.includes(`components/${picture})`))) problems.push(`${PICTURES}/${picture}: no page shows it`);
  }
  return problems;
}
