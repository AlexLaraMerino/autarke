# Preguntas frecuentes

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## ¿Dónde se guardan mis contraseñas? {#storage}

Las convencionales en la bóveda cifrada local. Las deterministas se calculan cuando se necesitan a partir de material operativo y parámetros guardados.

## ¿Autarké recibe mi frase? {#phrase}

El proyecto no dispone de un servidor que la reciba. La herramienta local la procesa para derivar o recuperar; no la compartas por red ni con asistentes.

## ¿Necesito Bitcoin o internet? {#bitcoin}

La derivación y recuperación preparadas funcionan offline sin Bitcoin. Obtener fuentes y preparar dependencias puede requerir conexión. Usa frases distintas para cartera y Autarké.

## ¿Y si pierdo o quiero cambiar las 24 palabras? {#lost}

Una frase distinta constituye una identidad distinta. Usa R05 si queda acceso operativo y R06 si no lo hay. Migra con una instalación separada y valida cuentas y respaldos.

## ¿Puedo reconstruir todas las contraseñas con las palabras? {#all}

Solo las deterministas con parámetros exactos. No se regeneran contraseñas convencionales ni metadatos. R07–R10 explican qué recuperar.

## ¿Por qué influyen usuario y dominio? {#inputs}

Participan los bytes exactos y el dominio canónico. Subdominio, puerto, espacios y opción www pueden cambiar la derivación. Si olvidas el usuario busca metadatos conservados, no adivines en sitios activos.

## ¿Cambia Autarké contraseñas automáticamente? {#external}

El cambio externo lo haces en el servicio. Verifica primero y después confirma la revisión local.

## ¿Qué ocurre si roban una copia? {#theft}

El contenedor está cifrado, pero tamaño y fecha pueden ser visibles. Evalúa exposición de frase y claves. I07 e I08 distinguen archivo completo y partes.

## ¿Por qué hacen falta dos partes y frase? {#threshold}

Dos partes compatibles reconstruyen el contenedor cifrado. La frase lo autentica y permite descifrar; una parte no reconstruye.

## ¿Se abre un respaldo antiguo? {#old}

Sí, si el formato y la identidad son compatibles y autentican. Su fecha y contenido pueden ser anteriores a cambios importantes. Una bóveda interna M4 requiere lectura/migración M4/M5, no el lector de sobres M5.

## ¿Y si desaparece Autarké? {#continuity}

Conserva especificaciones, herramientas, dependencias, vectores y copias auténticas; usa los ensayos de portabilidad y R15–R17.

## ¿Es resistente a la computación cuántica o ha sido auditado? {#assurance}

No se afirma resistencia poscuántica, ni las pruebas experimentales equivalen a auditoría independiente.

## ¿Por qué es gratuito y qué licencias se aplican? {#license}

La política de versiones oficiales prevé gratuidad y donaciones voluntarias en Bitcoin. MIT cubre motor, herramientas de recuperación y código web propios; GPL-3.0-only cubre aplicaciones oficiales; CC BY-SA 4.0 cubre documentación. Las licencias permiten usos comerciales sujetos a sus condiciones. La marca y los materiales ajenos tienen términos propios.

## ¿Puedo compilarlo? {#build}

Sí, conserva fuentes y sigue MACOS_BUILD.md para una instalación de desarrollo firmada con perfil autorizado. Una vista ad hoc no valida Keychain.

## ¿Varios dispositivos, Linux, Windows, móvil o extensión? {#platforms}

M5 permite recuperar en otra instalación compatible nueva, con nueva certificación. No hay sincronización M6 ni cliente nativo adicional aprobado, extensión o móvil. Las referencias independientes no son esos productos.

## ¿Virgil recupera mi contraseña y puedo usar un modelo local? {#virgil}

Virgil explica, no ejecuta la recuperación. Puedes usar un modelo local compatible o leer sin IA. Comparte versión, plataforma, identificador del caso y síntomas ficticios; no compartas frases, contraseñas, partes ni copias reales.

## Dónde ampliar {#navigation}

[Manual](USER_GUIDE.md) · [Recuperación](RECOVERY_GUIDE.md) · [Estado](FEATURE_STATUS.md) · [Virgil](VIRGIL_PROMPT.md).
