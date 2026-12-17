# Frases semilla

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Distingue entropía aleatoria, frase mnemónica, semilla binaria y clave privada. Aunque se use «semilla» informalmente para todos ellos, intervienen en pasos diferentes.

## Objetivos de aprendizaje {#objectives}

Ordena entropía, checksum, mnemónico y semilla binaria, y explica por qué las palabras no deben elegirse a mano.

## Cómo funciona {#concepts}

BIP39 añade a la entropía unos bits de checksum, divide el resultado en grupos de once bits e indexa una lista de 2048 palabras. Por ejemplo, 256 bits y 8 de checksum producen 24 palabras. La frase y una passphrase opcional se procesan con PBKDF2-HMAC-SHA-512 para producir una semilla de 512 bits. Una cartera puede usarla en una derivación como BIP32. El checksum detecta algunos errores de transcripción y no aporta secreto adicional.

## Ejercicio práctico {#exercise}

Representa el flujo con tarjetas vacías: azar, checksum, palabras, derivación y claves. Etiqueta dónde interviene una passphrase y qué parámetros conservarías. Usa solo marcadores de papel, sin generar una frase real.

## Riesgos, límites y errores frecuentes {#limits}

Escoger palabras a mano crea patrones predecibles. Contrastar frases reales en páginas web puede exponerlas. Una passphrase olvidada puede producir una cartera distinta y aparentemente vacía. Mantén frases diferentes para Bitcoin y Autarké para reducir daños cruzados.

## Pregunta frecuente {#faq}

**¿Una frase válida demuestra que es la correcta?** El checksum prueba coherencia limitada. Verifica cuentas o direcciones públicas conocidas en una recuperación controlada.

## Referencias {#references}

- [Bitcoin BIPs · BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki)
- [Bitcoin BIPs · BIP32](https://github.com/bitcoin/bips/blob/master/bip-0032.mediawiki)

## Capítulos relacionados {#related}

- [Recuperación e independencia](b06-recovery.md)
- [Qué significa preservar un secreto](d01-secret.md)
- [Glosario bilingüe](glossary.md)
