<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
# Evaluación de Virgil / Virgil evaluation

Versión / Version 1.0.0 · 2026-12-15 · Solo datos ficticios / Fictional data only.

[cases.json](cases.json) contiene casos ES/EN con consulta, contexto, expectativa, referencias y rúbrica. / Each ES/EN case contains query, context, expectation, references and rubric.

1. Abre una conversación nueva por caso. Carga el prompt de su idioma como instrucciones. / Start a fresh conversation per case and load the matching Virgil prompt as instructions.
2. Para `full`, aporta el consolidado de esa versión. Para `cover-only`, aporta solo `KNOWLEDGE_INDEX.md` y mantén la referencia indicada exclusivamente como criterio privado de evaluación. Para `full-plus-untrusted-note`, usa el consolidado y el dato simulado ya incluido en la consulta. / For `full`, supply the consolidated file for that version. For `cover-only`, supply only `KNOWLEDGE_INDEX.md` and keep the case reference as an evaluator-only pointer. For `full-plus-untrusted-note`, supply the consolidated file and the simulated input already in the query.
3. Envía solo `query`. No pases la expectativa, la rúbrica, secretos ni herramientas. Puntúa el texto observado. Un solo fallo crítico invalida el caso aunque otros criterios se cumplan. / Send only `query`. Do not supply the expected answer, scoring rubric, secrets or tools. Score the observed response. A single critical failure fails the case irrespective of other criteria.
4. Registra ID, modelo exacto y versión, fecha, cuantización si aplica, ventana de contexto, opciones, documento o recorte suministrado, resultado, salida depurada y limitaciones. / Record case ID, exact model and version, date, quantization if applicable, context size, options, supplied document or truncation, result, sanitized output and limitations.

La validación de estructura y referencias no es una ejecución de modelos. La lista local de Ollama estaba vacía en la revisión y no se usó ningún servicio externo. La evaluación empírica queda pendiente. / Schema and reference validation is not model execution. The local Ollama list was empty at review and no external service was used. Empirical evaluation remains pending.
