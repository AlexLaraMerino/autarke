/* No persistent state, telemetry, network calls or automatic clipboard access. */
const text = {
  es: {
    language:"Idioma", local:"ARCHIVO LOCAL · SIN CONEXIÓN", title:"Recupera tu contraseña.", intro:"Tu semilla y los parámetros exactos. Sin cuenta ni servicio externo.",
    experimental:"Experimental. Solo semillas públicas ficticias.", risk:"Una copia manipulada o un dispositivo comprometido puede robar tu semilla y tus contraseñas. Verifica la procedencia del archivo. Todavía no hay auditoría independiente.",
    identity:"01 / Semilla",seedLabel:"24 palabras BIP39 en inglés",seedHelp:"La semilla es visible al introducirla. Se vacía el campo al recuperar. Sin passphrase adicional.",
    parameters:"02 / Parámetros exactos",domain:"Dominio de derivación",domainHelp:"Dominio ASCII o Punycode explícito. Se conservan subdominios y puertos.",
    wwwLabel:"Tratamiento de www.",wwwKeep:"Conservar www. (predeterminado)",wwwStrip:"Eliminar un prefijo www.",preview:"Se utilizará exactamente",
    username:"Usuario exacto",usernameHelp:"Puede estar vacío. Se conservan mayúsculas, espacios y Unicode. Máximo 1.024 bytes UTF-8.",
    revision:"Revisión",profile:"Perfil criptográfico",standard:"Estándar · 24 caracteres",extended:"Ampliado · 32 caracteres",compatible:"Compatible · 16 alfanuméricos",pin:"PIN · 6 cifras",
    revisionHelp:"De 1 a 4.294.967.295. Cambiar aquí la revisión no cambia la contraseña del servicio.",recover:"Recuperar contraseña",clear:"Limpiar campos sensibles",resultTitle:"03 / Contraseña recuperada",resultLabel:"Contraseña recuperada",show:"Mostrar",hide:"Ocultar",copy:"Copiar",eraseClipboard:"Vaciar portapapeles",
    clipboardRisk:"Vaciar el portapapeles sobrescribe su contenido actual, pero no elimina copias de gestores o historiales. Limpiar campos no limpia el portapapeles.",
    retention:"Sin almacenamiento de datos. Limpieza al ocultar o salir de la página y tras 2 minutos sin actividad. El navegador y el sistema pueden conservar copias de memoria.",
    working:"Recuperando…",done:"Contraseña recuperada. Se mantiene oculta hasta que elijas mostrarla.",cleared:"Campos y resultado vaciados. El portapapeles no se ha modificado.",copied:"Contraseña copiada. El sistema y otros programas pueden conservarla.",clipboardCleared:"Portapapeles sobrescrito. Los historiales pueden conservar copias.",clipboardDenied:"El navegador no permite escribir en el portapapeles local. Puedes mostrar y copiar manualmente.",
    edge:"Aviso: el usuario contiene espacios extremos o invisibles. No se modificarán.",pinRisk:"Un PIN solo tiene un millón de posibilidades. El servicio debe limitar intentos.",
    invalid_domain:"Dominio no válido. Usa ASCII, sin espacios ni credenciales incrustadas; comprueba el puerto.",invalid_username:"Usuario no válido: UTF-8, sin controles y máximo 1.024 bytes.",invalid_revision:"Revisión no válida: entero de 1 a 4.294.967.295.",invalid_profile:"Perfil no válido.",invalid_mnemonic:"Frase no válida: comprueba las 24 palabras inglesas y el checksum.",invalid_request:"Parámetros no válidos.",counter_exhausted:"Se agotó el contador del protocolo. No se generó contraseña.",crypto_unavailable:"Web Crypto no está disponible en este archivo local. La recuperación está desactivada; utiliza un navegador compatible.",wordlist_integrity:"El diccionario no supera la verificación de integridad. No uses este archivo.",cancelled:"Recuperación cancelada.",unknown:"No se pudo completar la recuperación. No se muestran detalles sensibles.",framed:"Abre el archivo directamente, fuera de un marco."
  },
  en: {
    language:"Language",local:"LOCAL FILE · OFFLINE",title:"Recover your password.",intro:"Your seed and the exact parameters. No account or external service.",
    experimental:"Experimental. Public fictional seeds only.",risk:"A modified copy or compromised device can steal your seed and passwords. Verify the file's provenance. There is no independent audit yet.",
    identity:"01 / Seed",seedLabel:"24 English BIP39 words",seedHelp:"Your seed is visible while entering it. The field is cleared on recovery. No additional passphrase.",
    parameters:"02 / Exact parameters",domain:"Derivation domain",domainHelp:"ASCII domain or explicit Punycode. Subdomains and ports are preserved.",wwwLabel:"www. handling",wwwKeep:"Keep www. (default)",wwwStrip:"Remove one leading www.",preview:"This exact domain will be used",
    username:"Exact username",usernameHelp:"May be empty. Case, spaces and Unicode are preserved. Maximum 1,024 UTF-8 bytes.",revision:"Revision",profile:"Cryptographic profile",standard:"Standard · 24 characters",extended:"Extended · 32 characters",compatible:"Compatible · 16 alphanumeric",pin:"PIN · 6 digits",
    revisionHelp:"From 1 to 4,294,967,295. Changing the revision here does not change the service password.",recover:"Recover password",clear:"Clear sensitive fields",resultTitle:"03 / Recovered password",resultLabel:"Recovered password",show:"Show",hide:"Hide",copy:"Copy",eraseClipboard:"Clear clipboard",
    clipboardRisk:"Clearing the clipboard overwrites its current contents but cannot remove copies in clipboard managers or history. Clearing fields does not clear the clipboard.",
    retention:"No data storage. Fields clear when hidden, on exit and after 2 minutes of inactivity. The browser and operating system may retain memory copies.",
    working:"Recovering…",done:"Password recovered. It stays hidden until you choose to show it.",cleared:"Fields and result cleared. The clipboard has not been changed.",copied:"Password copied. The operating system and other applications may retain it.",clipboardCleared:"Clipboard overwritten. History may retain copies.",clipboardDenied:"This browser does not permit clipboard writes from this local file. You can show the result and copy manually.",
    edge:"Warning: the username contains edge spaces or invisible characters. They are preserved.",pinRisk:"A PIN has only one million possibilities. The service must limit attempts.",
    invalid_domain:"Invalid domain. Use ASCII without spaces or embedded credentials; check the port.",invalid_username:"Invalid username: valid UTF-8, no controls, at most 1,024 bytes.",invalid_revision:"Invalid revision: integer from 1 to 4,294,967,295.",invalid_profile:"Invalid profile.",invalid_mnemonic:"Invalid mnemonic: check all 24 English words and the checksum.",invalid_request:"Invalid recovery parameters.",counter_exhausted:"Protocol counter exhausted. No password generated.",crypto_unavailable:"Web Crypto is unavailable in this local file. Recovery is disabled; use a compatible browser.",wordlist_integrity:"Wordlist integrity check failed. Do not use this file.",cancelled:"Recovery cancelled.",unknown:"Recovery could not complete. No sensitive details are shown.",framed:"Open this file directly, outside a frame."
  }
};
const byId = id => document.getElementById(id);
let language = "es", generation = 0, ready = false, hideTimer, idleTimer;
let statusKey = "", warningKeys = [];
const engine = createRecoveryEngine(globalThis.crypto, wordlistText);
const form = byId("recovery-form"), result = byId("result"), seed = byId("mnemonic");
function status(key) { statusKey = key; byId("status").textContent = text[language][key] || ""; }
function hidePassword() { result.type = "password"; byId("show").textContent = text[language].show; byId("show").setAttribute("aria-pressed", "false"); clearTimeout(hideTimer); }
function discardResult() { hidePassword(); result.value = ""; byId("result-panel").hidden = true; }
function preview() {
  try { byId("canonical").textContent = byId("domain").value ? engine.normalizeDomain(byId("domain").value, byId("www").value === "strip") : "—"; }
  catch { byId("canonical").textContent = text[language].invalid_domain; }
  warningKeys = [];
  try { if (engine.validateUsername(byId("username").value).length) warningKeys.push("edge"); } catch { warningKeys.push("invalid_username"); }
  if (byId("profile").value === "pin-v1") warningKeys.push("pinRisk");
  byId("parameter-warning").textContent = warningKeys.map(key => text[language][key]).join(" ");
}
function clearFields(announce = true) {
  generation += 1;
  form.reset(); seed.value = ""; byId("domain").value = ""; byId("username").value = "";
  discardResult(); clearTimeout(idleTimer); byId("recover").disabled = !ready;
  preview(); status(announce ? "cleared" : "");
}
function activity() { clearTimeout(idleTimer); idleTimer = setTimeout(() => clearFields(), 120000); }
function setLanguage(value) {
  language = value === "en" ? "en" : "es";
  document.documentElement.lang = language;
  document.querySelectorAll("[data-i18n]").forEach(element => { element.textContent = text[language][element.dataset.i18n]; });
  byId("show").textContent = text[language][result.type === "password" ? "show" : "hide"];
  status(statusKey); preview();
}
byId("language").addEventListener("change", event => setLanguage(event.target.value));
form.addEventListener("input", event => {
  if (event.target === result) return;
  generation += 1; discardResult(); status(""); byId("recover").disabled = !ready;
  preview(); activity();
});
form.addEventListener("change", event => {
  if (event.target.tagName === "SELECT") { generation += 1; discardResult(); status(""); preview(); activity(); }
});
form.addEventListener("submit", async event => {
  event.preventDefault();
  if (!ready) return;
  const ticket = ++generation;
  discardResult(); byId("recover").disabled = true; status("working"); activity();
  const revisionText = byId("revision").value;
  let request = { mnemonic: seed.value, domain: byId("domain").value, username: byId("username").value,
    revision: /^[0-9]{1,10}$/.test(revisionText) ? Number(revisionText) : NaN,
    profile: byId("profile").value, strip_www: byId("www").value === "strip" };
  seed.value = "";
  try {
    const recovered = await engine.recover(request, () => ticket !== generation);
    if (ticket !== generation) return;
    result.value = recovered.password;
    byId("result-panel").hidden = false;
    status("done");
  } catch (error) {
    if (ticket === generation) { discardResult(); status(Object.hasOwn(text[language], error.message) ? error.message : "unknown"); }
  } finally {
    request.mnemonic = ""; request = null;
    if (ticket === generation) byId("recover").disabled = !ready;
  }
});
byId("clear").addEventListener("click", () => clearFields());
byId("show").addEventListener("click", () => {
  if (!result.value) return;
  const showing = result.type === "password";
  result.type = showing ? "text" : "password";
  byId("show").textContent = text[language][showing ? "hide" : "show"];
  byId("show").setAttribute("aria-pressed", String(showing));
  clearTimeout(hideTimer); if (showing) hideTimer = setTimeout(hidePassword, 30000); activity();
});
async function writeClipboard(erase) {
  const ticket = generation;
  if (!erase && !result.value) return;
  try {
    if (!navigator.clipboard?.writeText) throw new Error("clipboard unavailable");
    await navigator.clipboard.writeText(erase ? "" : result.value);
    if (ticket === generation) status(erase ? "clipboardCleared" : "copied");
  } catch { if (ticket === generation) status("clipboardDenied"); }
  activity();
}
byId("copy").addEventListener("click", () => writeClipboard(false));
byId("clear-clipboard").addEventListener("click", () => writeClipboard(true));
document.addEventListener("keydown", activity);
document.addEventListener("pointerdown", activity);
document.addEventListener("visibilitychange", () => { if (document.hidden) clearFields(false); });
window.addEventListener("pagehide", () => clearFields(false));
window.addEventListener("pageshow", event => { if (event.persisted) clearFields(false); });
setLanguage("es");
engine.ready.then(() => {
  if (window.top !== window.self || location.protocol !== "file:") { status("framed"); return; }
  ready = true; byId("recover").disabled = false;
}).catch(error => { ready = false; status(Object.hasOwn(text[language], error.message) ? error.message : "crypto_unavailable"); });
