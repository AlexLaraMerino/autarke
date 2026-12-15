<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->
# Autarké G0.2 · Privacidad de Git y revisión de publicación

[English](../../G0_2_CLOSURE.md) · 15 de diciembre de 2026

G0.3 actualiza el estado de Git y sustituye los casos HKDF y HMAC externos. [Cierre G0](G0_CLOSURE.md)

**Commit inicial.** `b6478ed41a61deebdab436bb16e7ff171f5586f020b0bfda1e242074ab7204e5`. El autor y el registrador usan Alejandro Lara <109611424+AlexLaraMerino@users.noreply.github.com>. La configuración de Git se actualizó solo en este repositorio. El commit anterior y el revisado conservan el mismo mensaje y el árbol exacto de 182 rutas `d86e6153bdc15de7d449f8cf211df5a7cfb40d21ee52aec5b3f214c5a51d6aa9`. Se mantienen SHA-256, `main` y el `origin` oficial. Solo `main` referencia la raíz revisada. El objeto anterior permanece en local fuera de las referencias de publicación. El buzón oficial para vulnerabilidades es [alejandro.lara@almadomum.com](mailto:alejandro.lara@almadomum.com). Envía los informes por privado y mantén los detalles sensibles fuera de GitHub Issues. [Política de seguridad](SECURITY.md)

**Avisos de terceros.** Se reproduce el aviso MIT de Trezor para los dos casos BIP39 verificados. Para Ed25519 consta el crédito directo del corpus y la declaración de dominio público de la fuente original. Sigue pendiente confirmar la aplicación de los términos históricos del IETF a los datos HKDF y HMAC tal como se incorporaron. Los casos oficiales se conservan localmente mientras se obtiene confirmación o se autorizan sustitutos de cobertura equivalente verificados de forma independiente. Se preservan ambos casos HPKE propios y las pruebas actuales. [Revisión por fuente](THIRD_PARTY_NOTICES.md) · [Inventario de componentes](../licensing/COMPONENTS.md)

**Inventario de publicación.** El [índice candidato de 184 rutas](../licensing/PUBLICATION_FILES.txt) incluye dos informes de cierre nuevos y los cambios documentales enumerados abajo. El árbol del commit conserva 182 rutas. Se examinó el índice y el contenido de todos los commits alcanzables en busca de rutas privadas, credenciales y correos no autorizados. El correo personal anterior está ausente de ambos. El commit obsoleto queda fuera del conjunto de publicación. [Revisión de secretos](../licensing/SECRET_REVIEW.md)

**Regresión.** Desde una exportación de las fuentes pasaron 8 pruebas por defecto de Rust, 17 unitarias de soberanía, el ejecutor sin red con 10 pruebas Python/Rust y las pruebas nativas Swift de archivos y FFI, 40 pruebas Python, 4.875 casos Rust/Python por implementación y la suite JavaScript. Coinciden las sumas de los vectores congelados de derivación v1 y M5. La prueba de documentación `sovereign::interpolation` reprodujo E0433 con `sovereign` y pasó con `sovereign,gf256/thread-rng` en la ejecución de diagnóstico. Se preservó la configuración de producción. W2 pasó la instalación, compilación y validación desde la exportación, con 57 páginas, 2.184 referencias locales, 56 alternos recíprocos y 20 pares de contraste. Los cambios preparados se limitan a documentación y al inventario de texto.

**Ajustes de Vercel.** Repositorio `AlexLaraMerino/autarke`, preset `Other`, raíz `website`, instalación `npm ci`, compilación `npm run build`, salida `dist`, rama de producción `main`, dominio futuro `autarkeproject.org`. La validación local confirmó la compilación y las directivas de revisión `noindex, nofollow`. Estas directivas solicitan a los rastreadores que las respeten que eviten indexar y seguir enlaces. El control de acceso es independiente. [Configuración de compilación](https://vercel.com/docs/builds/configure-a-build)

**Decisiones del propietario.** Aprobar por separado cualquier commit documental posterior. Confirmar el permiso para los dos casos RFC pendientes o autorizar sustitutos equivalentes. Completar la revisión independiente, aceptar W2 antes de la publicación de la web y autorizar expresamente la publicación. El canal macOS se decide antes de distribuir binarios. No se hicieron push, despliegues ni cambios de DNS. M6 sigue en pausa.

## Rutas exactas preparadas

```text
G0_2_CLOSURE.md
L0_CLOSURE.md
SECURITY.md
THIRD_PARTY_NOTICES.md
docs/es/G0_2_CLOSURE.md
docs/es/L0_CLOSURE.md
docs/es/SECURITY.md
docs/es/THIRD_PARTY_NOTICES.md
docs/licensing/COMPONENTS.md
docs/licensing/DEPENDENCIES.md
docs/licensing/PUBLICATION_FILES.txt
docs/licensing/SECRET_REVIEW.md
```
