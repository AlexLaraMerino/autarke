# Respaldos cifrados

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Una copia de seguridad tiene una vía de restauración y normalmente algún historial. La sincronización replica estado y puede propagar borrados o corrupción.

## Objetivos de aprendizaje {#objectives}

Reconoce la diferencia entre copia y sincronización. Verifica una restauración de una versión anterior.

## Cómo funciona {#concepts}

Combina cifrado autenticado, versiones y al menos una copia que el equipo principal no pueda sobrescribir continuamente, si tu riesgo lo exige. Cifrado y autenticación cumplen funciones distintas: comprueba que la herramienta verifica integridad antes de devolver datos. Registra formato, lector, versión, ubicación de clave y parámetros. Prevé que la clave también pueda perderse o dejar de estar disponible.

## Ejercicio práctico {#exercise}

Respalda dos versiones de una carpeta ficticia. Desconecta un medio, elimina una copia de ensayo y restaura la versión anterior en una carpeta aparte. Compara hash y número de archivos. Intenta abrir con una clave ficticia equivocada y confirma que falla sin presentar datos como válidos.

## Riesgos, límites y errores frecuentes {#limits}

Guardar la clave junto a la copia facilita recuperación y también exposición. Una copia que requiere autenticación del proveedor puede depender de una cuenta perdida. Evita restaurar encima de la única versión que aún puedes revisar.

## Pregunta frecuente {#faq}

**¿Más versiones siempre ayudan?** Amplían la ventana de recuperación. También retienen información antigua, ocupan espacio y complican la expiración y el acceso.

## Referencias {#references}

- [CISA · StopRansomware guide](https://www.cisa.gov/stopransomware/ransomware-guide)
- [RFC 5116 · Authenticated encryption](https://www.rfc-editor.org/rfc/rfc5116.html)
- [NIST SP 800-34 Rev. 1 · Contingency planning](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-34r1.pdf)

## Capítulos relacionados {#related}

- [Qué significa preservar un secreto](d01-secret.md)
- [Simulacros de recuperación](d07-drills.md)
- [Glosario bilingüe](glossary.md)
