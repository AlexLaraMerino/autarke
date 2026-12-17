# Criptografía poscuántica

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Avanzado

Prepara migraciones según la vida útil de los datos y la evidencia disponible. Evita poner fecha a un ordenador cuántico capaz de romper sistemas desplegados o atribuir resistencia cuántica a Autarké.

## Objetivos de aprendizaje {#objectives}

Distingue Shor de Grover e identifica los datos y usos criptográficos que priorizarías en una migración.

## Cómo funciona {#concepts}

En un ordenador cuántico suficientemente capaz, Shor amenaza problemas como factorización y logaritmo discreto, base de RSA y criptografía de curva elíptica. Grover da una ventaja cuadrática ideal para búsqueda genérica; el coste físico y la interacción con parámetros simétricos requieren análisis, y el efecto no equivale al de Shor. Los equipos actuales no han demostrado romper esos sistemas desplegados con tamaños criptográficos. Almacenar hoy tráfico cifrado para descifrarlo en el futuro importa si el dato seguirá siendo sensible. NIST publicó FIPS 203 para ML-KEM, FIPS 204 para ML-DSA y FIPS 205 para SLH-DSA. IR 8547 final describe criterios de transición, que no constituyen una fecha predictiva.

## Ejercicio práctico {#exercise}

Haz inventario de un sistema ficticio: dónde intercambia claves, dónde firma y cuánto tiempo importan los datos. Señala implementaciones y formatos que pueden migrar. Define pruebas de interoperabilidad, rotación y reversión que eviten degradación. Prioriza datos con larga vida útil y dependencias difíciles de actualizar.

## Riesgos, límites y errores frecuentes {#limits}

Agregar algoritmos nuevos sin soporte, pruebas o controles de degradación puede introducir más fallos que los que reduce. No supongas que cambiar el cifrado de un componente cubre firmas, protocolos, respaldos y mano de obra de una migración.

## Pregunta frecuente {#faq}

**¿Qué significa agilidad criptográfica?** Poder cambiar algoritmos, claves, parámetros y formatos con un inventario y un proceso de pruebas, sin perder datos ni aceptar retrocesos inseguros.

## Referencias {#references}

- [NIST · Post-quantum cryptography project](https://www.nist.gov/pqcrypto)
- [NIST FIPS 203 · ML-KEM](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.203.pdf)
- [NIST FIPS 204 · ML-DSA](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.204.pdf)
- [NIST FIPS 205 · SLH-DSA](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.205.pdf)
- [NIST IR 8547 · Transition to post-quantum cryptography standards](https://nvlpubs.nist.gov/nistpubs/ir/2026/NIST.IR.8547.pdf)

## Capítulos relacionados {#related}

- [Criptografía moderna](e05-cryptography.md)
- [La seguridad como proceso](e07-process.md)
- [Glosario bilingüe](glossary.md)
