# Compilación y verificación macOS — M4

[English](../../MACOS_BUILD.md) · [Aceptación](M4_ACCEPTANCE.md) · [Informe](MILESTONE_REPORT.md)

Aceptación experimental terminada 2026-12-13 en macOS 27.0.1 arm64 con datos ficticios. Mantener cerradas puertas de uso real/publicación. Sin autorización M5.

## Compilar y ejecutar

Preparación: Xcode 27.2 / Swift 6.4.2 (modo de lenguaje Swift 5), Rust/Cargo 1.100.1 y dependencias fijadas en caché, Python para scripts de desarrollo. Destino: arquitectura del equipo, macOS 14+; no probados Intel ni ejecución en sistema mínimo. Aplicación sin Python/Node/servidor/procesos auxiliares al ejecutarse.

```sh
security find-identity -v -p codesigning
python3 tools/build_macos.py --profile "$AUTARKE_PROFILE" --identity "$AUTARKE_SIGNING_IDENTITY"
codesign --verify --strict --verbose=2 build/macos/Autarke.app
codesign -d --entitlements - build/macos/Autarke.app
open build/macos/Autarke.app
```

En otro Mac autorizado, aportar perfil Mac App Development compatible y nombre/huella exactos de certificado válido. El script valida fechas, OSX, UDID de aprovisionamiento de este Mac, certificado, equipo, App ID org.autarkeproject.autarke y grupo Keychain. Incorpora perfil en Contents, firma con hardened runtime/App Sandbox, sin permisos de red/depuración, y verifica. No crea identificadores/perfiles Apple, pide credenciales, exporta claves privadas, notariza ni publica.

Perfil local vence 2027-12-11; certificado elegido antes, 2027-09-14. Sistema decide autorización efectiva. Encontrar archivo de perfil por sí solo no la demuestra.

Cargo --offline --locked --no-default-features --features runtime --lib enlaza Rust estático. Sin cargo en PATH se reutiliza ~/.cache/autarke-m2 preparado. Preparación inicial descarga herramientas/dependencias; compilación preparada/ejecución no las necesita. Sin promesa de compilar offline en equipo nuevo no preparado.

Sin perfil/identidad el script sigue generando vista previa ad hoc, sustituyendo bundle local. No permite DP Keychain aprobado ni ofrece alternativa débil; no sirve para reproducir aceptación firmada. No borra bóveda almacenada aparte.

## Verificación automática y real

```sh
python3 tools/test_macos.py
/usr/bin/sandbox-exec -f tests/offline.sb .venv/bin/python -u tests/offline_native.py
python3 tools/build_keychain_acceptance.py --identity DEF22DC597F207B240587B4646441F786245A859
build/acceptance/KeychainProbe.app/Contents/MacOS/KeychainProbe --network-denial
build/acceptance/KeychainProbe.app/Contents/MacOS/KeychainProbe --audit-files
```

Ejecutable nativo prueba archivos/FFI/portapapeles reales y modelo con claves aportadas; fallos Keychain explícitamente simulados. -34018 sin firma autorizada es control negativo. Comprobador firmado separado usa servicios reales y permisos efectivos heredados; sin custodia simulada. Solo atributos no sensibles permitidos y bytes cifrados propios para oráculo independiente. Nunca entrega claves/estado claro; excluido de Autarke.app.

Durante fase de dos registros ficticios, escenario protegido/retirada demostró denegación IPv4/IPv6 y lectura de claves/reapertura autenticadas en mismo proceso. Rechaza intencionadamente ese escenario en bóveda final vacía o con registros/raíz distintos. Recrear solo datos ficticios para repetirlo; evidencia archivada en build/acceptance excluido. Sandbox externo anidado produjo trap libsecinit antes de main; App Sandbox firmado propio conservado para probar denegación IP. Sin afirmar desconexión global del sistema.

Comandos M1–M3 en [Pruebas](TESTING.md). Rust: cargo test --manifest-path core/Cargo.toml --offline --locked --features runtime. Pruebas independientes requieren .venv/biblioteca dinámica de producción preparadas. Nunca introducir raíces reales en adaptadores de trazas.

## Lista real completada

Superadas las seis áreas originales en [alcance registrado](M4_ACCEPTANCE.md):

1. Frase aleatoria de solo lectura, confirmaciones, autorización de bóveda vacía; elementos/metadatos protegidos reales.
2. Cerrar/abrir/contraseña/Touch ID, lecturas sucesivas, cancelación, denegación sin interacción y atributos no sincronizables/solo dispositivo. Reinicio de aplicación, no del sistema.
3. Credenciales deterministas/convencionales y recuperación independiente; reparación real de clave ausente/frase errónea sin sobrescribir.
4. Manual/inactividad/pantalla/suspensión reales y acceso posterior; limpieza visible. Carreras/fallos asíncronos complementados con pruebas del modelo.
5. Cancelar/confirmar candidata, historial operativo, papelera/restaurar/purgar y eliminar identidad con autenticación nueva. Cancelar eliminación aparte conservó archivo exacto/ambas claves protegidas.
6. Teclado nativo, etiquetas EN/ES y legibilidad; revisión limitada VoiceOver en español por propietario. No certificación completa.

Valores restaurados: inactividad 300 segundos, portapapeles 30. Aplicación bloqueada con identidad pública ficticia vacía de prueba negativa. Nunca usarla para credenciales reales. Captura QA cifrada conservada solo como artefacto de desarrollo.

## Capturas y límites

`python3 tools/capture_macos.py` genera **capturas ficticias separadas/rotuladas**, no prueba autenticación. Históricas: [incorporación española](../screenshots/m4-onboarding-es.png), [credenciales oscuras](../screenshots/m4-credentials-es.png), [ajustes claros ingleses](../screenshots/m4-settings-en-light.png). Aceptación real usó aplicación firmada; propietario realizó/confirmó métodos físicos y VoiceOver.

Registro detalla correcciones de perfil/igualdad de ACL, logs acotados y límites de memoria/portapapeles/rollback, corte físico, plataformas, navegadores de recuperación, licencias/recurso original y revisión independiente. Compilar como desarrollador no concede garantía de producción ni distribución.

## Compilación experimental firmada de M5

Tras preparar dependencias, usa el perfil de desarrollo y la identidad autorizados con `python3 tools/build_macos.py --sovereign --profile <ruta> --identity <identidad>`. La aplicación queda en `build/macos-m5/Autarke.app`. Añade `--sovereign-qa` para generar `build/macos-m5-qa/Autarke.app` con almacenamiento local y servicio de Keychain propios para datos ficticios. Mantén cerrada la instalación M4 ordinaria durante las pruebas. Comprueba con `codesign --verify --strict`. M5 añade lectura y escritura de archivos elegidos por el usuario y marcadores limitados a la aplicación. Comprueba los permisos efectivos y realiza las autenticaciones físicas por separado. [Resultados actuales](MILESTONE_REPORT.md).

## Instalaciones QA firmadas por nombre

Usa `--qa-slot migration` con M4 y vuelve a usarlo junto con `--sovereign` para M5. En ambos casos indica el perfil y la identidad autorizados. Las dos compilaciones comparten la instalación ficticia de migración. Para instalaciones nuevas M5 usa `--sovereign --qa-slot whole`, `ab`, `ac` o `bc`. La app conserva el identificador autorizado y asigna un directorio y un servicio de Keychain a cada instalación. Cierra una compilación antes de abrir otra con el mismo identificador y comprueba el nombre visible. [Resultados y límites de las pruebas firmadas](M5_ACCEPTANCE.md).

La [sonda firmada M5](../../apps/macos/Tests/SovereigntyAcceptance.swift) es independiente de la aplicación de escritorio. Compílala con `python3 tools/build_sovereignty_acceptance.py --identity <identidad> --fictional-backup <respaldo-firmado-ficticio>` tras compilar la instalación QA de migración M5. La sonda comprueba los registros ficticios esperados y solo usa directorios QA firmados. Sus modos son `--cycle`, `--restore-audit`, `--partial-export` y `--cancel-device`. `--interrupt-export <UUID>` termina la sonda tras publicar la primera parte. `--audit-interrupted-export <mismo UUID>` comprueba el estado desde otro proceso. Ambos usan un subdirectorio de pruebas aislado.

## Sondas firmadas de interrupción y conciliación

Usa un UUID nuevo por caso en la sonda firmada de migración. Ejecuta `--closure-stage <migration|import|device|compact> <UUID>`, espera salida por señal 137 y ejecuta `--closure-audit <caso> <mismo UUID>` en otro proceso. Para altas, `--closure-resume` requiere la autorización protegida pertinente y `--closure-cancel` espera cancelación del sistema. Cada caso usa su propio directorio y servicio de Keychain de prueba. La instalación firmada `closure` admite tres fragmentos cifrados de prueba mediante `--fixture-parts` del constructor de la sonda.
