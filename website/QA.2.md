# Autarké Web · QA.2

## Cierre / Closure

**ES.** Se revisó la web local bilingüe con WCAG 2.2 AA como objetivo. Se corrigieron bloqueos de foco y reflujo en la presentación. La confirmación de locución con VoiceOver y la comprobación de la futura infraestructura quedan pendientes. Este informe cubre el sitio construido y las rutas probadas.

**EN.** The bilingual local website was reviewed against a WCAG 2.2 AA target. Focus and reflow issues in presentation were fixed. VoiceOver speech verification and checks of the eventual hosting environment remain pending. This report covers the built website and routes exercised. [WCAG 2.2](https://www.w3.org/TR/WCAG22/)

## Compatibilidad / Compatibility

macOS 27.0.1 (26A434), Apple Silicon. Las dimensiones son simuladas / Viewports were simulated.

| Browser | Desktop 1440 × 1000 | Tablet 768 × 1024 | Mobile 320 × 780 | Scope |
| --- | --- | --- | --- | --- |
| Chrome 159.0.8154.107 | Light and dark | Light and dark | Light and dark | 882 automated loads across all 147 pages; targeted keyboard, downloads and axe |
| Playwright WebKit 26.0 | Light and dark | Light and dark | Light and dark | 882 automated loads; targeted keyboard and downloads |
| Safari 27.0.1 | Native macOS window | Pending in native Safari | Pending in native Safari | Manual ES/EN Virgil, language switch, accessibility tree and table on Feature status; keyboard skip to main |
| Firefox 146.0.1 test build | Pending | Pending | Pending | Headless launch failed in this environment, with sandbox and rendering errors |

Las rutas revisadas incluyeron inicio y selector de idioma, proyecto/manifiesto, soberanía digital, capítulos, rutas de aprendizaje, glosarios, Knowledge, Virgil, Protocol, descargas, seguridad y riesgos. Las licencias se sirvieron como archivos de texto. La ruta inexistente devolvió un 404 del servidor local de prueba; no hay una página de error propia en el árbol estático. / Coverage included home and language selector, project/manifesto, digital sovereignty, chapters, learning paths, glossaries, Knowledge, Virgil, Protocol, downloads, security and risks. Licenses were served as text files. A missing route returned a 404 from the local test server; the static tree has no custom error page.

## Accesibilidad / Accessibility

| Área / Area | Evidencia / Evidence | Resultado / Result |
| --- | --- | --- |
| Teclado, salto y foco / Keyboard, bypass and focus | Virgil ES/EN, quick links, language and download; mobile disclosures with Enter and Space; mobile focus traversal; native Safari Option–Tab then Return on Feature status | Skip moves to main, mobile menu expands and collapses, focus visible on tested controls. Open menu no longer sits over adjacent links. |
| Encabezados, regiones e idioma / Headings, landmarks and language | DOM across both engines; native Safari accessibility tree on Virgil and Feature status | One main heading per page, no heading-level jumps in main, page language and reciprocal alternates. Table exposed in native Safari tree. |
| Alternativas e identidad / Alternatives and visual identity | DOM presence of image alternatives; review of sampled page layouts and assets | Wordmark and centaur described, decorative marks hidden from assistive technology where marked. Existing artwork retained. |
| Contraste y movimiento / Contrast and motion | 20 static palette checks; axe on sampled Chrome pages in light and dark; reduced-motion media query | Automated samples and palette checks passed after corrections. |
| Reflujo y ampliación / Reflow and resize | Full layout sweep at 320 CSS px; targeted 200% root text-size simulation in formats | Page-wide horizontal overflow removed. Wide code and table content can scroll within their regions. |
| Tablas y código / Tables and code | Named scroll regions, native tables with column headers, Chrome keyboard horizontal scrolling in format diagrams | Regions and code can receive focus; the arrow key scrolls long code. |
| Descargas / Downloads | Static links plus keyboard-triggered Ready-to-Use in both engines | Local download targets resolve; ES/EN filenames confirmed. |
| VoiceOver en Safari / VoiceOver in Safari | Audio capture unavailable in this review environment | Pending actual speech, rotor and table-header announcements. The review ZIP contains the manual procedure and observations to record. |

## Hallazgos / Findings

| ID | Prioridad / Priority | Resultado / Disposition |
| --- | --- | --- |
| QA.2-01 | P1 | Bloques de código desplazables inaccesibles mediante teclado en las páginas de formatos ES/EN. Ahora reciben foco y se probó el desplazamiento con flecha. / Scrollable code lacked keyboard access in both formats pages. Code now receives focus and arrow-key scrolling passed. |
| QA.2-02 | P1 | El menú compacto abierto ocultaba enlaces que recibían foco. Ahora ocupa su espacio en el flujo. / The expanded compact menu covered links receiving focus. The menu now participates in layout. |
| QA.2-03 | P1 | La página de formatos desbordaba a 320 px con texto al 200 %. Se ajustó el reflujo de la cabecera y el desplazamiento de tablas. / Formats overflowed at 320 px with text at 200%. Header wrapping and table scrolling were corrected. |
| QA.2-04 | P1 pendiente / open | Falta comprobar VoiceOver con locución real. / Real VoiceOver speech verification remains open. |
| QA.2-05 | P2 pendiente / open | Firefox sin validación por fallo de lanzamiento; comprobar en un entorno compatible. / Firefox remains unverified because its test launch failed. |
| QA.2-06 | P2 pendiente / open | Validar página de error, código HTTP y privacidad cuando exista alojamiento. El servidor de prueba no certifica el comportamiento del anfitrión. / Verify the error response, HTTP status and privacy when hosting is available. The local test server does not establish host behavior. |

**Editorial.** Se compararon nombres, versiones, alcance experimental y distinción entre M0–M5, M6 en pausa y M7 pendiente. Knowledge 1.0.0, las instrucciones de Virgil 1.1.0 y las fuentes normativas se conservaron. No se registró una discrepancia normativa nueva que requiera decisión. / The review compared names, releases, experimental scope and the distinction between M0–M5, paused M6 and pending M7. Knowledge 1.0.0, Virgil 1.1.0 instructions and normative sources were preserved. No new normative discrepancy requiring a decision was identified.

**Privacidad y portabilidad / Privacy and portability.** Las cargas probadas usaron únicamente recursos locales y no detectaron cookies ni almacenamiento web. El sitio HTML no carga scripts externos ni formularios y las hojas de estilo usan tipografías del sistema. Los enlaces externos se activan al elegirlos; su destino y el futuro alojamiento quedan fuera de la comprobación. El HTML de recuperación independiente, descargado del Knowledge Kit, reprodujo 27 vectores ficticios desde `file://` en Chrome y WebKit sin solicitudes remotas. Se comprobaron los seis ZIP, manifiestos y sumas y los destinos de descarga. / Tested page loads used local resources only, with no cookies or web storage detected. The site HTML loads no external scripts or forms and uses system fonts. External destinations are user-initiated and future hosting remains outside this check. Standalone recovery HTML from the Knowledge Kit reproduced 27 fictional vectors via `file://` in Chrome and WebKit with zero remote requests. All six ZIPs, manifests, checksums and download destinations were checked.

**Pruebas pendientes / Outstanding checks.** VoiceOver con locución, Firefox, validación de Safari nativo para las dimensiones tablet y móvil, dispositivos físicos, y el entorno de alojamiento. El sitio conserva `noindex, nofollow`. / VoiceOver speech, Firefox, native Safari tablet and mobile widths, physical devices, and production hosting. The site retains `noindex, nofollow`.
