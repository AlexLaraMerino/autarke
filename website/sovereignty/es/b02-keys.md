# Claves públicas y privadas

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Una clave privada permite producir determinadas firmas. La clave pública proporciona a terceros una referencia para verificarlas sin recibir el secreto.

## Objetivos de aprendizaje {#objectives}

Distingue clave de firma, clave de verificación y mensaje. Describe las consecuencias de pérdida y compromiso.

## Cómo funciona {#concepts}

Una firma vincula una clave a unos datos según el algoritmo y sus reglas de codificación. Cambiar destinatario u otro campo firmado invalida la comprobación correspondiente. Probar control de la clave no implica revelar el valor: se firma un reto fresco, con contexto, y se verifica su respuesta. Quién está autorizado a firmar depende también del protocolo y la política aplicable.

## Ejercicio práctico {#exercise}

En papel, compara un comprobante ficticio firmado para una operación de prueba con otro donde cambió el destinatario. Señala los campos a comprobar antes de firmar y el identificador de clave que usaría quien verifica.

## Riesgos, límites y errores frecuentes {#limits}

Si se pierde la clave y no hay vía alternativa, se puede perder la capacidad de autorizar. Si se compromete, otra persona puede firmar. Una copia de la clave pública no sustituye un respaldo de la privada. Evita firmar un mensaje cuyo propósito no entiendes.

## Pregunta frecuente {#faq}

**¿Una firma cifra el mensaje?** Por lo general el mensaje sigue legible. La firma permite verificar integridad y relación con la clave; la confidencialidad requiere otro mecanismo.

## Referencias {#references}

- [Bitcoin Developer Guide · Transactions](https://developer.bitcoin.org/devguide/transactions.html)
- [Satoshi Nakamoto · Bitcoin white paper](https://bitcoin.org/bitcoin.pdf)

## Capítulos relacionados {#related}

- [Frases semilla](b03-seeds.md)
- [Criptografía moderna](e05-cryptography.md)
- [Glosario bilingüe](glossary.md)
