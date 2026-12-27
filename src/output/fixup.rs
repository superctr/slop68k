//! Truncated addresses, put in place after linking.
//!
//! The linker of 2500 A.D. cuts an address down to the size of the field it
//! goes in: `dc.w label.and.$ffff` gives the lower word of the address. The
//! GNU linker checks that addresses fit instead, so such fields are left out
//! of the relocations of the code. Each has an entry in a section of its
//! own, which is not loaded: the address of the field, the value, and the
//! size of the field. The first two are relocated in full, and once the
//! program is linked the value is written to the field, cut down to its
//! size.

use super::elf::FIXUP_SECTION;

const SHT_NOBITS: u32 = 8;
const SHF_ALLOC: u32 = 2;

fn u16_at(d: &[u8], at: usize) -> Option<u16> {
    Some(u16::from_be_bytes(d.get(at..at + 2)?.try_into().ok()?))
}

fn u32_at(d: &[u8], at: usize) -> Option<u32> {
    Some(u32::from_be_bytes(d.get(at..at + 4)?.try_into().ok()?))
}

struct Section {
    name: u32,
    kind: u32,
    flags: u32,
    addr: u32,
    offset: usize,
    size: usize,
}

/// Puts the values of the fix-up section of a linked ELF program in their
/// fields. Returns how many there were.
pub fn apply(elf: &mut [u8]) -> Result<usize, String> {
    let bad = || "Not a big-endian 32-bit ELF file".to_string();
    if elf.get(..6) != Some(&[0x7f, b'E', b'L', b'F', 1, 2][..]) {
        return Err(bad());
    }
    let shoff = u32_at(elf, 32).ok_or_else(bad)? as usize;
    let shentsize = u16_at(elf, 46).ok_or_else(bad)? as usize;
    let shnum = u16_at(elf, 48).ok_or_else(bad)? as usize;
    let shstrndx = u16_at(elf, 50).ok_or_else(bad)? as usize;
    if shentsize < 40 {
        return Err(bad());
    }
    let mut sections = Vec::with_capacity(shnum);
    for n in 0..shnum {
        let h = shoff + n * shentsize;
        let field = |k: usize| u32_at(elf, h + k).ok_or_else(bad);
        sections.push(Section {
            name: field(0)?,
            kind: field(4)?,
            flags: field(8)?,
            addr: field(12)?,
            offset: field(16)? as usize,
            size: field(20)? as usize,
        });
    }
    let names = sections.get(shstrndx).ok_or_else(bad)?.offset;
    let name_of = |s: &Section| -> &[u8] {
        let start = names + s.name as usize;
        let rest = elf.get(start..).unwrap_or(&[]);
        &rest[..rest.iter().position(|&b| b == 0).unwrap_or(rest.len())]
    };
    let Some(table) = sections.iter().find(|s| name_of(s) == FIXUP_SECTION.as_bytes()) else {
        return Ok(0);
    };
    let entries: Vec<(u32, u32, u32)> = elf
        .get(table.offset..table.offset + table.size)
        .ok_or_else(bad)?
        .as_chunks::<12>()
        .0
        .iter()
        .map(|e| (u32_at(e, 0).unwrap(), u32_at(e, 4).unwrap(), u32_at(e, 8).unwrap()))
        .collect();
    for &(addr, value, width) in &entries {
        if !matches!(width, 1 | 2 | 4) {
            return Err(format!("Fix-up of {} bytes at ${:08X}", width, addr));
        }
        let section = sections
            .iter()
            .filter(|s| s.flags & SHF_ALLOC != 0 && s.kind != SHT_NOBITS)
            .find(|s| addr >= s.addr && (addr - s.addr) as u64 + width as u64 <= s.size as u64)
            .ok_or_else(|| format!("No section holds the fix-up at ${:08X}", addr))?;
        let at = section.offset + (addr - section.addr) as usize;
        let bytes = value.to_be_bytes();
        let field = elf.get_mut(at..at + width as usize).ok_or_else(bad)?;
        field.copy_from_slice(&bytes[4 - width as usize..]);
    }
    Ok(entries.len())
}
