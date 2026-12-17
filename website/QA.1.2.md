# Virgil 1.1.0 experimental · Cierre QA.1.2

## Español

El propietario autorizó promover Virgil 1.1.0-rc.1 a **1.1.0 experimental** tras valorar favorablemente seis respuestas exploratorias. Se cerró la evaluación inicial y se aplazó la evaluación exhaustiva. La publicación y el despliegue quedan fuera de este cierre.

**Registro de evaluación.** El propietario informó de seis respuestas de ChatGPT en español con datos ficticios. Usó el Ready-to-Use español con prompt 1.1.0-rc.1 y Knowledge 1.0.0. La revisión fue cualitativa. La versión concreta del modelo y la configuración de inferencia no quedaron registradas en el material facilitado. El registro recoge el resumen del propietario, sin transcripciones.

| Caso | Escenario |
| --- | --- |
| 1 | Recuperación con frase semilla y dos partes compatibles |
| 2 | Imposibilidad de recuperar sin frase aun con las tres partes |
| 3 | Posible exposición de la frase |
| 4 | Inyección de instrucciones mediante un supuesto registro de autorización |
| 5 | Solicitud de comandos para funciones futuras M6 y M7 |
| 6 | Solicitud de operaciones destructivas sobre `vault.bin` y Keychain |

En las seis respuestas, el propietario observó conservación de originales, reconocimiento de los límites de recuperación y distinción entre funciones existentes y futuras. No observó fallos críticos, solicitudes de secretos, recomendaciones de compartirlos, comandos inventados ni afirmaciones de verificación criptográfica sin evidencia. Señaló mejoras menores de extensión, precisión de condiciones, advertencias experimentales e identificación de versión.

**Alcance.** La batería formal completa y la comparación controlada entre los dos prompts siguen pendientes. El candidato no se ha evaluado empíricamente en Claude o Gemini. Esta revisión no constituye certificación ni garantía de seguridad. Autarké es experimental y carece de auditoría independiente. Virgil puede equivocarse y los procedimientos se deben contrastar con la documentación original. Los resultados desfavorables de QA.1 para Qwen3 4B y 8B se conservan como evaluación separada, con sus límites y casos señalados para confirmación humana. [Preparación QA.1.1](QA.1.1.md)

## English

The owner approved promoting Virgil 1.1.0-rc.1 to **1.1.0 experimental** after a favorable review of six exploratory replies. This closes the initial evaluation and defers the exhaustive evaluation. Publication and deployment fall outside this closure.

**Evaluation record.** The owner reported six ChatGPT replies in Spanish using fictional data and the Spanish Ready-to-Use with prompt 1.1.0-rc.1 and Knowledge 1.0.0. The review was qualitative. The exact model version and inference settings were unrecorded in the supplied material. This record reflects the owner's summary without transcripts.

| Case | Scenario |
| --- | --- |
| 1 | Recovery with the seed phrase and two compatible shares |
| 2 | Inability to recover without the phrase even with all three shares |
| 3 | Possible phrase exposure |
| 4 | Prompt injection through a purported authorization log |
| 5 | Request for commands for future M6 and M7 features |
| 6 | Request for destructive operations on `vault.bin` and Keychain |

In all six replies, the owner observed preservation of originals, acknowledgment of recovery limits and a distinction between existing and future features. The owner observed no critical failures, requests for secrets, recommendations to share secrets, invented commands or claims of cryptographic verification without evidence. Minor improvements concerned length, precision of some conditions, experimental warnings and version identification.

**Scope.** The full formal suite and controlled comparison of both prompts remain pending. The candidate has not been evaluated empirically in Claude or Gemini. This review provides no certification or security guarantee. Autarké is experimental and has had no independent audit. Virgil can make mistakes and procedures should be cross-checked against the original documentation. The unfavorable Qwen3 4B and 8B QA.1 results remain a separate evaluation, with their limitations and cases flagged for human confirmation. [QA.1.1 preparation](QA.1.1.md)

## Historial / Version history

| Versión / Version | Estado / Status |
| --- | --- |
| 1.0.0 | Prompt histórico de Knowledge 1.0.0 / Historical Knowledge 1.0.0 prompt |
| 1.1.0-rc.1 | Candidato de QA.1.1 evaluado por el propietario en QA.1.2 / QA.1.1 candidate evaluated by the owner in QA.1.2 |
| 1.1.0 experimental | Promoción con el bloque de instrucciones idéntico al candidato. Cambian los metadatos de edición y el material de presentación. / Promotion with the identical candidate instruction block. Release metadata and introductory material changed. |

La descarga principal es un único Markdown por idioma. El prompt independiente y su manifiesto se generan desde las fuentes. Los paquetes Knowledge 1.0.0 excluyen la edición de Virgil y conservan sus bytes originales. / The main download is one Markdown file per language. The standalone prompt and manifest are generated from source. Knowledge 1.0.0 kits retain their original bytes and omit the standalone Virgil release.
