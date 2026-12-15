/* Independent Autarke v1 implementation. Cryptographic primitives: Web Crypto. */
function createRecoveryEngine(cryptoProvider, wordlistText) {
  "use strict";
  const subtle = cryptoProvider?.subtle;
  const encode = new TextEncoder();
  const full = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%&*+-_";
  const profiles = Object.freeze({
    "standard-v1": [24, full, 216],
    "extended-v1": [32, full, 216],
    "compatible-v1": [16, "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789", 248],
    "pin-v1": [6, "0123456789", 250]
  });
  const words = wordlistText.trimEnd().split("\n");
  const indices = new Map(words.map((word, index) => [word, index]));
  const fail = code => { throw new Error(code); };
  const hex = bytes => Array.from(bytes, b => b.toString(16).padStart(2, "0")).join("");
  const ready = (async () => {
    if (!subtle) fail("crypto_unavailable");
    if (words.length !== 2048 || indices.size !== 2048 ||
        hex(new Uint8Array(await subtle.digest("SHA-256", encode.encode(wordlistText)))) !==
        "2f5eed53a4727b4bf8880d8f3f199efc90e58503646d9ff8eff3a2ed3b24dbda") fail("wordlist_integrity");
  })();
  const decimal = (value, limit) => {
    if (!/^[0-9]+$/.test(value)) return null;
    const digits = value.replace(/^0+/, "") || "0";
    const bound = String(limit);
    if (digits.length > bound.length || (digits.length === bound.length && digits > bound)) return null;
    return Number(digits);
  };
  const isIpv4 = host => {
    const labels = host.split(".");
    return labels.length === 4 && labels.every(label => decimal(label, 255) !== null);
  };
  function normalizeDomain(source, stripWww = false) {
    if (typeof source !== "string" || typeof stripWww !== "boolean" || !source || /[^\x21-\x7e]|\\/.test(source)) fail("invalid_domain");
    const authority = source.replace(/^https?:\/\//i, "").split(/[/?#]/, 1)[0];
    if (!authority || /[@\[\]]/.test(authority) || (authority.match(/:/g) || []).length > 1) fail("invalid_domain");
    let [host, rawPort] = authority.split(":");
    let port = "";
    if (rawPort !== undefined) {
      const value = decimal(rawPort, 65535);
      if (value === null || value === 0) fail("invalid_domain");
      port = ":" + value;
    }
    host = host.replace(/\.$/, "").toLowerCase();
    if (!host || host.length > 253 || host.split(".").some(label =>
      label.length > 63 || !/^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$/.test(label))) fail("invalid_domain");
    if (isIpv4(host)) fail("invalid_domain");
    if (stripWww && host.startsWith("www.")) host = host.slice(4);
    if (!host || isIpv4(host)) fail("invalid_domain");
    return host + port;
  }
  const whitespace = c => /^[\u0009-\u000d\u0020\u0085\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000]$/u.test(c);
  function validateUsername(username) {
    if (typeof username !== "string" || /[\u0000-\u001f\u007f-\u009f]/u.test(username)) fail("invalid_username");
    for (const point of username) {
      const value = point.codePointAt(0);
      if (value >= 0xd800 && value <= 0xdfff) fail("invalid_username");
    }
    if (encode.encode(username).length > 1024) fail("invalid_username");
    const points = Array.from(username), warnings = [];
    if (points.length && (whitespace(points[0]) || whitespace(points[points.length - 1]))) warnings.push("edge_whitespace");
    if (points.some(c => /\p{Cf}/u.test(c) || (c !== " " && whitespace(c)))) warnings.push("invisible_characters");
    return warnings;
  }
  async function decodeMnemonic(mnemonic) {
    if (typeof mnemonic !== "string" || /[^A-Za-z \t\r\n]/.test(mnemonic)) fail("invalid_mnemonic");
    const phrase = mnemonic.toLowerCase().replace(/^[ \t\r\n]+|[ \t\r\n]+$/g, "").split(/[ \t\r\n]+/);
    if (phrase.length !== 24 || phrase.some(word => !indices.has(word))) fail("invalid_mnemonic");
    const bits = phrase.map(word => indices.get(word).toString(2).padStart(11, "0")).join("");
    const entropy = Uint8Array.from({ length: 32 }, (_, i) => parseInt(bits.slice(i * 8, i * 8 + 8), 2));
    try {
      const digest = new Uint8Array(await subtle.digest("SHA-256", entropy));
      const valid = digest[0] === parseInt(bits.slice(256), 2);
      digest.fill(0);
      if (!valid) fail("invalid_mnemonic");
      return entropy;
    } catch (error) { entropy.fill(0); throw error; }
  }
  function u32(value) {
    const bytes = new Uint8Array(4);
    new DataView(bytes.buffer).setUint32(0, value, false);
    return bytes;
  }
  function concat(...parts) {
    const output = new Uint8Array(parts.reduce((n, part) => n + part.length, 0));
    let offset = 0;
    for (const part of parts) { output.set(part, offset); offset += part.length; }
    return output;
  }
  const field = text => { const data = encode.encode(text); return concat(u32(data.length), data); };
  function prefixFor(domain, username, revision, profile) {
    return concat(field("autarke/v1/credential"), field(domain), field(username), u32(revision), field(profile));
  }
  class ByteStream {
    constructor(key, prefix) { this.key = key; this.prefix = prefix; this.counter = 0; this.block = new Uint8Array(0); this.offset = 0; }
    async next() {
      if (this.offset === this.block.length) {
        if (this.counter > 0xffffffff) fail("counter_exhausted");
        this.block.fill(0);
        this.block = new Uint8Array(await subtle.sign("HMAC", this.key, concat(this.prefix, u32(this.counter))));
        this.counter += 1;
        this.offset = 0;
      }
      return this.block[this.offset++];
    }
    clear() { this.block.fill(0); this.prefix.fill(0); this.key = null; }
  }
  async function sample(profile, stream, cancelled = () => false) {
    const [length, alphabet, threshold] = profiles[profile];
    let candidate = "";
    while (true) {
      if (cancelled()) fail("cancelled");
      const value = await stream.next();
      if (value >= threshold) continue;
      candidate += alphabet[value % alphabet.length];
      if (candidate.length !== length) continue;
      if (profile === "pin-v1" || (/[A-Z]/.test(candidate) && /[a-z]/.test(candidate) && /[0-9]/.test(candidate) &&
          (profile === "compatible-v1" || /[!@#$%&*+_\-]/.test(candidate)))) return candidate;
      candidate = "";
    }
  }
  async function recover(request, cancelled = () => false) {
    await ready;
    if (!request || typeof request !== "object" || Array.isArray(request) ||
        Object.keys(request).some(key => !["domain", "username", "revision", "profile", "strip_www", "mnemonic", "protocol"].includes(key)) ||
        (request.protocol !== undefined && request.protocol !== "autarke/v1")) fail("invalid_request");
    const domain = normalizeDomain(request.domain, request.strip_www === undefined ? false : request.strip_www);
    const warnings = validateUsername(request.username);
    const revision = request.revision === undefined ? 1 : request.revision;
    const profile = request.profile === undefined ? "standard-v1" : request.profile;
    if (!Number.isInteger(revision) || revision < 1 || revision > 0xffffffff) fail("invalid_revision");
    if (typeof profile !== "string" || !Object.hasOwn(profiles, profile)) fail("invalid_profile");
    let entropy, rootKey, passwordKey, stream;
    try {
      entropy = await decodeMnemonic(request.mnemonic);
      if (cancelled()) fail("cancelled");
      rootKey = await subtle.importKey("raw", entropy, "HKDF", false, ["deriveKey"]);
      passwordKey = await subtle.deriveKey({ name: "HKDF", hash: "SHA-256", salt: encode.encode("autarke/v1/root"),
        info: encode.encode("autarke/v1/password") }, rootKey,
        { name: "HMAC", hash: "SHA-256", length: 256 }, false, ["sign"]);
      entropy.fill(0);
      rootKey = null;
      stream = new ByteStream(passwordKey, prefixFor(domain, request.username, revision, profile));
      const password = await sample(profile, stream, cancelled);
      return { protocol: "autarke/v1", normalization: "domain-v1", domain, username: request.username, revision, profile, warnings, password };
    } finally {
      entropy?.fill(0);
      stream?.clear();
      rootKey = null; passwordKey = null;
    }
  }
  return Object.freeze({ ready, normalizeDomain, validateUsername, recover });
}
