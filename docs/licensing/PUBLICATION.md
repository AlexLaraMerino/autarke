<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
# Preparación para publicar / Publication readiness

L0 · 2026-12-15 · [Licencias](../../LICENSING.md) · [Inventario](COMPONENTS.md) · [Dependencias](DEPENDENCIES.md) · [Referencias web](WEB_HANDOFF.md)

## Revisión inicial L0 · Español

**Publicación pendiente de autorización y revisión del paquete final.** La revisión leyó el árbol fuente, los manifiestos y los metadatos de dependencias, e inspeccionó nombres y extensiones en árboles de compilación. Se buscaron patrones de credenciales conocidas y rutas personales en los candidatos textuales. La coincidencia de patrones no sustituye un escaneo del paquete final, la revisión de los fixtures ni una inspección visual de imágenes. Los artefactos, bases de datos del Llavero y credenciales de firma se excluyen por su naturaleza. La revisión no abrió material privado de firma ni volcó registros de usuario.

| Acción | Rutas y evidencia |
| --- | --- |
| Candidatos de código y documentación | Usar la lista por ruta de [componentes](COMPONENTS.md), confirmar titulares, dependencias, archivos mixtos y exclusiones antes de incorporar. Mantener el contacto de seguridad y la revisión independiente como puertas de publicación existentes. |
| Revisar o sanear | `MACOS_BUILD.md`, `MILESTONE_REPORT.md`, sus pares en `docs/es/` y `website/W0-W1.md` contienen rutas personales. Sustituirlas por rutas relativas o ejemplos antes de distribuir. Revisar también referencias a identidad de firma, cuentas, IDs de equipo y dispositivos. |
| Excluir compilaciones | `build/`, `core/target/`, `website/dist/`, `website/website-W2/`, `website/website-W2.zip`, `.venv/`, `node_modules/`, `__pycache__/`, `.DS_Store`, configuraciones locales y derivados de QA. Se encontraron 13 `embedded.provisionprofile` en `build/`, junto con bundles firmados, informes de aceptación, logs y datos generados de QA. Excluir esos árboles completos, aunque parte de su contenido sea ficticio. |
| Excluir credenciales y material de dispositivo | Perfiles, certificados/identidades privadas y contenedores de firma (`.p12`, `.pfx`, claves y almacenes), `.env`, configuraciones con tokens, datos del Llavero y sus logs, credenciales, semillas, respaldos, partes, bóvedas, registros privados y capturas que los muestren. Nunca extraer secretos del Llavero para revisarlos. Revisar perfiles, entitlements, xattrs y metadatos del artefacto específico si se distribuye una aplicación firmada. |
| Revisar imágenes | `docs/screenshots/`, `website/review/` y `website/brand/` requieren revisión visual y de metadatos. Confirmar datos ficticios, identidad de marca y derechos sobre lo representado. El original y las propuestas gráficas permanecen fuera del paquete fuente hasta el cierre de procedencia. |
| Revisar pruebas | Confirmar que los vectores propios se regeneran con datos sintéticos, que no contienen claves reales y que los anclajes externos tienen los avisos adecuados. La semilla de ejemplo de longitud 24 en los fixtures está expuesta deliberadamente como dato ficticio. Mantener separados los datos de pruebas privadas y de aceptación. |
| Revisar historial | En la copia indicada no se detectó repositorio Git mediante `git rev-parse`, ni `.git` de raíz o de la web. Si se usa otra copia, revisar todos los refs y su historia, incluidos blobs borrados, etiquetas, stashes, Git LFS, submódulos y remotos. Revocar o rotar credenciales reales si se descubre una exposición. |

## Initial L0 review · English

**Publication is pending separate authorization and review of the final package.** L0 examined the source tree, dependency manifests and metadata, and names and extensions in build trees. Candidate text was scanned for common credential patterns and personal paths. Perform a fresh scan of the final package and review fixtures and images. Build outputs, Keychain databases and signing credentials are excluded by category. The review did not open private signing material or dump user records.

| Action | Paths and evidence |
| --- | --- |
| Source and documentation candidates | Use the [path inventory](COMPONENTS.md), then verify copyright notices, dependency obligations, mixed files and exclusions. Retain the existing security contact and independent review release gates. |
| Review or redact | `MACOS_BUILD.md`, `MILESTONE_REPORT.md`, their counterparts under `docs/es/`, and `website/W0-W1.md` contain personal paths. Replace them with relative or example paths. Check developer identities, account and team identifiers and device references. |
| Exclude build outputs | `build/`, `core/target/`, `website/dist/`, `website/website-W2/`, `website/website-W2.zip`, `.venv/`, `node_modules/`, `__pycache__/`, `.DS_Store`, local configuration and QA outputs. The `build/` tree includes 13 embedded provisioning profiles, signed bundles, acceptance reports, logs and QA data. Exclude the whole tree even where data is fictional. |
| Exclude credentials and device data | Profiles, private certificates and signing identities, `.p12` and `.pfx` containers, keys and stores, `.env`, files with tokens, Keychain data and logs, credentials, seeds, vault backups, recovery shares, private records and screenshots that display them. Keep Keychain secrets out of the scan output. Review profiles, entitlements, extended attributes and artifact metadata for any signed application selected for distribution. |
| Review images and tests | Inspect `docs/screenshots/`, `website/review/` and `website/brand/` visually and for metadata. Confirm synthetic fixtures and the relevant notices for external anchors. Keep the centaur source and proposals out of the source package until provenance is complete. |
| Review history | `git rev-parse` found no repository in this copy. No root or web `.git` was found. For any alternate repository, inspect all refs and history including deleted blobs, tags, stashes, LFS, submodules and remotes. Revoke or rotate exposed live credentials. |

## Decisiones registradas en L0 / Decisions recorded in L0

| Asunto / Item | Cierre requerido / Required before release |
| --- | --- |
| Titularidad / Copyright | Identificar titulares, años y atribuciones MIT, GPL y CC, incluida la documentación y sus traducciones. Confirm verified holders, years and attribution for each relevant work. |
| Distribución macOS / macOS distribution | Elegir canal y revisar GPLv3 §§5, 6 y 10 con los términos reales. La firma local de QA no autoriza distribución. Evaluate direct Developer ID/notarization and any proposed App Store channel separately, including further restrictions and installation requirements where applicable. [Apple program terms](https://developer.apple.com/support/terms/) · [Apple standard EULA](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/) · [GPLv3](../../LICENSES/GPL-3.0-only.txt) |
| Dependencias / Dependencies | Resolver los pendientes del [informe](DEPENDENCIES.md), conservar avisos originales y construir el paquete de notices a partir del artefacto real, destino y features efectivos. Finalize notices for the actual runtime and corresponding-source package. |
| Identidad / Identity | Confirmar procedencia, contrato aplicable y titularidad de aportes humanos, revisar signos anteriores y autorizar cada activo publicado. Verify provenance and use rights for published assets before making exclusivity or permission claims. [Política / Policy](../../TRADEMARKS.md) |
| Exportación / Export | Armar un árbol explícito por lista de inclusión. Revisar archivos ocultos, enlaces, ZIP y metadatos, escanear secretos y verificar que cada binario o descarga lleve avisos, fuentes o enlaces adecuados. Review the exact release tree and archive entries before any upload, and obtain owner authorization. |

## L0.2 · Inventario definitivo de fuentes / Final source allowlist

[182 rutas exactas / 182 exact paths](PUBLICATION_FILES.txt) · [Revisión de secretos / Secret review](SECRET_REVIEW.md) · [Cierre EN](../../L0_CLOSURE.md) · [Cierre ES](../es/L0_CLOSURE.md)

La lista incluye el vector HPKE propio y cuatro PNG de W2 necesarios para su compilación. Se mantienen fuera el vector externo, el JPEG maestro, las demás propuestas, los informes locales con rutas personales, las capturas, los perfiles y las salidas de compilación. El aviso del propietario está confirmado para las aportaciones originales cuyos derechos le correspondan. La creación del repositorio y la publicación requieren autorización separada. / The allowlist includes the original HPKE fixture and the four existing W2 PNGs needed to build. The external fixture, master JPEG, remaining proposals, local reports with personal paths, screenshots, provisioning profiles and build outputs stay out. The owner notice is confirmed for original contributions whose rights belong to the owner. Creating a repository and publishing require separate authorization.

## BTC.2 · Donaciones firmadas / Signed donations

El inventario incorpora únicamente los cuatro archivos públicos autorizados, las guías bilingües, los QR locales, el generador y el informe BTC.2. La verificación OpenPGP, la validación del formato y la decodificación de los QR se registran en [BTC.2](../../website/BTC.2.md). El dictamen QA.3 sigue vigente. / The allowlist adds only the four authorized public files, bilingual guides, local QR images, generator and BTC.2 report. See BTC.2 for validation and pending checks. The QA.3 verdict still applies.
