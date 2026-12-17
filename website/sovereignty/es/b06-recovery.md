# Recuperación e independencia

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Comprueba una restauración completa y registra los parámetros que necesita. Dos aplicaciones pueden aceptar las mismas palabras y producir resultados distintos.

## Objetivos de aprendizaje {#objectives}

Enumera los parámetros que necesita una restauración y elige una comprobación pública del resultado.

## Cómo funciona {#concepts}

Además de la frase, pueden importar passphrase, derivación, red, tipo de salida, cuentas y política de firmas. Los descriptores describen condiciones de gasto y derivación, aunque un descriptor puede contener información sensible. Registra el estándar y las versiones compatibles. Un dispositivo de repuesto útil debe permitir verificar resultados sin activar una dependencia inesperada.

## Ejercicio práctico {#exercise}

En un entorno de prueba, usa materiales ficticios y restaura con una implementación compatible distinta. Compara dos direcciones públicas esperadas y el contexto de la cuenta. Registra las discrepancias sin escribir palabras reales. Para multisig ficticia incluye los conjuntos necesarios y ensaya la ausencia de una clave.

## Riesgos, límites y errores frecuentes {#limits}

Una cartera restaurada aparentemente vacía puede indicar red, cuenta o passphrase incorrectas. Nunca intentes resolverlo introduciendo una frase real en herramientas aleatorias. Evita probar sobre la única copia disponible.

## Pregunta frecuente {#faq}

**¿Puedo conservar solo las palabras?** A veces los parámetros están implícitos en una aplicación concreta. Para independencia, documenta lo necesario para interpretar las palabras y compruébalo con otra implementación.

## Referencias {#references}

- [Bitcoin BIPs · BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki)
- [Bitcoin BIPs · BIP32](https://github.com/bitcoin/bips/blob/master/bip-0032.mediawiki)
- [Bitcoin BIPs · BIP380 output script descriptors](https://github.com/bitcoin/bips/blob/master/bip-0380.mediawiki)

## Capítulos relacionados {#related}

- [Frases semilla](b03-seeds.md)
- [Simulacros de recuperación](d07-drills.md)
- [Glosario bilingüe](glossary.md)
