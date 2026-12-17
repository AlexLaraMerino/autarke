# Arquitectura de seguridad

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Implementado.** Password y Vault son claves operativas separadas en macOS. El registro de dispositivo M5 guarda su propia semilla de firma bajo autorización. La raíz, entropía, PRK y claves privadas soberanas no deben persistir. Keychain Data Protection usa acceso `WhenUnlockedThisDeviceOnly`, presencia de usuario y sin sincronización. No se garantiza que claves sean inextraíbles ni estén directamente en Secure Enclave. Autenticación del sistema habilita acceso a material custodiado; la criptografía del formato sigue siendo independiente de Touch ID.

## Sesión y memoria {#session}

Bloqueo manual, inactividad, bloqueo de pantalla y suspensión invalidan trabajo pendiente y limpian el estado de aplicación de forma limitada. Las copias del sistema, memoria, TTY y portapapeles de terceros pueden sobrevivir. No se exponen trazas en la ruta operativa, y los adaptadores con trazas son solo para casos ficticios. El HTML standalone M3 usa una política CSP local; un archivo sustituido puede cambiar tanto el código como sus protecciones.

## Comunicación privada {#disclosure}

Comunica versión, plataforma, impacto y reproducción ficticia a [alejandro.lara@almadomum.com](mailto:alejandro.lara@almadomum.com). Evita GitHub Issues para detalles sensibles, frases, claves, archivos y capturas sin depurar. Véanse [amenazas](threats.md) y [riesgos](risks.md).
