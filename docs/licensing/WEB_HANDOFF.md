<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
# Referencias para la web / Website references

L0 · 2026-12-15 · [Política / Policy](../../LICENSING.md) · [Inventario / Inventory](COMPONENTS.md)

| Ubicación / Location | Español | English |
| --- | --- | --- |
| Pie / Footer | Licencias · Política de marca · Avisos de terceros | Licensing · Trademark policy · Third-party notices |
| Transparencia / Transparency | Código web, motor y recuperación (MIT). Aplicaciones oficiales (GPL-3.0-only). Documentación, Knowledge y Virgil (CC BY-SA 4.0). | Website code, engine and recovery (MIT). Official applications (GPL-3.0-only). Documentation, Knowledge and Virgil (CC BY-SA 4.0). |
| Compromiso / Commitment | Las versiones oficiales son gratuitas. El proyecto se financia exclusivamente con donaciones voluntarias en Bitcoin y prescinde de suscripciones, publicidad, funciones premium, telemetría comercial y venta de datos. Los derechos comerciales de terceros se rigen por la licencia de cada componente. | Official releases are free of charge. The project is funded exclusively by voluntary Bitcoin donations, with no subscriptions, advertising, premium features, commercial telemetry or data sales. Third-party commercial rights follow each component’s license. |

Los destinos de referencia son [licencias ES](../es/LICENSING.md), [EN](../../LICENSING.md), [marca ES](../es/TRADEMARKS.md), [EN](../../TRADEMARKS.md), [avisos ES](../es/THIRD_PARTY_NOTICES.md) y [EN](../../THIRD_PARTY_NOTICES.md). El equipo web asignará URLs públicas cuando se autorice la puesta en línea. Sustituir las dos frases pendientes en `website/src/content.mjs`, añadir pares ES/EN equivalentes y conservar enlaces de idioma y contraste.

Reference destinations are the language-specific project documents above. Add equivalent routes and language switches when publication is authorized. Include a license, verified attribution and changes notice as applicable in standalone Knowledge/Virgil resources, consolidated Markdown and each locale ZIP. Keep MIT code, CC BY-SA copy, and brand assets separately identified in mixed output, including the CSS, HTML and generated downloads. Preserve third-party recovery notices in any offline HTML download. Carry GPLv3 terms and Corresponding Source arrangements with official binaries if and when offered. Check the original centaur’s clearance before distributing the favicon, wordmark and variants. Rebuild and validate the final release package after integration.

## Vercel · Configuración / Configuration

| Ajuste / Setting | Valor / Value |
| --- | --- |
| Root Directory | `website` |
| Framework Preset | Other |
| Install Command | `npm ci` |
| Build Command | `npm run build` |
| Output Directory | `dist` (relativo a `website/` / relative to `website/`) |
| Node.js | Una versión admitida que cumpla `>=20` / supported release satisfying `>=20` |
| Validación local / Local validation | `npm test` después de compilar / after build |

La compilación desde el inventario de L0.2 verificó estos ajustes y las cuatro imágenes de W2. La entrega pública de W2 sigue pendiente de un punto de entrada público y de integrar avisos y licencias en la web y sus descargas. / A build from the L0.2 allowlist verified these settings and the four W2 images. A public W2 release still needs a public build entry point and integration of licenses and notices in the website and its downloads.

[Configuración de compilación / Build configuration](https://vercel.com/docs/builds/configure-a-build)

## L0.2

El inventario incorpora los cuatro PNG exactos ya seleccionados por W2, sin modificar imágenes, fuentes ni generador. El JPEG maestro y las demás propuestas se conservan localmente. La inclusión de los PNG en el inventario para una futura publicación de Autarké Project no concede una licencia general sobre la identidad. El generador sigue siendo de revisión y emite `noindex, nofollow`. / The allowlist carries the four exact PNGs already selected by W2, with no changes to images, website sources or the generator. The master JPEG and other proposals remain local. Inclusion of the PNGs for future Autarké Project publication grants no general license to the identity. The build remains a review build and emits `noindex, nofollow`. [Procedencia / Provenance](../../TRADEMARKS.md)

## W4 · Configuración prevista / Planned build settings

| Campo / Field | Valor / Value |
| --- | --- |
| Repository | `AlexLaraMerino/autarke` |
| Framework Preset | `Other` |
| Root Directory | `website` |
| Include files outside the root directory in the Build Step | Enabled |
| Install / Build / Output | `npm ci` / `npm run build` / `dist` |
| Production Branch | `main` |

La compilación lee contratos, código, licencias, inventario y vectores del mismo repositorio por encima de `website/`. En Vercel, mantener habilitada **Include files outside the root directory in the Build Step** en Root Directory. Se comprobó la opción en la documentación oficial el 16 de diciembre de 2026 y se reprodujo el build local. Sin crear proyecto ni despliegue. / The build reads contracts, code, licenses, inventory and vectors above `website/` in the same repository. Keep **Include files outside the root directory in the Build Step** enabled under Root Directory. Verified against current official build documentation on 16 December 2026 and tested locally. No project or deployment was created. [Vercel build configuration](https://vercel.com/docs/builds/configure-a-build#root-directory)
