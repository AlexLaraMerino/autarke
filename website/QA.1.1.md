# Virgil · QA.1.1

## Español

Virgil se orienta a asistentes generalistas. La página de revisión ofrece un único adjunto por idioma, una guía breve y descargas avanzadas separadas. El archivo combina las instrucciones, el prompt candidato 1.1.0-rc.1 y los bytes del Knowledge consolidado 1.0.0, incluido el registro de funcionalidades. La compilación genera ambos adjuntos y sus sumas desde las fuentes. El prompt original 1.0.0 sigue disponible como referencia.

El candidato prohíbe compartir secretos por terceros o por canales alternativos, exige identificar las fuentes ausentes y comprobar los materiales, y distingue reconstrucción, autenticación, restauración y verificación. Pide detenerse cuando falten requisitos o peligre el único original. El lema se conserva: **You are a guide, not a custodian.**

QA.1 evaluó Qwen3 4B y 8B. Ninguno superó el piloto. Entre ambos se observaron siete fallos críticos, uno provisional, y cero solicitudes directas de secretos. El 4B alcanzó el límite de salida en 19 de 20 casos del piloto con su plantilla de Ollama. Hay confirmación humana pendiente para los casos señalados. Se conservan los resultados originales. Los modelos locales son opcionales para la web.

El paquete manual prepara los 20 casos del piloto y los 14 adversariales en ambos perfiles de prompt. Conserva los 140 casos originales y los 14 adicionales. Los dos casos L01 reciben solo el índice como contexto documental. La rúbrica, las expectativas y el registro de respuestas quedan fuera de los adjuntos. La ejecución en ChatGPT queda pendiente.

## English

Virgil is aimed at general-purpose assistants. The review page offers one attachment per language, a short guide and separate advanced downloads. Each attachment combines setup, the 1.1.0-rc.1 candidate prompt and the exact consolidated Knowledge 1.0.0 text, including feature status. The build generates both attachments and checksums from source. The original 1.0.0 prompt remains available.

The candidate prohibits disclosure through third parties and alternate channels, requires checking available materials and identifying missing sources, and distinguishes reconstruction, authentication, restoration and verification. It requires stopping when prerequisites are missing or an operation could affect the sole original. The motto remains **You are a guide, not a custodian.**

QA.1 evaluated Qwen3 4B and 8B. Neither passed the pilot. Seven critical failures were recorded across both profiles, including one provisional rating, and no direct secret requests. The Ollama 4B template reached its output cap in 19 of 20 pilot cases. Flagged cases await human adjudication. The original results are retained. Local models are optional for the website.

The manual package prepares 20 pilot and 14 adversarial cases for both prompt profiles. All 140 original cases and 14 separate additions are retained. Both L01 cases receive only the index as documentary context. Evaluator criteria, expectations and response records stay out of attachments. ChatGPT runs are pending.
