# Mantenimiento a largo plazo

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Un equipo recuperable exige mantenimiento aunque apenas se use. Calendario, copia y repuestos importan tanto como la instalación inicial.

## Objetivos de aprendizaje {#objectives}

Programa mantenimiento, detecta cuándo migrar y ensaya la recuperación sin el equipo principal.

## Cómo funciona {#concepts}

Registra versiones, soporte, ubicación de instaladores verificados, instrucciones y datos necesarios para reinstalar. Revisa actualizaciones sin romper un flujo validado: prueba primero, conserva respaldo y verifica después. Observa errores de lectura, batería, conectores y almacenamiento. Migra a hardware compatible antes de que el último lector o repuesto falle. Al retirar un soporte aplica sanitización adecuada a su tecnología y sensibilidad.

## Ejercicio práctico {#exercise}

Programa una revisión trimestral ficticia: arranque, lectura de una copia, verificación de hash, revisión de soporte y ensayo de recuperación. Simula que el SSD no arranca. Reinstala en otro soporte de prueba y restaura antes de modificar el entorno principal.

## Riesgos, límites y errores frecuentes {#limits}

Diagnósticos de disco no predicen todos los fallos. Borrar archivos o reinstalar no equivale a sanitizar, especialmente en SSD. Evita guardar el único instalador o la única guía dentro del equipo que pretendes recuperar.

## Pregunta frecuente {#faq}

**¿Cuándo migrar?** Cuando cae el soporte, aumenta el riesgo de fallo o pierdes compatibilidad. Confirma la recuperación en el destino mientras la fuente aún funciona.

## Referencias {#references}

- [NIST SP 800-193 · Platform firmware resiliency](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-193.pdf)
- [NIST SP 800-88 Rev. 2 · Media sanitization](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-88r2.pdf)
- [NIST SP 800-34 Rev. 1 · Contingency planning](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-34r1.pdf)

## Capítulos relacionados {#related}

- [Operación sin conexión](c06-offline.md)
- [Simulacros de recuperación](d07-drills.md)
- [Glosario bilingüe](glossary.md)
