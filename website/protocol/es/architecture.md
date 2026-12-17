# Arquitectura y fronteras

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Explicación y decisiones.** Las capas usan formatos versionados para que un lector no dependa de la interfaz ni del proveedor. El contrato de derivación es independiente del almacén y de la interfaz. La referencia Python y el HTML M3 verifican una parte de ese contrato sin invocar la aplicación nativa.

## Flujo y relaciones de confianza {#flow}

```text
OS CSPRNG → entropy[32] ↔ BIP39[24]
                 ├─ Password → domain-v1 + username + revision + profile → ASCII
                 ├─ Vault → fresh salt + nonce → authenticated vault.bin
                 └─ Authority / Backup / History → M5 identity
                      Authority → certifies fresh device signer
                      signer + public recipient keys → .autarke / Ledger
                      .autarke → ciphertext split → .autarkepart × 3
                      phrase + whole envelope or valid pair → authenticated recovery
```

Swift controla permisos, autenticación, reemplazo de archivos y presentación. La ABI C acota entradas y entrega resultados con liberación explícita. Rust implementa el contrato criptográfico. Keychain custodia claves operativas y la semilla de dispositivo, dentro de la frontera del OS. El POSIX filesystem puede truncar, alterar o reponer instantáneas y no es una autoridad criptográfica. Los servicios externos determinan si aceptan una contraseña; la rotación local requiere confirmación manual. HTML/CLI independientes solo se ejecutan localmente y necesitan un binario o fuente auténticos.

## Compatibilidad independiente {#interop}

Compara tu resultado con vectores intermedios públicos antes de intentar formatos cifrados. No deduzcas compatibilidad de un perfil parcial. Conserva parámetros exactos, versiones, avisos y herramientas. [Formatos](formats.md) · [Verificación](verification.md).
