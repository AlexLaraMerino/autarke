# Formato distribuido M5 v1

[English](../../DISTRIBUTED_BACKUP_FORMAT.md)

Shamir 2 de 3 sobre el contenedor cifrado completo. GF(2^8) módulo 0x11b, evaluaciones 1, 2 y 3. Coeficiente uniforme independiente por byte, incluye cero y procede de CSPRNG. Rust gf256 y Python shamir-mnemonic interpolan en el mismo campo. Python puede muestrear el valor en 1 y obtener los otros dos a partir de (0,cifrado) y (1,aleatorio). Sin codificación SLIP-39 ni partir semilla.

`AUTKPART[8] || versión:u16be=1 || conjunto aleatorio[16] || índice:u8 || total:u8=3 || umbral:u8=2 || longitud:u32be || datos || SHA256(todo lo anterior)[32]`. Tamaño N+65 por parte, total 3N+195. N ≤ 64 MiB + 70. Rechazar duplicados, tamaños, conjuntos y checksums incorrectos. Con tres partes exigir igualdad de las tres reconstrucciones. Checksum detecta corrupción accidental y la autenticidad final depende de HPKE y firmas. Identificador, tamaño, ruta y fecha pueden correlacionar partes. Con copia completa basta la semilla. Rutas diferentes no prueban dispositivos independientes.
