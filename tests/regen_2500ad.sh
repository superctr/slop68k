#!/bin/bash
# Regenerates the expected output of the 2500 A.D. test cases with the
# original assembler and linker, run under emu2 (a DOS emulator).
#
#   EMU2=/path/to/emu2 X68K=/path/to/X68K.EXE L68K=/path/to/L68K.EXE \
#       tests/regen_2500ad.sh [case ...]
#
# Each case is a source file in tests/ad2500. It is assembled and then
# linked on its own at address 0, and the S-records the linker writes are
# kept next to it, for the tests to compare against.

set -e
: "${EMU2:?set EMU2 to the path of emu2}"
: "${X68K:?set X68K to the path of X68K.EXE}"
: "${L68K:?set L68K to the path of L68K.EXE}"
EMU2=$(realpath "$EMU2")
X68K=$(realpath "$X68K")
L68K=$(realpath "$L68K")
cd "$(dirname "$0")/ad2500"
cases_dir=$(pwd)

cases=("$@")
[ ${#cases[@]} -eq 0 ] && cases=(*.asm)

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$X68K" "$work/X68K.EXE"
cp "$L68K" "$work/L68K.EXE"

dos() {
    (cd "$work" && EMU2_DRIVE_C="$work" "$EMU2" "$@" < /dev/null)
}

for src in "${cases[@]}"; do
    name=$(basename "$src" .asm)
    cp "$name.asm" "$work/"
    rm -f "$work/$name.obj" "$work/$name.s28"
    dos X68K.EXE -q "$name" "$name" > "$work/$name.out"
    if grep -q '\*\*\*\*\*' "$work/$name.out"; then
        cat "$work/$name.out"
        echo "$name: errors from the assembler" >&2
        exit 1
    fi
    # The linker asks for the address of each section of the module: the
    # code, and the section for absolute short addresses if it is used.
    {
        printf '.\\%s\r\n0\r\n' "$name"
        grep -qi '\.section' "$name.asm" && printf '_\r\n'
        printf '_\r\n.\\%s\r\n_\r\nsd\r\n' "$name"
    } > "$work/$name.lnk"
    dos L68K.EXE "$name.lnk" > "$work/$name.link"
    if ! grep -q 'Link Errors :  0' "$work/$name.link"; then
        cat "$work/$name.link"
        echo "$name: errors from the linker" >&2
        exit 1
    fi
    cp "$work/$name.s28" "$cases_dir/$name.s28"
    echo "$name"
done
