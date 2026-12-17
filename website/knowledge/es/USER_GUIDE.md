# Manual de usuario

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Modelo de uso {#basics}

Autarké combina derivación determinista y un almacén local cifrado para credenciales y notas. La derivación se ejecuta offline y el almacén sigue siendo necesario para conservar las contraseñas convencionales y los parámetros que apuntan a las deterministas. M4/M5 son experimentales. El usuario es responsable de respaldos y pruebas de restauración. Bitcoin no interviene en la derivación y una frase de cartera debe mantenerse separada. Sigue [primeros pasos](GETTING_STARTED.md) antes de usar datos ficticios.

## Credenciales deterministas {#deterministic}

Conserva `autarke/v1`, dominio canónico, usuario exacto UTF-8 (puede estar vacío), revisión (1–4294967295) y perfil. La frase no recupera parámetros olvidados. El nombre visible, las notas y la URL descriptiva no participan. El dominio conserva subdominios y puertos explícitos válidos, incluidos los predeterminados explícitos. Elimina esquema HTTP(S), ruta, consulta y fragmento según domain-v1, y guarda la vista previa canónica. Quitar `www.` es opcional, solo una vez. Al usar el dominio ya canónico no vuelvas a activarlo. El nombre de usuario conserva espacios y secuencias Unicode distintas, aunque se vean iguales. Los límites de serialización cuentan bytes (hasta 1024 para usuario), no caracteres visuales.

| Perfil | Resultado |
| --- | --- |
| `standard-v1` | 24 ASCII, mayúscula, minúscula, dígito y símbolo |
| `extended-v1` | 32, mismas clases |
| `compatible-v1` | 16 alfanuméricos, con las tres clases |
| `pin-v1` | 6 dígitos, conserva ceros iniciales, requiere límite de intentos en el servicio |

Ejercicio: usa la primera entrada del vector público `tests/vectors/derivation-v1.json` del repositorio. Reproduce sus parámetros en [R17](RECOVERY_GUIDE.md#r17) y compara localmente el resultado con la expectativa del vector. No pruebes resultados en un servicio externo.

## Credenciales convencionales {#conventional}

Crea o edita una entrada convencional y copia en el campo local una contraseña ficticia existente, o genera una aleatoria (8–128, por defecto 24 con todos los grupos; debe quedar al menos un grupo). Introducir una contraseña existente es una operación manual. No se presupone importador masivo. La bóveda cifrada guarda ese valor, que solo se recupera mediante un almacén accesible o una copia que lo incluya. La frase no regenera una elección aleatoria.

## Cambiar una contraseña {#rotation}

1. Para una entrada determinista, prepara la siguiente revisión en la vista de renovación preservando la anterior.
2. En un ejercicio simula el cambio externo. En el diseño del flujo, el usuario realiza y verifica el cambio en el servicio antes de confirmar la revisión local. Autarké no se comunica con ese servicio.
3. Si el servicio conserva la anterior y no se hizo el cambio, cancela. Si el resultado externo es incierto, no confirmes a ciegas: preserva las revisiones candidatas, verifica el estado por la vía legítima y consulta [R09](RECOVERY_GUIDE.md#r09).
4. Tras confirmar, usa las revisiones anteriores si se conservaron. Una revisión restaurada localmente no cambia la contraseña aceptada por el servicio.

## Organización y protección local {#maintenance}

Busca entradas y organiza favoritos, notas y metadatos. Cambiar parámetros deterministas puede cambiar la salida. La papelera permite restaurar mientras la entrada siga allí. Verifica una copia antes de purgar y detente si es la única copia del valor. El borrado local no borra exportaciones, respaldos antiguos ni copias retenidas por el sistema. Distingue parámetros históricos cifrados de la entrada y el [Ledger M5](BACKUP_GUIDE.md#history).

Keychain local exige presencia de usuario y autenticación del sistema (Touch ID cuando esté disponible). Bloqueo manual, inactividad, bloqueo de pantalla y suspensión interrumpen el acceso; perder foco no bloquea por sí solo. Valores por defecto: inactividad 300 s y portapapeles 30 s si sigue siendo propiedad de la app. Rango de inactividad 30–3600 s, portapapeles 10–300 s. No se garantiza borrado de memoria ni vaciado de historiales del portapapeles ajenos.
