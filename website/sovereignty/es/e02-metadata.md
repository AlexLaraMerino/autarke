# Telemetría y metadatos

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Incluso si un servicio no ve el contenido, otros datos pueden revelar hábitos o relaciones. Minimizar qué se recoge y durante cuánto tiempo reduce lo que puede quedar expuesto.

## Objetivos de aprendizaje {#objectives}

Localiza metadatos de un archivo ficticio y distingue registro local, telemetría y solicitudes de red.

## Cómo funciona {#concepts}

Telemetría es información registrada sobre uso o funcionamiento, como versión, fallos y acciones. Una dirección IP, identificador estable y patrón horario pueden correlacionar sesiones. Fotografías y documentos pueden incluir ubicación, autor, nombres internos o historial. Los operadores de infraestructura pueden conservar registros aunque la aplicación no añada telemetría propia. Distingue lo que sale del equipo, quién lo recibe y cuánto dura.

## Ejercicio práctico {#exercise}

Prepara un documento ficticio con autor de prueba. Examina las propiedades en tu editor local, exporta una copia con los metadatos eliminados que permita la herramienta y comprueba la copia. Para una web local, inspecciona el panel de red y distingue peticiones de navegación y recursos de carga automática.

## Riesgos, límites y errores frecuentes {#limits}

Limpiar un campo visible no elimina metadatos ocultos ni lo ya compartido. El mismo patrón horario o nombres de archivos puede identificar una actividad. Evita subir archivos privados a un servicio de limpieza cuyo funcionamiento ignoras.

## Pregunta frecuente {#faq}

**¿Eliminar telemetría elimina todos los registros?** No. Pueden seguir existiendo registros del servidor, proveedor de conexión y dispositivo. Pregunta por cada capa.

## Referencias {#references}

- [NIST · Privacy Framework](https://www.nist.gov/privacy-framework)
- [EFF · Your security plan](https://ssd.eff.org/module/your-security-plan)

## Capítulos relacionados {#related}

- [Privacidad, seguridad y anonimato](e01-privacy.md)
- [Malware y dispositivos comprometidos](e04-malware.md)
- [Glosario bilingüe](glossary.md)
