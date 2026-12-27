//! Compares what is assembled from source written for the 2500 A.D.
//! assembler with what the original assembler and linker made of it.
//!
//! The cases in tests/ad2500 were assembled with X68K and linked on their
//! own at address 0 with L68K; tests/regen_2500ad.sh makes the S-records
//! that are kept next to them. Here each case is assembled as a relocatable
//! module, as 2500 A.D. would, and linked at address 0 by applying its
//! relocations.

use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

use slop68k::m68k::fixup::FixKind;
use slop68k::options::Options;
use slop68k::value::Base;
use slop68k::Config;

fn case(name: &str) -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tests").join("ad2500").join(name)
}

/// Assembles a case and links it at address 0.
fn assemble(name: &str) -> Vec<u8> {
    let mut cfg = Config::new(case(&format!("{}.asm", name)).to_str().unwrap());
    cfg.options = Options::ad2500();
    cfg.relocatable = true;
    let asm = slop68k::assemble(&cfg);
    let messages: Vec<String> = asm.messages.iter().map(|m| m.to_string()).collect();
    assert!(asm.ok(), "{}", messages.join("\n"));
    assert_eq!(asm.warnings, 0, "{}", messages.join("\n"));

    // The only section with code is the one 2500 A.D. calls CODE.
    let with_code: Vec<usize> = (0..asm.sections.len()).filter(|&i| asm.sections[i].has_data()).collect();
    assert_eq!(with_code, [1], "code outside of the default section");
    let text = &asm.sections[1];
    let mut image: Vec<u8> = Vec::new();
    for c in &text.chunks {
        let end = c.addr as usize + c.data.len();
        if image.len() < end {
            image.resize(end, 0);
        }
        image[c.addr as usize..end].copy_from_slice(&c.data);
    }
    for r in &asm.relocs {
        assert_eq!(r.section, 1);
        assert_eq!(r.base, Base::Section(1), "relocation against something other than the section");
        let at = r.offset as usize;
        let pc_relative = matches!(r.kind, FixKind::Branch8 | FixKind::Branch16 | FixKind::PcDisp8 | FixKind::PcDisp16);
        let mut v = r.addend as u32;
        if pc_relative {
            v = v.wrapping_sub(r.offset);
        }
        let width = r.kind.width();
        let bytes = v.to_be_bytes();
        image[at..at + width].copy_from_slice(&bytes[4 - width..]);
    }
    image
}

/// Reads the S-records of the expected output.
fn expected(name: &str) -> Vec<u8> {
    let text = std::fs::read_to_string(case(&format!("{}.s28", name))).unwrap();
    let mut mem = BTreeMap::new();
    for line in text.lines() {
        let line = line.trim();
        let Some(kind) = line.strip_prefix('S').and_then(|l| l.chars().next()) else { continue };
        let addr_len = match kind {
            '1' => 2,
            '2' => 3,
            '3' => 4,
            _ => continue,
        };
        let bytes: Vec<u8> = (2..line.len()).step_by(2).map(|i| u8::from_str_radix(&line[i..i + 2], 16).unwrap()).collect();
        let count = bytes[0] as usize;
        let addr = bytes[1..1 + addr_len].iter().fold(0usize, |a, &b| a << 8 | b as usize);
        let data = &bytes[1 + addr_len..count];
        for (n, &b) in data.iter().enumerate() {
            mem.insert(addr + n, b);
        }
    }
    let size = mem.keys().next_back().map_or(0, |&a| a + 1);
    (0..size).map(|a| mem.get(&a).copied().unwrap_or(0)).collect()
}

fn check(name: &str) {
    let got = assemble(name);
    let want = expected(name);
    if got != want {
        let at = got.iter().zip(&want).position(|(a, b)| a != b).unwrap_or(got.len().min(want.len()));
        panic!(
            "{}: differs from offset ${:x}; {} bytes against {}\n got  {:02x?}\n want {:02x?}",
            name,
            at,
            got.len(),
            want.len(),
            &got[at..(at + 16).min(got.len())],
            &want[at..(at + 16).min(want.len())]
        );
    }
}

#[test]
fn expressions() {
    check("expressions");
}

#[test]
fn directives() {
    check("directives");
}

#[test]
fn macros() {
    check("macros");
}

#[test]
fn instructions() {
    check("instructions");
}
