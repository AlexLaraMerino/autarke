//! M5 portable cryptographic formats. No filesystem, Keychain, or trace access.
use ed25519_dalek::{Signature, Signer, SigningKey, VerifyingKey};
use gf256::gf;
use hkdf::Hkdf;
use hpke::{
    aead::ChaCha20Poly1305, kdf::HkdfSha256, kem::X25519HkdfSha256, Deserializable, Kem, OpModeR,
    OpModeS, Serializable,
};
use rand_chacha::{rand_core::SeedableRng, ChaCha20Rng};
use serde::Deserialize;
use sha2::{Digest, Sha256};
use std::collections::BTreeSet;
use zeroize::Zeroizing;

pub type Result<T> = std::result::Result<T, &'static str>;
type K = X25519HkdfSha256;
pub const MAX_ENVELOPE: usize = 64 * 1024 * 1024 + 70;
pub const MAX_LEDGER: usize = 8 * 1024 * 1024;
const MAGIC: &[u8; 8] = b"AUTARK5\0";
const MANIFEST: &[u8] = b"autarke/m5/manifest\0";
const DEVICE: &[u8] = b"autarke/m5/device\0";
const CHAIN: &[u8] = b"autarke/m5/chain\0";
const CUT: &[u8] = b"autarke/m5/cut\0";

#[gf(polynomial = 0x11b, generator = 0x03)]
type ShareField;

#[gf256::shamir::shamir(gf=ShareField, u=u8, rng=rand::thread_rng())]
mod interpolation {}

fn random<const N: usize>() -> Result<[u8; N]> {
    let mut bytes = [0; N];
    getrandom::getrandom(&mut bytes).map_err(|_| "random")?;
    Ok(bytes)
}

fn sector(phrase: &str, name: &[u8]) -> Result<Zeroizing<[u8; 32]>> {
    let (entropy, normalized) = crate::decode_mnemonic(phrase)?;
    let entropy = Zeroizing::new(entropy);
    let _normalized = Zeroizing::new(normalized);
    let mut out = Zeroizing::new([0; 32]);
    Hkdf::<Sha256>::new(Some(b"autarke/v1/root"), &entropy)
        .expand(name, out.as_mut())
        .map_err(|_| "hkdf")?;
    Ok(out)
}

fn authority(phrase: &str) -> Result<SigningKey> {
    Ok(SigningKey::from_bytes(&*sector(
        phrase,
        b"autarke/v1/authority",
    )?))
}

fn recipient(phrase: &str, kind: u8) -> Result<(<K as Kem>::PrivateKey, <K as Kem>::PublicKey)> {
    let name = match kind {
        1 => b"autarke/v1/backup".as_slice(),
        2 => b"autarke/v1/history".as_slice(),
        _ => return Err("kind"),
    };
    Ok(K::derive_keypair(sector(phrase, name)?.as_ref()))
}

fn concat(parts: &[&[u8]]) -> Vec<u8> {
    parts.concat()
}
fn hash(data: &[u8]) -> [u8; 32] {
    Sha256::digest(data).into()
}

fn verify(key: &[u8], message: &[u8], sig: &[u8]) -> Result<()> {
    let public = VerifyingKey::from_bytes(key.try_into().map_err(|_| "public key")?)
        .map_err(|_| "public key")?;
    let signature = Signature::from_slice(sig).map_err(|_| "signature")?;
    public
        .verify_strict(message, &signature)
        .map_err(|_| "signature")
}

pub fn manifest(phrase: &str) -> Result<[u8; 160]> {
    let key = authority(phrase)?;
    let mut out = [0; 160];
    out[..32].copy_from_slice(key.verifying_key().as_bytes());
    out[32..64].copy_from_slice(&recipient(phrase, 1)?.1.to_bytes());
    out[64..96].copy_from_slice(&recipient(phrase, 2)?.1.to_bytes());
    let signature = key.sign(&concat(&[MANIFEST, &out[..96]]));
    out[96..].copy_from_slice(&signature.to_bytes());
    Ok(out)
}

pub fn verify_manifest(manifest: &[u8]) -> Result<()> {
    if manifest.len() != 160 || manifest[32..64] == manifest[64..96] {
        return Err("manifest");
    }
    verify(
        &manifest[..32],
        &concat(&[MANIFEST, &manifest[..96]]),
        &manifest[96..],
    )
}

pub fn enroll(phrase: &str) -> Result<([u8; 160], [u8; 113], Zeroizing<[u8; 32]>)> {
    let manifest = manifest(phrase)?;
    let seed = Zeroizing::new(random::<32>()?);
    let mut certificate = [0; 113];
    certificate[..32].copy_from_slice(SigningKey::from_bytes(&seed).verifying_key().as_bytes());
    certificate[32..48].copy_from_slice(&random::<16>()?);
    certificate[48] = 3;
    let signed = concat(&[DEVICE, &hash(&manifest), &certificate[..49]]);
    certificate[49..].copy_from_slice(&authority(phrase)?.sign(&signed).to_bytes());
    Ok((manifest, certificate, seed))
}

pub fn verify_certificate(manifest: &[u8], certificate: &[u8]) -> Result<()> {
    verify_manifest(manifest)?;
    if certificate.len() != 113 || certificate[48] != 3 {
        return Err("certificate");
    }
    verify(
        &manifest[..32],
        &concat(&[DEVICE, &hash(manifest), &certificate[..49]]),
        &certificate[49..],
    )
}

fn info(kind: u8) -> Result<&'static [u8]> {
    match kind {
        1 => Ok(b"autarke/m5/backup\0"),
        2 => Ok(b"autarke/m5/event\0"),
        _ => Err("kind"),
    }
}

fn uint(data: &[u8]) -> usize {
    u32::from_be_bytes(data.try_into().expect("fixed length")) as usize
}

pub fn structure(bytes: &[u8], kind: u8) -> Result<()> {
    info(kind)?;
    if !(70..=MAX_ENVELOPE).contains(&bytes.len())
        || &bytes[..8] != MAGIC
        || bytes[8..18] != [0, 1, kind, 0, 0, 32, 0, 1, 0, 3]
        || uint(&bytes[18..22]) != bytes.len() - 54
    {
        return Err("envelope");
    }
    Ok(())
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Backup<'a> {
    #[serde(rename = "created")]
    _created: u64,
    reference: &'a str,
    #[serde(borrow)]
    vault: &'a serde_json::value::RawValue,
    ledger: Option<IncludedLedger>,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct IncludedLedger {
    anchor: Option<String>,
    frames: Vec<String>,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Event {
    id: String,
    previous: String,
    #[serde(rename = "created")]
    _created: u64,
    action: String,
    record: Option<String>,
}

fn lowercase_hex(text: &str, length: usize) -> bool {
    text.len() == length
        && text
            .bytes()
            .all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))
}

fn unhex(text: &str) -> Result<Vec<u8>> {
    if text.len() % 2 != 0 || !lowercase_hex(text, text.len()) {
        return Err("hex");
    }
    (0..text.len())
        .step_by(2)
        .map(|i| u8::from_str_radix(&text[i..i + 2], 16).map_err(|_| "hex"))
        .collect()
}

// serde treats missing Option fields as null; this wrapper instead requires a field.
fn require_fields(json: &[u8], fields: &[&str]) -> Result<()> {
    let object: std::collections::BTreeMap<String, &serde_json::value::RawValue> =
        serde_json::from_slice(json).map_err(|_| "schema")?;
    if object.len() != fields.len() || !fields.iter().all(|field| object.contains_key(*field)) {
        return Err("schema");
    }
    Ok(())
}

fn validate_body(json: &[u8], kind: u8, manifest: &[u8]) -> Result<()> {
    if kind == 1 {
        let backup: Backup = serde_json::from_slice(json).map_err(|_| "backup schema")?;
        require_fields(json, &["created", "reference", "vault", "ledger"])?;
        if !lowercase_hex(backup.reference, 32) {
            return Err("reference");
        }
        crate::runtime::validate_vault(backup.vault.get().as_bytes())?;
        if let Some(ledger) = backup.ledger {
            let frames = ledger.frames;
            if frames.len() > 4096 || frames.iter().map(String::len).sum::<usize>() > 2 * MAX_LEDGER
            {
                return Err("ledger size");
            }
            let frames: Vec<Vec<u8>> = frames
                .iter()
                .map(|frame| unhex(frame))
                .collect::<Result<_>>()?;
            let anchor = ledger.anchor.as_deref().map(unhex).transpose()?;
            validate_ledger(manifest, &frames, anchor.as_deref(), None)?;
        }
    } else {
        let event: Event = serde_json::from_slice(json).map_err(|_| "event schema")?;
        require_fields(json, &["id", "previous", "created", "action", "record"])?;
        if !lowercase_hex(&event.id, 32)
            || !lowercase_hex(&event.previous, 64)
            || ![
                "create",
                "edit",
                "renew",
                "trash",
                "restore",
                "purge",
                "backup",
                "policy",
                "compact",
                "interrupt",
            ]
            .contains(&event.action.as_str())
            || event
                .record
                .as_deref()
                .is_some_and(|id| !crate::runtime::uuid4(id))
        {
            return Err("event schema");
        }
    }
    Ok(())
}

pub fn seal(
    kind: u8,
    json: &[u8],
    manifest: &[u8],
    certificate: &[u8],
    seed: &[u8; 32],
) -> Result<Vec<u8>> {
    let info = info(kind)?;
    if json.len() > MAX_ENVELOPE - 407 {
        return Err("size");
    }
    verify_certificate(manifest, certificate)?;
    validate_body(json, kind, manifest)?;
    let device = SigningKey::from_bytes(seed);
    if device.verifying_key().as_bytes() != &certificate[..32] {
        return Err("device binding");
    }
    let recipient_start = kind as usize * 32;
    let public =
        <K as Kem>::PublicKey::from_bytes(&manifest[recipient_start..recipient_start + 32])
            .map_err(|_| "recipient")?;
    let random_seed = Zeroizing::new(random::<32>()?);
    let mut rng = ChaCha20Rng::from_seed(*random_seed);
    let (enc, mut ctx) = hpke::setup_sender::<ChaCha20Poly1305, HkdfSha256, K, _>(
        &OpModeS::Base,
        &public,
        info,
        &mut rng,
    )
    .map_err(|_| "hpke setup")?;
    let signed = Zeroizing::new(concat(&[info, manifest, certificate, json]));
    let signature = device.sign(&signed).to_bytes();
    let body = Zeroizing::new(concat(&[manifest, certificate, &signature, json]));
    let mut header = Vec::from(MAGIC.as_slice());
    header.extend([0, 1, kind, 0, 0, 32, 0, 1, 0, 3]);
    header.extend(((body.len() + 16) as u32).to_be_bytes());
    header.extend(enc.to_bytes());
    let ciphertext = ctx.seal(&body, &header).map_err(|_| "hpke seal")?;
    header.extend(ciphertext);
    Ok(header)
}

pub fn open(kind: u8, bytes: &[u8], phrase: &str) -> Result<Zeroizing<Vec<u8>>> {
    open_bound(kind, bytes, phrase, None)
}

fn open_bound(
    kind: u8,
    bytes: &[u8],
    phrase: &str,
    expected_certificate: Option<&[u8]>,
) -> Result<Zeroizing<Vec<u8>>> {
    structure(bytes, kind)?;
    let info = info(kind)?;
    let enc = <K as Kem>::EncappedKey::from_bytes(&bytes[22..54]).map_err(|_| "encapsulation")?;
    let (private, _) = recipient(phrase, kind)?;
    let mut ctx = hpke::setup_receiver::<ChaCha20Poly1305, HkdfSha256, K>(
        &OpModeR::Base,
        &private,
        &enc,
        info,
    )
    .map_err(|_| "hpke setup")?;
    let body = Zeroizing::new(
        ctx.open(&bytes[54..], &bytes[..54])
            .map_err(|_| "authentication")?,
    );
    if body.len() < 337 || body[..160] != manifest(phrase)? {
        return Err("identity");
    }
    let manifest = &body[..160];
    let certificate = &body[160..273];
    if expected_certificate.is_some_and(|expected| expected != certificate) {
        return Err("event author binding");
    }
    let json = &body[337..];
    verify_certificate(manifest, certificate)?;
    let signed = Zeroizing::new(concat(&[info, manifest, certificate, json]));
    verify(&certificate[..32], &signed, &body[273..337])?;
    validate_body(json, kind, manifest)?;
    Ok(Zeroizing::new(json.to_vec()))
}

// The library's generate() excludes zero slopes. Sample every coefficient from
// the full field with getrandom, evaluate the fixed linear polynomial using its
// field type, and use the library Shamir interpolator to reconstruct.
fn split_with(blob: &[u8], mut rng: impl FnMut(&mut [u8]) -> Result<()>) -> Result<[Vec<u8>; 3]> {
    structure(blob, 1)?;
    let mut set = [0; 16];
    rng(&mut set)?;
    let mut slopes = Zeroizing::new(vec![0; blob.len()]);
    rng(&mut slopes)?;
    Ok(std::array::from_fn(|i| {
        let index = (i + 1) as u8;
        let mut part = Vec::with_capacity(blob.len() + 65);
        part.extend(b"AUTKPART");
        part.extend([0, 1]);
        part.extend(set);
        part.extend([index, 3, 2]);
        part.extend((blob.len() as u32).to_be_bytes());
        for (byte, slope) in blob.iter().zip(slopes.iter()) {
            part.push(u8::from(
                ShareField::from(*byte) + ShareField::from(*slope) * ShareField::from(index),
            ));
        }
        part.extend(hash(&part));
        part
    }))
}

pub fn split(blob: &[u8]) -> Result<[Vec<u8>; 3]> {
    split_with(blob, |bytes| {
        getrandom::getrandom(bytes).map_err(|_| "random")
    })
}

pub fn join(parts: &[&[u8]]) -> Result<Vec<u8>> {
    if !(2..=3).contains(&parts.len()) {
        return Err("share count");
    }
    let mut indices = BTreeSet::new();
    let mut shares = Vec::new();
    for &part in parts {
        if !(135..=MAX_ENVELOPE + 65).contains(&part.len())
            || &part[..10] != b"AUTKPART\0\x01"
            || part[27..29] != [3, 2]
            || !(1..=3).contains(&part[26])
            || !indices.insert(part[26])
            || uint(&part[29..33]) != part.len() - 65
            || part.len() != parts[0].len()
            || part[10..26] != parts[0][10..26]
            || hash(&part[..part.len() - 32]) != part[part.len() - 32..]
        {
            return Err("share");
        }
        shares.push(concat(&[&part[26..27], &part[33..part.len() - 32]]));
    }
    let reconstructed = interpolation::reconstruct(&shares[..2]);
    if shares.len() == 3
        && (interpolation::reconstruct(&[&shares[0], &shares[2]]) != reconstructed
            || interpolation::reconstruct(&shares[1..]) != reconstructed)
    {
        return Err("share consistency");
    }
    structure(&reconstructed, 1)?;
    Ok(reconstructed)
}

pub fn append_event(
    manifest: &[u8],
    certificate: &[u8],
    seed: &[u8; 32],
    previous: [u8; 32],
    created: u64,
    action: &str,
    record: Option<&str>,
) -> Result<Vec<u8>> {
    let id = random::<16>()?;
    let json = serde_json::to_vec(&serde_json::json!({"id":crate::hex(&id),"previous":crate::hex(&previous),"created":created,"action":action,"record":record})).map_err(|_|"event schema")?;
    let envelope = seal(2, &json, manifest, certificate, seed)?;
    let mut frame = concat(&[
        &id,
        &previous,
        certificate,
        &(envelope.len() as u32).to_be_bytes(),
        &envelope,
    ]);
    let signed = concat(&[CHAIN, &frame]);
    frame.extend(SigningKey::from_bytes(seed).sign(&signed).to_bytes());
    Ok(frame)
}

fn validate_frame(manifest: &[u8], frame: &[u8]) -> Result<()> {
    if frame.len() < 299 || frame.len() > MAX_LEDGER {
        return Err("frame size");
    }
    let end = frame.len() - 64;
    if uint(&frame[161..165]) != end - 165 {
        return Err("frame size");
    }
    let certificate = &frame[48..161];
    verify_certificate(manifest, certificate)?;
    structure(&frame[165..end], 2)?;
    verify(
        &certificate[..32],
        &concat(&[CHAIN, &frame[..end]]),
        &frame[end..],
    )
}

pub fn validate_ledger(
    manifest: &[u8],
    frames: &[Vec<u8>],
    anchor: Option<&[u8]>,
    expected: Option<[u8; 32]>,
) -> Result<[u8; 32]> {
    verify_manifest(manifest)?;
    if frames.len() > 4096 || frames.iter().map(Vec::len).sum::<usize>() > MAX_LEDGER {
        return Err("ledger size");
    }
    let mut previous = [0; 32];
    if let Some(anchor) = anchor {
        if anchor.len() != 96 {
            return Err("anchor");
        }
        previous.copy_from_slice(&anchor[..32]);
        verify(
            &manifest[..32],
            &concat(&[CUT, &hash(manifest), &previous]),
            &anchor[32..],
        )?;
    }
    let mut ids = BTreeSet::new();
    for frame in frames {
        validate_frame(manifest, frame)?;
        if frame[16..48] != previous || !ids.insert(&frame[..16]) {
            return Err("chain");
        }
        previous = hash(frame);
    }
    if expected.is_some_and(|head| head != previous) {
        return Err("head");
    }
    Ok(previous)
}

pub fn read_event(frame: &[u8], phrase: &str) -> Result<Zeroizing<Vec<u8>>> {
    validate_frame(&manifest(phrase)?, frame)?;
    let json = open_bound(
        2,
        &frame[165..frame.len() - 64],
        phrase,
        Some(&frame[48..161]),
    )?;
    let event: Event = serde_json::from_slice(&json).map_err(|_| "event schema")?;
    if event.id != crate::hex(&frame[..16]) || event.previous != crate::hex(&frame[16..48]) {
        return Err("event binding");
    }
    Ok(json)
}

pub fn authorize_cut(phrase: &str, previous: [u8; 32]) -> Result<Vec<u8>> {
    let identity = manifest(phrase)?;
    let signature = authority(phrase)?.sign(&concat(&[CUT, &hash(&identity), &previous]));
    Ok(concat(&[&previous, &signature.to_bytes()]))
}

/// Separate M5 operations on bounded buffers. M4 calls retain their original bounds.
pub(crate) fn invoke(op: u32, input: &[u8], key: &[u8]) -> Result<Vec<u8>> {
    fn phrase(data: &[u8]) -> Result<&str> {
        if data.len() > 4096 {
            return Err("mnemonic size");
        }
        std::str::from_utf8(data).map_err(|_| "mnemonic UTF-8")
    }
    let device = || -> Result<&[u8; 32]> { key.try_into().map_err(|_| "device seed") };
    match op {
        20 if key.is_empty() => Ok(manifest(phrase(input)?)?.to_vec()),
        21 if key.is_empty() => {
            let (manifest, certificate, seed) = enroll(phrase(input)?)?;
            Ok(concat(&[&manifest, &certificate, seed.as_ref()]))
        }
        22 if input.len() >= 273 => {
            seal(1, &input[273..], &input[..160], &input[160..273], device()?)
        }
        23 => {
            let phrase = phrase(key)?;
            let body = open(1, input, phrase)?;
            let backup: Backup = serde_json::from_slice(&body).map_err(|_| "backup schema")?;
            if let Some(ledger) = backup.ledger {
                for frame in ledger.frames {
                    read_event(&unhex(&frame)?, phrase)?;
                }
            }
            Ok(body.to_vec())
        }
        24 if key.is_empty() => {
            let parts = split(input)?;
            Ok(concat(&[&parts[0], &parts[1], &parts[2]]))
        }
        25 if key.is_empty() && input.len() > 1 => {
            let count = input[0] as usize;
            if !(2..=3).contains(&count) || (input.len() - 1) % count != 0 {
                return Err("share count");
            }
            join(
                &input[1..]
                    .chunks_exact((input.len() - 1) / count)
                    .collect::<Vec<_>>(),
            )
        }
        26 if input.len() >= 273 => {
            #[derive(Deserialize)]
            #[serde(deny_unknown_fields)]
            struct Append {
                previous: [u8; 32],
                created: u64,
                action: String,
                record: Option<String>,
            }
            let event: Append =
                serde_json::from_slice(&input[273..]).map_err(|_| "event request")?;
            append_event(
                &input[..160],
                &input[160..273],
                device()?,
                event.previous,
                event.created,
                &event.action,
                event.record.as_deref(),
            )
        }
        27 => Ok(read_event(input, phrase(key)?)?.to_vec()),
        28 => authorize_cut(phrase(key)?, input.try_into().map_err(|_| "head")?),
        29 if key.is_empty() => {
            structure(input, 1)?;
            Ok(vec![1])
        }
        _ => Err("operation"),
    }
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct LocalState<'a> {
    #[serde(borrow)]
    vault: &'a serde_json::value::RawValue,
    manifest: String,
    certificate: String,
    policy: String,
    ledger: IncludedLedger,
    pending: Option<ExportIntent>,
    #[serde(rename="retentionDays")]
    retention_days: Option<u16>,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct ExportIntent {
    names: Vec<String>,
    digests: Vec<String>,
}

pub(crate) fn validate_local(data: &[u8]) -> Result<()> {
    if data.is_empty() || data.len() > crate::runtime::MAX_PLAIN {
        return Err("local size");
    }
    let state: LocalState = serde_json::from_slice(data).map_err(|_| "local schema")?;
    crate::runtime::validate_vault(state.vault.get().as_bytes())?;
    if !matches!(state.policy.as_str(), "off" | "full" | "limited")
        || (state.policy == "limited" && !state.retention_days.is_some_and(|days| (1..=3650).contains(&days)))
        || (state.policy != "limited" && state.retention_days.is_some()) {
        return Err("policy");
    }
    if let Some(intent) = &state.pending {
        if !matches!(intent.names.len(), 1 | 3)
            || intent.names.len() != intent.digests.len()
            || intent.names.iter().any(|name| name.is_empty() || name.len() > 255 || name.contains('/') || name.contains('\0'))
            || intent.digests.iter().any(|value| !lowercase_hex(value,64)) {
            return Err("export intent");
        }
    }
    let identity = unhex(&state.manifest)?;
    verify_certificate(&identity, &unhex(&state.certificate)?)?;
    if state.ledger.frames.len() > 4096
        || state.ledger.frames.iter().map(String::len).sum::<usize>() > 2 * MAX_LEDGER
    {
        return Err("ledger size");
    }
    let frames = state
        .ledger
        .frames
        .iter()
        .map(|frame| unhex(frame))
        .collect::<Result<Vec<_>>>()?;
    let anchor = state.ledger.anchor.as_deref().map(unhex).transpose()?;
    validate_ledger(&identity, &frames, anchor.as_deref(), None)?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rfc9180_x25519_chacha_base() {
        let vectors: Vec<serde_json::Value> = serde_json::from_str(include_str!(
            "../../tests/vectors/hpke-autarke-base-x25519-chacha.json"
        ))
        .unwrap();
        assert_eq!(vectors.len(), 2);
        for vector in vectors {
            assert_eq!(vector["mode"], 0);
            assert_eq!(vector["kem_id"], 32);
            assert_eq!(vector["kdf_id"], 1);
            assert_eq!(vector["aead_id"], 3);
            let raw = |key: &str| unhex(vector[key].as_str().unwrap()).unwrap();
            let (private, public) = K::derive_keypair(&raw("ikmR"));
            assert_eq!(public.to_bytes().as_slice(), raw("pkRm"));
            assert_eq!(
                K::derive_keypair(&raw("ikmE")).1.to_bytes().as_slice(),
                raw("pkEm")
            );
            let enc = <K as Kem>::EncappedKey::from_bytes(&raw("enc")).unwrap();
            let mut context = hpke::setup_receiver::<ChaCha20Poly1305, HkdfSha256, K>(
                &OpModeR::Base,
                &private,
                &enc,
                &raw("info"),
            )
            .unwrap();
            let entry = |key: &str| unhex(vector["encryption"][key].as_str().unwrap()).unwrap();
            assert_eq!(
                context.open(&entry("ct"), &entry("aad")).unwrap(),
                entry("pt")
            );
        }
    }

    #[test]
    fn rfc8032_ed25519_empty_message() {
        let seed =
            unhex("9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60").unwrap();
        let key = SigningKey::from_bytes(seed.as_slice().try_into().unwrap());
        assert_eq!(crate::hex(&key.sign(b"").to_bytes()),"e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e065224901555fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b");
    }

    #[test]
    fn shamir_randomness_failure_and_validation() {
        let fixture: serde_json::Value =
            serde_json::from_str(include_str!("../../tests/vectors/sovereign-m5-v1.json")).unwrap();
        let blob = unhex(fixture["backup"].as_str().unwrap()).unwrap();
        let mut calls = 0;
        let result = split_with(&blob, |bytes| {
            calls += 1;
            if calls == 2 {
                return Err("random");
            }
            bytes.fill(42);
            Ok(())
        });
        assert_eq!(result.unwrap_err(), "random");
        assert_eq!(calls, 2);
        let mut excessive = blob.clone();
        excessive.resize(MAX_ENVELOPE + 1, 0);
        assert!(structure(&excessive, 1).is_err());
        assert!(split(&blob[..53]).is_err());
    }
}
