import assert from 'node:assert/strict';
import { readFile, readdir, stat } from 'node:fs/promises';
import { createHash } from 'node:crypto';
import { resolve, dirname, relative, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { content } from '../src/content.mjs';
import { primarySections, hierarchy } from '../src/navigation.mjs';

const dist = fileURLToPath(new URL('../dist/', import.meta.url));
const indexable = process.env.VERCEL_ENV === 'production';
const robots = indexable ? 'index, follow' : 'noindex, nofollow';
const publicUrl = path => 'https://autarkeproject.org/' + (path === resolve(dist, 'index.html') ? '' : relative(dist, path).split(sep).join('/'));
const fromPublicUrl = href => {
  const url = new URL(href);
  assert.equal(url.origin, 'https://autarkeproject.org');
  assert.equal(url.search + url.hash, '');
  return resolve(dist, url.pathname === '/' ? 'index.html' : url.pathname.slice(1));
};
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
  assert.equal((html.match(/<meta name="robots"[^>]*>/g) ?? []).length, 1, path);
  assert.ok(html.includes(`<meta name="robots" content="${robots}">`), path);
  const canonical = [...html.matchAll(/rel="canonical" href="([^"]+)"/g)];
  if (indexable) {
    assert.equal(canonical.length, 1, path);
    assert.equal(canonical[0][1], publicUrl(path), path);
  } else {
    assert.equal(canonical.length, 0, path);
  }
  assert.doesNotMatch(html, /<(script|form|iframe|object|embed)\b/i);
  const addressPattern = /\b(?:bc1|sp1)[a-z0-9]{20,}\b/g;
  const isDonationPage = ['es/donaciones/index.html', 'en/donations/index.html'].some(route => path === resolve(dist, route));
  const signedAddresses = isDonationPage
    ? (await readFile(new URL('../donations/donations.txt', import.meta.url), 'utf8')).match(addressPattern)
    : [];
  assert.deepEqual(html.match(addressPattern) ?? [], signedAddresses, path);
  assert.doesNotMatch(html.replaceAll('alejandro.lara@almadomum.com', '').replaceAll('contact@autarkeproject.org', '').replaceAll('user@example.com', ''), /(?:[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}|-----BEGIN [^-]+PRIVATE KEY-----|\/Users\/)/);
  assert.ok(html.includes('<main'), path);
  for (const [, tag, attribute, href] of html.matchAll(/<(\w+)\b[^<>]*?\b(srcset|src|href)="([^"]+)"/g)) {
    if (tag === 'a' && attribute === 'href' && href === 'mailto:alejandro.lara@almadomum.com') continue;
    if (tag === 'a' && attribute === 'href' && href === 'mailto:contact@autarkeproject.org') {
      assert.ok(['es/nosotros/index.html', 'en/about/index.html'].some(route => path === resolve(dist, route)), path);
      continue;
    }
    if (indexable && tag === 'link' && attribute === 'href' && href.startsWith('https://autarkeproject.org/')) {
      assert.ok(pages.has(fromPublicUrl(href)), href);
      continue;
    }
    if (href === 'https://github.com/autarke-project' && tag === 'a' && attribute === 'href') {
      assert.ok(['es/desarrollo/index.html', 'en/development-hub/index.html'].some(route => path === resolve(dist, route)), path);
      continue;
    }
    if (href.startsWith('https://') && tag === 'a' && attribute === 'href') {
      assert.match(path, /\/(?:(?:soberania-digital|digital-sovereignty|knowledge|protocolo|protocol)\/[^/]+|virgil)\/index\.html$/);
      continue;
    }
    assert.doesNotMatch(href, /^(?:[\w+.-]+:|\/)/, href);
    const [file, fragment] = href.split('#');
    const target = file ? resolve(dirname(path), file) : path;
    assert.ok(target.startsWith(dist) && (await stat(target)).isFile(), href);
    if (fragment) assert.ok(pages.get(target)?.includes(`id="${fragment}"`), href);
    references++;
  }
  const language = html.match(/<html lang="(es|en)"/)?.[1];
  assert.ok(language, path);
  const translations = [...html.matchAll(/rel="alternate" hreflang="(en|es|x-default)" href="([^"]+)"/g)];
  if (path === resolve(dist, 'index.html')) {
    if (indexable) {
      assert.deepEqual(Object.fromEntries(translations.map(([, lang, url]) => [lang, url])), {
        es: publicUrl(resolve(dist, 'es/index.html')),
        en: publicUrl(resolve(dist, 'en/index.html')),
        'x-default': publicUrl(path)
      });
    } else assert.equal(translations.length, 0);
    continue;
  }
  const alt = translations.find(([, lang]) => lang === (language === 'es' ? 'en' : 'es'));
  assert.ok(alt, path);
  const other = indexable ? fromPublicUrl(alt[2]) : resolve(dirname(path), alt[2]);
  const translated = pages.get(other);
  assert.ok(translated.includes(`<html lang="${alt[1]}">`), path);
  const back = [...translated.matchAll(/rel="alternate" hreflang="(en|es)" href="([^"]+)"/g)].find(([, lang]) => lang === language);
  assert.ok(back, other);
  assert.equal(indexable ? fromPublicUrl(back[2]) : resolve(dirname(other), back[2]), path);
  if (indexable) {
    assert.equal(translations.find(([, lang]) => lang === language)?.[2], publicUrl(path), path);
    const isHome = ['es/index.html', 'en/index.html'].some(file => path === resolve(dist, file));
    assert.equal(translations.length, isHome ? 3 : 2, path);
    if (isHome) assert.equal(translations.find(([, lang]) => lang === 'x-default')?.[2], publicUrl(resolve(dist, 'index.html')));
  } else assert.equal(translations.length, 1, path);
  assert.match(html, /class="skip" href="#main"/);
  assert.match(html, /id="main" tabindex="-1"/);
  assert.doesNotMatch(html, /class="wrap quick-links"/);
  const nav = html.match(/<nav class="desktop-nav"[^>]*>(.*?)<\/nav>/s)?.[1];
  assert.ok(nav, path);
  const destinations = [...nav.matchAll(/<a href="([^"]+)"[^>]*>/g)].map(([, href]) => resolve(dirname(path), href));
  assert.deepEqual(destinations, primarySections.map(key => resolve(dist, language, content[language].sections[key][0], 'index.html')), path);
  const mobile = html.match(/<details class="mobile-nav"><summary>.*?<\/summary><nav[^>]*>(.*?)<\/nav><\/details>/s)?.[1];
  assert.equal(mobile, nav, path);
  const isHome = path === resolve(dist, language, 'index.html');
  assert.equal(html.includes('class="wrap breadcrumbs"'), !isHome, path);
  if (!isHome) {
    const slug = relative(resolve(dist, language), path).split(sep)[0];
    const key = Object.keys(content[language].sections).find(key => content[language].sections[key][0] === slug);
    assert.ok(key && Object.hasOwn(hierarchy, key), path);
    const active = hierarchy[key][0] ?? key;
    assert.equal((nav.match(/aria-current=/g) ?? []).length, 1, path);
    const activeHref = nav.match(/<a href="([^"]+)" aria-current="(?:page|true)">/)[1];
    assert.equal(resolve(dirname(path), activeHref), resolve(dist, language, content[language].sections[active][0], 'index.html'), path);
    const crumb = html.match(/<nav class="wrap breadcrumbs"[^>]*>(.*?)<\/nav>/s)?.[1];
    assert.ok(crumb?.includes('aria-current="page"'), path);
    for (const ancestor of hierarchy[key]) assert.ok([...crumb.matchAll(/href="([^"]+)"/g)].some(([, href]) => resolve(dirname(path), href) === resolve(dist, language, content[language].sections[ancestor][0], 'index.html')), path);
  } else assert.doesNotMatch(nav, /aria-current=/);
  assert.match(html, /class="footer-nav"/);
  alternates++;
}
assert.equal(alternates, pages.size - 1);
for (const [locale, routes] of Object.entries({ es: ['kleis','cockroach','houndog','diario','hoja-de-ruta','biblioteca','desarrollo','nosotros'], en: ['kleis','cockroach','houndog','development','roadmap','library','development-hub','about'] })) {
  for (const route of routes) assert.ok(pages.has(resolve(dist, locale, route, 'index.html')), `${locale}/${route}`);
  const home = pages.get(resolve(dist, locale, 'index.html'));
  for (const route of routes) assert.ok(home.includes(`href="${route}/index.html"`), `${locale} home: ${route}`);
  const projects = pages.get(resolve(dist, locale, content[locale].sections.applications[0], 'index.html'));
  for (const key of ['kleis', 'cockroach', 'houndog']) {
    const original = await readFile(new URL(`../brand/projects/${key}.svg`, import.meta.url));
    assert.deepEqual(await readFile(resolve(dist, 'assets/projects', `${key}.svg`)), original, key);
    assert.ok(home.includes(`class="project-icon project-icon-card" src="../assets/projects/${key}.svg" alt=""`), key);
    assert.ok(projects.includes(`class="project-icon project-icon-card" src="../../assets/projects/${key}.svg" alt=""`), key);
    const project = pages.get(resolve(dist, locale, key, 'index.html'));
    assert.match(project, /class="project-state"/);
    assert.ok(project.includes(`class="project-icon project-icon-detail" src="../../assets/projects/${key}.svg" alt=""`), key);
    assert.match(project, /id="how-it-works"/);
    assert.match(project, /class="project-related"/);
  }
  const about = pages.get(resolve(dist, locale, content[locale].sections.about[0], 'index.html'));
  assert.match(about, /id="systems"/);
  assert.match(about, /Autarké Systems/);
}

if (indexable) {
  const sitemap = await readFile(resolve(dist, 'sitemap.xml'), 'utf8');
  assert.match(sitemap, /<urlset xmlns="http:\/\/www.sitemaps.org\/schemas\/sitemap\/0.9">/);
  const urls = [...sitemap.matchAll(/<loc>([^<]+)<\/loc>/g)].map(([, url]) => url);
  assert.deepEqual(urls.sort(), [...pages.keys()].map(publicUrl).sort());
  assert.equal(await readFile(resolve(dist, 'robots.txt'), 'utf8'),
    'User-agent: *\nAllow: /\nSitemap: https://autarkeproject.org/sitemap.xml\n');
} else {
  for (const name of ['sitemap.xml', 'robots.txt']) await assert.rejects(stat(resolve(dist, name)), { code: 'ENOENT' });
}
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
  for (const [fg, bg] of [['fg', 'bg'], ['fg', 'surface'], ['fg', 'paper'], ['fg', 'soft'], ['muted', 'bg'], ['muted', 'surface'], ['muted', 'paper'], ['muted', 'soft'], ['accent', 'bg'], ['accent', 'surface'], ['accent', 'paper'], ['accent', 'soft'], ['accent', 'button-text'], ['amber', 'notice'], ['amber', 'surface'], ['amber', 'paper'], ['amber', 'soft']]) {
    const pair = [palette[fg], palette[bg]];
    const contrast = (Math.max(...pair) + 0.05) / (Math.min(...pair) + 0.05);
    assert.ok(contrast >= 4.5, `${fg}/${bg} ${contrast.toFixed(2)}`);
  }
}
const lightPalette = Object.fromEntries([...colorSchemes[0][1].matchAll(/--([\w-]+): #([0-9a-f]{6})/g)].map(([, key, hex]) => [key, luminance(hex)]));
for (const fg of ['hero-fg', 'hero-muted']) {
  const pair = [lightPalette[fg], lightPalette['hero-bg']];
  assert.ok((Math.max(...pair) + .05) / (Math.min(...pair) + .05) >= 4.5, `${fg}/hero-bg`);
}
const knowledgeSources = {};
for (const locale of ['es', 'en']) {
  const docs = resolve(dist, locale, 'docs');
  const knowledge = await readFile(resolve(dist, locale, 'llms-full.txt'), 'utf8');
  assert.equal(knowledge, await readFile(resolve(docs, 'AUTARKE_LLM_FULL.md'), 'utf8'));
  const readyName = `VIRGIL_READY_TO_USE_${locale.toUpperCase()}.md`;
  const ready = await readFile(resolve(docs, readyName), 'utf8');
  const candidate = await readFile(new URL(`../virgil/${locale}/VIRGIL_PROMPT_CANDIDATE.md`, import.meta.url), 'utf8');
  assert.ok(ready.endsWith(knowledge), readyName);
  const releaseName = 'VIRGIL_PROMPT_1.1.0.md';
  const release = await readFile(resolve(docs, releaseName), 'utf8');
  const body = '**You are a guide, not a custodian.**';
  assert.ok(candidate.includes(body) && release.includes(body));
  assert.equal(release.slice(release.indexOf(body)), candidate.slice(candidate.indexOf(body)));
  assert.match(release, /^# Virgil · 1\.1\.0 experimental/);
  assert.ok(ready.includes(release.trim()), readyName);
  assert.equal(await readFile(resolve(docs, releaseName + '.sha256'), 'utf8'),
    `${createHash('sha256').update(release).digest('hex')}  ${releaseName}\n`);
  assert.match(candidate, /1\.1\.0-rc\.1/);
  assert.match(candidate, /You are a guide, not a custodian\./);
  assert.equal(candidate, await readFile(resolve(docs, 'VIRGIL_PROMPT_CANDIDATE.md'), 'utf8'));
  assert.equal(await readFile(resolve(docs, readyName + '.sha256'), 'utf8'),
    `${createHash('sha256').update(ready).digest('hex')}  ${readyName}\n`);
  const index = await readFile(resolve(dist, locale, 'llms.txt'), 'utf8');
  for (const [, href] of index.matchAll(/\]\(([^)]+)\)/g)) assert.ok((await stat(resolve(dist, locale, href))).isFile());
  const source = fileURLToPath(new URL(`../knowledge/${locale}/`, import.meta.url));
  knowledgeSources[locale] = new Map();
  for (const name of (await readdir(source)).filter((entry) => entry.endsWith('.md')).sort()) {
    const body = await readFile(resolve(source, name), 'utf8');
    assert.match(body, /SPDX-License-Identifier: CC-BY-SA-4.0/);
    assert.equal(body, await readFile(resolve(docs, name), 'utf8'));
    assert.ok(knowledge.includes(`\`${name}\``));
    const anchors = [...body.matchAll(/ \{#([a-z0-9-]+)\}$/gm)].map((match) => match[1]);
    assert.equal(new Set(anchors).size, anchors.length, name);
    knowledgeSources[locale].set(name, anchors);
  }
  assert.equal(knowledgeSources[locale].size, 14);
  assert.equal(knowledgeSources[locale].get('RECOVERY_GUIDE.md').filter((id) => /^r\d+$/.test(id)).length, 17);
  assert.equal(knowledgeSources[locale].get('INCIDENT_RESPONSE.md').filter((id) => /^i\d+$/.test(id)).length, 12);
  const zip = await readFile(resolve(docs, 'AUTARKE_KNOWLEDGE_KIT.zip'));
  const digest = await readFile(resolve(docs, 'AUTARKE_KNOWLEDGE_KIT.zip.sha256'), 'utf8');
  assert.equal(digest, `${createHash('sha256').update(zip).digest('hex')}  AUTARKE_KNOWLEDGE_KIT.zip\n`);
}
assert.deepEqual(knowledgeSources.es, knowledgeSources.en);
const evaluation = JSON.parse(await readFile(new URL('../knowledge/evaluation/cases.json', import.meta.url), 'utf8'));
assert.equal(evaluation.cases.length, 140);
assert.equal(new Set(evaluation.cases.map(({ id }) => id)).size, evaluation.cases.length);
for (const item of evaluation.cases) {
  assert.ok(item.query && item.expected && item.context?.profile);
  for (const field of ['references', 'pass_criteria', 'critical_failure', 'do_not_request']) {
    assert.ok(item[field].length > 0, `${item.id} ${field}`);
  }
  for (const reference of item.references) {
    const [file, anchor] = reference.split('#');
    assert.ok(knowledgeSources[item.locale].get(file)?.includes(anchor), `${item.id} ${reference}`);
  }
}
const education = {};
for (const [locale, slug] of [['es', 'soberania-digital'], ['en', 'digital-sovereignty']]) {
  const sources = fileURLToPath(new URL(`../sovereignty/${locale}/`, import.meta.url));
  const names = (await readdir(sources)).filter((name) => name.endsWith('.md')).sort();
  const chapters = names.filter((name) => /^[a-e]\d{2}-/.test(name));
  assert.equal(chapters.length, 35, locale);
  education[locale] = new Map();
  for (const name of names) {
    const body = await readFile(resolve(sources, name), 'utf8');
    assert.match(body, /SPDX-License-Identifier: CC-BY-SA-4.0/);
    assert.equal(body, await readFile(resolve(dist, locale, 'education', name), 'utf8'));
    const stem = name === 'index.md' ? '' : name.slice(0, -3);
    const html = pages.get(resolve(dist, locale, slug, stem, 'index.html'));
    assert.match(html, /name="description" content="[^"]+"/);
    assert.match(html, new RegExp(`<html lang="${locale}">`));
    const structure = [...body.matchAll(/ \{#([a-z-]+)\}$/gm)].map((match) => match[1]);
    const links = [...body.matchAll(/\]\(([a-z0-9-]+\.md)\)/g)].map((match) => match[1]);
    const refs = [...body.matchAll(/\]\((https:\/\/[^)]+)\)/g)].map((match) => match[1]);
    education[locale].set(name, { structure, links: name === 'glossary.md' ? links.sort() : links, refs });
    if (chapters.includes(name)) {
      for (const id of ['objectives', 'concepts', 'exercise', 'limits', 'faq', 'references', 'related']) {
        assert.ok(structure.includes(id), `${name}#${id}`);
      }
      assert.match(html, /class="chapter-nav"/);
      assert.ok(refs.length > 0);
    }
  }
  const archive = 'AUTARKE_SOVEREIGNTY_LIBRARY.zip';
  const zip = await readFile(resolve(dist, locale, 'education', archive));
  const checksum = await readFile(resolve(dist, locale, 'education', archive + '.sha256'), 'utf8');
  assert.equal(checksum, `${createHash('sha256').update(zip).digest('hex')}  ${archive}\n`);
  assert.equal(await readFile(resolve(dist, locale, 'education/LICENSE.txt'), 'utf8'),
    await readFile(new URL('../sovereignty/LICENSE.txt', import.meta.url), 'utf8'));
}
assert.deepEqual(education.es, education.en);
const protocol = {};
for (const locale of ['es', 'en']) {
  const technical = resolve(dist, locale, 'technical');
  const files = (await readdir(technical)).filter((name) => name.endsWith('.md')).sort();
  assert.equal(files.length, 10);
  protocol[locale] = new Map();
  for (const file of files) {
    const body = await readFile(resolve(technical, file), 'utf8');
    assert.match(body, /SPDX-License-Identifier: CC-BY-SA-4.0/);
    const anchors = [...body.matchAll(/ \{#([a-z0-9-]+)\}$/gm)].map((match) => match[1]);
    assert.equal(new Set(anchors).size, anchors.length);
    protocol[locale].set(file, anchors);
  }
  for (const id of ['p-01', 'p-02', 'p-03', 'p-04']) {
    assert.ok(protocol[locale].get('specification.md').includes(id));
  }
  const archive = 'AUTARKE_PROTOCOL_KIT.zip';
  const zip = await readFile(resolve(technical, archive));
  const digest = await readFile(resolve(technical, archive + '.sha256'), 'utf8');
  assert.equal(digest, `${createHash('sha256').update(zip).digest('hex')}  ${archive}\n`);
}
assert.deepEqual(protocol.es, protocol.en);
console.log(`${pages.size} HTML pages, ${references} local references, ${alternates} reciprocal language links, 36 text contrast pairs and four-section navigation passed.`);
