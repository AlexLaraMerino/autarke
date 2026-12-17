# Simulacros de recuperación

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Un ensayo convierte una promesa de respaldo en evidencia de recuperación. Hazlo en un entorno separado con archivos y credenciales ficticios.

## Objetivos de aprendizaje {#objectives}

Ensaya restauración aislada, verifica los archivos previstos y documenta tiempos y fallos observados.

## Cómo funciona {#concepts}

**Preparación.** Crea dos archivos ficticios y guarda un manifiesto con sus hashes. Inventaría copia, lector, versión y materiales de acceso ficticios. **Pérdida simulada.** Aparta el entorno original y declara que un medio falta. **Restauración.** Trabaja en otra máquina o VM sin acceso de escritura al original. Usa una ruta prevista por las instrucciones. **Validación.** Compara hashes, cantidad, permisos relevantes y capacidad de abrir los archivos. **Cierre.** Anota tiempos, incidencias, dependencia más frágil y fecha del siguiente ensayo.

## Ejercicio práctico {#exercise}

Repite el caso con una copia de versión anterior y después con un lector distinto compatible. Registra una tabla de fecha, escenario, objetivo, tiempo, resultado y corrección. Incorpora las mejoras a las instrucciones y vuelve a ensayar cuando cambie el entorno.

## Riesgos, límites y errores frecuentes {#limits}

Abrir un único archivo no prueba la recuperación completa. Un simulacro puede escribir sobre datos si comparte carpetas y permisos con el origen. Nunca uses contraseñas, semillas ni archivos reales en un ejercicio educativo.

## Pregunta frecuente {#faq}

**¿Cómo sé si el ensayo pasó?** Los archivos previstos se abren y coinciden, se respetan los límites del escenario y puedes explicar qué versión recuperaste y cuánto tardó.

## Referencias {#references}

- [NIST SP 800-34 Rev. 1 · Contingency planning](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-34r1.pdf)
- [CISA · StopRansomware guide](https://www.cisa.gov/stopransomware/ransomware-guide)

## Capítulos relacionados {#related}

- [Respaldos cifrados](d03-backups.md)
- [Construir una estrategia personal](a06-strategy.md)
- [Glosario bilingüe](glossary.md)
