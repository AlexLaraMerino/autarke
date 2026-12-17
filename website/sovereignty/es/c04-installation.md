# Preparación e instalación

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Prepara una instalación repetible desde el origen hasta el simulacro de restauración. Practica primero con un soporte prescindible o una máquina virtual sin acceso a los discos del anfitrión.

## Objetivos de aprendizaje {#objectives}

Identifica el soporte antes de cualquier escritura, comprueba el origen de la imagen y verifica una restauración.

## Cómo funciona {#concepts}


1. Elige la edición y arquitectura desde el sitio oficial.
2. Verifica el manifiesto o instalador con las instrucciones del proveedor.
3. Identifica el USB por capacidad, modelo y etiqueta, y retira otros medios. **Escribir la imagen borra el contenido del USB elegido.** Usa la herramienta recomendada por el proveedor.
4. Arranca el medio; identifica el disco interno por modelo y tamaño. **Borrar o particionar puede eliminar el sistema y los datos.** Detente si hay discrepancias y verifica el respaldo en otro equipo antes de continuar.
5. Habilita cifrado del almacenamiento de acuerdo con el instalador y guarda por separado su recuperación.
6. Actualiza sistema y firmware por los canales autenticados.
7. Usa cuenta cotidiana sin privilegios y administración separada cuando el sistema lo permita.
8. Instala solo herramientas necesarias.
9. Crea un respaldo cifrado y una copia de la documentación.
10. Simula restaurar un archivo y abrir el volumen desde un medio previsto para recuperación.

### Antes de arrancar {#preflight}

Prepara un inventario de discos con modelo, capacidad y función (origen, USB de instalación y destino). Conserva una captura o nota de los identificadores sin exponer números de serie si la compartes. Si la interfaz solo presenta un nombre ambiguo, cancela y documenta qué falta. Retira los discos que no participan cuando sea posible. Identifica también la arquitectura del equipo y comprueba que la guía del proveedor corresponda a la versión que descargaste.

Comprueba que puedes leer el respaldo desde otro sistema. Una buena comprobación incluye abrir un archivo de muestra y saber cómo obtener el programa que lo restaura. Instalar en una VM primero te enseña el orden de las pantallas, pero no verifica la compatibilidad de Wi-Fi, SSD o arranque del hardware final.

### Cifrado según el sistema {#platform-encryption}

En Debian y otras distribuciones Linux, el instalador puede ofrecer almacenamiento cifrado basado en LUKS. Revisa qué volúmenes quedan protegidos y qué exige el arranque; algunas particiones de arranque pueden quedar fuera. Anota en qué pantalla se solicita la frase y cómo recuperarías con un medio externo. La reasignación de particiones o el cifrado durante la instalación puede borrar datos.

En macOS, usa el flujo oficial de FileVault y comprueba cómo recuperará el acceso el titular autorizado. En Windows, consulta la edición del sistema y la política del dispositivo para BitLocker o el cifrado del dispositivo. Comprueba qué volumen protege y dónde quedó guardada la clave de recuperación; en equipos administrados puede residir en la organización. Guarda un medio de recuperación separado cuando corresponda y comprueba quién controla esa copia.

### Después del primer arranque {#first-boot}

Verifica que el cifrado se completó antes de introducir material sensible. Registra la versión del sistema, aplica actualizaciones autenticadas y vuelve a comprobar cifrado, arranque y permisos después de reiniciar. Reduce extensiones y servicios a los que necesita la tarea. Ensaya la restauración en un destino diferente con una cuenta sin privilegios cuando ese sea el flujo previsto. Conserva una nota de qué parte requería administración y cuándo fue posible operar sin ella.

## Ejercicio práctico {#exercise}

Crea un archivo ficticio de cinco líneas y guarda su hash. Instala en una máquina virtual de prueba, anota opciones y repite el procedimiento con la máquina recién iniciada. Crea un usuario normal, respalda el archivo y restaura en otra carpeta. Comprueba que coinciden los bytes. Una VM permite practicar el proceso pero no valida el firmware ni el cifrado físico del equipo final.

## Riesgos, límites y errores frecuentes {#limits}

Una recuperación almacenada exclusivamente en el volumen cifrado no sirve si este queda inaccesible. Un instalador iniciado correctamente puede apuntar al disco equivocado. Nunca improvises la identificación de discos ni des por comprobada una copia solo porque terminó de escribirse.

## Pregunta frecuente {#faq}

**¿Tengo que borrar mi equipo para aprender?** Puedes ensayar en una VM o en hardware prescindible. No apliques los pasos destructivos a un disco con datos sin verificar una alternativa de recuperación.

## Referencias {#references}

- [Debian · Installation media verification](https://www.debian.org/CD/verify)
- [Canonical · Ubuntu image verification](https://documentation.ubuntu.com/security/software-integrity/image-verification/)
- [Linux Mint · Installation guide](https://linuxmint-installation-guide.readthedocs.io/en/latest/)
- [Apple Platform Security · FileVault](https://support.apple.com/guide/security/volume-encryption-with-filevault-sec4c6dc1b6e/web)
- [Microsoft Learn · BitLocker overview](https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/)

## Capítulos relacionados {#related}

- [Verificación de software](c05-verification.md)
- [Respaldos cifrados](d03-backups.md)
- [Glosario bilingüe](glossary.md)
