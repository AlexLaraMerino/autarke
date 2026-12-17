# Identidad digital

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Introductorio

Distingue la identidad que se declara, la prueba que se presenta al entrar y las acciones que la sesión autoriza. Un nombre visible no identifica de forma fiable a quien controla la cuenta.

## Objetivos de aprendizaje {#objectives}

Distingue identidad, autenticación y autorización. Traza qué cuentas dependen de un mismo mecanismo de recuperación.

## Cómo funciona {#concepts}

Una contraseña demuestra conocimiento. Un autenticador criptográfico demuestra control de una clave al responder a un reto. Un segundo factor añade una categoría distinta, como posesión. WebAuthn vincula la respuesta al servicio esperado. Identificadores descentralizados pueden distribuir funciones de registro y custodia, con dependencias en resolutores, billeteras o procesos de recuperación. Federar el acceso concentra su recuperación en el proveedor de identidad.

## Ejercicio práctico {#exercise}

Con una cuenta de prueba, registra un autenticador principal y otro de respaldo. Simula la pérdida del teléfono, comprueba los medios de recuperación y registra quién puede revocar sesiones. Guarda los códigos de emergencia por separado.

## Riesgos, límites y errores frecuentes {#limits}

El correo de recuperación puede desbloquear varias cuentas. Dos contraseñas no son dos factores. La robustez de una llave pierde valor si el soporte permite un restablecimiento fácilmente suplantable.

## Pregunta frecuente {#faq}

**¿Un código de un solo uso evita todo phishing?** Reduce algunas formas de reutilización. Puede ser reenviado a un sitio legítimo por un intermediario; un método vinculado al origen trata ese riesgo de otra forma.

## Referencias {#references}

- [NIST SP 800-63B-4 · Authentication and authenticator management](https://pages.nist.gov/800-63-4/sp800-63b.html)
- [W3C · Web Authentication Level 2](https://www.w3.org/TR/webauthn-2/)

## Capítulos relacionados {#related}

- [Construir una estrategia personal](a06-strategy.md)
- [Modelos de amenazas](e03-threats.md)
- [Glosario bilingüe](glossary.md)
