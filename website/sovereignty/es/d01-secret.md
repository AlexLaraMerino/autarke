# Qué significa preservar un secreto

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Introductorio

Un secreto preservado debe seguir disponible para quien lo necesita y fuera del alcance ajeno. Confidencialidad, disponibilidad, integridad y autenticidad pueden exigir medidas distintas.

## Objetivos de aprendizaje {#objectives}

Aplica confidencialidad, disponibilidad, integridad y autenticidad a un caso de pérdida o exposición.

## Cómo funciona {#concepts}

Confidencialidad limita lectura; disponibilidad permite acceso oportuno; integridad conserva los bytes; autenticidad ayuda a saber si provienen de donde se espera. El cifrado puede proteger una copia robada, pero una clave perdida deja la copia inaccesible. Multiplicar copias reduce algunos fallos e incrementa lugares desde los que puede filtrarse el contenido.

## Ejercicio práctico {#exercise}

Haz cuatro columnas para un documento ficticio. Marca dónde se guarda, quién accede, cómo detectas alteración y qué harías si no abre. Simula inundación y pérdida de una clave por separado. Asigna un punto de revisión a cada medida.

## Riesgos, límites y errores frecuentes {#limits}

Un secreto ilegible tras diez años es un fallo aunque nadie lo haya leído. Un respaldo legible para cualquiera es otro fallo. Evita poner etiqueta reveladora a una caja o guardar todos los medios y claves juntos.

## Pregunta frecuente {#faq}

**¿Cuántas copias necesito?** Depende de qué fallos independientes deseas resistir y cómo limitarás exposición. Un ensayo aporta más que una cifra universal.

## Referencias {#references}

- [NIST SP 800-34 Rev. 1 · Contingency planning](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-34r1.pdf)
- [EFF · Your security plan](https://ssd.eff.org/module/your-security-plan)

## Capítulos relacionados {#related}

- [Medios físicos](d02-media.md)
- [Respaldos cifrados](d03-backups.md)
- [Glosario bilingüe](glossary.md)
