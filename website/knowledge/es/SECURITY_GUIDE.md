# Guía de seguridad

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Protección local y límites {#local}

Mantén el equipo actualizado, usa instalaciones verificadas y ensaya con material ficticio. En macOS la bóveda cifrada se protege mediante material operativo bajo Data Protection Keychain, con acceso solo en este dispositivo desbloqueado, presencia de usuario y sin sincronización. El método concreto depende de macOS y Touch ID. No se afirma que estas claves sean inextraíbles ni que estén directamente en Secure Enclave. Malware o acceso a sesión activa puede alcanzar datos cuando se usan. El timeout del portapapeles solo se aplica mientras la copia siga siendo de la app; el portapapeles de terceros, grabaciones, memoria y logs pueden retener datos.

## Separación y autenticación {#separation}

La raíz, claves operativas y claves soberanas tienen distintos alcances. El [catálogo I06](INCIDENT_RESPONSE.md#i06) recoge el alcance de cada sector. Verificar el checksum de una copia no sustituye autenticación con la frase y verificación de identidad, firmas y formato. Un sobre válido antiguo puede pasar sin una referencia de frescura externa. No se ha realizado una auditoría independiente y no se afirma resistencia poscuántica. M6 está en pausa y no aporta revocación remota a M0–M5.

## Comunicación privada {#report}

Envía informes privados a [alejandro.lara@almadomum.com](mailto:alejandro.lara@almadomum.com). Evita GitHub Issues para detalles sensibles. Describe versión, sistema, impacto y reproducción ficticia. Mantén fuera de mensajes las frases completas o parciales, contraseñas, claves, partes, respaldos reales, capturas sin revisar y códigos. Si ya compartiste algo, [I11](INCIDENT_RESPONSE.md#i11).
