# Verificación, vectores y preservación

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Solo datos ficticios.** Guarda ZIP, manifiesto, fuentes, versiones de herramientas y suministros externos para una futura compilación sin red. Abre `START.md` del Protocol Kit. El hash exterior y `MANIFEST.sha256` comprueban bytes relativos a una referencia. Obtén esa referencia por un canal de confianza; el propio ZIP no demuestra su origen.

## Vectores y cotejo {#vectors}

| Archivo en `tests/vectors/` | Alcance |
| --- | --- |
| `derivation-v1.json` | 27 casos: frase ficticia, parámetros y resultados, intermedios hexadecimales, candidatos/errores y contraseña de prueba. Verifica cada campo con la misma versión. |
| `sovereign-m5-v1.json` | Sobre y partes hexadecimales, manifiesto y resultado esperado. Comprueba sobre y pares AB, AC y BC; comprueba límites y rechazos mediante pruebas. |
| `hkdf-hmac-autarke.json` | Casos propios G0.3 con PRK, OKM y tags, OpenSSL/CryptoKit. |
| `hpke-autarke-base-x25519-chacha.json` | Dos casos propios L0.2, PyHPKE y Rust. |

Los vectores propios llevan MIT. Se mantienen los créditos de BIP39 y Ed25519 en `THIRD_PARTY_NOTICES.md`. El extracto HPKE externo y los casos reemplazados en G0.3 quedan fuera. Coincidencia no prueba seguridad general.

## Preparación y construcción {#build}

Desde la raíz extraída: Rust/Cargo (registro experimental 1.100.1), Python 3 con módulos venv/pip y Node 20+ para pruebas JS; el ensayo nativo M5 requiere macOS arm64 con Xcode/Swift, AppKit, Security y sandbox-exec. La instalación firmada de la app requiere además perfil, identidad y permisos autorizados conforme a `MACOS_BUILD.md`. La prueba M5 nativa de abajo usa un ejecutable de prueba, no sustituye la aceptación firmada. Prepara almacén Cargo y paquetes Python fijados con conectividad o copias confiables. Los comandos de requisitos usan red si no hay caché preparada. Conserva los entornos M3 y M5 separados. El HTML standalone necesita solo navegador compatible. No se incluyen toolchains, wheels, perfiles ni librerías de terceros.

```sh
cargo fetch --manifest-path core/Cargo.toml --locked
cargo test --manifest-path core/Cargo.toml --offline --locked
cargo build --manifest-path core/Cargo.toml --offline --locked
python3 -m venv .venv
.venv/bin/python -m pip install -r reference/python/requirements.txt
.venv/bin/python tests/verify.py
node tests/js_recovery.cjs
python3 -m venv build/m5-python
build/m5-python/bin/python -m pip install -r reference/python/requirements-m5.txt
build/m5-python/bin/python tools/test_sovereignty.py
```

`tools/test_sovereignty.py` realiza las unitarias Sovereign, construye la biblioteca y corre Python/Rust y las pruebas Swift bajo su política local. El doctest upstream `sovereign::interpolation` falla con E0433 en `--features sovereign` y pasa con `--features sovereign,gf256/thread-rng` solo para diagnóstico. No actives ese cambio como requisito de producción. [Herramientas](implementations.md#tools).

## Banderas, licencias y versiones {#licenses}

El código Core, referencias, recuperación y vectores propios usan MIT; las fuentes oficiales de app y sus scripts específicos, GPL-3.0-only; documentación y especificaciones, CC BY-SA 4.0. Conserva `LICENSES/`, `LICENSING.md` y los avisos. Revisa licencias de dependencias antes de redistribuirlas. W4 1.0.0 integra contratos previos: v1 determinista, BIP39/HTML/CLI M3, bóveda M4 y formatos soberanos M5. No introduce cambios de algoritmos ni formatos.
