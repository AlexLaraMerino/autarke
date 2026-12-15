//! Experimental Autarke v1 derivation. Public fictional test data only.
use bip39::{Language, Mnemonic};
#[cfg(feature = "experimental-traces")]
use hkdf::Hkdf;
#[cfg(feature = "experimental-traces")]
use hmac::{Hmac, Mac};
#[cfg(feature = "experimental-traces")]
use serde_json::{json, Map, Value};
#[cfg(feature = "experimental-traces")]
use sha2::Sha256;
#[cfg(feature = "experimental-traces")]
use std::collections::BTreeMap;
use unicode_general_category::{get_general_category, GeneralCategory};

type Result<T> = std::result::Result<T, &'static str>;
#[cfg(feature = "experimental-traces")]
const SALT: &[u8] = b"autarke/v1/root";
const CONTEXT: &[u8] = b"autarke/v1/credential";
const FULL: &[u8] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%&*+-_";
const ALPHANUMERIC: &[u8] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
const NUMERIC: &[u8] = b"0123456789";
#[cfg(feature = "experimental-traces")]
const SECTORS: [&str; 7] = ["password", "vault", "sync", "discovery", "authority", "backup", "history"];

pub fn hex(bytes: &[u8]) -> String {
    bytes.iter().map(|b| format!("{b:02x}")).collect()
}

fn bounded_decimal(text: &str, maximum: u32) -> Option<u32> {
    if text.is_empty() || !text.bytes().all(|b| b.is_ascii_digit()) {
        return None;
    }
    let significant = text.trim_start_matches('0');
    let significant = if significant.is_empty() { "0" } else { significant };
    let limit = maximum.to_string();
    if (significant.len(), significant) > (limit.len(), limit.as_str()) {
        return None;
    }
    significant.parse().ok()
}

pub fn normalize_domain(input: &str, strip_www: bool) -> Result<String> {
    if input.is_empty() || !input.bytes().all(|b| (0x21..=0x7e).contains(&b) && b != b'\\') {
        return Err("invalid_domain");
    }
    let mut remainder = input;
    for scheme in ["http://", "https://"] {
        if remainder.get(..scheme.len()).is_some_and(|s| s.eq_ignore_ascii_case(scheme)) {
            remainder = &remainder[scheme.len()..];
            break;
        }
    }
    let authority = remainder.split(['/', '?', '#']).next().unwrap_or("");
    if authority.is_empty() || authority.contains(['@', '[', ']']) || authority.matches(':').count() > 1 {
        return Err("invalid_domain");
    }
    let (hostname, port) = match authority.split_once(':') {
        None => (authority, None),
        Some((host, digits)) => {
            let number = bounded_decimal(digits, 65535).filter(|n| *n != 0).ok_or("invalid_domain")?;
            (host, Some(number))
        }
    };
    let hostname = hostname.strip_suffix('.').unwrap_or(hostname).to_ascii_lowercase();
    if hostname.is_empty() || hostname.len() > 253 {
        return Err("invalid_domain");
    }
    let labels: Vec<_> = hostname.split('.').collect();
    for label in &labels {
        if label.is_empty() || label.len() > 63 || label.starts_with('-') || label.ends_with('-')
            || !label.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'-') {
            return Err("invalid_domain");
        }
    }
    if labels.len() == 4 && labels.iter().all(|label| bounded_decimal(label, 255).is_some()) {
        return Err("invalid_domain");
    }
    let selected = if strip_www { hostname.strip_prefix("www.").unwrap_or(&hostname) } else { &hostname };
    if selected.is_empty() {
        return Err("invalid_domain");
    }
    let selected_labels: Vec<_> = selected.split('.').collect();
    if selected_labels.len() == 4 && selected_labels.iter().all(|label| bounded_decimal(label,255).is_some()) {
        return Err("invalid_domain");
    }
    Ok(match port { Some(n) => format!("{selected}:{n}"), None => selected.to_owned() })
}

fn white_space(c: char) -> bool {
    matches!(c as u32, 0x9..=0xd | 0x20 | 0x85 | 0xa0 | 0x1680 | 0x2000..=0x200a | 0x2028..=0x2029 | 0x202f | 0x205f | 0x3000)
}

pub fn validate_username(username: &str) -> Result<Vec<&'static str>> {
    if username.len() > 1024 || username.chars().any(|c| (c as u32) < 32 || (0x7f..=0x9f).contains(&(c as u32))) {
        return Err("invalid_username");
    }
    let mut warnings = Vec::new();
    if username.chars().next().is_some_and(white_space) || username.chars().next_back().is_some_and(white_space) {
        warnings.push("edge_whitespace");
    }
    if username.chars().any(|c| get_general_category(c) == GeneralCategory::Format || (white_space(c) && c != ' ')) {
        warnings.push("invisible_characters");
    }
    Ok(warnings)
}

pub fn decode_mnemonic(text: &str) -> Result<(Vec<u8>, String)> {
    if !text.bytes().all(|b| b.is_ascii_alphabetic() || matches!(b, b' ' | b'\t' | b'\r' | b'\n')) {
        return Err("invalid_mnemonic");
    }
    let normalized = text.split_ascii_whitespace().map(str::to_ascii_lowercase).collect::<Vec<_>>().join(" ");
    if normalized.split(' ').count() != 24 {
        return Err("invalid_mnemonic");
    }
    let mnemonic = Mnemonic::parse_in_normalized(Language::English, &normalized).map_err(|_| "invalid_mnemonic")?;
    let entropy = mnemonic.to_entropy();
    if entropy.len() != 32 {
        return Err("invalid_mnemonic");
    }
    Ok((entropy, normalized))
}

pub fn encode_entropy(entropy: &[u8]) -> Result<String> {
    if entropy.len() != 32 {
        return Err("invalid_entropy");
    }
    Mnemonic::from_entropy_in(Language::English, entropy).map(|m| m.to_string()).map_err(|_| "invalid_entropy")
}

#[cfg(feature = "experimental-traces")]
pub fn sector_keys(entropy: &[u8]) -> Result<(Vec<u8>, BTreeMap<String, Vec<u8>>)> {
    if entropy.len() != 32 {
        return Err("invalid_entropy");
    }
    let (prk, hkdf) = Hkdf::<Sha256>::extract(Some(SALT), entropy);
    let mut keys = BTreeMap::new();
    for sector in SECTORS {
        let mut key = vec![0; 32];
        hkdf.expand(format!("autarke/v1/{sector}").as_bytes(), &mut key).map_err(|_| "invalid_request")?;
        keys.insert(sector.to_owned(), key);
    }
    Ok((prk.to_vec(), keys))
}

fn profile_config(profile: &str) -> Result<(usize, &'static [u8], u8)> {
    match profile {
        "standard-v1" => Ok((24, FULL, 216)),
        "extended-v1" => Ok((32, FULL, 216)),
        "compatible-v1" => Ok((16, ALPHANUMERIC, 248)),
        "pin-v1" => Ok((6, NUMERIC, 250)),
        _ => Err("invalid_profile"),
    }
}

pub fn credential_prefix(domain: &str, username: &str, revision: u32, profile: &str) -> Result<Vec<u8>> {
    if normalize_domain(domain, false)? != domain { return Err("invalid_domain"); }
    validate_username(username)?;
    if revision == 0 { return Err("invalid_revision"); }
    profile_config(profile)?;
    let mut prefix = Vec::new();
    for field in [CONTEXT, domain.as_bytes(), username.as_bytes()] {
        prefix.extend_from_slice(&(field.len() as u32).to_be_bytes());
        prefix.extend_from_slice(field);
    }
    prefix.extend_from_slice(&revision.to_be_bytes());
    prefix.extend_from_slice(&(profile.len() as u32).to_be_bytes());
    prefix.extend_from_slice(profile.as_bytes());
    Ok(prefix)
}

#[cfg(feature = "experimental-traces")]
pub struct HmacStream {
    key: Vec<u8>,
    prefix: Vec<u8>,
    next_counter: u64,
    buffer: Vec<u8>,
    offset: usize,
    pub blocks: Vec<Value>,
}

#[cfg(feature = "experimental-traces")]
impl HmacStream {
    pub fn new(key: &[u8], prefix: &[u8]) -> Result<Self> {
        if key.len() != 32 { return Err("invalid_request"); }
        Ok(Self { key: key.to_vec(), prefix: prefix.to_vec(), next_counter: 0,
            buffer: Vec::new(), offset: 0, blocks: Vec::new() })
    }
}

#[cfg(feature = "experimental-traces")]
impl Iterator for HmacStream {
    type Item = Result<u8>;
    fn next(&mut self) -> Option<Self::Item> {
        if self.offset == self.buffer.len() {
            let counter = match u32::try_from(self.next_counter) {
                Ok(counter) => counter,
                Err(_) => return Some(Err("counter_exhausted")),
            };
            let mut message = self.prefix.clone();
            message.extend_from_slice(&counter.to_be_bytes());
            let mut mac = Hmac::<Sha256>::new_from_slice(&self.key).expect("HMAC accepts any key length");
            mac.update(&message);
            self.buffer = mac.finalize().into_bytes().to_vec();
            self.blocks.push(json!({"counter":counter,"message_hex":hex(&message),"hmac_hex":hex(&self.buffer)}));
            self.next_counter += 1;
            self.offset = 0;
        }
        let byte = self.buffer[self.offset];
        self.offset += 1;
        Some(Ok(byte))
    }
}

#[cfg(feature = "experimental-traces")]
pub fn sample_password(profile: &str, stream: &mut impl Iterator<Item = Result<u8>>) -> Result<Value> {
    let (length, alphabet, threshold) = profile_config(profile)?;
    let mut candidate = Vec::new();
    let mut rejected = Vec::new();
    let mut candidates = Vec::new();
    let mut consumed = 0u64;
    for value in stream {
        let value = value?;
        let offset = consumed;
        consumed += 1;
        if value >= threshold {
            rejected.push(offset);
            continue;
        }
        candidate.push(alphabet[value as usize % alphabet.len()]);
        if candidate.len() == length {
            let valid = profile == "pin-v1" || (candidate.iter().any(u8::is_ascii_uppercase)
                && candidate.iter().any(u8::is_ascii_lowercase) && candidate.iter().any(u8::is_ascii_digit)
                && (profile == "compatible-v1" || candidate.iter().any(|c| b"!@#$%&*+-_".contains(c))));
            let text = String::from_utf8(candidate.clone()).expect("profile alphabets are ASCII");
            candidates.push(json!({"text":text,"end_offset":consumed,"accepted":valid}));
            if valid {
                return Ok(json!({"password":text,"consumed_bytes":consumed,"rejected_offsets":rejected,"candidates":candidates}));
            }
            candidate.clear();
        }
    }
    Err("counter_exhausted")
}

#[cfg(feature = "experimental-traces")]
pub fn handle(request: &Map<String, Value>) -> Result<Value> {
    let operation = match request.get("operation") {
        None => "derive", Some(v) => v.as_str().ok_or("invalid_request")?,
    };
    let allowed: &[&str] = match operation {
        "derive" => &["operation","protocol","domain","username","revision","profile","strip_www","mnemonic"],
        "normalize" => &["operation","protocol","domain","strip_www"],
        "decode" => &["operation","protocol","mnemonic"],
        "from_entropy" => &["operation","protocol","entropy_hex"],
        _ => return Err("invalid_request"),
    };
    if request.keys().any(|key| !allowed.contains(&key.as_str())) { return Err("invalid_request"); }
    if request.get("protocol").is_some_and(|v| v.as_str() != Some("autarke/v1")) { return Err("invalid_request"); }
    if operation == "from_entropy" {
        let text = request.get("entropy_hex").and_then(Value::as_str).ok_or("invalid_entropy")?;
        if text.len() != 64 || !text.bytes().all(|b| b.is_ascii_hexdigit()) { return Err("invalid_entropy"); }
        let entropy: Vec<u8> = (0..64).step_by(2).map(|i| u8::from_str_radix(&text[i..i+2],16).expect("validated hex")).collect();
        return Ok(json!({"entropy_hex":hex(&entropy),"mnemonic":encode_entropy(&entropy)?}));
    }
    if operation == "decode" {
        let text = request.get("mnemonic").and_then(Value::as_str).ok_or("invalid_mnemonic")?;
        let (entropy, mnemonic) = decode_mnemonic(text)?;
        return Ok(json!({"entropy_hex":hex(&entropy),"mnemonic":mnemonic}));
    }
    let source = request.get("domain").and_then(Value::as_str).ok_or("invalid_domain")?;
    let strip_www = match request.get("strip_www") { None => false, Some(v) => v.as_bool().ok_or("invalid_domain")? };
    let domain = normalize_domain(source, strip_www)?;
    if operation == "normalize" { return Ok(json!({"domain":domain})); }
    let username = request.get("username").and_then(Value::as_str).ok_or("invalid_username")?;
    let warnings = validate_username(username)?;
    let revision = match request.get("revision") {
        None => 1,
        Some(v) => v.as_u64().filter(|n| *n > 0 && *n <= u32::MAX as u64).ok_or("invalid_revision")? as u32,
    };
    let profile = match request.get("profile") {
        None => "standard-v1", Some(v) => v.as_str().ok_or("invalid_profile")?,
    };
    profile_config(profile)?;
    let text = request.get("mnemonic").and_then(Value::as_str).ok_or("invalid_mnemonic")?;
    let (entropy, mnemonic) = decode_mnemonic(text)?;
    let (prk, keys) = sector_keys(&entropy)?;
    let prefix = credential_prefix(&domain, username, revision, profile)?;
    let mut stream = HmacStream::new(&keys["password"], &prefix)?;
    let sample = sample_password(profile, &mut stream)?;
    let sector_hex: BTreeMap<_, _> = keys.iter().map(|(k,v)| (k,hex(v))).collect();
    let mut result = json!({"protocol":"autarke/v1","normalization":"domain-v1","domain":domain,
        "username":username,"revision":revision,"profile":profile,"warnings":warnings,
        "entropy_hex":hex(&entropy),"mnemonic":mnemonic,"prk_hex":hex(&prk),"sector_keys_hex":sector_hex,
        "prefix_hex":hex(&prefix),"blocks":stream.blocks});
    result.as_object_mut().expect("constructed object").extend(sample.as_object().expect("sample object").clone());
    Ok(result)
}

#[cfg(all(test, feature = "experimental-traces"))]
mod tests {
    use super::*;

    fn vector_bytes(vector: &serde_json::Value, key: &str) -> Vec<u8> {
        let value = vector[key].as_str().unwrap();
        assert_eq!(value.len() % 2, 0);
        (0..value.len())
            .step_by(2)
            .map(|offset| u8::from_str_radix(&value[offset..offset + 2], 16).unwrap())
            .collect()
    }

    #[test]
    fn hkdf_sha256_public_vectors() {
        let fixtures: serde_json::Value = serde_json::from_str(include_str!(
            "../../tests/vectors/hkdf-hmac-autarke.json"
        )).unwrap();
        for vector in fixtures["hkdf"].as_array().unwrap() {
            let raw = |key: &str| vector_bytes(vector, key);
            let (prk, hkdf) = Hkdf::<Sha256>::extract(Some(&raw("salt")), &raw("ikm"));
            assert_eq!(prk.as_slice(), raw("prk"));
            let expected = raw("okm");
            let mut output = vec![0; expected.len()];
            hkdf.expand(&raw("info"), &mut output).unwrap();
            assert_eq!(output, expected);
        }
    }

    #[test]
    fn hmac_sha256_public_vectors() {
        let fixtures: serde_json::Value = serde_json::from_str(include_str!(
            "../../tests/vectors/hkdf-hmac-autarke.json"
        )).unwrap();
        for vector in fixtures["hmac"].as_array().unwrap() {
            let raw = |key: &str| vector_bytes(vector, key);
            let mut mac = Hmac::<Sha256>::new_from_slice(&raw("key")).unwrap();
            mac.update(&raw("message"));
            assert_eq!(mac.finalize().into_bytes().as_slice(), raw("tag"));
        }
    }

    #[test]
    fn all_sampler_bytes_are_unbiased() {
        for profile in ["standard-v1","extended-v1","compatible-v1","pin-v1"] {
            let (_,alphabet,threshold)=profile_config(profile).unwrap();
            let mut counts=vec![0;alphabet.len()];
            for b in 0..=255u8 {
                let mut bytes=vec![b,0,26,52,62];
                bytes.extend(std::iter::repeat_n(0,40));
                let sample=sample_password(profile,&mut bytes.into_iter().map(Ok)).unwrap();
                if b < threshold {
                    let index=b as usize % alphabet.len();
                    counts[index]+=1;
                    assert_eq!(sample["candidates"][0]["text"].as_str().unwrap().as_bytes()[0],alphabet[index]);
                    assert!(!sample["rejected_offsets"].as_array().unwrap().contains(&json!(0)));
                } else {
                    assert!(sample["rejected_offsets"].as_array().unwrap().contains(&json!(0)));
                }
            }
            assert!(counts.iter().all(|count| *count==threshold as usize/alphabet.len()));
        }
    }

    #[test]
    fn bip39_public_answers() {
        assert_eq!(encode_entropy(&[0;32]).unwrap(), format!("{}art", "abandon ".repeat(23)));
        assert_eq!(encode_entropy(&[255;32]).unwrap(), format!("{}vote", "zoo ".repeat(23)));
        assert_eq!(decode_mnemonic(&encode_entropy(&[0;32]).unwrap()).unwrap().0, [0;32]);
        assert!(decode_mnemonic(&"abandon ".repeat(24)).is_err());
    }

    #[test]
    fn serialization_known_layout() {
        let prefix = credential_prefix("a", "é", 1, "pin-v1").unwrap();
        assert_eq!(hex(&prefix), "0000001561757461726b652f76312f63726564656e7469616c000000016100000002c3a9000000010000000670696e2d7631");
        assert_eq!(SALT.len(),15);
        assert_eq!(CONTEXT.len(),21);
    }

    #[test]
    fn sampler_boundaries_and_whole_candidate_rejection() {
        for (profile, last, first, len) in [("standard-v1",215,216,24), ("compatible-v1",247,248,16), ("pin-v1",249,250,6)] {
            let mut bytes = vec![first,255,last];
            bytes.extend_from_slice(&[0,26,52,62]);
            bytes.extend(std::iter::repeat_n(0, len));
            let sample = sample_password(profile,&mut bytes.into_iter().map(Ok)).unwrap();
            assert_eq!(sample["rejected_offsets"],json!([0,1]));
        }
        let mut bytes = vec![0;24];
        bytes.extend_from_slice(&[0,26,52,62]);
        bytes.extend(std::iter::repeat_n(0,20));
        let sample = sample_password("standard-v1",&mut bytes.into_iter().map(Ok)).unwrap();
        assert_eq!(sample["candidates"][0]["accepted"],false);
        assert_eq!(sample["candidates"][1]["end_offset"],48);
        assert_eq!(sample["password"],"Aa0!AAAAAAAAAAAAAAAAAAAA");
        let sample = sample_password("pin-v1", &mut vec![0,1,2,3,4,5].into_iter().map(Ok)).unwrap();
        assert_eq!(sample["password"],"012345");
    }

    #[test]
    fn last_counter_does_not_wrap() {
        let mut stream = HmacStream::new(&[1;32],b"public fixture").unwrap();
        stream.next_counter = u32::MAX as u64;
        for _ in 0..32 { assert!(stream.next().unwrap().is_ok()); }
        assert_eq!(stream.blocks.len(),1);
        assert_eq!(stream.blocks[0]["counter"],u32::MAX);
        assert_eq!(stream.next(),Some(Err("counter_exhausted")));
        assert_eq!(stream.next(),Some(Err("counter_exhausted")));
    }

    #[test]
    fn domain_and_username_bounds() {
        let host = format!("{}.{}.{}.{}", "a".repeat(63), "b".repeat(63), "c".repeat(63), "d".repeat(61));
        assert_eq!(host.len(),253);
        assert!(normalize_domain(&(host.clone()+".:65535"),false).is_ok());
        assert!(normalize_domain(&(host+"a"),false).is_err());
        assert!(validate_username(&"😀".repeat(256)).is_ok());
        assert!(validate_username(&"😀".repeat(257)).is_err());
        for c in (0..32).chain(0x7f..=0x9f) { assert!(validate_username(&char::from_u32(c).unwrap().to_string()).is_err()); }
    }
}

#[cfg(feature = "runtime")]
pub mod runtime;

#[cfg(feature = "sovereign")]
pub mod sovereign;
