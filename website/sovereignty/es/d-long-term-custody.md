# Custodia a largo plazo

W2 · v1.0 · 2026-12-15

## Objetivo {#objective}

Diseña un respaldo recuperable tras perder un dispositivo, un soporte o una ubicación.

## Conceptos fundamentales {#concepts}

Conserva las semillas fuera de fotos y mensajes. Elige soportes según humedad, fuego, deterioro y acceso físico. Separa ubicaciones para evitar pérdidas correlacionadas. Protege las copias frente al acceso ajeno, y comprueba su legibilidad.

## Explicación sencilla {#explanation}

Un respaldo cifrado protege el contenido mientras se mantenga secreta su clave. Un esquema 2 de 3 tolera la pérdida de un fragmento, siempre que dos fragmentos válidos y los demás requisitos sigan disponibles.

## Aplicación técnica {#technical}

| Método | Qué distribuye |
| --- | --- |
| Compartición de un secreto | Participaciones generadas a partir del secreto por un esquema de umbral. |
| Distribución de respaldo cifrado | El respaldo ya cifrado. Reconstruirlo todavía exige la clave de descifrado. |

Cortar una lista de palabras no ofrece por sí solo las garantías de un esquema de umbral. Documenta formato, versiones, herramientas y requisitos de recuperación. Repite el ensayo con datos de prueba y tras migrar, antes de retirar copias antiguas. Deja un plan sucesorio con instrucciones y roles sin reunir todos los secretos en un solo documento.

## Ejemplo ficticio {#example}

Mar guarda tres fragmentos del respaldo de prueba por separado y ensaya la recuperación con dos y la clave de prueba. Otra persona comprueba que las instrucciones indican qué herramienta utilizar.

## Riesgos {#risks}

Dos fragmentos pueden quedar expuestos juntos. También puedes conservar todos los fragmentos y perder la clave, el lector o las instrucciones.

## Errores habituales {#mistakes}

Contar copias en el mismo sitio como independientes, guardar instrucciones solo dentro del propio respaldo o migrar sin validar el resultado.

## Preguntas frecuentes {#faq}

**¿Cada fragmento contiene parte de la semilla?** Depende de qué distribuyas. Los fragmentos de un respaldo cifrado reconstruyen datos cifrados. Las participaciones de un secreto reconstruyen ese secreto.

## Referencias {#references}

- [SLIP-0039 · threshold mnemonic shares](https://github.com/satoshilabs/slips/blob/master/slip-0039.md)
- [NIST · data integrity and recovery](https://www.nccoe.nist.gov/publication/1800-11/VolA/index.html)
