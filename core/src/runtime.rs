//! Bounded, traceless native ABI. No PRK or diagnostic operation is exported.
use aes_gcm::{Aes256Gcm, Nonce, aead::{Aead, KeyInit, Payload}};
use hkdf::Hkdf;
use hmac::{Hmac, Mac};
use serde::Deserialize;
use sha2::Sha256;
use std::{collections::BTreeSet, ptr};
use zeroize::{Zeroize, Zeroizing};

type Result<T> = std::result::Result<T, &'static str>;
pub const MAX_PLAIN:usize=16*1024*1024;
const MAGIC:&[u8;8]=b"AUTARKE\0";

#[derive(Deserialize,Clone)]
#[serde(deny_unknown_fields)]
pub struct Parameters {
    pub protocol:String,pub normalization:String,pub original_domain:String,pub domain:String,
    pub username:String,pub revision:u32,pub profile:String,
}
impl Drop for Parameters {fn drop(&mut self){self.original_domain.zeroize();self.domain.zeroize();self.username.zeroize();}}
impl Parameters {
    fn validate(&self)->Result<()> {
        if self.protocol!="autarke/v1" || self.normalization!="domain-v1" {return Err("version");}
        if self.original_domain.len()>65536 {return Err("domain");}
        let keep=crate::normalize_domain(&self.original_domain,false)?;
        let strip=crate::normalize_domain(&self.original_domain,true).ok();
        if keep!=self.domain && strip.as_deref()!=Some(self.domain.as_str()) {return Err("domain");}
        crate::credential_prefix(&self.domain,&self.username,self.revision,&self.profile)?;
        Ok(())
    }
}
#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Credential {
    id:String,title:String,url:String,display_username:String,notes:String,favorite:bool,kind:String,
    created_at:u64,modified_at:u64,deleted_at:Option<u64>,derivation:Option<Parameters>,
    history:Vec<Parameters>,password:Option<String>,
}
impl Drop for Credential {fn drop(&mut self){self.title.zeroize();self.url.zeroize();self.display_username.zeroize();self.notes.zeroize();if let Some(password)=self.password.as_mut(){password.zeroize();}}}
#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Vault {schema:u32,identity_id:String,credentials:Vec<Credential>}
pub(crate) fn uuid4(text:&str)->bool {
    text.len()==36 && text.bytes().enumerate().all(|(i,b)| if [8,13,18,23].contains(&i) {b==b'-'} else {b.is_ascii_digit() || (b'a'..=b'f').contains(&b)})
        && text.as_bytes()[14]==b'4' && b"89ab".contains(&text.as_bytes()[19])
}
pub fn validate_vault(bytes:&[u8])->Result<()> {
    if bytes.is_empty() || bytes.len()>MAX_PLAIN {return Err("size");}
    let state:Vault=serde_json::from_slice(bytes).map_err(|_|"schema")?;
    if state.schema!=1 || !uuid4(&state.identity_id) || state.credentials.len()>10000 {return Err("schema");}
    let mut ids=BTreeSet::new();
    for c in &state.credentials {
        let _=(c.favorite,c.deleted_at);
        if !uuid4(&c.id) || !ids.insert(c.id.clone()) || c.title.len()>256 || c.url.len()>2048 || c.display_username.len()>1024
            || c.notes.len()>16384 || c.modified_at<c.created_at || c.deleted_at.is_some_and(|d| d<c.created_at || d>c.modified_at) || c.history.len()>1000 {return Err("schema");}
        match c.kind.as_str() {
            "deterministic"=>{
                c.derivation.as_ref().ok_or("schema")?.validate()?;
                if c.password.is_some(){return Err("schema");}
                for p in &c.history {p.validate()?;}
            },
            "conventional"=>{
                let password=c.password.as_ref().ok_or("schema")?;
                if password.is_empty() || password.len()>4096 || password.chars().any(|c| (c as u32)<32 || (0x7f..=0x9f).contains(&(c as u32)))
                    || c.derivation.is_some() || !c.history.is_empty(){return Err("schema");}
            },
            _=>return Err("schema"),
        }
    }
    Ok(())
}
fn random(bytes:&mut[u8])->Result<()> {getrandom::getrandom(bytes).map_err(|_|"random")}
pub fn operational_keys(mnemonic:&str)->Result<Vec<u8>> {
    let (entropy,normalized)=crate::decode_mnemonic(mnemonic)?;
    let mut entropy=Zeroizing::new(entropy);let mut normalized=Zeroizing::new(normalized);normalized.zeroize();
    let hk=Hkdf::<Sha256>::new(Some(b"autarke/v1/root"),&entropy);
    let mut output=vec![0;64];
    hk.expand(b"autarke/v1/password",&mut output[..32]).map_err(|_|"crypto")?;
    hk.expand(b"autarke/v1/vault",&mut output[32..]).map_err(|_|"crypto")?;
    entropy.zeroize();Ok(output)
}
pub fn password(key:&[u8],parameters:&Parameters)->Result<Vec<u8>> {
    if key.len()!=32{return Err("key");}parameters.validate()?;
    let prefix=Zeroizing::new(crate::credential_prefix(&parameters.domain,&parameters.username,parameters.revision,&parameters.profile)?);
    let (length,alphabet,threshold)=crate::profile_config(&parameters.profile)?;
    let mut counter=0u64;let mut block=Zeroizing::new(Vec::new());let mut offset=0;
    let mut candidate=Zeroizing::new(Vec::new());
    loop {
        if offset==block.len() {
            let index=u32::try_from(counter).map_err(|_|"counter")?;
            let mut mac=<Hmac<Sha256> as Mac>::new_from_slice(key).map_err(|_|"key")?;
            mac.update(&prefix);mac.update(&index.to_be_bytes());
            block.zeroize();*block=mac.finalize().into_bytes().to_vec();offset=0;counter+=1;
        }
        let b=block[offset];offset+=1;if b>=threshold {continue;}
        candidate.push(alphabet[b as usize%alphabet.len()]);
        if candidate.len()==length {
            let valid=parameters.profile=="pin-v1" || (candidate.iter().any(u8::is_ascii_uppercase)&&candidate.iter().any(u8::is_ascii_lowercase)&&candidate.iter().any(u8::is_ascii_digit)
                &&(parameters.profile=="compatible-v1"||candidate.iter().any(|c|b"!@#$%&*+-_".contains(c))));
            if valid {return Ok(candidate.to_vec());}candidate.zeroize();candidate.clear();
        }
    }
}
fn file_key(key:&[u8],salt:&[u8])->Result<Zeroizing<[u8;32]>> {
    if key.len()!=32{return Err("key");}let mut out=Zeroizing::new([0;32]);
    Hkdf::<Sha256>::new(Some(salt),key).expand(b"autarke/v1/vault-file",out.as_mut()).map_err(|_|"crypto")?;Ok(out)
}
fn seal_with(key:&[u8],plain:&[u8],mut rng:impl FnMut(&mut[u8])->Result<()>)->Result<Vec<u8>> {
    validate_vault(plain)?;
    seal_version(key,plain,1,&mut rng)
}
fn seal_version(key:&[u8],plain:&[u8],version:u16,mut rng:impl FnMut(&mut[u8])->Result<()>)->Result<Vec<u8>> {
    let mut header=vec![0;60];header[..8].copy_from_slice(MAGIC);header[8..10].copy_from_slice(&version.to_be_bytes());
    header[10..12].copy_from_slice(&1u16.to_be_bytes());header[12..16].copy_from_slice(&(plain.len() as u32).to_be_bytes());
    rng(&mut header[16..48])?;rng(&mut header[48..60])?;
    let subkey=file_key(key,&header[16..48])?;
    let cipher=Aes256Gcm::new_from_slice(subkey.as_ref()).map_err(|_|"key")?;
    let encrypted=cipher.encrypt(Nonce::from_slice(&header[48..60]),Payload{msg:plain,aad:&header}).map_err(|_|"crypto")?;
    header.extend(encrypted);Ok(header)
}
pub fn seal(key:&[u8],plain:&[u8])->Result<Vec<u8>> {seal_with(key,plain,random)}
pub fn open(key:&[u8],data:&[u8])->Result<Vec<u8>> {
    let mut plain=open_version(key,data,1)?;
    if let Err(error)=validate_vault(&plain){plain.zeroize();return Err(error);}
    Ok(plain)
}
fn open_version(key:&[u8],data:&[u8],version:u16)->Result<Vec<u8>> {
    if data.len()<77 || data.len()>MAX_PLAIN+76 || &data[..8]!=MAGIC || data[8..10]!=version.to_be_bytes() || data[10..12]!=1u16.to_be_bytes(){return Err("format");}
    let size=u32::from_be_bytes(data[12..16].try_into().map_err(|_|"format")?) as usize;
    if size==0 || size>MAX_PLAIN || data.len()!=size+76 {return Err("size");}
    let subkey=file_key(key,&data[16..48])?;
    let cipher=Aes256Gcm::new_from_slice(subkey.as_ref()).map_err(|_|"key")?;
    cipher.decrypt(Nonce::from_slice(&data[48..60]),Payload{msg:&data[60..],aad:&data[..60]}).map_err(|_|"authentication")
}
#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Generator {length:usize,groups:u8}
fn generate(config:Generator)->Result<Vec<u8>> {
    if !(8..=128).contains(&config.length) || config.groups==0 || config.groups>15 {return Err("generator");}
    let groups:[&[u8];4]=[b"ABCDEFGHIJKLMNOPQRSTUVWXYZ",b"abcdefghijklmnopqrstuvwxyz",b"0123456789",b"!@#$%&*+-_"];
    let alphabet:Vec<u8>=groups.iter().enumerate().filter(|(i,_)|config.groups&(1<<i)!=0).flat_map(|(_,g)|g.iter().copied()).collect();
    let threshold=256/alphabet.len()*alphabet.len();let mut candidate=Zeroizing::new(Vec::new());
    loop {
        let mut bytes=Zeroizing::new([0;128]);random(bytes.as_mut())?;
        for b in bytes.iter(){if (*b as usize)>=threshold{continue;}candidate.push(alphabet[*b as usize%alphabet.len()]);
            if candidate.len()==config.length {
                if groups.iter().enumerate().all(|(i,g)|config.groups&(1<<i)==0 || candidate.iter().any(|b|g.contains(b))){return Ok(candidate.to_vec());}
                candidate.zeroize();candidate.clear();
            }
        }
    }
}
pub fn invoke(operation:u32,input:&[u8],key:&[u8])->Result<Vec<u8>> {
    #[cfg(feature = "sovereign")]
    if operation==30 || operation==31 {
        return if operation==30 {
            crate::sovereign::validate_local(input)?;
            seal_version(key,input,2,random)
        }else{
            let mut plain=open_version(key,input,2)?;
            if let Err(error)=crate::sovereign::validate_local(&plain){plain.zeroize();return Err(error);}
            Ok(plain)
        };
    }
    #[cfg(feature = "sovereign")]
    if (20..=29).contains(&operation) {return crate::sovereign::invoke(operation,input,key);}
    if input.len()>MAX_PLAIN+76{return Err("size");}
    match operation {
        1=>{if !input.is_empty() || !key.is_empty(){return Err("input");}let mut entropy=Zeroizing::new([0;32]);random(entropy.as_mut())?;Ok(crate::encode_entropy(entropy.as_ref())?.into_bytes())},
        2=>{if !key.is_empty(){return Err("input");}operational_keys(std::str::from_utf8(input).map_err(|_|"utf8")?)},
        3=>{let params:Parameters=serde_json::from_slice(input).map_err(|_|"schema")?;password(key,&params)},
        4=>seal(key,input),5=>open(key,input),
        6=>{if !key.is_empty(){return Err("input");}generate(serde_json::from_slice(input).map_err(|_|"schema")?)},
        7=>{#[derive(Deserialize)] #[serde(deny_unknown_fields)] struct Domain{source:String,strip_www:bool}
            let d:Domain=serde_json::from_slice(input).map_err(|_|"schema")?;Ok(crate::normalize_domain(&d.source,d.strip_www)?.into_bytes())},
        _=>Err("operation"),
    }
}
#[repr(C)]
pub struct Buffer {pub data:*mut u8,pub length:usize}
/// Caller owns valid borrowed input/key slices and an exclusive output pointer.
/// Output must be freed exactly once with autarke_buffer_free; never free foreign pointers.
#[no_mangle]
pub unsafe extern "C" fn autarke_call(operation:u32,input:*const u8,input_len:usize,key:*const u8,key_len:usize,out:*mut Buffer)->i32 {
    if out.is_null(){return 1;}ptr::write(out,Buffer{data:ptr::null_mut(),length:0});
    let max_input=MAX_PLAIN+76;
    let max_key=64;
    #[cfg(feature = "sovereign")]
    let (max_input,max_key) = match operation {
        25 => (3*(crate::sovereign::MAX_ENVELOPE+65)+1,0),
        20..=29 => (crate::sovereign::MAX_ENVELOPE,4096),
        _ => (max_input,max_key),
    };
    if input_len>max_input || key_len>max_key || (input.is_null()&&input_len!=0)||(key.is_null()&&key_len!=0){return 1;}
    let result=std::panic::catch_unwind(||{
        let bytes=if input_len==0{&[][..]}else{std::slice::from_raw_parts(input,input_len)};
        let keys=if key_len==0{&[][..]}else{std::slice::from_raw_parts(key,key_len)};
        invoke(operation,bytes,keys)
    });
    match result {
        Ok(Ok(bytes))=>{let slice=bytes.into_boxed_slice();let length=slice.len();let data=Box::into_raw(slice) as *mut u8;ptr::write(out,Buffer{data,length});0},
        Ok(Err("random"))=>3,Ok(Err("authentication"))=>2,Ok(Err("format"|"version"))=>4,Ok(Err(_))=>1,Err(_)=>5,
    }
}
#[no_mangle]
pub unsafe extern "C" fn autarke_buffer_free(buffer:Buffer) {
    if !buffer.data.is_null(){let mut owned=Box::from_raw(ptr::slice_from_raw_parts_mut(buffer.data,buffer.length));owned.zeroize();drop(owned);}
}
#[cfg(test)]
mod tests {
    use super::*;
    fn state()->Vec<u8>{br#"{"schema":1,"identity_id":"00000000-0000-4000-8000-000000000001","credentials":[]}"#.to_vec()}
    #[test]fn vault_roundtrip_and_freshness(){let a=seal(&[1;32],&state()).unwrap();let b=seal(&[1;32],&state()).unwrap();assert_ne!(&a[16..48],&b[16..48]);assert_ne!(&a[48..60],&b[48..60]);assert_eq!(open(&[1;32],&a).unwrap(),state());}
    #[test]fn corruption_and_wrong_keys(){let file=seal(&[1;32],&state()).unwrap();assert!(open(&[2;32],&file).is_err());for index in 0..file.len(){let mut data=file.clone();data[index]^=1;assert!(open(&[1;32],&data).is_err());}}
    #[test]fn lengths_versions_and_rng(){let file=seal(&[1;32],&state()).unwrap();for n in 0..file.len(){assert!(open(&[1;32],&file[..n]).is_err());}let mut extra=file.clone();extra.push(0);assert!(open(&[1;32],&extra).is_err());assert!(seal_with(&[1;32],&state(), |_|Err("random")).is_err());assert!(seal(&[1;32],&vec![0;MAX_PLAIN+1]).is_err());}
    #[test]fn schema_rejects_ambiguous(){for value in [br#"{"schema":1,"schema":1,"identity_id":"00000000-0000-4000-8000-000000000001","credentials":[]}"#.as_slice(),b"{}",br#"{"schema":1,"identity_id":"00000000-0000-4000-8000-000000000001","credentials":[],"unknown":1}"#]{assert!(validate_vault(value).is_err());}}
    #[test]fn native_matches_all_public_vectors(){let json:serde_json::Value=serde_json::from_str(include_str!("../../tests/vectors/derivation-v1.json")).unwrap();for v in json["vectors"].as_array().unwrap(){let r=&v["expected"]["result"];let params=serde_json::from_value(serde_json::json!({"protocol":"autarke/v1","normalization":"domain-v1","original_domain":r["domain"],"domain":r["domain"],"username":r["username"],"revision":r["revision"],"profile":r["profile"]})).unwrap();let keys=operational_keys(r["mnemonic"].as_str().unwrap()).unwrap();assert_eq!(crate::hex(&keys[..32]),r["sector_keys_hex"]["password"]);assert_eq!(crate::hex(&keys[32..]),r["sector_keys_hex"]["vault"]);assert_eq!(String::from_utf8(password(&keys[..32],&params).unwrap()).unwrap(),r["password"]);}}
    #[test]fn random_generator_groups(){for groups in 1..16{for length in [8,24,128]{let out=generate(Generator{length,groups}).unwrap();assert_eq!(out.len(),length);for (i,g) in [b"ABCDEFGHIJKLMNOPQRSTUVWXYZ".as_slice(),b"abcdefghijklmnopqrstuvwxyz",b"0123456789",b"!@#$%&*+-_"].iter().enumerate(){if groups&(1<<i)!=0{assert!(out.iter().any(|b|g.contains(b)));}else{assert!(!out.iter().any(|b|g.contains(b)));}}}}assert!(generate(Generator{length:7,groups:15}).is_err());assert!(generate(Generator{length:24,groups:0}).is_err());}
}
