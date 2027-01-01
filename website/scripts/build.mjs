import { createHash } from 'node:crypto';
import { mkdir, readFile, readdir, rm, writeFile } from 'node:fs/promises';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { content } from '../src/content.mjs';
import { primarySections, projectKeys, hierarchy, ui } from '../src/navigation.mjs';
import MarkdownIt from 'markdown-it';

const root = fileURLToPath(new URL('../', import.meta.url));
const dist = resolve(root, 'dist');
// Only the production environment is indexable; local and preview builds fail closed.
const indexable = process.env.VERCEL_ENV === 'production';
const robots = indexable ? 'index, follow' : 'noindex, nofollow';
const publicUrl = (file) => 'https://autarkeproject.org/' + (file === 'index.html' ? '' : file);
const htmlPages = new Set();
const languages = { es: 'Español', en: 'English' };
const markdown = new MarkdownIt({ html: false });
const protocolRoutes = {
  es: { overview: 'descripcion', architecture: 'arquitectura', specification: 'especificaciones',
    security: 'seguridad', threats: 'modelo-de-amenazas', risks: 'riesgos', verification: 'pruebas',
    roadmap: 'hoja-de-ruta', formats: 'formatos', implementations: 'implementaciones' },
  en: { overview: 'overview', architecture: 'architecture', specification: 'specifications',
    security: 'security', threats: 'threat-model', risks: 'risks', verification: 'tests',
    roadmap: 'roadmap', formats: 'formats', implementations: 'implementations' },
};
const protocolLegacyOrder = ['overview', 'architecture', 'specification', 'security', 'threats', 'risks', 'verification', 'roadmap'];
const escape = (value) => value.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

const labels = {
  es: { sectionIndex: 'En esta página', prompt: 'Prompt de Virgil (.md)', kit: 'Documentación consolidada (.md)', knowledgeKit: 'Kit por idioma (.zip)', source: 'Descargar fuente Markdown', other: 'Idioma', footer: 'Documentación', next: 'Explorar las aplicaciones', project: 'Estado del proyecto' },
  en: { sectionIndex: 'On this page', prompt: 'Virgil prompt (.md)', kit: 'Consolidated documentation (.md)', knowledgeKit: 'Language kit (.zip)', source: 'Download Markdown source', other: 'Language', footer: 'Documentation', next: 'Explore the applications', project: 'Project status' },
};

function page(locale, key, guide) {
  const section = content[locale].sections[key];
  if (!section) return `${locale}/index.html`;
  const subsection = key === 'protocol' ? protocolRoutes[locale][protocolLegacyOrder[guide] ?? guide] : guide?.replace(/\.md$/, '').toLowerCase();
  return [locale, section[0], subsection, 'index.html'].filter(Boolean).join('/');
}

function link(from, to) {
  return relative(dirname(from), to) || 'index.html';
}

const sectionTitle = (locale, key) => key === 'home' ? content[locale].home : content[locale].sections[key][1];
const sectionHref = (locale, from, key, guide) => link(from, page(locale, key, guide));

function breadcrumbs(locale, current, from, title, guide) {
  if (current === 'home') return '';
  const ancestors = ['home', ...(hierarchy[current] ?? []), ...(guide === undefined ? [] : [current])];
  const items = ancestors.map(key => `<li><a href="${sectionHref(locale, from, key)}">${escape(sectionTitle(locale, key))}</a></li>`);
  items.push(`<li><span aria-current="page">${escape(guide === undefined ? sectionTitle(locale, current) : title)}</span></li>`);
  return `<nav class="wrap breadcrumbs" aria-label="${ui[locale].breadcrumb}"><ol>${items.join('')}</ol></nav>`;
}

function groupedFooter(locale, from, wordmark) {
  const t = content[locale];
  const copy = ui[locale];
  const a = (key, label = sectionTitle(locale, key)) => `<a href="${sectionHref(locale, from, key)}">${label}</a>`;
  const group = (heading, links) => `<div class="footer-group"><h2>${heading}</h2><ul>${links.map(item => `<li>${item}</li>`).join('')}</ul></div>`;
  return `<footer class="site-footer"><div class="wrap footer-inner">
    <div class="footer-brand">${wordmark}<p>${t.values}</p><p><a href="mailto:alejandro.lara@almadomum.com">${copy.report}</a></p></div>
    <nav class="footer-nav" aria-label="${copy.footer}">
      ${group(sectionTitle(locale, 'applications'), projectKeys.map(key => a(key)))}
      ${group(sectionTitle(locale, 'library'), ['sovereignty', 'knowledge', 'virgil'].map(key => a(key)))}
      ${group(copy.aboutLabel, ['developmentHub', 'about', 'donations'].map(key => a(key)).concat(`<a href="${sectionHref(locale, from, 'about')}#systems">${copy.systems}</a>`))}
    </nav>
  </div></footer>`;
}

function render(locale, current, from, title, lead, main, guide) {
  const other = locale === 'es' ? 'en' : 'es';
  const t = content[locale];
  const sectionLink = (key) => link(from, page(locale, key));
  const wordmark = `<a class="wordmark" href="${sectionLink('home')}"><picture>
        <source media="(prefers-color-scheme: dark)" srcset="${link(from, 'assets/logo-horizontal-light.png')}">
        <img src="${link(from, 'assets/logo-horizontal-dark.png')}" alt="Autarké" width="1180" height="380">
      </picture></a>`;
  const area = hierarchy[current]?.[0] ?? current;
  const nav = primarySections.map((key) => `<a href="${sectionLink(key)}"${area === key ? ` aria-current="${current === key ? 'page' : 'true'}"` : ''}>${sectionTitle(locale, key)}</a>`).join('');
  const altUrl = link(from, page(other, current, guide));
  const alternate = indexable ? publicUrl(page(other, current, guide)) : altUrl;
  const seo = indexable ? `\n  <link rel="canonical" href="${publicUrl(from)}">\n  <link rel="alternate" hreflang="${locale}" href="${publicUrl(from)}">${current === 'home' ? `\n  <link rel="alternate" hreflang="x-default" href="${publicUrl('index.html')}">` : ''}` : '';
  return `<!doctype html>
<html lang="${locale}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="robots" content="${robots}">
  <meta name="description" content="${escape(lead)}">
  <meta name="color-scheme" content="light dark">
  <title>${escape(title)}${title === 'Autarké' ? '' : ' · Autarké'}</title>
  <link rel="icon" href="${link(from, 'assets/favicon.png')}">
  <link rel="stylesheet" href="${link(from, 'assets/site.css')}">
  <link rel="alternate" hreflang="${other}" href="${alternate}">${seo}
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
  <aside class="notice"><div class="wrap">${t.warning}</div></aside>
  ${breadcrumbs(locale, current, from, title, guide)}
  <main id="main" tabindex="-1">${['protocol', 'knowledge', 'virgil', 'recovery'].includes(current) ? `<p class="wrap historic-note">${locale === 'es' ? 'Documentación de referencia histórica de Kleis (M0–M5). Para el estado actual:' : 'Historical Kleis reference documentation (M0–M5). For current status:'} <a href="${sectionLink('kleis')}">Kleis</a>.</p>` : ''}${main}</main>
  ${groupedFooter(locale, from, wordmark)}
</body>
</html>
`;
}

// Official project artwork is copied unchanged from the owner-approved assets.
function projectIcon(key, from, size) {
  return `<img class="project-icon project-icon-${size}" src="${link(from, `assets/projects/${key}.svg`)}" alt="" width="${size === 'detail' ? 104 : 60}" height="${size === 'detail' ? 104 : 60}">`;
}

function projectGrid(locale, from) {
  const copy = ui[locale];
  return `<div class="project-grid">${projectKeys.map(key => {
    const project = copy.projects[key];
    return `<article class="project-teaser project-${key}"><a class="project-link" href="${sectionHref(locale, from, key)}"><div class="project-card-identity">${projectIcon(key, from, 'card')}<p class="project-field">${project.field}</p></div><h3>${sectionTitle(locale, key)} <span aria-hidden="true">↗</span></h3><p class="project-summary">${project.summary}</p><div class="project-meta"><p>${project.status}</p><p class="project-caution">${project.caution}</p></div></a></article>`;
  }).join('')}</div>`;
}

function resourceRows(locale, from, items) {
  return `<ul class="resource-rows">${items.map(([key, description = '', guide, customTitle]) => `<li><a href="${sectionHref(locale, from, key, guide)}"><span><strong>${customTitle ?? sectionTitle(locale, key)}</strong>${description ? `<span class="resource-description">${description}</span>` : ''}</span><span class="resource-arrow" aria-hidden="true">↗</span></a></li>`).join('')}</ul>`;
}

function home(locale, from) {
  const t = content[locale];
  const copy = ui[locale];
  return `<section class="hero-shell"><div class="wrap hero">
    <div class="hero-copy"><p class="eyebrow">${t.philosophy}</p>
      <h1>${t.tagline.map((phrase) => `<span>${phrase}</span>`).join(' ')}</h1>
      <p class="hero-lead">${copy.heroLead}</p>
      <a class="hero-button" href="${sectionHref(locale, from, 'applications')}">${copy.explore} <span aria-hidden="true">↗</span></a>
    </div>
    <div class="hero-emblem"><img src="${link(from, 'assets/pixel-48.png')}" width="384" height="248" alt="${locale === 'es' ? 'Centauro de Autarké en pixel art' : 'Autarké centaur in pixel art'}"></div>
  </div></section>
  <section class="wrap home-section" aria-labelledby="ecosystem"><div class="section-heading"><h2 id="ecosystem">${copy.ecosystem}</h2><a class="text-link" href="${sectionHref(locale, from, 'applications')}">${copy.allProjects} <span aria-hidden="true">↗</span></a></div>
    ${projectGrid(locale, from)}
  </section>
  <section class="home-resources"><div class="wrap home-resource-grid">
    <article><h2>${copy.libraryTitle}</h2><p>${copy.libraryIntro}</p>${resourceRows(locale, from, Object.keys(copy.libraryItems).map(key => [key, copy.libraryItems[key]]))}<p><a class="text-link" href="${sectionHref(locale, from, 'library')}">${copy.libraryAccess} <span aria-hidden="true">↗</span></a></p></article>
    <article><h2>${copy.latest}</h2><p class="journal-date">${t.sections.development[3][0][0]}</p><p>${t.sections.development[3][0][1]}</p>${resourceRows(locale, from, [['development', '', undefined, copy.readJournal], ['roadmap', '', undefined, copy.seeRoadmap]])}<p><a class="text-link" href="${sectionHref(locale, from, 'developmentHub')}">${copy.developmentAccess} <span aria-hidden="true">↗</span></a></p></article>
  </div></section>`;
}

function hub(locale, key, from) {
  const t = content[locale];
  const copy = ui[locale];
  const [, title, lead] = t.sections[key];
  const heading = `<div class="hub-heading"><h1>${title}</h1><p class="lead">${lead}</p></div>`;
  if (key === 'applications') return `<div class="wrap hub">${heading}<h2>${copy.ecosystem}</h2>${projectGrid(locale, from)}<p class="scope-note">${copy.experimental}</p><div class="related-section"><h2>${copy.related}</h2>${resourceRows(locale, from, [['developmentHub', copy.developmentIntro], ['library', copy.libraryIntro]])}</div></div>`;
  if (key === 'library') return `<div class="wrap hub">${heading}${resourceRows(locale, from, Object.keys(copy.libraryItems).map(id => [id, copy.libraryItems[id]]))}</div>`;
  if (key === 'developmentHub') return `<div class="wrap hub">${heading}<div class="hub-columns"><section><h2>${copy.latest}</h2>${resourceRows(locale, from, ['development', 'roadmap'].map(id => [id, copy.developmentItems[id]]))}<p><a class="text-link" href="https://github.com/autarke-project">${copy.repository} <span aria-hidden="true">↗</span></a></p><p class="scope-note">${copy.repositoryNote}</p></section><section><h2>${copy.technical}</h2>${resourceRows(locale, from, [['protocol', copy.developmentItems.protocol], ['protocol', '', 'security', copy.security], ['protocol', '', 'risks', copy.risks], ['protocol', '', 'verification', copy.verification], ['recovery', copy.developmentItems.recovery]])}</section></div></div>`;
  return `<div class="wrap hub about-hub">${heading}<div class="about-intro"><p class="lead">${t.intro}</p><img class="pixel-centaur" src="${link(from, 'assets/pixel-48.png')}" width="384" height="248" alt="${locale === 'es' ? 'Centauro de Autarké en pixel art' : 'Autarké centaur in pixel art'}"></div><section><h2>${copy.principles}</h2><div class="principles-grid">${t.approachCards.map(([title, body]) => `<article><h3>${title}</h3><p>${body}</p></article>`).join('')}</div>${resourceRows(locale, from, [['manifesto', copy.aboutItems.manifesto], ['donations', copy.aboutItems.donations]])}</section><section class="contact-section"><h2>${copy.contact}</h2><ul class="contact-list"><li><a href="mailto:contact@autarkeproject.org">${copy.generalContact}</a></li><li><a href="mailto:alejandro.lara@almadomum.com">${copy.report}</a></li></ul></section><section id="systems" class="studio-note"><h2>${copy.systems}</h2><p>${copy.systemsLead}</p></section></div>`;
}

function projectPage(locale, key, from) {
  const t = content[locale];
  const copy = ui[locale];
  const [, title, lead, entries] = t.sections[key];
  const project = copy.projects[key];
  const related = key === 'kleis' ? [['protocol', copy.developmentItems.protocol], ['recovery', copy.developmentItems.recovery], ['knowledge', copy.libraryItems.knowledge], ['knowledge', '', 'FEATURE_STATUS.md', locale === 'es' ? 'Registro histórico de funcionalidades' : 'Historical feature register'], ['development', copy.developmentItems.development]] : [['development', copy.developmentItems.development], ['roadmap', copy.developmentItems.roadmap], ['sovereignty', copy.libraryItems.sovereignty]];
  const topic = ([heading, body], i) => `<section id="topic-${i + 1}" class="project-topic"><h2>${heading}</h2><p>${body}</p></section>`;
  return `<div class="wrap project-page project-${key}"><div class="project-hero"><div><div class="project-heading">${projectIcon(key, from, 'detail')}<div><p class="project-field">${project.field}</p><h1>${title}</h1></div></div><p class="lead">${lead}</p></div><aside class="project-state"><p>${project.status}</p><strong>${project.caution}</strong></aside></div><div class="project-layout"><article class="project-body">${topic(entries[0], 0)}<section class="project-topic" id="how-it-works"><h2>${copy.how}</h2><p>${project.how}</p></section>${entries.slice(1).map((entry, i) => topic(entry, i + 1)).join('')}</article><aside class="project-related"><h2>${copy.related}</h2>${resourceRows(locale, from, related)}<a class="text-link" href="${sectionHref(locale, from, 'applications')}">${copy.allProjects} <span aria-hidden="true">↗</span></a></aside></div></div>`;
}

function section(locale, key, from) {
  if (primarySections.includes(key)) return hub(locale, key, from);
  if (projectKeys.includes(key)) return projectPage(locale, key, from);
  const [, title, lead, entries] = content[locale].sections[key];
  const topics = entries.map(([heading, body], i) => `<section id="topic-${i + 1}"><h2>${heading}</h2>${
    Array.isArray(body) ? '<ul>' + body.map((item) => `<li>${item}</li>`).join('') + '</ul>' : `<p>${body}</p>`
  }</section>`).join('');
  const centaur = key === 'manifesto' ? `<img class="pixel-centaur" src="${link(from, 'assets/pixel-48.png')}" alt="${locale === 'es' ? 'Centauro de Autarké en pixel art' : 'Autarké centaur in pixel art'}" width="384" height="248">` : '';
  const help = key === 'recovery' ? resourceRows(locale, from, [['knowledge', '', 'RECOVERY_GUIDE.md', locale === 'es' ? 'Abrir la guía de recuperación' : 'Open the recovery guide']]) : '';
  const copies = ui[locale];
  const related = key === 'manifesto' ? [['about', ''], ['donations', copies.aboutItems.donations]] : key === 'development' ? [['roadmap', copies.developmentItems.roadmap], ['applications', '']] : key === 'roadmap' ? [['development', copies.developmentItems.development], ['applications', '']] : key === 'recovery' ? [['kleis', ''], ['protocol', copies.developmentItems.protocol]] : [];
  return `<article class="wrap article"><h1>${title}</h1><p class="lead">${lead}</p>${centaur}${topics}${help}${related.length ? `<section class="related-section"><h2>${copies.related}</h2>${resourceRows(locale, from, related)}</section>` : ''}</article>`;
}

function renderMarkdown(body, locale, markdownLink) {
  const source = body.replace(/^# .*\r?\n/, '').replace(/^<!-- SPDX-[^\n]+ -->\r?\n/gm, '');
  const tokens = markdown.parse(source, {});
  if (markdownLink) {
    for (const token of tokens) {
      for (const child of token.children ?? []) {
        const href = child.type === 'link_open' && child.attrGet('href');
        const target = href && href.match(/^([a-z0-9_-]+\.md)(#[a-z0-9-]+)?$/i);
        if (target) child.attrSet('href', markdownLink(target[1]) + (target[2] ?? ''));
      }
    }
  }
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
  const tableLabel = locale === 'es' ? 'Tabla desplazable horizontalmente' : 'Horizontally scrollable table';
  const html = markdown.renderer.render(tokens, markdown.options, {})
    .replaceAll('<table>', `<div class="table-scroll" role="region" aria-label="${tableLabel}" tabindex="0"><table>`)
    .replaceAll('</table>', '</table></div>')
    .replaceAll('<th>', '<th scope="col">')
    .replaceAll('<pre>', '<pre tabindex="0">');
  const firstHeading = html.indexOf('<h2');
  if (markdownLink && firstHeading >= 0) {
    return html.slice(0, firstHeading) + index + html.slice(firstHeading);
  }
  return index + html;
}

async function emit(path, value) {
  if (path.endsWith('.html')) htmlPages.add(path);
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

const educationArchive = 'AUTARKE_SOVEREIGNTY_LIBRARY.zip';
const educationLicense = await readFile(join(root, 'sovereignty/LICENSE.txt'));
const chapterPattern = /^[a-e]\d{2}-/;

async function buildLibrary(locale) {
  const directory = join(root, 'sovereignty', locale);
  const library = [];
  for (const file of (await readdir(directory)).filter((name) => name.endsWith('.md')).sort()) {
    const body = await readFile(join(directory, file), 'utf8');
    library.push({ file, body, title: body.split('\n')[0].slice(2) });
    await emit(`${locale}/education/${file}`, body);
  }
  const es = locale === 'es';
  const pageFor = (file) => page(locale, 'sovereignty', file === 'index.md' ? undefined : file);
  const packageFiles = new Map(library.map(({ file, body }) => [file, body]));
  packageFiles.set('LICENSE.txt', educationLicense);
  await emit(`${locale}/education/LICENSE.txt`, educationLicense);
  const zip = zipArchive(packageFiles);
  await emit(`${locale}/education/${educationArchive}`, zip);
  const hash = createHash('sha256').update(zip).digest('hex');
  await emit(`${locale}/education/${educationArchive}.sha256`, `${hash}  ${educationArchive}\n`);
  const chapters = library.filter(({ file }) => chapterPattern.test(file));
  for (const { file, body, title } of library) {
    const from = pageFor(file);
    const isIndex = file === 'index.md';
    const chapter = chapters.findIndex((entry) => entry.file === file);
    const go = (entry, label) => entry
      ? `<a href="${link(from, pageFor(entry.file))}">${label}: ${escape(entry.title)}</a>` : '';
    const adjacent = chapter < 0 ? '' : `<nav class="chapter-nav" aria-label="${es ? 'Secuencia de capítulos' : 'Chapter sequence'}">${go(chapters[chapter - 1], es ? 'Anterior' : 'Previous')}${go(chapters[chapter + 1], es ? 'Siguiente' : 'Next')}</nav>`;
    const download = (name, label) => `<a download href="${link(from, `${locale}/education/${name}`)}">${label}</a>`;
    const downloads = isIndex
      ? `<p class="library-download">${download(educationArchive, es ? 'Descargar biblioteca Markdown (.zip)' : 'Download Markdown library (.zip)')} · ${download(educationArchive + '.sha256', 'SHA-256')}</p>`
      : '';
    const back = isIndex ? '' : `<p><a href="${link(from, pageFor('index.md'))}">${es ? 'Biblioteca de soberanía digital' : 'Digital sovereignty library'}</a></p>`;
    const description = body.split('\n\n').find((block, i) => i > 0 && !/^(?:#|<!--|\*\*|W2)/.test(block)) ?? content[locale].sections.sovereignty[2];
    const main = `<article class="wrap article">${back}<h1>${escape(title)}</h1>${downloads}${renderMarkdown(body, locale, (target) => link(from, pageFor(target)))}${adjacent}<p>${download(file, labels[locale].source)} · ${download('LICENSE.txt', 'CC BY-SA 4.0')}</p></article>`;
    await emit(from, render(locale, 'sovereignty', from, title, description, main, isIndex ? undefined : file));
  }
}

const knowledgeVersion = '1.0.0';
const knowledgeDate = '2026-12-15';
const knowledgeZip = 'AUTARKE_KNOWLEDGE_KIT.zip';
const knowledgeOrder = [
  'KNOWLEDGE_INDEX', 'GETTING_STARTED', 'USER_GUIDE', 'BACKUP_GUIDE', 'RECOVERY_GUIDE', 'RECOVERY_MATRIX',
  'SECURITY_GUIDE', 'INCIDENT_RESPONSE', 'TROUBLESHOOTING', 'FAQ', 'GLOSSARY', 'DATA_PORTABILITY',
  'FEATURE_STATUS', 'VIRGIL_PROMPT',
].map((name) => name + '.md');
const portableFiles = [
  'recovery.html', 'recovery.html.sha256', 'recovery_cli.py', 'sovereign_recovery_cli.py',
  'recovery/cli_core.py', 'reference/python/autarke.py', 'reference/python/sovereign.py',
  'reference/python/requirements.txt', 'reference/python/requirements-m5.txt', 'reference/python/english.txt',
  'tests/vectors/derivation-v1.json', 'tests/vectors/sovereign-m5-v1.json',
  'LICENSES/MIT.txt', 'THIRD_PARTY_NOTICES.md',
];
const project = resolve(root, '..');
const portable = await Promise.all(portableFiles.map(async (file) =>
  [`tools/${file}`, await readFile(join(project, file))]));
const sha256 = (bytes) => createHash('sha256').update(bytes).digest('hex');

async function buildKnowledge(locale) {
  const es = locale === 'es';
  const t = content[locale];
  const l = labels[locale];
  const pageFor = (file) => file === 'VIRGIL_PROMPT.md'
    ? page(locale, 'virgil')
    : page(locale, 'knowledge', file === 'KNOWLEDGE_INDEX.md' ? undefined : file);
  const documents = await Promise.all(knowledgeOrder.map(async (file) => {
    const body = await readFile(join(root, 'knowledge', locale, file), 'utf8');
    return { file, body, title: body.split('\n')[0].slice(2) };
  }));
  const files = new Map(documents.map(({ file, body }) => [file, body]));
  const header = es
    ? 'Usa el registro de estado para verificar alcance. Ubica el caso R, I o D antes de sugerir una acción. Cita archivo y ancla indicados. Ante datos insuficientes, conserva materiales y reconoce el límite. Solo datos ficticios.'
    : 'Check scope in the feature register. Identify the R, I or D case before suggesting an action. Cite the specified file and anchor. When information is missing, preserve materials and state the limit. Fictional data only.';
  const catalog = documents.map(({ file, title }) => `- [${title}](${file})`).join('\n');
  const joined = documents.map(({ file, body, title }) => {
    const sections = body.replace(/^# [^\n]+\n/, '')
      .replace(/^<!-- SPDX-[^\n]+ -->\n/gm, '')
      .replace(/^## /gm, '### ').trim();
    return `## ${title}\n\n${es ? 'Fuente' : 'Source'}: \`${file}\`\n\n${sections}`;
  }).join('\n\n---\n\n');
  const consolidated = `# Autarké Knowledge · ${locale} · v${knowledgeVersion}\n\n${knowledgeDate} · CC BY-SA 4.0\n\n${header}\n\n${catalog}\n\n${joined}\n`;
  const readyName = `VIRGIL_READY_TO_USE_${locale.toUpperCase()}.md`;
  const candidateName = 'VIRGIL_PROMPT_CANDIDATE.md';
  const [start, candidate] = await Promise.all(['START.md', candidateName].map((file) =>
    readFile(join(root, 'virgil', locale, file), 'utf8')));
  const releaseName = 'VIRGIL_PROMPT_1.1.0.md';
  // Promote the exact instruction body evaluated in QA.1.2.
  const instructionStart = candidate.indexOf('**You are a guide, not a custodian.**');
  if (instructionStart < 0) throw new Error(`Missing Virgil instruction body: ${locale}`);
  const release = `# Virgil · 1.1.0 experimental\n\n2026-12-16 · QA.1.2 · Knowledge 1.0.0\n\n${candidate.slice(instructionStart)}`;
  const readyIntro = es
    ? 'Usa el prompt Virgil 1.1.0 experimental como instrucciones. El Knowledge adjunto incluye su prompt original como referencia histórica y el registro de funcionalidades bajo `FEATURE_STATUS.md`. Cita el archivo y ancla o caso indicados en el consolidado.'
    : 'Use the Virgil 1.1.0 experimental prompt as the instructions. The attached Knowledge includes its original prompt for historical reference and the feature register under `FEATURE_STATUS.md`. Cite the source file and anchor or case shown in the consolidated text.';
  const ready = `# Virgil · 1.1.0 experimental · 2026-12-16\n\n${readyIntro}\n\n${start.trim()}\n\n---\n\n${release.trim()}\n\n---\n\n${consolidated}`;
  for (const [file, bytes] of [[readyName, ready], [releaseName, release], [candidateName, candidate]]) {
    await emit(`${locale}/docs/${file}`, bytes);
    await emit(`${locale}/docs/${file}.sha256`, `${sha256(bytes)}  ${file}\n`);
  }
  const virgilManifest = [[readyName, ready], [releaseName, release], [candidateName, candidate],
    ['VIRGIL_PROMPT.md', files.get('VIRGIL_PROMPT.md')], ['AUTARKE_LLM_FULL.md', consolidated],
    ['FEATURE_STATUS.md', files.get('FEATURE_STATUS.md')]];
  await emit(`${locale}/docs/VIRGIL_MANIFEST.sha256`, virgilManifest
    .map(([file, bytes]) => `${sha256(bytes)}  ${file}\n`).join(''));
  files.set('AUTARKE_LLM_FULL.md', consolidated);
  files.set('VERSION.txt', `Autarké Knowledge ${knowledgeVersion} · ${locale} · ${knowledgeDate}\n`);
  files.set('LICENSE.txt', educationLicense);
  for (const [file, data] of files) await emit(`${locale}/docs/${file}`, data);
  const kit = new Map([...files, ...portable]);
  const integrity = [...kit].map(([file, bytes]) => `${sha256(bytes)}  ${file}`).join('\n') + '\n';
  kit.set('MANIFEST.sha256', integrity);
  const zip = zipArchive(kit);
  await emit(`${locale}/docs/${knowledgeZip}`, zip);
  await emit(`${locale}/docs/${knowledgeZip}.sha256`, `${sha256(zip)}  ${knowledgeZip}\n`);
  await emit(`${locale}/llms-full.txt`, consolidated);
  const from = `${locale}/llms.txt`;
  await emit(from, `# Autarké Knowledge · v${knowledgeVersion} · ${locale}\n\n> ${t.intro} ${t.warning}\n\n- [${t.sections.protocol[1]}](${link(from, page(locale, 'protocol'))})\n- [${es ? 'Especificaciones' : 'Specifications'}](${link(from, page(locale, 'protocol', 2))})\n${documents.map(({ file, title }) => `- [${title}](docs/${file})`).join('\n')}\n- [${l.kit}](llms-full.txt)\n`);
  for (const { file, body, title } of documents) {
    const from = pageFor(file);
    const isVirgil = file === 'VIRGIL_PROMPT.md';
    const isIndex = file === 'KNOWLEDGE_INDEX.md';
    const download = (name, label) => `<a download href="${link(from, `${locale}/docs/${name}`)}">${label}</a>`;
    const menu = isIndex || isVirgil
      ? `<ul class="resource-list"><li>${download(knowledgeZip, l.knowledgeKit)} · ${download(knowledgeZip + '.sha256', 'SHA-256')}</li><li>${download('AUTARKE_LLM_FULL.md', l.kit)}</li>${isVirgil ? `<li>${download(file, l.prompt)}</li>` : ''}</ul>`
      : '';
    const back = isIndex ? '' : `<p><a href="${link(from, pageFor('KNOWLEDGE_INDEX.md'))}">Knowledge</a></p>`;
    if (isVirgil) {
      const readyLabel = es ? 'Descargar Virgil listo para usar (.md)' : 'Download Virgil ready to use (.md)';
      const advancedLabel = es ? 'Descargas avanzadas' : 'Advanced downloads';
      const originalLabel = es ? 'Prompt original 1.0.0' : 'Original prompt 1.0.0';
      const releaseLabel = es ? 'Prompt 1.1.0 experimental (.md)' : 'Experimental prompt 1.1.0 (.md)';
      const candidateLabel = es ? 'Prompt candidato 1.1.0-rc.1 (.md)' : 'Candidate prompt 1.1.0-rc.1 (.md)';
      const main = `<article class="wrap article">${back}<h1>Virgil</h1>
<p>${download(readyName, readyLabel)} · ${download(readyName + '.sha256', 'SHA-256')}</p>
${renderMarkdown(start, locale, (target) => link(from, pageFor(target)))}
<p><a href="${link(from, pageFor('KNOWLEDGE_INDEX.md'))}">${es ? 'Leer el índice de Knowledge' : 'Read the Knowledge index'}</a></p>
<h2>${advancedLabel}</h2>${menu}
<p>${download(releaseName, releaseLabel)} · ${download(releaseName + '.sha256', 'SHA-256')} · ${download('VIRGIL_MANIFEST.sha256', es ? 'Manifiesto' : 'Manifest')}</p>
<p>${download(candidateName, candidateLabel)} · ${download('FEATURE_STATUS.md', es ? 'Estado de funcionalidades' : 'Feature status')} · ${download('LICENSE.txt', 'CC BY-SA 4.0')}</p>
<details><summary>${originalLabel}</summary>${renderMarkdown(body, locale, (target) => link(from, pageFor(target)))}</details></article>`;
      await emit(from, render(locale, 'virgil', from, 'Virgil', t.sections.virgil[2], main));
      continue;
    }
    const main = `<article class="wrap article">${back}<h1>${escape(title)}</h1>${menu}${renderMarkdown(body, locale, (target) => link(from, pageFor(target)))}<p>${download(file, l.source)} · ${download('LICENSE.txt', 'CC BY-SA 4.0')}</p></article>`;
    await emit(from, render(locale, 'knowledge', from, title, t.sections.knowledge[2], main, isIndex ? undefined : file));
  }
}

const protocolArchive = 'AUTARKE_PROTOCOL_KIT.zip';
const protocolDocs = [
  'index', 'architecture', 'specification', 'formats', 'security', 'threats', 'risks',
  'implementations', 'verification', 'roadmap',
];
const approvedPaths = new Set((await readFile(join(project, 'docs/licensing/PUBLICATION_FILES.txt'), 'utf8')).trim().split('\n'));
const protocolSources = (await readFile(join(root, 'protocol/FILES.txt'), 'utf8')).trim().split('\n');
if (new Set(protocolSources).size !== protocolSources.length) throw new Error('Duplicate Protocol Kit source');
const protocolShared = await Promise.all(protocolSources.map(async (file) => {
  if (!approvedPaths.has(file)) throw new Error(`Protocol Kit source is outside the publication inventory: ${file}`);
  return [file, await readFile(join(project, file))];
}));

async function buildProtocol(locale) {
  const es = locale === 'es';
  const t = content[locale];
  const base = `${locale}/technical`;
  const downloads = (from, name) => link(from, `${base}/${name}`);
  const pageFor = (id) => page(locale, 'protocol', id === 'index' ? undefined : id);
  const documents = await Promise.all(protocolDocs.map(async (id) => {
    const file = `protocol/${locale}/${id}.md`;
    if (!approvedPaths.has(`website/${file}`)) throw new Error(`Missing publication entry: website/${file}`);
    const body = await readFile(join(root, file), 'utf8');
    return { id, file, body, title: body.split('\n')[0].slice(2) };
  }));
  const spec = await readFile(join(project, es ? 'docs/es/SPECIFICATION.md' : 'SPECIFICATION.md'), 'utf8');
  const end = es ? '## Contrato de pruebas y errores' : '## Test contract and failure rules';
  const contract = spec.slice(spec.indexOf('## P-01'), spec.indexOf(end))
    .replace(/^## P-(\d\d) (.*)$/gm, '## P-$1 $2 {#p-$1}').trim();
  if (!contract.startsWith('## P-01') || !contract.includes('{#p-04}')) {
    throw new Error(`Cannot locate canonical derivation sections in ${locale}`);
  }
  const kit = new Map(protocolShared);
  const version = '1.0.0 · 2026-12-16';
  const start = es
    ? '# Autarké Protocol Kit\n\nSolo datos ficticios. Abre [el índice técnico](protocol/es/index.md). Consulta [instrucciones de construcción](protocol/es/verification.md) y verifica MANIFEST.sha256. Los archivos históricos pueden incluir enlaces a propuestas de red que quedan deliberadamente fuera del kit.'
    : '# Autarké Protocol Kit\n\nFictional data only. Open the [technical index](protocol/en/index.md). See [build instructions](protocol/en/verification.md) and verify MANIFEST.sha256. Historical source files may refer to network proposals deliberately outside the kit.';
  kit.set('START.md', `${start}\n\n${version}\n`);
  kit.set('VERSION.txt', `Autarké Protocol Kit · ${locale} · ${version}\n`);
  for (const { id, file, body } of documents) {
    const packaged = id === 'specification' ? `${body}\n${contract}\n` : body;
    kit.set(file, packaged);
    await emit(`${base}/${id}.md`, packaged);
  }
  kit.set('MANIFEST.sha256', [...kit].map(([file, bytes]) => `${sha256(bytes)}  ${file}`).join('\n') + '\n');
  const zip = zipArchive(kit);
  await emit(`${base}/${protocolArchive}`, zip);
  await emit(`${base}/${protocolArchive}.sha256`, `${sha256(zip)}  ${protocolArchive}\n`);
  for (const document of documents) {
    const { id, title } = document;
    const from = pageFor(id);
    const isIndex = id === 'index';
    const extra = isIndex ? `<p><a download href="${downloads(from, protocolArchive)}">Protocol Kit (.zip)</a> · <a download href="${downloads(from, protocolArchive + '.sha256')}">SHA-256</a></p><p><a href="${link(from, page(locale, 'knowledge'))}">Knowledge</a> · <a href="${link(from, page(locale, 'sovereignty'))}">${t.sections.sovereignty[1]}</a></p>` : '';
    const back = isIndex ? '' : `<p><a href="${link(from, pageFor('index'))}">${t.sections.protocol[1]}</a></p>`;
    const body = renderMarkdown(kit.get(document.file), locale, (target) => link(from, pageFor(target.slice(0, -3))));
    const main = `<article class="wrap article">${back}<h1>${escape(title)}</h1>${extra}${body}<p><a download href="${downloads(from, id + '.md')}">${labels[locale].source}</a></p></article>`;
    await emit(from, render(locale, 'protocol', from, title, t.sections.protocol[2], main, isIndex ? undefined : id));
  }
  const overview = pageFor('overview');
  const title = es ? 'Descripción técnica' : 'Technical overview';
  const message = es ? 'Consulta la portada técnica de M0–M5 y sus descargas.' : 'Open the M0–M5 technical index and downloads.';
  await emit(overview, render(locale, 'protocol', overview, title, message,
    `<article class="wrap article"><h1>${title}</h1><p><a href="${link(overview, pageFor('index'))}">${message}</a></p></article>`, 'overview'));
}

if (process.argv.length > 2) throw new Error('Unexpected build arguments; VERCEL_ENV selects the build mode.');
await rm(dist, { recursive: true, force: true });
await emit('assets/site.css', await readFile(join(root, 'src/site.css')));
for (const name of ['favicon.png', 'logo-horizontal-dark.png', 'logo-horizontal-light.png', 'pixel-48.png']) {
  await emit(`assets/${name}`, await readFile(join(root, 'brand/proposals', name)));
}
for (const key of projectKeys) {
  await emit(`assets/projects/${key}.svg`, await readFile(join(root, 'brand/projects', `${key}.svg`)));
}
const rootSeo = indexable ? `<link rel="canonical" href="${publicUrl('index.html')}"><link rel="alternate" hreflang="es" href="${publicUrl('es/index.html')}"><link rel="alternate" hreflang="en" href="${publicUrl('en/index.html')}"><link rel="alternate" hreflang="x-default" href="${publicUrl('index.html')}">` : '';
await emit('index.html', `<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="robots" content="${robots}">${rootSeo}<title>Autarké</title><link rel="icon" href="assets/favicon.png"><link rel="stylesheet" href="assets/site.css"></head><body><main class="language-landing"><div class="language-choice"><picture class="wordmark"><source media="(prefers-color-scheme: dark)" srcset="assets/logo-horizontal-light.png"><img src="assets/logo-horizontal-dark.png" width="1180" height="380" alt="Autarké"></picture><h1>Elige tu idioma</h1><p lang="en">Choose your language</p><div class="language-options"><a href="es/index.html">Español</a><a href="en/index.html" lang="en">English</a></div></div></main></body></html>\n`);

for (const locale of Object.keys(languages)) {
  const t = content[locale];
  const mainPage = page(locale, 'home');
  await emit(mainPage, render(locale, 'home', mainPage, 'Autarké', t.intro, home(locale, mainPage)));
  const donationPage = page(locale, 'donations');
  const es = locale === 'es';
  const signedFiles = ['donations.txt', 'donations.txt.asc', 'autarke-public-key.asc', 'FINGERPRINT.txt'];
  const paymentFolder = 'donation-files';
  const donationSource = await readFile(join(root, 'donations', 'donations.txt'), 'utf8');
  for (const name of [...signedFiles, 'silent.png', 'onchain.png']) {
    await emit(`${paymentFolder}/${name}`, await readFile(join(root, 'donations', name)));
  }
  const methods = [
    ['sp1', 'silent.png', es ? 'Silent Payments · Preferente' : 'Silent Payments · Preferred'],
    ['bc1', 'onchain.png', es ? 'Bitcoin convencional · Alternativa' : 'On-chain Bitcoin · Alternative'],
  ].map(([prefix, qr, label]) => {
    const addresses = donationSource.split(/\r?\n/).filter(line => line.startsWith(prefix));
    if (addresses.length !== 1 || !/^[a-z0-9]+$/.test(addresses[0])) throw new Error('Invalid donation source');
    const address = addresses[0];
    return `<section><h2>${label}</h2><p><code>${address}</code></p><img class="donation-qr" width="216" src="${link(donationPage, paymentFolder + '/' + qr)}" alt="${es ? 'Código QR de la dirección indicada arriba' : 'QR code for the address shown above'}"></section>`;
  }).join('');
  const downloads = signedFiles.map(name => `<li><a download href="${link(donationPage, paymentFolder + '/' + name)}">${name}</a></li>`).join('');
  const donationGuide = await readFile(join(root, 'donations', locale + '.md'), 'utf8');
  const [, donationTitle, donationLead] = t.sections.donations;
  await emit(donationPage, render(locale, 'donations', donationPage, donationTitle, donationLead,
    `<article class="wrap article"><h1>${donationTitle}</h1>${methods}<ul class="resource-list">${downloads}</ul>${renderMarkdown(donationGuide, locale)}</article>`));
  for (const [key, [, title, lead]] of Object.entries(t.sections)) {
    if (['sovereignty', 'knowledge', 'virgil', 'protocol', 'donations'].includes(key)) continue;
    const from = page(locale, key);
    await emit(from, render(locale, key, from, title, lead, section(locale, key, from)));
  }
  await buildProtocol(locale);
  await buildKnowledge(locale);
  await buildLibrary(locale);
}

await emit('llms.txt', '# Autarké Knowledge\n\n- [Español](es/llms.txt)\n- [English](en/llms.txt)\n');
if (indexable) {
  const urls = [...htmlPages].sort().map(file => `  <url><loc>${escape(publicUrl(file))}</loc></url>`).join('\n');
  await emit('sitemap.xml', `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls}\n</urlset>\n`);
  await emit('robots.txt', 'User-agent: *\nAllow: /\nSitemap: https://autarkeproject.org/sitemap.xml\n');
}
console.log(`Built bilingual static pages and Knowledge packages in dist/ (${robots}).`);
