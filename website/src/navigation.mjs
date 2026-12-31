// Bilingual information architecture for Web 3.0. Existing routes remain canonical.
export const primarySections = ['applications', 'library', 'developmentHub', 'about'];
export const projectKeys = ['kleis', 'cockroach', 'houndog'];

export const hierarchy = {
  home: [], applications: [], library: [], developmentHub: [], about: [],
  kleis: ['applications'], cockroach: ['applications'], houndog: ['applications'],
  recovery: ['applications', 'kleis'],
  sovereignty: ['library'], knowledge: ['library'], virgil: ['library'],
  development: ['developmentHub'], roadmap: ['developmentHub'], protocol: ['developmentHub'],
  manifesto: ['about'], donations: ['about'],
};

export const ui = {
  es: {
    heroLead: 'Software independiente para conservar el control sobre tu vida digital.',
    explore: 'Descubre nuestros proyectos',
    ecosystem: 'El ecosistema',
    projects: {
      kleis: { field: 'Identidad digital', summary: 'Credenciales bajo tu custodia, con recuperación independiente.', status: 'macOS e iOS · M6.5', caution: 'Solo datos ficticios', how: 'La derivación combina una frase de Autarké y metadatos compatibles. Los datos no deterministas requieren un respaldo cifrado. La sincronización manual y la recuperación multidispositivo siguen en investigación experimental.' },
      cockroach: { field: 'Patrimonio digital', summary: 'Una cartera Bitcoin orientada a la autocustodia y a estándares abiertos.', status: 'Escritorio · Hito 5 experimental', caution: 'Solo signet · sin fondos reales', how: 'La cartera utiliza el servidor Electrum elegido por el usuario y trabaja con carteras de solo lectura y software. Los PSBT facilitan la firma externa. El desarrollo actual se limita a signet.' },
      houndog: { field: 'Entorno digital', summary: 'Visibilidad local sobre lo que ocurre en tu equipo.', status: 'macOS · Monitor experimental', caution: 'Avisa, no bloquea automáticamente', how: 'Lee señales del sistema, procesos, recursos, puertos y conexiones. Presenta observaciones y avisos para que el usuario pueda entender su entorno, sin depender de análisis remotos ni aplicar bloqueos automáticos.' },
    },
    experimental: 'Los tres proyectos están en desarrollo. Ninguno es una versión estable ni dispone de una auditoría independiente.',
    libraryTitle: 'Conocimiento abierto', libraryIntro: 'Tres maneras de aprender y conservar la capacidad de recuperación.',
    libraryItems: { sovereignty: 'Guías para comprender y practicar la soberanía digital.', knowledge: 'Referencia documentada sobre el funcionamiento y la recuperación de Kleis M0–M5.', virgil: 'Instrucciones para usar un asistente como guía, nunca como custodio.' },
    developmentTitle: 'Desarrollo abierto', developmentIntro: 'Consulta los avances, las prioridades y los límites de cada proyecto.',
    developmentItems: { development: 'Hitos fechados y avances del ecosistema.', roadmap: 'Prioridades y próximos pasos, sin fechas de lanzamiento comprometidas.', protocol: 'Especificaciones, arquitectura y kit histórico de Kleis M0–M5.', recovery: 'Herramientas y guías para la recuperación independiente.' },
    technical: 'Referencia técnica de Kleis', security: 'Seguridad', risks: 'Riesgos', verification: 'Pruebas y verificación',
    repository: 'Organización en GitHub', repositoryNote: 'Los repositorios de desarrollo permanecen privados en esta etapa.',
    latest: 'Últimos avances', readJournal: 'Leer el diario de desarrollo', seeRoadmap: 'Consultar la hoja de ruta',
    how: 'Cómo funciona', related: 'Contenido relacionado', allProjects: 'Todos los proyectos',
    libraryAccess: 'Explorar la biblioteca', developmentAccess: 'Seguir el desarrollo',
    principles: 'Nuestros principios', aboutItems: { manifesto: 'La filosofía que da sentido al proyecto.', donations: 'Apoya el proyecto libre de forma voluntaria.' },
    contact: 'Contacto', generalContact: 'Contacto general', report: 'Comunicar una vulnerabilidad en privado',
    systems: 'Autarké Systems', systemsLead: 'El estudio independiente de software de Autarké, actualmente en preparación. Su actividad profesional será independiente del proyecto libre y de sus donaciones.',
    breadcrumb: 'Ruta de navegación', footer: 'Índice del sitio', learn: 'Biblioteca', aboutLabel: 'Autarké',
  },
  en: {
    heroLead: 'Independent software to keep control over your digital life.',
    explore: 'Discover our projects',
    ecosystem: 'The ecosystem',
    projects: {
      kleis: { field: 'Digital identity', summary: 'Credentials under your custody, with independent recovery.', status: 'macOS and iOS · M6.5', caution: 'Fictional data only', how: 'Derivation combines an Autarké phrase with compatible metadata. Non-deterministic data requires an encrypted backup. Manual synchronization and multi-device recovery remain experimental research.' },
      cockroach: { field: 'Digital wealth', summary: 'A Bitcoin wallet focused on self-custody and open standards.', status: 'Desktop · Experimental milestone 5', caution: 'Signet only · no real funds', how: 'The wallet uses the Electrum server chosen by the user and works with watch-only and software wallets. PSBTs enable external signing. Current development is limited to signet.' },
      houndog: { field: 'Digital environment', summary: 'Local visibility into what happens on your device.', status: 'macOS · Experimental monitor', caution: 'Alerts, no automatic blocking', how: 'It reads system signals, processes, resources, ports and connections. It presents observations and alerts so users can understand their environment, without relying on remote analysis or automatically blocking activity.' },
    },
    experimental: 'All three projects remain under development. None is a stable or independently audited release.',
    libraryTitle: 'Open knowledge', libraryIntro: 'Three ways to learn and retain the ability to recover.',
    libraryItems: { sovereignty: 'Guides to understand and practise digital sovereignty.', knowledge: 'Documented reference for Kleis M0–M5 operation and recovery.', virgil: 'Instructions for using an assistant as a guide, never as a custodian.' },
    developmentTitle: 'Development in the open', developmentIntro: 'Follow each project’s progress, priorities and limits.',
    developmentItems: { development: 'Dated milestones and ecosystem progress.', roadmap: 'Priorities and next steps, with no committed release dates.', protocol: 'Specifications, architecture and the historical Kleis M0–M5 kit.', recovery: 'Tools and guidance for independent recovery.' },
    technical: 'Kleis technical reference', security: 'Security', risks: 'Risks', verification: 'Tests and verification',
    repository: 'GitHub organization', repositoryNote: 'The development repositories remain private at this stage.',
    latest: 'Latest progress', readJournal: 'Read the development journal', seeRoadmap: 'See the roadmap',
    how: 'How it works', related: 'Related resources', allProjects: 'All projects',
    libraryAccess: 'Explore the library', developmentAccess: 'Follow development',
    principles: 'Our principles', aboutItems: { manifesto: 'The philosophy behind the project.', donations: 'Support the free project voluntarily.' },
    contact: 'Contact', generalContact: 'General contact', report: 'Report a vulnerability privately',
    systems: 'Autarké Systems', systemsLead: 'Autarké’s independent software studio, currently in preparation. Its professional activity will be separate from the free project and its donations.',
    breadcrumb: 'Breadcrumb', footer: 'Site index', learn: 'Library', aboutLabel: 'Autarké',
  },
};
