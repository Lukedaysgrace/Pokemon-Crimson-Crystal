#!/usr/bin/env python3
"""Build tcg_standalone.gbc: the TCG banks with a test ROM0.

usage: standalone.py <rgbds directory> <output rom>

Crimson Crystal is not involved. The banks are at the same numbers as in the
finished game, so the ROM is 4 MiB and mostly empty. The header says MBC5: the
engine only ever writes 8-bit ROM bank numbers to $2000-$2fff, which MBC5 and
MBC30 treat alike, and emulators that mask MBC3 bank numbers can run it.
"""

import subprocess
import sys
import tempfile
from pathlib import Path

TCG = Path(__file__).resolve().parents[2] / 'tcg'


def main():
    rgbds, out = Path(sys.argv[1]), Path(sys.argv[2])
    with tempfile.TemporaryDirectory() as tmp:
        o, rom0 = Path(tmp) / 'rom0.o', Path(tmp) / 'rom0.bin'
        subprocess.run([rgbds / 'rgbasm', '-I', TCG / 'src/', '-I', TCG / 'standalone/',
                        '-o', o, TCG / 'standalone/rom0.asm'], check=True)
        subprocess.run([rgbds / 'rgblink', '-o', rom0, '-n', out.with_suffix('.rom0.sym'), o], check=True)
        rom = bytearray(b'\xff' * 0x400000)
        data = rom0.read_bytes()[:0x4000]
        rom[:len(data)] = data
    for f in sorted((TCG / 'bin').glob('bank_*.bin')):
        bank = int(f.stem.split('_')[1], 16)
        rom[bank * 0x4000:(bank + 1) * 0x4000] = f.read_bytes()
    out.write_bytes(rom)
    subprocess.run([rgbds / 'rgbfix', '-C', '-j', '-v', '-m', '0x1b', '-r', '0x05',
                    '-t', 'TCGTEST', out], check=True)


if __name__ == '__main__':
    main()
