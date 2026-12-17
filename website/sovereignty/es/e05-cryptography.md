# Criptografía moderna

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Avanzado

Escoge primitivas por la propiedad que aportan. Una huella, una firma y un mensaje cifrado resuelven problemas distintos, incluso cuando todos se representan como bytes.

## Objetivos de aprendizaje {#objectives}

Relaciona primitivas con propiedades, y asigna una función a cada clave, hash, firma y cifrado de un ejemplo.

## Cómo funciona {#concepts}

Entropía describe incertidumbre sobre un valor, no su longitud impresa. Una función hash resume bytes sin secreto; úsala como una huella para comparar, no como una firma. HMAC usa una clave compartida para autenticar un mensaje. HKDF extrae y expande material para claves de usos separados con contexto; no convierte una contraseña débil en una fuente fuerte. El cifrado simétrico usa claves compartidas y el cifrado autenticado también verifica cambios y datos asociados. La criptografía asimétrica usa pares de claves. Firmas permiten verificación pública; un intercambio o encapsulación establece material compartido y exige autenticar a las partes cuando el contexto lo requiera.

## Ejercicio práctico {#exercise}

Dibuja un envío ficticio con sobre, etiqueta de destino y precinto. Asocia confidencialidad al sobre y autenticación a la comprobación del precinto, luego identifica dónde falla la analogía: cualquiera puede imprimir un precinto visual, mientras un verificador criptográfico usa una clave y unos datos concretos. Para Autarké consulta su especificación cuando quieras ver parámetros y decisiones de uso propias.

## Riesgos, límites y errores frecuentes {#limits}

Reutilizar un nonce bajo la misma clave puede romper ciertos modos; aplicar un hash rápido a una contraseña es insuficiente ante muchas adivinaciones. Evita diseñar un protocolo combinando nombres de algoritmos sin especificar claves, contexto, autenticación, errores y recuperación.

## Pregunta frecuente {#faq}

**¿Puedo usar un hash para guardar una contraseña?** Para verificarlas se usan esquemas específicos con sal y coste adecuados. Un hash rápido sin ese diseño facilita comprobar muchas hipótesis.

## Referencias {#references}

- [NIST FIPS 180-4 · Secure Hash Standard](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.180-4.pdf)
- [RFC 2104 · HMAC](https://www.rfc-editor.org/rfc/rfc2104.html)
- [RFC 5869 · HKDF](https://www.rfc-editor.org/rfc/rfc5869.html)
- [RFC 5116 · Authenticated encryption](https://www.rfc-editor.org/rfc/rfc5116.html)
- [RFC 9180 · HPKE](https://www.rfc-editor.org/rfc/rfc9180.html)

## Capítulos relacionados {#related}

- [Claves públicas y privadas](b02-keys.md)
- [Criptografía poscuántica](e06-quantum.md)
- [Glosario bilingüe](glossary.md)
