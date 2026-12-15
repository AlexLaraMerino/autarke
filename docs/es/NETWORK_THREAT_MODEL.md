# Modelo de amenazas de Network M6

[English](../../NETWORK_THREAT_MODEL.md) · [Modelo existente](THREAT_MODEL.md)

Activos: frase y privadas de instalación, credenciales, cabecera y revocaciones conocidas, claves de época y DAG vigente. Límites de confianza: red local y archivos hostiles, custodia del sistema, proceso desbloqueado, ceremonia soberana, servicios externos donde se usan contraseñas y almacenamiento que puede copiarse o revertirse.

| Escenario | Respuesta | Límite |
| --- | --- | --- |
| Observador LAN/radio | Anuncios rotatorios sin ID/clave/nombre estable, TLS/HPKE, interfaz acotada | MAC, IP, tiempos, tamaños, presencia y tráfico propio del SO correlacionables |
| Intermediario, QR repetido o anuncio falso | Pins, transcripción/exportador, prueba mutua, QR breve y SAS, límites | Relay óptico de autorizado comprometido, comparación o aprobación engañada |
| Certificado falso o sustitución | Manifiesto fijado, lista activa y destinatario exacto | Frase comprometida habilita Authority, migrar identidad y rotar servicios |
| Instalación autorizada comprometida | Permisos, firmas, conflictos sin resolución silenciosa | Puede copiar datos y claves que conozca, emitir cambios plausibles u ocultar |
| Revocado y partición | Corte conocido, época aleatoria nueva y claves nuevas para reincorporar | Revocación aún desconocida, Password Key o contraseñas previas conservadas |
| Bifurcación y rollback | Congelar, conciliar unión de revocaciones, fijar descendencia conocida | Restauración fresca no acredita actualidad, rollback total puede borrar anclas |
| Eventos ausentes/desordenados o fallo | Cierre causal, espera acotada, commit atómico y relectura | Pérdida de disponibilidad o sufijo omitido y desconocido |
| Tramas inválidas/agotamiento | Gramática estricta, cotas, pausas, límites y admisión | Denegación local y falta de almacenamiento |
| Dispositivo perdido o claves parciales | Respaldos M5 autónomos, pares activos o compañero independiente | Sin envoltura o compañero, claves aleatorias irrecuperables por frase sola |
| VPN, virtuales, DNS o ruta incorrecta | Interfaz/ruta comprobadas y captura, desactivar rutas no verificables | Límites de observación del SO; Offline impone aislamiento superior |
| Archivo histórico accidental | DAG acotado, checkpoint nuevo, retirar claves y evitar histórico en snapshots | Copias, SSD y pares hostiles pueden conservar información; sin borrado físico |
| Archivos/AirDrop | HPKE más firmas de destinatario/cabecera, detección de replay | Intermediario puede observar, retener o borrar, y AirDrop puede usar Internet |

La revisión de diseño no equivale a auditoría ni anonimato. Verificar mediante [plan de pruebas](NETWORK_TEST_PLAN.md).
