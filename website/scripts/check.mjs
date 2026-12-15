import assert from 'node:assert/strict';
import { readFile, readdir, stat } from 'node:fs/promises';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { content } from '../src/content.mjs';

const dist = fileURLToPath(new URL('../dist/', import.meta.url));
const files = await readdir(dist, { recursive: true, withFileTypes: true });
const htmlFiles = files.filter((entry) => entry.isFile() && entry.name.endsWith('.html'));
const pages = new Map();
for (const { parentPath, name } of htmlFiles) {
  const path = resolve(parentPath, name);
  pages.set(path, await readFile(path, 'utf8'));
}

assert.deepEqual(Object.keys(content.es.sections), Object.keys(content.en.sections));
for (const key of Object.keys(content.es.sections)) {
  assert.equal(content.es.sections[key][3].length, content.en.sections[key][3].length, key);
}

let alternates = 0;
let references = 0;
for (const [path, html] of pages) {
  assert.equal((html.match(/<h1>/g) ?? []).length, 1, path);
  assert.match(html, /name="robots" content="noindex, nofollow"/);
  assert.doesNotMatch(html, /<(script|form|iframe|object|embed)\b/i);
  assert.doesNotMatch(html, /(?:[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}|\bbc1[a-z0-9]{20,}|-----BEGIN [^-]+PRIVATE KEY-----|\/Users\/)/);
  assert.ok(html.includes('<main'), path);
  for (const [, tag, attribute, href] of html.matchAll(/<(\w+)\b[^<>]*?\b(srcset|src|href)="([^"]+)"/g)) {
    if (href.startsWith('https://') && tag === 'a' && attribute === 'href') {
      assert.match(path, /\/(soberania-digital|digital-sovereignty)\/[^/]+\/index\.html$/);
      continue;
    }
    assert.doesNotMatch(href, /^(?:[\w+.-]+:|\/)/, href);
    const [file, fragment] = href.split('#');
    const target = file ? resolve(dirname(path), file) : path;
    assert.ok(target.startsWith(dist) && (await stat(target)).isFile(), href);
    if (fragment) assert.ok(pages.get(target)?.includes(`id="${fragment}"`), href);
    references++;
  }
  const alt = html.match(/rel="alternate" hreflang="(en|es)" href="([^"]+)"/);
  if (!alt) {
    assert.equal(path, resolve(dist, 'index.html'));
    continue;
  }
  const other = resolve(dirname(path), alt[2]);
  const translated = pages.get(other);
  assert.ok(translated.includes(`<html lang="${alt[1]}">`), path);
  const back = translated.match(/rel="alternate" hreflang="(en|es)" href="([^"]+)"/);
  assert.equal(resolve(dirname(other), back[2]), path);
  assert.match(html, /class="skip" href="#main"/);
  assert.match(html, /id="main" tabindex="-1"/);
  alternates++;
}
assert.equal(alternates, 56);
const css = await readFile(resolve(dist, 'assets/site.css'), 'utf8');
assert.doesNotMatch(css, /@import|url\(/);
for (const rule of ['prefers-color-scheme: dark', 'max-width: 43rem', 'prefers-reduced-motion: reduce', ':focus-visible']) {
  assert.ok(css.includes(rule), rule);
}
const colorSchemes = [...css.matchAll(/:root\s*\{([^}]+)\}/g)];
function luminance(hex) {
  const rgb = hex.match(/\w{2}/g).map((part) => parseInt(part, 16) / 255);
  const linear = rgb.map((value) => value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4);
  return linear[0] * 0.2126 + linear[1] * 0.7152 + linear[2] * 0.0722;
}
for (const [, block] of colorSchemes) {
  const palette = Object.fromEntries([...block.matchAll(/--([\w-]+): #([0-9a-f]{3,6})/g)].map(([, key, hex]) => [
    key, luminance(hex.length === 3 ? [...hex].map((c) => c.repeat(2)).join('') : hex),
  ]));
  for (const [fg, bg] of [['fg', 'bg'], ['fg', 'surface'], ['fg', 'soft'], ['muted', 'bg'], ['muted', 'surface'], ['muted', 'soft'], ['accent', 'bg'], ['accent', 'surface'], ['accent', 'button-text'], ['amber', 'notice']]) {
    const pair = [palette[fg], palette[bg]];
    const contrast = (Math.max(...pair) + 0.05) / (Math.min(...pair) + 0.05);
    assert.ok(contrast >= 4.5, `${fg}/${bg} ${contrast.toFixed(2)}`);
  }
}
for (const locale of ['es', 'en']) {
  const knowledge = await readFile(resolve(dist, locale, 'llms-full.txt'), 'utf8');
  assert.equal(knowledge, await readFile(resolve(dist, locale, 'docs/AUTARKE_LLM_FULL.md'), 'utf8'));
  const index = await readFile(resolve(dist, locale, 'llms.txt'), 'utf8');
  for (const [, href] of index.matchAll(/\]\(([^)]+)\)/g)) assert.ok((await stat(resolve(dist, locale, href))).isFile());
}
console.log(`${pages.size} HTML pages, ${references} local references, ${alternates} reciprocal language links and 20 text contrast pairs passed.`);
