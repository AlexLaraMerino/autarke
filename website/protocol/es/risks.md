# Riesgos y agilidad criptográfica

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

El registro central es `RISKS.md` del Protocol Kit. El estado operativo se limita a M0–M5 y a datos ficticios. Un vector aprobado verifica comportamiento observado; no demuestra seguridad ante todos los adversarios ni una auditoría independiente.

## Migración y preservación {#migration}

Versiona documentación aparte de `autarke/v1`, `domain-v1`, bóveda local v1/v2 y sobres, partes y Ledger M5 v1. Un cambio de contexto, serialización, alfabeto o canonicalización puede producir contraseñas distintas. Conserva herramientas y vectores por formato, verifica compatibilidad con material ficticio y demuestra restauración antes de migrar. Rechaza versiones desconocidas. El kit no incorpora una suite nueva ni resistencia poscuántica. Revisa las dependencias y conserva el historial de decisiones `DECISIONS.md`. [Modelo de amenazas](threats.md).
