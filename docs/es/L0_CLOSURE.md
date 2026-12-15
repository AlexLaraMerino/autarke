<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
# Autarké L0.2 · Cierre final de licencias

[English](../../L0_CLOSURE.md) · 15 de diciembre de 2026

G0.3 actualiza el estado de Git y sustituye los casos HKDF y HMAC externos. [Cierre G0](G0_CLOSURE.md)

G0.2 actualiza el estado de publicación y de Git descrito abajo. El buzón público de seguridad está establecido y el árbol inicial está registrado con la identidad de privacidad de GitHub. [Cierre G0.2](G0_2_CLOSURE.md)

**Autarké Project** es el nombre público. El propietario confirmó `Copyright (c) 2026 Alex Lara` para las aportaciones originales cuyos derechos le correspondan. La confirmación se incorporó al aviso MIT y a los metadatos SPDX de material propio. Se conservaron los términos y créditos de terceros, incluido el aviso BIP39 integrado en la herramienta de recuperación sin conexión. [Licencias](LICENSING.md) · [Componentes](../licensing/COMPONENTS.md) · [Dependencias](../licensing/DEPENDENCIES.md) · [Avisos de terceros](THIRD_PARTY_NOTICES.md)

**Identidad visual.** El propietario confirmó que el centauro original se generó en ChatGPT a partir de sus instrucciones y sucesivas iteraciones de diseño. El registro de procedencia identifica el JPEG maestro conservado y las adaptaciones existentes de W2. El inventario incluye los dos logos horizontales, el favicon y el pixel art de 48 columnas utilizados por W2. Se conservaron sus bytes y todos los archivos de la web. Las condiciones europeas atribuyen los derechos sobre el resultado entre el usuario y OpenAI en la medida permitida por la ley. Los derechos de autor pueden proteger las aportaciones humanas originales que reúnan los requisitos legales. No se reivindican registro de marca ni exclusividad y no se verificaron la cuenta ni la versión contractual exactas en la fecha de generación. [Política de marca y procedencia](TRADEMARKS.md)

**HPKE.** Dos casos propios con licencia MIT sustituyen al extracto del CFRG en las pruebas Rust y Python. Usan entradas ficticias con el modo Base de RFC 9180, X25519, HKDF-SHA256 y ChaCha20-Poly1305. El generador y el JSON documentan las etiquetas de derivación, entradas, claves públicas, encapsulado y texto cifrado. PyHPKE 0.6.4 reproduce, cifra y descifra los casos. La implementación independiente Rust hpke 0.13.0 verifica ambas claves públicas y descifra el mismo texto cifrado. El extracto anterior se conserva localmente. Los vectores congelados de derivación v1 y M5 conservan sus sumas SHA-256 anteriores al cambio. En Rust y Python solo se modificó código de pruebas. [Vector](../../tests/vectors/hpke-autarke-base-x25519-chacha.json) · [Generador](../../tests/build_hpke_vectors.py)

## Regresión desde el inventario exacto de fuentes

| Comprobación | Resultado |
| --- | --- |
| Rust por defecto y soberanía | Pasaron 8 pruebas por defecto y 17 unitarias de soberanía |
| Ejecutor soberano sin red | Pasaron 10 pruebas Python/Rust y las pruebas nativas Swift de archivos y FFI bajo el ejecutor existente sin red |
| Python y recuperación JS | Pasaron 40 pruebas Python, 4.875 casos Rust/Python por implementación y los casos JS de interoperabilidad y recuperación |
| Documentación de gf256 | Con `sovereign`, el ejemplo generado de `sovereign::interpolation` falla con E0433 por `shamir` sin resolver. Con `sovereign,gf256/thread-rng` pasa. Esa opción expone el módulo por defecto que referencia el ejemplo upstream. Se reprodujo el fallo documentado y se mantuvo la configuración de producción. |
| Web | Pasaron `npm ci`, `npm run build` y `npm test` con los activos del inventario. Se verificaron 57 páginas HTML, 2.184 referencias locales, 56 alternos recíprocos y 20 pares de contraste. |

## Estado de publicación

El inventario definitivo contiene **182 rutas**. Las compilaciones, los perfiles, datos privados, el extracto HPKE histórico, las capturas y las variantes de marca sin uso se conservan localmente. Esta copia de fuentes carece de historial Git auditable. [Inventario exacto](../licensing/PUBLICATION_FILES.txt) · [Revisión de secretos](../licensing/SECRET_REVIEW.md)

Para publicar en GitHub siguen pendientes el contacto de seguridad, la revisión independiente y la autorización separada. Queda por revisar los demás anclajes de prueba de terceros y completar los avisos de las dependencias que se redistribuyan. Se verificó la configuración de Vercel con `website/` como raíz y `dist` como salida. La compilación pública y la integración de licencias corresponden a W2. La compilación actual emite `noindex, nofollow`. El canal macOS y la conformidad GPL para binarios pueden resolverse antes de publicarlos. No se creó ningún repositorio ni se hicieron commits, push, despliegues o publicaciones. M6 sigue en pausa. [Preparación para publicar](../licensing/PUBLICATION.md) · [Entrega web](../licensing/WEB_HANDOFF.md)
