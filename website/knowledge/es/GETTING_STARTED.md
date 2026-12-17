# Primeros pasos

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Preparación experimental {#scope}

Prepara un entorno desechable y datos ficticios. M4/M5 nativos se comprobaron en Mac arm64 con macOS 27.0.1. El objetivo mínimo de la compilación es macOS 14, pero ni la ejecución en el mínimo ni Intel se verificaron. Conserva cualquier bóveda existente. Para una instalación de desarrollo autorizada usa los requisitos y el procedimiento de firma de `MACOS_BUILD.md` del árbol fuente. La compilación M5 requiere el modo soberano y un perfil autorizado con permisos de archivos seleccionados por el usuario y bookmarks con ámbito de aplicación. La vista ad hoc no valida custodia real en Keychain. No elimines perfiles o almacenes para resolver un error de instalación.

## Crear y comprobar una identidad {#enroll}

1. Abre la instalación experimental vacía y elige crear identidad. El sistema genera 256 bits de azar y presenta 24 palabras inglesas BIP39 de solo lectura.
2. Guarda el orden en un soporte de prueba y confirma las palabras 1, 12 y 24. No fotografíes ni sincronices frases. Autoriza explícitamente el almacén vacío y la autenticación del sistema.
3. Ajusta idioma, aspecto y tiempos si procede. Añade una credencial ficticia y comprueba su lectura. Bloquea, abre de nuevo con autenticación macOS y revisa que el conjunto esperado aparece.
4. Si tienes M5, activa la identidad soberana con la frase y autenticación requerida, luego crea y autentica un [respaldo de ensayo](BACKUP_GUIDE.md). Si aparece un almacén previo, falla la autorización o no reconoces el resultado, detente y consulta [diagnóstico](TROUBLESHOOTING.md).
