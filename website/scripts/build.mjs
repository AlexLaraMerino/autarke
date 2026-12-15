import { mkdir, readFile, readdir, rm, writeFile } from 'node:fs/promises';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { content } from '../src/content.mjs';
import MarkdownIt from 'markdown-it';

const root = fileURLToPath(new URL('../', import.meta.url));
const dist = resolve(root, 'dist');
const languages = { es: 'Español', en: 'English' };
const mainSections = ['manifesto', 'sovereignty', 'applications', 'knowledge', 'protocol', 'donations'];
const markdown = new MarkdownIt({ html: false });
const protocolSlugs = {
  es: ['descripcion', 'arquitectura', 'especificaciones', 'seguridad', 'modelo-de-amenazas', 'riesgos', 'pruebas', 'hoja-de-ruta'],
  en: ['overview', 'architecture', 'specifications', 'security', 'threat-model', 'risks', 'tests', 'roadmap'],
};
const escape = (value) => value.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

const labels = {
  es: { guideStatus: 'Borrador W1 · v0.1.0', sectionIndex: 'En esta página', prompt: 'Prompt de Virgil (.md)', kit: 'Documentación consolidada (.md)', knowledgeKit: 'Kit por idioma (.zip)', source: 'Descargar fuente Markdown', other: 'Idioma', footer: 'Documentación', next: 'Explorar las aplicaciones', project: 'Estado del proyecto' },
  en: { guideStatus: 'W1 draft · v0.1.0', sectionIndex: 'On this page', prompt: 'Virgil prompt (.md)', kit: 'Consolidated documentation (.md)', knowledgeKit: 'Language kit (.zip)', source: 'Download Markdown source', other: 'Language', footer: 'Documentation', next: 'Explore the applications', project: 'Project status' },
};

function page(locale, key, guide) {
  const section = content[locale].sections[key];
  if (!section) return `${locale}/index.html`;
  const subsection = key === 'protocol' ? protocolSlugs[locale][guide] : guide?.replace(/\.md$/, '').toLowerCase();
  return [locale, section[0], subsection, 'index.html'].filter(Boolean).join('/');
}

function link(from, to) {
  return relative(dirname(from), to) || 'index.html';
}

function render(locale, current, from, title, lead, main, guide) {
  const other = locale === 'es' ? 'en' : 'es';
  const t = content[locale];
  const l = labels[locale];
  const sectionLink = (key) => link(from, page(locale, key));
  const wordmark = `<a class="wordmark" href="${sectionLink('home')}"><picture>
        <source media="(prefers-color-scheme: dark)" srcset="${link(from, 'assets/logo-horizontal-light.png')}">
        <img src="${link(from, 'assets/logo-horizontal-dark.png')}" alt="Autarké" width="1180" height="380">
      </picture></a>`;
  const nav = mainSections.map((key) => `<a href="${sectionLink(key)}"${current === key ? ' aria-current="true"' : ''}>${key === 'manifesto' ? (locale === 'es' ? 'Proyecto' : 'Project') : t.sections[key][1]}</a>`).join('');
  const quickLinks = [
    ['virgil', undefined, 'Virgil'],
    ['protocol', 3, locale === 'es' ? 'Seguridad' : 'Security'],
    ['protocol', 5, locale === 'es' ? 'Riesgos' : 'Risks'],
    ['recovery', undefined, t.sections.recovery[1]],
  ].map(([key, sub, label]) => `<a href="${link(from, page(locale, key, sub))}">${label}</a>`).join('');
  const altUrl = link(from, page(other, current, guide));
  return `<!doctype html>
<html lang="${locale}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="robots" content="noindex, nofollow">
  <meta name="description" content="${escape(lead)}">
  <meta name="color-scheme" content="light dark">
  <title>${escape(title)}${title === 'Autarké' ? '' : ' · Autarké'}</title>
  <link rel="icon" href="${link(from, 'assets/favicon.png')}">
  <link rel="stylesheet" href="${link(from, 'assets/site.css')}">
  <link rel="alternate" hreflang="${other}" href="${altUrl}">
</head>
<body>
  <a class="skip" href="#main">${t.skip}</a>
  <header class="site-header">
    <div class="wrap header-inner">
      ${wordmark}
      <nav class="desktop-nav" aria-label="${t.navLabel}">${nav}</nav>
      <div class="header-actions">
        <details class="mobile-nav"><summary>${t.menu}</summary><nav aria-label="${t.navLabel}">${nav}</nav></details>
        <a class="locale" href="${altUrl}" hreflang="${other}" lang="${other}">${languages[other]}</a>
      </div>
    </div>
  </header>
  <nav class="wrap quick-links" aria-label="${locale === 'es' ? 'Accesos directos' : 'Quick links'}">${quickLinks}</nav>
  <aside class="notice"><div class="wrap"><span aria-hidden="true">●</span> ${t.warning}</div></aside>
  <main id="main" tabindex="-1">${main}</main>
  <footer>
    <div class="wrap footer-inner">
      <div>${wordmark}<p>${t.values}</p></div>
      <nav aria-label="${l.footer}">${Object.keys(t.sections).map((key) => `<a href="${sectionLink(key)}">${t.sections[key][1]}</a>`).join('')}</nav>
    </div>
  </footer>
</body>
</html>
`;
}

function home(locale, from) {
  const t = content[locale];
  const l = labels[locale];
  return `<section class="wrap hero">
    <div class="hero-copy">
      <p class="eyebrow">${t.philosophy}</p>
      <h1>${t.tagline.map((line) => `<span>${line}</span>`).join('')}</h1>
      <p class="lead">${t.intro}</p>
      <div class="actions">
        <a class="button" href="${link(from, page(locale, 'recovery'))}">${t.sections.recovery[1]} <span aria-hidden="true">↗</span></a>
        <a class="text-link" href="${link(from, page(locale, 'manifesto'))}">${t.sections.manifesto[1]}</a>
      </div>
    </div>
    <figure class="recovery-figure">
      <figcaption>${t.diagram}</figcaption>
      <ol>${t.diagramSteps.map(([step, explanation]) => `<li><strong>${step}</strong><span>${explanation}</span></li>`).join('')}</ol>
    </figure>
  </section>
  <section class="approach"><div class="wrap">
    <h2>${t.approach}</h2>
    <div class="cards">${t.approachCards.map(([title, body]) => `<article><h3>${title}</h3><p>${body}</p></article>`).join('')}</div>
  </div></section>
  <section class="wrap progress">
    <h2>${t.progress}</h2><p>${t.progressText}</p>
    <a class="text-link" href="${link(from, page(locale, 'applications'))}">${l.next} <span aria-hidden="true">↗</span></a>
  </section>`;
}

function section(locale, key, from, guides, library) {
  const [, title, lead, entries] = content[locale].sections[key];
  const l = labels[locale];
  const assets = (name) => link(from, `${locale}/docs/${name}`);
  const guideList = key === 'knowledge' ? `<p class="eyebrow">${l.guideStatus}</p><ul class="resource-list">${guides.map(({ file, title }) => `<li><a href="${link(from, page(locale, key, file))}">${escape(title)}</a></li>`).join('')}</ul><a class="text-link" href="${link(from, page(locale, 'virgil'))}">Virgil ↗</a>` : '';
  const kit = key === 'virgil' ? `<ul class="resource-list">
    <li><a href="${assets('VIRGIL_PROMPT.md')}" download>${l.prompt}</a></li>
    <li><a href="${assets('AUTARKE_LLM_FULL.md')}" download>${l.kit}</a></li>
    <li><a href="${assets('AUTARKE_KNOWLEDGE_KIT.zip')}" download>${l.knowledgeKit}</a></li>
  </ul>` : '';
  const index = key === 'protocol' ? `<nav class="section-index" aria-label="${l.sectionIndex}"><ul>${entries.map(([heading], i) => `<li><a href="${link(from, page(locale, key, i))}">${heading}</a></li>`).join('')}</ul></nav>` : '';
  const topics = key === 'protocol' ? '' : entries.map(([heading, body], i) => `<section id="topic-${i + 1}"><h2>${heading}</h2>${
    Array.isArray(body) ? '<ul>' + body.map((item) => `<li>${item}</li>`).join('') + '</ul>' : `<p>${body}</p>`
  }</section>`).join('');
  const libraryIndex = key === 'sovereignty' ? `<nav class="section-index" aria-label="${l.sectionIndex}"><ol>${library.map(({ file, title }) => `<li><a href="${link(from, page(locale, key, file))}">${escape(title)}</a></li>`).join('')}</ol></nav>` : '';
  const centaur = key === 'manifesto' ? `<img class="pixel-centaur" src="${link(from, 'assets/pixel-48.png')}" alt="${locale === 'es' ? 'Centauro de Autarké en pixel art' : 'Autarké centaur in pixel art'}" width="384" height="248">` : '';
  return `<div class="wrap article"><h1>${title}</h1><p class="lead">${lead}</p>${centaur}${libraryIndex}${index}${guideList}${topics}${kit}</div>`;
}

function renderMarkdown(body, locale) {
  const tokens = markdown.parse(body.replace(/^# .*\r?\n/, ''), {});
  const headings = [];
  const used = new Set();
  for (const [i, token] of tokens.entries()) {
    if (token.type !== 'heading_open') continue;
    const heading = tokens[i + 1];
    const explicit = heading.content.match(/ \{#([a-z][a-z0-9-]*)\}$/);
    if (explicit) {
      heading.content = heading.content.slice(0, -explicit[0].length);
      heading.children = markdown.parseInline(heading.content, {})[0].children;
    }
    const slug = explicit?.[1] ?? heading.content.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
    let id = slug || 'section';
    for (let n = 2; used.has(id); n++) id = `${slug || 'section'}-${n}`;
    used.add(id);
    token.attrSet('id', id);
    if (token.tag === 'h2') headings.push(`<li><a href="#${id}">${escape(heading.content)}</a></li>`);
  }
  const index = headings.length ? `<nav class="section-index" aria-label="${labels[locale].sectionIndex}"><ul>${headings.join('')}</ul></nav>` : '';
  return index + markdown.renderer.render(tokens, markdown.options, {});
}

async function emit(path, value) {
  const name = join(dist, path);
  await mkdir(dirname(name), { recursive: true });
  await writeFile(name, value);
}

function zipArchive(files) {
  const polynomial = 0xedb88320;
  const crcTable = Array.from({ length: 256 }, (_, value) => {
    for (let i = 0; i < 8; i++) value = (value >>> 1) ^ ((value & 1) ? polynomial : 0);
    return value;
  });
  const localRecords = [];
  const directoryEntries = [];
  let offset = 0;
  for (const [file, text] of files) {
    const name = Buffer.from(file);
    const data = Buffer.from(text);
    const crc = (data.reduce((sum, byte) => (sum >>> 8) ^ crcTable[(sum ^ byte) & 255], 0xffffffff) ^ 0xffffffff) >>> 0;
    const local = Buffer.alloc(30);
    local.writeUInt32LE(0x04034b50, 0);
    local.writeUInt16LE(20, 4);
    local.writeUInt16LE(33, 12);
    local.writeUInt32LE(crc, 14);
    local.writeUInt32LE(data.length, 18);
    local.writeUInt32LE(data.length, 22);
    local.writeUInt16LE(name.length, 26);
    const central = Buffer.alloc(46);
    central.writeUInt32LE(0x02014b50, 0);
    central.writeUInt16LE(20, 4);
    local.copy(central, 6, 4);
    central.writeUInt32LE(offset, 42);
    localRecords.push(local, name, data);
    directoryEntries.push(central, name);
    offset += local.length + name.length + data.length;
  }
  const directory = Buffer.concat(directoryEntries);
  const end = Buffer.alloc(22);
  end.writeUInt32LE(0x06054b50, 0);
  end.writeUInt16LE(files.size, 8);
  end.writeUInt16LE(files.size, 10);
  end.writeUInt32LE(directory.length, 12);
  end.writeUInt32LE(offset, 16);
  return Buffer.concat([...localRecords, directory, end]);
}

if (process.argv.length > 2) throw new Error('Only the local, noindex review build is supported.');
await rm(dist, { recursive: true, force: true });
await emit('assets/site.css', await readFile(join(root, 'src/site.css')));
for (const name of ['favicon.png', 'logo-horizontal-dark.png', 'logo-horizontal-light.png', 'pixel-48.png']) {
  await emit(`assets/${name}`, await readFile(join(root, 'brand/proposals', name)));
}
await emit('index.html', `<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="robots" content="noindex, nofollow"><title>Autarké</title><link rel="icon" href="assets/favicon.png"><link rel="stylesheet" href="assets/site.css"><main class="wrap article"><h1>Autarké</h1><ul class="resource-list"><li><a href="es/index.html">Español</a></li><li><a href="en/index.html" lang="en">English</a></li></ul></main></html>\n`);

for (const locale of Object.keys(languages)) {
  const t = content[locale];
  const knowledge = join(root, 'knowledge', locale);
  const files = new Map();
  for (const file of (await readdir(knowledge)).filter((name) => name.endsWith('.md')).sort()) {
    files.set(file, await readFile(join(knowledge, file), 'utf8'));
  }
  const guides = [...files].filter(([file]) => file !== 'VIRGIL_PROMPT.md').map(([file, body]) => ({ file, body, title: body.split('\n')[0].slice(2) }));
  const library = [];
  for (const file of (await readdir(join(root, 'sovereignty', locale))).filter((name) => name.endsWith('.md')).sort()) {
    const body = await readFile(join(root, 'sovereignty', locale, file), 'utf8');
    library.push({ file, body, title: body.split('\n')[0].slice(2) });
  }
  const consolidated = '# Autarké Knowledge · v0.1.0 · ' + locale + '\n\n' + guides.map(({ file, body }) => `<!-- ${file} -->\n\n${body.trimEnd()}`).join('\n\n---\n\n') + '\n';
  files.set('AUTARKE_LLM_FULL.md', consolidated);
  for (const [file, body] of files) await emit(`${locale}/docs/${file}`, body);
  await emit(`${locale}/docs/AUTARKE_KNOWLEDGE_KIT.zip`, zipArchive(files));
  await emit(`${locale}/llms-full.txt`, consolidated);
  await emit(`${locale}/llms.txt`, `# Autarké\n\n> ${t.warning}\n\n${guides.map(({ file, title }) => `- [${title}](docs/${file})`).join('\n')}\n- [Virgil](docs/VIRGIL_PROMPT.md)\n- [Autarké Knowledge](llms-full.txt)\n`);

  const mainPage = page(locale, 'home');
  await emit(mainPage, render(locale, 'home', mainPage, 'Autarké', t.intro, home(locale, mainPage)));
  for (const [key, [, title, lead]] of Object.entries(t.sections)) {
    const from = page(locale, key);
    await emit(from, render(locale, key, from, title, lead, section(locale, key, from, guides, library)));
  }
  for (const [i, [title, body]] of t.sections.protocol[3].entries()) {
    const from = page(locale, 'protocol', i);
    const description = typeof body === 'string' ? body : t.sections.protocol[2];
    const details = Array.isArray(body) ? '<ul>' + body.map((item) => `<li>${item}</li>`).join('') + '</ul>' : `<p class="lead">${body}</p>`;
    const back = link(from, page(locale, 'protocol'));
    const main = `<article class="wrap article"><a class="text-link" href="${back}">${t.sections.protocol[1]}</a><h1>${title}</h1>${details}</article>`;
    await emit(from, render(locale, 'protocol', from, title, description, main, i));
  }
  for (const { file, body, title } of guides) {
    const from = page(locale, 'knowledge', file);
    const l = labels[locale];
    const main = `<article class="wrap article"><h1>${escape(title)}</h1><p class="eyebrow">${l.guideStatus}</p>${renderMarkdown(body, locale)}<p><a class="text-link" download href="${link(from, `${locale}/docs/${file}`)}">${l.source}</a></p></article>`;
    await emit(from, render(locale, 'knowledge', from, title, t.sections.knowledge[2], main, file));
  }
  for (const { file, body, title } of library) {
    const from = page(locale, 'sovereignty', file);
    await emit(`${locale}/education/${file}`, body);
    const main = `<article class="wrap article"><a href="${link(from, page(locale, 'sovereignty'))}">${t.sections.sovereignty[1]}</a><h1>${escape(title)}</h1>${renderMarkdown(body, locale)}<p><a download href="${link(from, `${locale}/education/${file}`)}">${labels[locale].source}</a></p></article>`;
    await emit(from, render(locale, 'sovereignty', from, title, t.sections.sovereignty[2], main, file));
  }
}

await emit('llms.txt', '# Autarké Knowledge\n\n- [Español](es/llms.txt)\n- [English](en/llms.txt)\n');
console.log('Built bilingual static pages and Knowledge packages in dist/.');
