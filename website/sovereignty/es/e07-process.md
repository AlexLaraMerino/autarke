# La seguridad como proceso

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

La seguridad se mantiene mediante decisiones repetidas: actualizar, revisar riesgos, responder a incidentes y comprobar que la recuperación sigue funcionando.

## Objetivos de aprendizaje {#objectives}

Diseña una respuesta verificable a un incidente ficticio y enumera qué necesita una comunicación privada útil.

## Cómo funciona {#concepts}

Una revisión interna corrige problemas visibles y una auditoría independiente evalúa un alcance y una versión definidos. Ninguna garantiza futuras versiones. Separa preparación, detección, respuesta y recuperación. Define quién recibe incidencias, prioriza por impacto y coordina comunicación sin exponer datos sensibles. Mantén un inventario de dependencias y retira versiones sin soporte con un plan de migración.

## Ejercicio práctico {#exercise}

Ensaya con un aviso ficticio sobre una copia corrupta. Registra versión, síntoma e impacto sin adjuntar secretos. Designa quien coordina, contiene y recupera. Verifica desde otra copia y crea una tarea concreta para evitar la repetición. Reporta vulnerabilidades de proyectos mediante sus canales privados autorizados.

## Riesgos, límites y errores frecuentes {#limits}

Un plan que solo existe en el servicio caído puede ser inservible. Publicar detalles de una vulnerabilidad en un issue puede aumentar el daño antes de la corrección. Evita recuperar sin comprobar si el entorno quedó en condiciones aceptables.

## Pregunta frecuente {#faq}

**¿Cuándo puede cerrarse un incidente?** Cuando se ha contenido, las funciones críticas están verificadas y quedan asignadas las mejoras y el seguimiento. Registra qué incertidumbres persisten.

## Referencias {#references}

- [NIST SP 800-61 Rev. 3 · Incident response](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-61r3.pdf)
- [CISA · Vulnerability Disclosure Policy](https://www.cisa.gov/sites/default/files/bod-20-01.pdf)
- [NIST SP 800-34 Rev. 1 · Contingency planning](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-34r1.pdf)

## Capítulos relacionados {#related}

- [Simulacros de recuperación](d07-drills.md)
- [Modelos de amenazas](e03-threats.md)
- [Glosario bilingüe](glossary.md)
