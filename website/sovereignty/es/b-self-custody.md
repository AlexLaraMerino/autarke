# Bitcoin y autocustodia

W2 · v1.0 · 2026-12-15

## Objetivo {#objective}

Entiende qué control proporciona una clave y qué debes conservar para recuperar una cartera.

## Conceptos fundamentales {#concepts}

Una clave privada permite autorizar firmas. En custodia delegada el custodio controla las claves y el acceso depende de su servicio. La capacidad técnica de firmar no resuelve cuestiones de titularidad legal.

## Explicación sencilla {#explanation}

Una frase mnemónica compatible con BIP39 representa entropía con una suma de comprobación y permite derivar una semilla junto con una frase adicional opcional. Hay otros estándares. Una contraseña de aplicación y una frase adicional BIP39 cumplen funciones diferentes.

## Aplicación técnica {#technical}

Guarda el contexto de recuperación, incluido formato, red, esquema de claves y parámetros que requiera tu cartera. Una frase adicional distinta deriva otra semilla. Autarké toma de Bitcoin la idea de que el titular pueda recuperar el acceso de forma independiente. Usa semillas completamente independientes para cada sistema y nunca introduzcas una semilla Bitcoin en Autarké, ni al revés.

## Ejemplo ficticio {#example}

Nora ensaya la recuperación de una cartera de prueba sin valor y comprueba con la documentación de su herramienta que recupera las direcciones esperadas.

## Riesgos {#risks}

Copiar la frase en un servicio externo puede entregar a terceros la capacidad de firmar. Perder la frase adicional, parámetros o claves requeridas puede bloquear la recuperación.

## Errores habituales {#mistakes}

Usar ejemplos públicos como secretos, confundir el PIN del dispositivo con el respaldo o confiar en que cualquier cartera interpreta la frase del mismo modo.

## Preguntas frecuentes {#faq}

**¿Bastan las palabras?** Depende del estándar y de la cartera. Puede hacer falta contexto adicional, especialmente cuando participan varias claves.

## Referencias {#references}

- [BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki)
