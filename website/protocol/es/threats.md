# Modelo técnico de amenazas

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Lectura informativa de M0–M5.** Cada fila combina activo y capacidad del adversario, control y supuesto, riesgo residual y acción del usuario. La referencia central, incluida sin cambios en el kit, es `RISKS.md`.

## Activos, adversarios y controles {#matrix}

| Amenaza / activo | Capacidad, medidas, supuestos, límites y acción |
| --- | --- |
| Pérdida de frase y parámetros | Operador pierde materiales; portabilidad y copias requieren conservar identidad y tupla exacta; sin ellas no hay recuperación garantizada. Ensaya copias separadas. |
| Robo de frase o clave | Quien la obtiene puede derivar o descifrar dentro de su alcance; separación sectorial limita una clave aislada, no raíz robada. Aísla origen, migra identidad y rota lo expuesto. |
| Dispositivo bloqueado o desbloqueado | Atacante físico; acceso por Keychain, cifrado y bloqueo supone OS y autenticación confiables. Sesión activa aumenta exposición. Conserva respaldo y revisa sesiones en servicios afectados. |
| Malware, teclado y memoria | Código privilegiado o extensiones observan entradas, sesiones o buffers; limpieza limitada y CSP no cubren OS comprometido. Suspende operaciones y cambia a un entorno confiable. |
| Robo de respaldos y partes | Atacante copia sobres o soportes; AEAD y Shamir suponen raíz no expuesta y azar adecuado. Tamaños y conjunto son visibles; dos partes revelan el cifrado. Separa ubicaciones y frase. |
| Manipulación y corrupción | Quien escribe archivos puede destruirlos; formato, AEAD y firmas rechazan cambios que no autentican. No recuperan bytes perdidos. Trabaja sobre copias y conserva versiones verificadas. |
| Rollback y omisión de eventos | Atacante repone una copia o corta un sufijo; cadena verifica eventos presentes; sin cabeza externa un estado antiguo puede pasar. Conserva referencia confiable separada. |
| Cadena de suministro | Distribución o dependencia comprometida puede sustituir código y checksum; lockfiles fijan versiones si el origen es auténtico. Comprueba procedencia y repite vectores. |
| Errores de usuario y daños físicos | Borrado, rotación prematura o fallo borra acceso; confirmaciones y reemplazo atómico reducen algunos fallos bajo un filesystem funcional. Ensaya restauración y no compartas todas las copias en un medio. |
| Computación cuántica | Adversario futuro suficientemente capaz amenaza X25519 y Ed25519; no existe diseño poscuántico aprobado aquí. Planifica preservación y revisión de versiones. |
| Desaparición del proyecto | Pérdida de web, código o herramientas; fuentes, formatos y vectores permiten reimplantar si se conservaron. Guarda compiladores, dependencias y una copia verificada independiente. |
