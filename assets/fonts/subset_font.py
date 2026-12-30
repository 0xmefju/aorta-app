#!/usr/bin/env python3
"""Rebuilds CascadiaMono-Regular.ttf.xh from CascadiaMono-Regular.ttf.

The bundled font keeps every Cascadia Mono glyph whose Unicode code point can be a
letter, mark, digit, punctuation, currency or symbol in a path, currency name or app
label. It drops only terminal/box graphics that cannot appear in such text:
control pictures (U+2400-2429), box drawing (U+2500-257F), block elements
(U+2580-259F), Braille (U+2800-28FF), the Symbols for Legacy Computing blocks
(U+1CC00-1CEFF, U+1FB00-1FBFF), plus glyphs unreachable from the kept cmap and
default OpenType layout. Hinting, GPOS mark/mkmk positioning, GSUB shaping,
the name records and the OFL text are kept; `--no-hinting` changes GDI pixels at
every size from 10 to 32 px, so hinting is required.

The TTF is compressed with ntdll's XPRESS_HUFF (format 4), which is built into
Windows 10/11. LZMS via cabinet.dll is smaller (104,382 B vs 129,323 B for the
current subset) but its first-use DLL load plus decompression costs over 3 ms
instead of under 1 ms, so XPRESS_HUFF is used.

Requires Python 3 and fontTools 4.62.1 (only to regenerate; building Aorta only
needs Blood and clang, because the .xh file is committed).
"""
import ctypes
import hashlib
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SOURCE = os.path.join(HERE, "CascadiaMono-Regular.ttf")
OUT_XH = os.path.join(HERE, "CascadiaMono-Regular.ttf.xh")

# Code point ranges dropped from the original font's cmap.
DROP_RANGES = [
    (0x2400, 0x2429),  # control pictures
    (0x2500, 0x259F),  # box drawing + block elements
    (0x2800, 0x28FF),  # Braille
    (0x1CC00, 0x1CEFF),  # Symbols for Legacy Computing Supplement (block/octant pieces)
    (0x1FB00, 0x1FBFF),  # Symbols for Legacy Computing (sextants/blocks)
]

XPRESS_HUFF = 4


def kept_codepoints(ttf_path):
    from fontTools.ttLib import TTFont
    cmap = TTFont(ttf_path).getBestCmap()
    kept = [cp for cp in sorted(cmap) if not any(a <= cp <= b for a, b in DROP_RANGES)]
    ranges = []
    start = prev = kept[0]
    for cp in kept[1:]:
        if cp == prev + 1:
            prev = cp
        else:
            ranges.append((start, prev))
            start = prev = cp
    ranges.append((start, prev))
    return " ".join(f"{a:04X}-{b:04X}" if a != b else f"{a:04X}" for a, b in ranges)


def compress_xpress_huff(data):
    ntdll = ctypes.WinDLL("ntdll")
    ntdll.RtlGetCompressionWorkSpaceSize.argtypes = [
        ctypes.c_ushort, ctypes.POINTER(ctypes.c_ulong), ctypes.POINTER(ctypes.c_ulong)
    ]
    ntdll.RtlCompressBuffer.argtypes = [
        ctypes.c_ushort, ctypes.c_void_p, ctypes.c_ulong, ctypes.c_void_p,
        ctypes.c_ulong, ctypes.c_ulong, ctypes.POINTER(ctypes.c_ulong), ctypes.c_void_p,
    ]
    ntdll.RtlDecompressBufferEx.argtypes = [
        ctypes.c_ushort, ctypes.c_void_p, ctypes.c_ulong, ctypes.c_void_p,
        ctypes.c_ulong, ctypes.POINTER(ctypes.c_ulong), ctypes.c_void_p,
    ]
    ws_size = ctypes.c_ulong()
    fragment = ctypes.c_ulong()
    status = ntdll.RtlGetCompressionWorkSpaceSize(XPRESS_HUFF, ctypes.byref(ws_size), ctypes.byref(fragment))
    if status != 0:
        raise RuntimeError(f"RtlGetCompressionWorkSpaceSize failed: {status:#x}")
    out = ctypes.create_string_buffer(len(data) + 4096)
    out_len = ctypes.c_ulong()
    ws = ctypes.create_string_buffer(ws_size.value)
    status = ntdll.RtlCompressBuffer(
        XPRESS_HUFF, data, len(data), out, len(out), 4096, ctypes.byref(out_len), ws
    )
    if status != 0:
        raise RuntimeError(f"RtlCompressBuffer failed: {status:#x}")
    packed = out.raw[: out_len.value]
    # Verify the round trip before writing the file.
    check = ctypes.create_string_buffer(len(data))
    final = ctypes.c_ulong()
    ws = ctypes.create_string_buffer(ws_size.value)
    status = ntdll.RtlDecompressBufferEx(
        XPRESS_HUFF, check, len(data), packed, len(packed), ctypes.byref(final), ws
    )
    if status != 0 or final.value != len(data) or check.raw != data:
        raise RuntimeError("XPRESS_HUFF round-trip failed")
    return packed


def main():
    codepoints = kept_codepoints(SOURCE)
    with tempfile.TemporaryDirectory() as tmp:
        out_ttf = os.path.join(tmp, "CascadiaMono-Regular.subset.ttf")
        cmd = [
            sys.executable, "-m", "fontTools.subset", SOURCE,
            f"--unicodes={codepoints}",
            "--name-IDs=0,1,2,3,4,5,6,13,14",
            f"--output-file={out_ttf}",
        ]
        subprocess.check_call(cmd)
        ttf = open(out_ttf, "rb").read()
    packed = compress_xpress_huff(ttf)
    open(OUT_XH, "wb").write(packed)
    print(f"subset TTF: {len(ttf)} B sha256 {hashlib.sha256(ttf).hexdigest()}")
    print(f"packed .xh: {len(packed)} B sha256 {hashlib.sha256(packed).hexdigest()}")


if __name__ == "__main__":
    main()
