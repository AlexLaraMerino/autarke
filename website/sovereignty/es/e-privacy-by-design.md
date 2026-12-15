# Privacidad por diseño

W2 · v1.0 · 2026-12-15

## Objetivo {#objective}

Reduce la información expuesta y elige controles según amenazas concretas.

## Conceptos fundamentales {#concepts}

Minimizar datos implica limitar recogida, copias, retención y destinatarios. La telemetría puede revelar identificadores, horas y uso aunque no incluya contenido. Define qué proteges, frente a quién y qué acceso tiene esa persona.

## Explicación sencilla {#explanation}

Mantén dispositivos actualizados y bloqueados. Verifica solicitudes inesperadas por otro canal. Para software libre, distingue permiso para inspeccionar, revisión efectiva y autenticidad del binario. Comprueba procedencia y firmas cuando estén disponibles.

## Aplicación técnica {#technical}

Limita los servicios de red local a los dispositivos necesarios. Autentica extremos y cifra cuando el riesgo lo justifique. El cifrado no oculta necesariamente tamaño, horas o identidad de los extremos y no protege los datos cuando un dispositivo comprometido los lee. La computación cuántica amenaza determinados mecanismos de clave pública. NIST publicó estándares poscuánticos, y la prioridad depende de cuánto tiempo deban mantenerse confidenciales tus datos y de los mecanismos que uses.

## Ejemplo ficticio {#example}

Eva anota que una app de inventario no necesita ubicación. Desactiva ese permiso y verifica qué información se incluye en su exportación de prueba.

## Riesgos {#risks}

El malware puede leer datos ya descifrados. La ingeniería social puede convencer al usuario para entregarlos. Una red local compartida permite accesos inesperados si confías implícitamente en los vecinos.

## Errores habituales {#mistakes}

Conservar registros indefinidamente, equiparar publicación de código con auditoría o instalar herramientas nuevas sin comprobar origen.

## Preguntas frecuentes {#faq}

**¿Cifrar equivale a ser anónimo?** No. Un tercero podría observar con quién te comunicas o vincular actividad por sus metadatos. Consulta también los [fundamentos](../a-fundamentals/index.html#concepts).

## Referencias {#references}

- [NIST · minimization](https://csrc.nist.gov/glossary/term/minimization)
- [NIST · FIPS 203](https://csrc.nist.gov/pubs/fips/203/final)
