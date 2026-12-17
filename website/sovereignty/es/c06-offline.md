# Operación sin conexión

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Avanzado

Desconexión temporal, red local sin internet y aislamiento físico responden a amenazas diferentes. Define qué comunicaciones permiten tus operaciones y cómo puedes comprobarlo.

## Objetivos de aprendizaje {#objectives}

Distingue tipos de desconexión y diseña una prueba completa que incluya archivos de entrada y salida.

## Cómo funciona {#concepts}

Desconectar internet deja posibles canales como Wi‑Fi, Bluetooth y dispositivos conectados. Una red local puede compartir archivos sin salida a internet y aún exponer servicios internos. Un air gap separa sistemas sin conexión de red entre ellos, pero sigue habiendo datos que entran y salen por medios, imágenes o interacción humana. Usa soportes definidos, desactiva ejecución automática cuando corresponda y verifica formato, procedencia e integridad antes de abrir.

## Ejercicio práctico {#exercise}

Ensaya con una copia ficticia y un equipo de prueba. Documenta interfaces permitidas; desconecta cable y radios. Incluye arranque desde cero, operación completa, guardado y reapertura. Si usas controles de red del sistema, prueba que bloquean un acceso conocido desde el entorno de ensayo. Registra si la aplicación exige activación, sincronización, fuentes remotas o ayuda en línea.

## Riesgos, límites y errores frecuentes {#limits}

El silencio observado no demuestra ausencia universal de comunicaciones ni protección frente a firmware hostil. Un USB puede fallar o presentar interfaces inesperadas. Evita mezclar soportes de trabajo habitual y operaciones sensibles sin plan de transferencia.

## Pregunta frecuente {#faq}

**¿Puedo actualizar un equipo aislado?** Puedes transportar paquetes autenticados y documentación mediante un procedimiento definido y probar la actualización en un entorno separado. El proceso de transporte pasa a formar parte del riesgo.

## Referencias {#references}

- [EFF · Your security plan](https://ssd.eff.org/module/your-security-plan)
- [NIST SP 800-193 · Platform firmware resiliency](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-193.pdf)
- [CISA · StopRansomware guide](https://www.cisa.gov/stopransomware/ransomware-guide)

## Capítulos relacionados {#related}

- [Verificación de software](c05-verification.md)
- [Mantenimiento a largo plazo](c07-maintenance.md)
- [Glosario bilingüe](glossary.md)
