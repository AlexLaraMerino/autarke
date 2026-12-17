# Shamir Secret Sharing

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Avanzado

Un esquema de umbral permite reconstruir un dato con un mínimo de participaciones. En 2 de 3, cualquier par válido basta y una participación por sí sola no revela el dato bajo el modelo correcto.

## Objetivos de aprendizaje {#objectives}

Explica 2 de 3, enumera sus pares y separa reconstrucción de descifrado en el caso M5.

## Cómo funciona {#concepts}

Shamir representa el secreto como el término constante de un polinomio sobre un cuerpo finito. En 2 de 3 usa una recta con pendiente aleatoria: dos puntos identifican la recta, uno deja muchas posibilidades. Cortar un texto manualmente revela partes literales; una multifirma combina aprobaciones de claves separadas sin reconstruir una clave única. El esquema básico no autentica participaciones. Formato, identificadores, campo, versión, calidad del azar y validación deben ser compatibles. En **Autarké M5** se reparte **el contenedor cifrado**, no la frase ni la clave raíz. La frase correspondiente sigue siendo necesaria para descifrar el contenedor reconstruido.

## Ejercicio práctico {#exercise}

Ilustra con tarjetas A, B y C que solo dicen el identificador de un respaldo ficticio. Enumera pares AB, AC y BC. En una herramienta de ensayo comprueba que cada par repone el mismo contenedor ficticio, que una parte no basta y que identificar contenido tras la reconstrucción sigue exigiendo desbloqueo. No uses secretos reales.

## Riesgos, límites y errores frecuentes {#limits}

Dos participaciones robadas pueden superar el umbral. Dos perdidas pueden imposibilitar el acceso. Una implementación defectuosa o partes de distintas generaciones pueden provocar fallos. Evita mezclar formatos o sustituir un ensayo completo por una cuenta de tarjetas.

## Pregunta frecuente {#faq}

**¿Una participación es una clave de descifrado?** Depende de qué dato reparte el esquema. En el caso de M5, una participación pertenece al contenedor cifrado y todavía hace falta la frase para descifrarlo tras reconstruirlo.

## Referencias {#references}

- [Adi Shamir · How to share a secret](https://cdn.nakamotoinstitute.org/docs/how-to-share-a-secret.pdf)
- [RFC 5116 · Authenticated encryption](https://www.rfc-editor.org/rfc/rfc5116.html)

## Capítulos relacionados {#related}

- [Distribución geográfica](d04-geography.md)
- [Modelos de custodia](b04-custody.md)
- [Simulacros de recuperación](d07-drills.md)
- [Glosario bilingüe](glossary.md)
