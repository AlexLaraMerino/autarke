# Formatos abiertos y reproducibilidad

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Para preservar datos necesitas saber interpretar sus bytes y conservar lo necesario para hacerlo. Una especificación pública facilita escribir otro lector y comparar su comportamiento.

## Objetivos de aprendizaje {#objectives}

Separa la sintaxis de un archivo de su significado y define una comprobación entre dos lectores.

## Cómo funciona {#concepts}

Distingue formato, versión, perfil y opciones. Un CSV necesita convenciones sobre separador, codificación, fechas y comillas. Un formato propietario puede tener lectores disponibles, pero el riesgo aumenta si su documentación o exportación depende de un proveedor. En software, una compilación reproducible permite a otras partes reconstruir artefactos idénticos con las mismas entradas y entorno documentado. Para un cálculo también importan versiones, parámetros y vectores de prueba.

## Ejercicio práctico {#exercise}

Exporta un inventario ficticio con acentos, fechas y comas. Ábrelo en dos lectores, compara registros y guarda un esquema de columnas junto al archivo. Conserva una copia original y valida la convertida antes de descartar cualquier formato.

## Riesgos, límites y errores frecuentes {#limits}

Un archivo válido puede perder semántica al migrar. Reproducir un binario confirma correspondencia con entradas de compilación, no que la fuente sea segura. Evita confiar en la extensión como prueba de compatibilidad.

## Pregunta frecuente {#faq}

**¿Conviene conservar siempre el original?** Cuando la conversión pierde información o tiene un futuro incierto, conservarlo junto a una versión abierta facilita corregir la migración.

## Referencias {#references}

- [Library of Congress · Sustainability of digital formats](https://www.loc.gov/preservation/digital/formats/)
- [Reproducible Builds · Definition](https://reproducible-builds.org/docs/definition/)

## Capítulos relacionados {#related}

- [La propiedad en el mundo digital](a02-ownership.md)
- [Verificación de software](c05-verification.md)
- [Glosario bilingüe](glossary.md)
