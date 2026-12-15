#[cfg(not(feature = "experimental-traces"))]
fn main() { eprintln!("Experimental trace adapter excluded from this build."); std::process::exit(2); }

#[cfg(feature = "experimental-traces")]
mod adapter {
// JSON-lines adapter exposing public test traces; never use real secrets.
use serde::de::{self, MapAccess, Visitor};
use serde::{Deserialize, Deserializer};
use serde_json::{json, Map, Value};
use std::fmt;
use std::io::{self, BufRead, Read, Write};

struct Request(Map<String, Value>);
impl<'de> Deserialize<'de> for Request {
    fn deserialize<D: Deserializer<'de>>(deserializer: D) -> Result<Self,D::Error> {
        struct Unique;
        impl<'de> Visitor<'de> for Unique {
            type Value = Request;
            fn expecting(&self, formatter: &mut fmt::Formatter) -> fmt::Result { formatter.write_str("one request object") }
            fn visit_map<A: MapAccess<'de>>(self, mut access: A) -> Result<Self::Value,A::Error> {
                let mut fields = Map::new();
                while let Some((key,value)) = access.next_entry::<String,Value>()? {
                    if fields.insert(key,value).is_some() { return Err(de::Error::custom("duplicate field")); }
                }
                Ok(Request(fields))
            }
        }
        deserializer.deserialize_map(Unique)
    }
}

pub fn run() -> io::Result<()> {
    if std::env::args().skip(1).collect::<Vec<_>>() != ["--public-test-vectors"] {
        eprintln!("Experimental test harness: requires --public-test-vectors; fictional data only.");
        std::process::exit(2);
    }
    const LIMIT: u64 = 65536;
    let mut input = io::stdin().lock();
    let mut output = io::stdout().lock();
    loop {
        let mut raw = Vec::new();
        if input.by_ref().take(LIMIT+1).read_until(b'\n',&mut raw)? == 0 { break; }
        let oversized = raw.len() > LIMIT as usize;
        if oversized && !raw.ends_with(b"\n") {
            loop {
                let mut tail = Vec::new();
                if input.by_ref().take(LIMIT+1).read_until(b'\n',&mut tail)? == 0 || tail.ends_with(b"\n") { break; }
            }
        }
        let result = if oversized { Err("invalid_request") } else {
            serde_json::from_slice::<Request>(&raw).map_err(|_|"invalid_request").and_then(|r| autarke_core::handle(&r.0))
        };
        let answer = match result { Ok(value) => json!({"ok":true,"result":value}), Err(code) => json!({"ok":false,"error":code}) };
        serde_json::to_writer(&mut output,&answer)?;
        output.write_all(b"\n")?;
        output.flush()?;
    }
    Ok(())
}

}
#[cfg(feature = "experimental-traces")]
fn main() -> std::io::Result<()> { adapter::run() }
