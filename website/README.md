# Autarké Web · revisión 3.0

Web estática bilingüe de `autarkeproject.org`. La revisión 2.0 presenta Autarké como ecosistema y conserva la identidad visual, las rutas previas y las descargas de W0–W4. Las páginas de Kleis, Cockroach, HounDog, diario y hoja de ruta separan el estado actual de la referencia técnica histórica. Las aplicaciones siguen siendo experimentales.

## Organización 3.0

- Cuatro entradas principales: Proyectos, Biblioteca, Desarrollo y Nosotros, con navegación contextual y migas de pan.
- La portada presenta los tres proyectos del ecosistema; las fichas separan propósito, funcionamiento, estado y recursos.
- Se mantienen las rutas, anclajes, descargas y contenido técnico de 2.0, así como la identidad visual y las dos versiones lingüísticas.
- Los iconos de Kleis, Cockroach y HounDog proceden de los SVG cuadrados aprobados por el propietario; los tres se conservan sin modificación en `brand/projects/` y se sirven localmente en la portada, el índice de proyectos y sus fichas. Los nombres de archivo web están normalizados.
- Autarké Systems se menciona como estudio independiente en preparación, separado de las donaciones y del proyecto libre. No enlaza a una oferta comercial ni publica su web.

## Compilación y vista local

Desde `website/`, usa Node.js **22.x** (la misma versión mayor fijada en `package.json` y Vercel). Si utilizas nvm, ejecuta `nvm use` con el archivo `.nvmrc`; Vercel seguirá aplicando las actualizaciones de mantenimiento de Node 22. Markdown-it se instala con el lockfile y solo se usa al compilar. El HTML generado usa CSS local, tipografías del sistema y cero JavaScript de cliente.

```sh
npm ci
npm run build
npm test
npm run preview
```

Abre `http://127.0.0.1:4173/` o `dist/index.html`. La vista previa necesita Python 3 y escucha en loopback. La compilación local y las vistas de revisión conservan `noindex, nofollow`, directivas de rastreo que no limitan el acceso. Solo `VERCEL_ENV=production` habilita `index, follow`, canonical y hreflang absolutos del dominio oficial, `robots.txt` y `sitemap.xml`. Para ensayar ese modo localmente, usa `VERCEL_ENV=production npm run build` y `VERCEL_ENV=production npm test`; vuelve después a compilar en modo revisión.

## Biblioteca y entregas

- [Soberanía digital en español](sovereignty/es/index.md) · [Digital sovereignty in English](sovereignty/en/index.md).
- `sovereignty/{es,en}/` aporta las mismas fuentes Markdown a las páginas y a las ediciones ZIP de `dist/{es,en}/education/`. Cada ZIP incluye índice, 35 capítulos, áreas, glosario, referencias y licencia, con su SHA-256 junto al archivo.
- `knowledge/{es,en}/` contiene Knowledge 1.0.0 y el prompt Virgil. El generador produce HTML, consolidado, índices LLM y kits con manifiesto y SHA-256. La evaluación reproducible está en `knowledge/evaluation/`.
- `brand/` conserva el JPEG original, las propuestas de 32, 48 y 64 columnas y la identidad aplicada. La web emplea la variante de 48 columnas.
- [W2](W2.md) conserva el registro histórico. [W2.1](W2.1.md) y el [cierre en inglés](W2.1.en.md) describen la biblioteca educativa. [W3](W3.md) y [W3 English](W3.en.md) documentan la revisión de Knowledge y Virgil.
- [Licencias](../LICENSING.md) · [Marca](../TRADEMARKS.md) · [Avisos](../THIRD_PARTY_NOTICES.md) · [Contacto privado de seguridad](../SECURITY.md).

## Configuración de alojamiento

Raíz `website/`, preset Other, instalación `npm ci`, compilación `npm run build` y salida `dist/`. Un alojamiento HTTP puede registrar IP, hora y URL. La revisión de W3 se realizó sin despliegue. Para ensamblar los kits el generador lee las herramientas originales de recuperación desde la raíz del proyecto. En Vercel, la compilación debe tener acceso a archivos del repositorio fuera de `website/` y las variables de sistema deben estar habilitadas; el modo de producción es el único indexable.

## W4 · Protocolo

Protocol Kit ofrece contratos, código y conformidad técnica de M0–M5, separado de Knowledge y de la biblioteca de soberanía. Los ZIP por idioma y sus SHA-256 se generan en `dist/{es,en}/technical/`. Consulta [W4](W4.md), [W4 English](W4.en.md) y [ajustes de Vercel](../docs/licensing/WEB_HANDOFF.md). Mantén habilitado el acceso a archivos del mismo repositorio fuera de `website/` para el build.
