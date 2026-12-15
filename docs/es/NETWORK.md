# Autarké Network

[English](../../NETWORK.md) · [Índice](README.md)

**Estado vigente, 15 de diciembre de 2026:** M5 aceptado experimentalmente. M6.1 entrega la especificación para revisión del propietario. La aplicación firmada existente sigue offline. [Aceptación M5](M5_ACCEPTANCE.md) · [Protocolo de red](NETWORK_PROTOCOL.md) · [Decisiones pendientes](DECISIONS.md#decisiones-de-revisión-m61) · [Criterios](NETWORK_TEST_PLAN.md).

La sincronización es opcional. Cada instalación conserva derivación, uso y recuperación local según M0–M5. El estado compartido queda dentro de una identidad soberana mediante transporte local autenticado o archivo cifrado explícito. La futura compilación de red y sus permisos requieren autorización separada.

## Borrador fundacional histórico · 10 de diciembre de 2026

# Red local de dispositivos

[English](../../NETWORK.md) · [Índice](README.md)

Estado: borrador fundacional · Actualizado: 2026-12-10

## Estado

Solo diseño futuro; no hay red ni sincronización implementadas. BLE y Wi-Fi local son transportes propuestos, no un protocolo de seguridad. Sin Internet obligatorio, servidores del proyecto, relays ni descubrimiento global. Cada dispositivo debe funcionar autónomamente. El descubrimiento y la transferencia en segundo plano dependen de permisos y planificación del sistema; la sincronización automática no está garantizada.

## Incorporación propuesta

1. El dispositivo crea una identidad o restaura una introduciendo la frase localmente; ningún otro dispositivo le envía la semilla. Generar claves de firma y transporte nuevas por instalación.
2. Una ceremonia soberana transitoria certifica las claves públicas y su vinculación a la identidad. El dispositivo restaurado puede trabajar solo antes de emparejarse. Formato y límites del certificado pendientes.
3. Emparejar después mediante QR temporal y de un solo uso con material de inicio acotado, nunca frase ni clave operativa permanente. Vincular identidades, roles, desafíos nuevos y transcripción de sesión. La caducidad no puede depender solo de un reloj no confiable.
4. Utilizar autenticación mutua revisada y canal cifrado, con confirmación humana explícita cuando corresponda. Definir consumo contra repeticiones, fallos y verificación inicial antes de transferir datos.
5. Los certificados de una misma autoridad permiten una red local conectada sin incorporación manual de cada pareja. Esto no implica conectividad simultánea, confianza transitiva en contenidos arbitrarios ni descubrimiento garantizado.

## Operaciones y conflictos

La propuesta Event Sourcing/DAG se aplaza hasta que exista trabajo concurrente entre dispositivos. No añadir ahora un motor genérico de eventos. Un registro futuro necesita un contenedor firmado canónico que vincule protocolo, identidad, autor, autorización, época, padres, identificador y contenido. Codificación y causalidad exactas pendientes.

Cada receptor verifica independientemente límites de parseo, identidad, autorización, firmas, cifrado autenticado, padres y continuidad, duplicados, semántica y conflictos. Los datos inválidos no deben sustituir estado correcto. Las ediciones independientes pueden combinarse; rotaciones concurrentes, cambios de identidad y conflictos de borrado y edición necesitan resolución explícita. No decidir por la última fecha de relojes locales. No sincronizar sobrescribiendo bóvedas completas.

## Revocación y épocas

La autorización soberana revoca una instalación y establece una época de sincronización nueva aleatoria, entregada solo a dispositivos aún autorizados. No derivarla de una clave anterior comprometida ni exponerla mediante un secreto de sincronización raíz antiguo compartido. Definir contenedores soberanos de recuperación por época; la frase no regenera claves aleatorias perdidas sin estos contenedores.

Una instalación revocada que regrese debe restablecerse, generar claves nuevas, introducir la frase y obtener certificación y emparejamiento nuevos. Nunca reactivar su identidad anterior. El comportamiento de un cliente honesto no limita a un atacante con la frase que puede ejercer autoridad soberana. Si la raíz está comprometida, hace falta migrar identidad.

Pendiente: revocaciones soberanas concurrentes, corte causal para operaciones offline, transiciones entre particiones, ciclo de certificados y claves antiguas de descubrimiento. El número de época no demuestra por sí solo vigencia de autoridad o estado.

## Integridad, vigencia y disponibilidad

Las firmas identifican autores autorizados; no prueban verdad, completitud ni último estado. Los enlaces hash revelan padres conocidos ausentes, pero no una bifurcación o continuación oculta. Los puntos de control y la comparación entre pares pueden detectar rollback; una restauración offline sin ancla reciente confiable no determina la vigencia global. Un revocado puede conservar registros y contraseñas anteriores, y los pares pueden aceptar operaciones antiguas hasta conocer la revocación.

El almacenamiento externo opcional es transporte de archivos no confiable: puede omitir, reproducir o destruir registros y revelar metadatos. Debe seguir siendo opcional y distinto de sincronización local, historial soberano y respaldos independientes.

## Antes de implementar

Especificar y revisar emparejamiento, suites, bytes de certificados y firmas, vinculación pública, recuperación de épocas, semántica DAG, interfaz de conflictos y límites. Probar repetición del QR, suplantación, registros malformados, operaciones duplicadas o desordenadas, particiones, revocaciones ocultas, restauraciones antiguas y regreso de revocados. Son pruebas previstas, no superadas.
