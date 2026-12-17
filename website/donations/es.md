Autarké es gratuito. Las donaciones son voluntarias y no desbloquean funciones premium. Puedes usar Autarké sin Bitcoin. El proyecto no impone un importe mínimo. Las comisiones de red dependen de la transacción.

## Bitcoin Mainnet

Silent Payments (BIP-352) es el método preferente y requiere una cartera compatible. Reduce la vinculación pública de pagos recibidos, sin garantizar anonimato absoluto. La dirección convencional es la alternativa. Reutilizarla permite correlacionar públicamente las transacciones recibidas.

## Verificar las direcciones

Descarga el documento, la firma separada, la clave pública y la huella. Antes de importar, contrasta la huella primaria completa mediante un canal confiable independiente. Usa la huella publicada junto a la clave como referencia local. Comprueba después la firma con GnuPG.

```sh
gpg --import autarke-public-key.asc
gpg --fingerprint 3082240F06C561B762B27132396D8E902D51A23A
gpg --verify donations.txt.asc donations.txt
```

Comprueba que la huella coincide y compara ambas direcciones con el documento firmado. Una firma válida autentica los bytes respecto a esa clave. La confianza en la identidad requiere verificar la huella por separado. Una advertencia sobre confianza puede coexistir con una firma válida. OpenPGP no demuestra el control de las claves Bitcoin.
