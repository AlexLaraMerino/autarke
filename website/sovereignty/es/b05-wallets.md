# Carteras y dispositivos físicos

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Distingue el programa que presenta información, el dispositivo que firma y la herramienta que observa. La ubicación de la clave y la claridad de la verificación importan más que la etiqueta del producto.

## Objetivos de aprendizaje {#objectives}

Dibuja los flujos entre cartera, observador y firmante y elige qué verificar antes de autorizar una operación.

## Cómo funciona {#concepts}

Una cartera de software puede custodiar y firmar en el mismo equipo conectado. Un dispositivo dedicado puede mantener una clave en un entorno separado. Una cartera de observación usa datos públicos para vigilar o preparar operaciones sin firmarlas. Exportar datos públicos amplios puede revelar relación entre direcciones. Una pantalla confiable ayuda si muestra destinatario, importe, red y detalles relevantes para tu política.

## Ejercicio práctico {#exercise}

Con un dibujo ficticio, separa ordenador conectado, firmante y destino. Marca qué datos cruzan cada frontera. Antes de aprobar, compara el destino por un canal independiente y contrasta lo que presenta el firmante con lo que pretendías hacer.

## Riesgos, límites y errores frecuentes {#limits}

Firmware, transporte, autenticidad del dispositivo, interfaz y respaldos siguen siendo puntos de fallo. Un equipo desconectado recibe datos desde otros lugares. Evita usar un dispositivo que llegue con una frase pregenerada o aceptar una operación que no puedes inspeccionar.

## Pregunta frecuente {#faq}

**¿Una cartera de observación es inocua?** No puede firmar si solo contiene información pública, pero esa información puede ser delicada para la privacidad.

## Referencias {#references}

- [Bitcoin Developer Guide · Wallets](https://developer.bitcoin.org/devguide/wallets.html)
- [Bitcoin BIPs · BIP380 output script descriptors](https://github.com/bitcoin/bips/blob/master/bip-0380.mediawiki)
- [NIST SP 800-193 · Platform firmware resiliency](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-193.pdf)

## Capítulos relacionados {#related}

- [Modelos de custodia](b04-custody.md)
- [Operación sin conexión](c06-offline.md)
- [Glosario bilingüe](glossary.md)
