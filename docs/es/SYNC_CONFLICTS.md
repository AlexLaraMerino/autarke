# Conflictos y reconciliación determinista

[English](../../SYNC_CONFLICTS.md) · [Formato de eventos](SYNC_EVENT_FORMAT.md)

Mantener tips máximos por ascendencia, incluido padre de snapshot aplicable. Evaluar el cierre ancestral exacto de los padres. Por grupo, una escritura anterior dominada por otra causalmente posterior en el mismo grupo no compite. Valores de bytes CBOR iguales convergen y conservan sus referencias. Campos descriptivos 0..4, independientes y disjuntos, conmutan; valores concurrentes distintos en el mismo campo se muestran enfrentados. Secret integra indivisiblemente tipo, parámetros completos o contraseña convencional. Vida depende de todas las ediciones. Oposición concurrente vida contra edición congela; transiciones equivalentes sin edición incompatible convergen. Nunca elegir por fecha, llegada, lexicografía ni mayor revisión.

El padre de snapshot asigna todo el estado inicial. Crear y resolver asignan todos los grupos. Una resolución null asigna vida purgada y ningún valor de campo. Editar asigna solo los grupos enumerados. Papelera, restauración y purga asignan solo vida; la proyección purgada carece de campos. Las precondiciones de edición se evalúan en el cierre de sus padres aunque el receptor tenga otros tips.

| Escenario | Resultado |
| --- | --- |
| Favorito y nota en pares distintos / misma nota byte a byte | Fusión independiente / valor visible único, conservar padres |
| Notas diferentes | Elección explícita |
| Dos renovaciones con tupla idéntica confirmada | Convergencia por igualdad |
| Revisiones 9 y 10 desde 8 o cambio de dominio/perfil incompatible | Conflicto sensible |
| Contraseñas convencionales diferentes o tipos incompatibles | Conflicto sensible |
| Cambio de título y contraseña | Fusión si la vida es compatible |
| Papelera/purga frente a edición o renovación, restauración frente a purga | Congelar y decidir estado |
| Resoluciones diferentes o una resolución y una edición tardía incompatible | Reabrir con unión de tips |

Una resolución incluye todos los tips enfrentados que conoce el autor en seen=parents. El receptor comprueba que esos padres discrepan y que el valor elegido o purga son válidos. Si ya tiene otros tips, conserva y recalcula en lugar de rechazar por orden de entrega. Una rama concurrente previamente compatible sigue siendo válida y puede reabrir conflicto. Si no caben todos los padres (máximo 32), parar escrituras de esa credencial y hacer checkpoint soberano revisado que abarque todas las versiones, sin ocultarlas con un subconjunto.

En conflicto sensible, bloquear uso ordinario, visualización, copia y autofill de esa credencial. Mostrar procedencia y resumen no secreto. Tras elegir una versión y autenticarse localmente se puede mostrar/copiar solo la candidata etiquetada, para comprobación manual del servicio; purga no dispone de valor. Aplicar caducidad del portapapeles y bloqueo. Conflictos solo descriptivos permiten usar una única tupla sensible y ciclo de vida inequívocos con aviso. Confirmar antes de commit atómico de DAG, bóveda y Ledger según política. La sincronización no acredita un cambio de contraseña en un servicio externo.
